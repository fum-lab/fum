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

typedef struct { int visible, extended; uint32_t selection; } LeapSheetState;

static Value leap_number(uint64_t number) {
    return (Value){(int64_t)number, 0, INT};
}

static Value leap_disk_record(uint64_t kind, uint64_t payload) {
    Value record = reserve(ARRAY, 3);
    if (failed) return invalid();
    cells[record.data] = leap_number(kind);
    cells[record.data + 1] = leap_number((uint32_t)payload);
    cells[record.data + 2] = leap_number(payload >> 32);
    return record;
}

static Value leap_disk_events(const unsigned char *journal, uint32_t reports) {
    Value events = reserve(ARRAY, reports);
    if (failed) return invalid();
    uint32_t modifiers = 0, key = 0, count = 0;
    for (uint32_t i = 0; i < reports; ++i) {
        const unsigned char *report = journal + LEAP_REPORT_SIZE * (i + 1);
        uint64_t kind = leap_disk_word(report);
        if (kind) {
            uint64_t payload = leap_disk_word(report + 8);
            if (modifiers || key || kind > 4 || ((kind == 2 || kind == 3) && payload >> 32))
                return invalid();
            cells[events.data + count++] = leap_disk_record(kind, payload);
            if (failed) return invalid();
            continue;
        }
        // Профиль проверяет одиночную клавишу и любой один Command.
        uint32_t next_modifiers = report[8], next_key = report[10];
        if (report[9] || !leap_disk_zeroes(report + 11, 5) ||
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

static Value leap_scalar(uint32_t scalar) {
    if (scalar < 0x20 || (scalar >= 0x7f && scalar < 0xa0) ||
        (scalar >= 0xd800 && scalar <= 0xdfff) || scalar >= 0x110000) return invalid();
    Value storage = reserve(ARRAY, 1);
    if (failed) return invalid();
    unsigned char *bytes = (unsigned char *)&cells[storage.data];
    if (scalar < 0x80) {
        bytes[0] = (unsigned char)scalar;
        return text(bytes, 1);
    }
    uint32_t count = scalar < 0x800 ? 2 : (scalar < 0x10000 ? 3 : 4);
    for (uint32_t i = count - 1; i > 0; --i) {
        bytes[i] = (unsigned char)(0x80 | (scalar & 63));
        scalar >>= 6;
    }
    bytes[0] = (unsigned char)((0xff << (8 - count)) | scalar);
    return text(bytes, count);
}

static uint32_t leap_boundary(const uint32_t *bounds, uint32_t count, uint32_t byte) {
    uint32_t index = 0;
    while (index < count && bounds[index] != byte) ++index;
    return index;
}

static int leap_canvas(Value (*canvas)(Value), uint32_t x, uint32_t y, LeapSheetState *state) {
    if (x >= 640 || y >= 480) return 1;
    uint32_t action = 0, row = 0;
    if (x >= CANVAS_CARD_X && x < CANVAS_CARD_X + CANVAS_CARD_WIDTH && y >= CANVAS_CARD_Y) {
        if (y < CANVAS_BUTTON_Y) {
            uint32_t offset = y - CANVAS_CARD_Y;
            if (offset % CANVAS_CARD_STEP < CANVAS_CARD_HEIGHT) {
                action = 1;
                row = offset / CANVAS_CARD_STEP + 1;
            }
        } else if (x < CANVAS_CARD_X + CANVAS_BUTTON_WIDTH && y < CANVAS_BUTTON_Y + CANVAS_BUTTON_HEIGHT) {
            action = 2;
        }
    }
    Value input = reserve(OBJECT, 5);
    if (failed) return 1;
    cells[input.data] = LEAP_KEY("текст");
    cells[input.data + 1] = (Value){state->visible, 0, BOOL};
    cells[input.data + 2] = LEAP_KEY("число");
    cells[input.data + 3] = leap_number(1);
    cells[input.data + 4] = LEAP_KEY("выбранный");
    cells[input.data + 5] = leap_number(state->selection);
    cells[input.data + 6] = LEAP_KEY("строка");
    cells[input.data + 7] = leap_number(row);
    cells[input.data + 8] = LEAP_KEY("действие");
    cells[input.data + 9] = leap_number(action);
    Value selected = path(canvas(input), LEAP_KEY("выбранный"), 0);
    if (failed || selected.kind != INT || selected.data < 0 || selected.data > 1) return 1;
    state->selection = (uint32_t)selected.data;
    return 0;
}

static Value leap_disk_assignment(Value input, Value record, uint32_t number, Value (*canvas)(Value), LeapSheetState *state) {
    Value memory = path(input, LEAP_KEY("память"), 0);
    uint32_t kind = (uint32_t)cells[record.data].data;
    uint32_t first = (uint32_t)cells[record.data + 1].data, last = (uint32_t)cells[record.data + 2].data;
    Value action = reserve(OBJECT, 3);
    if (failed) return invalid();
    if (kind == 1) {
        if (leap_canvas(canvas, first, last, state)) return invalid();
        action = (Value){0, 0, NIL};
    } else if (kind == 2) {
        cells[action.data] = LEAP_KEY("операция");
        cells[action.data + 1] = LEAP_KEY("вставить");
        cells[action.data + 2] = LEAP_KEY("текст");
        cells[action.data + 3] = leap_scalar(first);
        if (failed) return invalid();
        action.count = 2;
        state->visible = 1;
    } else {
        if (!state->visible || path(input, LEAP_KEY("поиск"), 0).kind != NIL) return invalid();
        Value old_text = path(memory, LEAP_KEY("текст"), 0);
        uint32_t bounds[EDITOR_OFFSET_CAPACITY], count;
        if (editor_offsets(old_text, bounds, &count)) return invalid();
        uint32_t begin = leap_boundary(bounds, count, first);
        uint32_t end = kind == 3 ? begin : leap_boundary(bounds, count, last);
        if (begin >= count || end >= count || (kind == 4 && begin >= end)) return invalid();
        cells[action.data] = LEAP_KEY("операция");
        if (kind == 3) {
            cells[action.data + 1] = LEAP_KEY("выделить");
            cells[action.data + 2] = LEAP_KEY("начало");
            cells[action.data + 3] = leap_number(begin);
            cells[action.data + 4] = LEAP_KEY("конец");
            cells[action.data + 5] = leap_number(end);
        } else {
            if (leap_set(memory, LEAP_KEY("начало"), leap_number(begin)) ||
                leap_set(memory, LEAP_KEY("конец"), leap_number(end))) return invalid();
            cells[action.data + 1] = LEAP_KEY("вставить");
            cells[action.data + 2] = LEAP_KEY("текст");
            cells[action.data + 3] = LEAP_KEY("");
            cells[action.data + 4] = LEAP_KEY("заменитьВыделение");
            cells[action.data + 5] = (Value){1, 0, BOOL};
        }
    }

    Value assignment = reserve(OBJECT, 2);
    if (failed) return invalid();
    cells[assignment.data] = LEAP_KEY("номер");
    cells[assignment.data + 1] = leap_number(number);
    cells[assignment.data + 2] = LEAP_KEY("действие");
    cells[assignment.data + 3] = action;
    return assignment;
}

static Value replay_leap_disk(const unsigned char *disk, Value input, Value (*step)(Value), Value (*canvas)(Value), LeapSheetState *state) {
    uint64_t reports = leap_disk_word(disk + 8);
    if (!same_text(text(disk, 8), LEAP_KEY("FUMAINP2")) || !reports || reports > 30 ||
        !leap_disk_zeroes(disk + 3 * LEAP_SECTOR, LEAP_DISK_SIZE - 3 * LEAP_SECTOR)) return invalid();

    const unsigned char *seed = disk + LEAP_SECTOR;
    if (leap_disk_word(seed) != 0 || leap_disk_word(seed + 8) != 1 || leap_disk_word(seed + 16) > 1 ||
        seed[SHEET_EXTENDED_OFFSET] > 1 || (!seed[SHEET_EXTENDED_OFFSET] && seed[24] > 60)) return invalid();
    if (seed[CANVAS_SELECTION_OFFSET] > 1) return invalid();
    *state = (LeapSheetState){seed[16], seed[SHEET_EXTENDED_OFFSET], seed[CANVAS_SELECTION_OFFSET]};
    Value original = text(seed + 25, seed[24]);
    uint32_t bounds[EDITOR_OFFSET_CAPACITY], count;
    if (editor_offsets(original, bounds, &count)) return invalid();
    uint32_t byte = seed[SHEET_CARET_OFFSET] ? (uint32_t)seed[SHEET_CARET_OFFSET] - 1 : original.count;
    uint32_t caret = leap_boundary(bounds, count, byte);
    if (caret == count) return invalid();

    Value memory = path(input, LEAP_KEY("память"), 0);
    Value events = leap_disk_events(disk, (uint32_t)reports);
    Value position = {caret, 0, INT};
    if (failed || leap_set(memory, LEAP_KEY("текст"), original) ||
        leap_set(memory, LEAP_KEY("начало"), position) || leap_set(memory, LEAP_KEY("конец"), position))
        return invalid();

    Value result = {0, 0, NIL};
    for (uint32_t i = 0; i < events.count; ++i) {
        Value event = cells[events.data + i];
        if (event.kind == ARRAY) {
            Value none = {0, 0, NIL};
            Value assignment = leap_disk_assignment(input, event, i + 1, canvas, state);
            if (leap_set(input, LEAP_KEY("событие"), none) ||
                leap_set(input, LEAP_KEY("назначение"), assignment)) return invalid();
        } else if (leap_set(input, LEAP_KEY("событие"), event)) return invalid();
        result = step(input);
        if (failed ||
            leap_set(input, LEAP_KEY("память"), path(result, LEAP_KEY("память"), 0)) ||
            leap_set(input, LEAP_KEY("поиск"), path(result, LEAP_KEY("поиск"), 0)) ||
            leap_set(input, LEAP_KEY("последний"), path(result, LEAP_KEY("последний"), 0)))
            return invalid();
        Value next_memory = path(result, LEAP_KEY("память"), 0);
        Value next_text = path(next_memory, LEAP_KEY("текст"), 0);
        if (failed || next_text.kind != TEXT || next_text.count > SHEET_EXTENDED_LIMIT) return invalid();
        if (next_text.count > 60) state->extended = 1;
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

static int stage_leap_snapshot(unsigned char *disk, Value result, LeapSheetState state) {
    const unsigned char *seed = disk + LEAP_SECTOR;
    unsigned char *snapshot = disk + 2 * LEAP_SECTOR;
    Value memory = path(result, LEAP_KEY("память"), 0);
    Value original = path(memory, LEAP_KEY("текст"), 0);
    Value start = path(memory, LEAP_KEY("начало"), 0), end = path(memory, LEAP_KEY("конец"), 0);
    if (failed || original.kind != TEXT || start.kind != INT || end.kind != INT ||
        original.count > SHEET_EXTENDED_LIMIT) return 1;

    uint32_t bounds[EDITOR_OFFSET_CAPACITY], count;
    if (editor_offsets(original, bounds, &count) || start.data < 0 ||
        end.data < start.data || end.data >= count) return 1;

    // FUMAINP2 сохраняет каретку; полное выделение и шаблон следуют из отчётов.
    int existing = !leap_disk_zeroes(snapshot, LEAP_SECTOR);
    for (uint32_t i = 0; i < LEAP_SECTOR; ++i) {
        unsigned char byte = seed[i];
        if (i == 16) byte = (unsigned char)state.visible;
        if (i == 24) byte = (unsigned char)original.count;
        if (i >= 25 && i < 25 + original.count)
            byte = ((const unsigned char *)(intptr_t)original.data)[i - 25];
        if (i >= 25 + original.count && i < 25 + (uint32_t)seed[24]) byte = 0;
        if (i == SHEET_CARET_OFFSET) byte = (unsigned char)(bounds[start.data] + 1);
        if (i == CANVAS_SELECTION_OFFSET) byte = (unsigned char)state.selection;
        if (i == SHEET_EXTENDED_OFFSET) byte = (unsigned char)state.extended;
        if (existing && snapshot[i] != byte) return 1;
        snapshot[i] = byte;
    }
    return 0;
}

#undef LEAP_KEY
