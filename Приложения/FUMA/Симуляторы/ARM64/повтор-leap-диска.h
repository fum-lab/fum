#define FUMA_A64_SHEET_CHORD
#include "разметка-холста.h"
#undef FUMA_A64_SHEET_CHORD

#define LEAP_KEY(key) text(key, sizeof(key) - 1)

enum { LEAP_SECTOR = 512, LEAP_REPORT_SIZE = 16, LEAP_DISK_SIZE = 8 * LEAP_SECTOR };

static uint64_t leap_disk_word(const unsigned char *bytes) {
    uint64_t value = 0;
    for (unsigned i = 0; i < 8; ++i) value |= (uint64_t)bytes[i] << (8 * i);
    return value;
}

static int leap_disk_zeroes(const unsigned char *bytes, uint32_t length) {
    for (uint32_t i = 0; i < length; ++i) if (bytes[i]) return 0;
    return 1;
}

// Меняет только входы, которые в проверочном графе поступают с диска.
static int leap_set(Value object, Value key, Value value) {
    if (object.kind != OBJECT || value.kind == INVALID) return 1;
    for (uint32_t i = 0; i < object.count; ++i) {
        uint32_t cell = (uint32_t)object.data + i * 2;
        if (same_text(cells[cell], key)) {
            cells[cell + 1] = value;
            return 0;
        }
    }
    return 1;
}

static Value leap_hid_event(uint32_t number, uint32_t key, int pressed, uint32_t modifiers) {
    Value event = reserve(OBJECT, 4);
    if (failed) return invalid();
    cells[event.data] = LEAP_KEY("номер");
    cells[event.data + 1] = (Value){number, 0, INT};
    cells[event.data + 2] = LEAP_KEY("клавиша");
    cells[event.data + 3] = (Value){key, 0, INT};
    cells[event.data + 4] = LEAP_KEY("фаза");
    cells[event.data + 5] = pressed ? LEAP_KEY("вниз") : LEAP_KEY("вверх");
    cells[event.data + 6] = LEAP_KEY("модификаторы");
    cells[event.data + 7] = (Value){modifiers, 0, INT};
    return event;
}

static Value leap_disk_events(const unsigned char *journal, uint32_t reports) {
    Value events = reserve(ARRAY, reports);
    if (failed) return invalid();
    uint32_t modifiers = 0, key = 0, count = 0;
    for (uint32_t i = 0; i < reports; ++i) {
        const unsigned char *report = journal + LEAP_REPORT_SIZE * (i + 1);
        // Профиль проверяет одиночную клавишу и любой один Command.
        uint32_t next_modifiers = report[8], next_key = report[10];
        if (!leap_disk_zeroes(report, 8) || report[9] || !leap_disk_zeroes(report + 11, 5) ||
            (next_modifiers != 0 && next_modifiers != 8 && next_modifiers != 128) ||
            (next_key && (next_key < 4 || next_key > 223))) return invalid();

        uint32_t changed_command = modifiers ^ next_modifiers;
        int pressed = next_key != 0;
        uint32_t usage = 0;
        if (changed_command) {
            if (next_key || key || changed_command == 136) return invalid();
            usage = changed_command == 8 ? 227 : 231;
            pressed = next_modifiers != 0;
        } else if (next_key != key && next_key) {
            if (key) return invalid();
            usage = next_key;
        }
        modifiers = next_modifiers;
        key = next_key;

        // Отпускание обычной клавиши и повтор HID-отчёта здесь не меняют редактор.
        if (usage) {
            if (count == events.count) return invalid();
            cells[events.data + count] = leap_hid_event(count + 1, usage, pressed, modifiers ? 8 : 0);
            if (failed) return invalid();
            ++count;
        }
    }
    if (!count || modifiers || key) return invalid();
    events.count = count;
    return events;
}

static Value replay_leap_disk(const unsigned char *disk, Value input, Value (*step)(Value)) {
    uint64_t reports = leap_disk_word(disk + 8);
    if (!same_text(text(disk, 8), LEAP_KEY("FUMAINP2")) || !reports || reports > 30 ||
        !leap_disk_zeroes(disk + 3 * LEAP_SECTOR, LEAP_DISK_SIZE - 3 * LEAP_SECTOR)) return invalid();

    const unsigned char *seed = disk + LEAP_SECTOR;
    if (leap_disk_word(seed) != 0 || leap_disk_word(seed + 8) != 1 || leap_disk_word(seed + 16) != 0 ||
        seed[SHEET_EXTENDED_OFFSET] > 1 || (!seed[SHEET_EXTENDED_OFFSET] && seed[24] > 60)) return invalid();
    Value original = text(seed + 25, seed[24]);
    uint32_t bounds[EDITOR_OFFSET_CAPACITY], count;
    if (editor_offsets(original, bounds, &count)) return invalid();
    uint32_t caret = 0;
    while (caret < count && bounds[caret] != seed[SHEET_CARET_OFFSET]) ++caret;
    if (caret == count) return invalid();

    Value memory = path(input, LEAP_KEY("память"), 0);
    Value events = leap_disk_events(disk, (uint32_t)reports);
    Value position = {caret, 0, INT};
    if (failed || leap_set(memory, LEAP_KEY("текст"), original) ||
        leap_set(memory, LEAP_KEY("начало"), position) || leap_set(memory, LEAP_KEY("конец"), position))
        return invalid();

    Value result = {0, 0, NIL};
    for (uint32_t i = 0; i < events.count; ++i) {
        if (leap_set(input, LEAP_KEY("событие"), cells[events.data + i])) return invalid();
        result = step(input);
        if (failed ||
            leap_set(input, LEAP_KEY("память"), path(result, LEAP_KEY("память"), 0)) ||
            leap_set(input, LEAP_KEY("поиск"), path(result, LEAP_KEY("поиск"), 0)) ||
            leap_set(input, LEAP_KEY("последний"), path(result, LEAP_KEY("последний"), 0)))
            return invalid();
    }
    return result;
}

static int check_leap_replay(Value actual, Value expected) {
    if (failed) return 1;
    Value completion = path(expected, LEAP_KEY("конец"), 0);
    return !equal(path(actual, LEAP_KEY("память"), 0), path(completion, LEAP_KEY("память"), 0)) ||
        !equal(path(actual, LEAP_KEY("исход"), 0), path(completion, LEAP_KEY("исход"), 0)) ||
        !equal(path(actual, LEAP_KEY("поиск"), 0), path(expected, LEAP_KEY("поиск"), 0)) ||
        !equal(path(actual, LEAP_KEY("последний"), 0), path(expected, LEAP_KEY("последний"), 0)) || failed;
}

static int stage_leap_snapshot(unsigned char *disk, Value result) {
    const unsigned char *seed = disk + LEAP_SECTOR;
    unsigned char *snapshot = disk + 2 * LEAP_SECTOR;
    Value memory = path(result, LEAP_KEY("память"), 0);
    Value original = path(memory, LEAP_KEY("текст"), 0);
    Value start = path(memory, LEAP_KEY("начало"), 0), end = path(memory, LEAP_KEY("конец"), 0);
    if (failed || original.kind != TEXT || start.kind != INT || end.kind != INT ||
        !same_text(original, text(seed + 25, seed[24]))) return 1;

    uint32_t bounds[EDITOR_OFFSET_CAPACITY], count;
    if (editor_offsets(original, bounds, &count) || start.data < 0 ||
        end.data < start.data || end.data >= count) return 1;

    // FUMAINP2 сохраняет каретку; полное выделение и шаблон следуют из отчётов.
    int existing = !leap_disk_zeroes(snapshot, LEAP_SECTOR);
    for (uint32_t i = 0; i < LEAP_SECTOR; ++i) {
        unsigned char byte = i == SHEET_CARET_OFFSET ? (unsigned char)bounds[start.data] : seed[i];
        if (existing && snapshot[i] != byte) return 1;
        snapshot[i] = byte;
    }
    return 0;
}

#undef LEAP_KEY
