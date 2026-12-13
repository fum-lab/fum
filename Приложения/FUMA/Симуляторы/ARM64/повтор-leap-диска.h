#define FUMA_A64_SHEET_CHORD
#include "разметка-холста.h"
#undef FUMA_A64_SHEET_CHORD

#define LEAP_KEY(key) text(key, sizeof(key) - 1)

enum { LEAP_SECTOR = 512, LEAP_REPORT_SIZE = 16, LEAP_DISK_SIZE = 8 * LEAP_SECTOR, LEAP_SHEET_STRIDE = 61 };

static uint64_t leap_disk_word(const unsigned char *bytes) {
    uint64_t value = 0;
    for (unsigned i = 0; i < 8; ++i) value |= (uint64_t)bytes[i] << (8 * i);
    return value;
}

enum { LEAP_BODY = 3 * LEAP_SECTOR, LEAP_RANGE = 3, LEAP_PATCH = 4 };

static void leap_store_word(unsigned char *bytes, uint64_t value) {
    for (unsigned i = 0; i < 8; ++i) bytes[i] = (unsigned char)(value >> (8 * i));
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

static Value leap_hid_event(uint32_t number, uint32_t key, int pressed, uint32_t modifiers, int single) {
    Value event = reserve(OBJECT, 5);
    if (failed) return invalid();
    cells[event.data] = LEAP_KEY("номер");
    cells[event.data + 1] = (Value){number, 0, INT};
    cells[event.data + 2] = LEAP_KEY("клавиша");
    cells[event.data + 3] = (Value){key, 0, INT};
    cells[event.data + 4] = LEAP_KEY("фаза");
    cells[event.data + 5] = pressed ? LEAP_KEY("вниз") : LEAP_KEY("вверх");
    cells[event.data + 6] = LEAP_KEY("модификаторы");
    cells[event.data + 7] = (Value){modifiers, 0, INT};
    cells[event.data + 8] = LEAP_KEY("одиночнаяКлавиша");
    cells[event.data + 9] = (Value){single, 0, BOOL};
    return event;
}

typedef struct { int visible, extended, explicit_caret; uint32_t selection, sheet, sheet_count, caret_byte; } LeapSheetState;

static Value leap_number(uint64_t number) {
    return (Value){(int64_t)number, 0, INT};
}

static Value leap_disk_record(uint64_t kind, uint64_t payload, uint32_t number) {
    Value record = reserve(ARRAY, 4);
    if (failed) return invalid();
    cells[record.data] = leap_number(kind);
    cells[record.data + 1] = leap_number((uint32_t)payload);
    cells[record.data + 2] = leap_number(payload >> 32);
    cells[record.data + 3] = leap_number(number);
    return record;
}

static Value leap_disk_events(const unsigned char *journal, uint32_t reports) {
    Value events = reserve(ARRAY, reports);
    if (failed) return invalid();
    uint32_t modifiers = 0, first = 0, second = 0, count = 0, number = 0;
    for (uint32_t i = 0; i < reports; ++i) {
        const unsigned char *report = journal + LEAP_REPORT_SIZE * (i + 1);
        uint64_t kind = leap_disk_word(report);
        if (kind) {
            uint64_t payload = leap_disk_word(report + 8);
            if (modifiers || first || second || kind > 4 || ((kind == 2 || kind == 3) && payload >> 32))
                return invalid();
            cells[events.data + count++] = leap_disk_record(kind, payload, ++number);
            if (failed) return invalid();
            continue;
        }
        uint32_t next_modifiers = report[8], next_first = report[10], next_second = report[11];
        if (report[9] || !leap_disk_zeroes(report + 12, 4) ||
            (next_modifiers != 0 && next_modifiers != 8 && next_modifiers != 128) ||
            (next_first && (next_first < 4 || next_first > 223)) ||
            (next_second && (next_second < 4 || next_second > 223 || next_second == next_first)))
            return invalid();

        uint32_t add_first = next_first && next_first != first && next_first != second ? next_first : 0;
        uint32_t add_second = next_second && next_second != first && next_second != second ? next_second : 0;
        uint32_t drop_first = first && first != next_first && first != next_second ? first : 0;
        uint32_t drop_second = second && second != next_first && second != next_second ? second : 0;
        uint32_t changed_command = modifiers ^ next_modifiers;
        unsigned changes = (add_first != 0) + (add_second != 0) + (drop_first != 0) + (drop_second != 0)
            + (changed_command != 0);
        if (changes > 1 || changed_command == 136) return invalid();
        modifiers = next_modifiers;
        first = next_first;
        second = next_second;
        if (changes) {
            uint32_t added = add_first | add_second;
            uint32_t usage = changed_command ? (changed_command == 8 ? 227 : 231) : added | drop_first | drop_second;
            int pressed = changed_command ? modifiers != 0 : added != 0;
            if (pressed || changed_command) ++number;
            int single = !modifiers && ((first != 0) != (second != 0));
            cells[events.data + count++] = leap_hid_event(number, usage, pressed, modifiers ? 8 : 0, single);
            if (failed) return invalid();
        }
    }
    if (modifiers || first || second) return invalid();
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

static int leap_scalar_boundary(Value value, uint32_t byte) {
    if (value.kind != TEXT || byte > value.count) return 0;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    return byte == value.count || (bytes[byte] & 0xc0) != 0x80;
}

static int leap_project_position(Value memory, Value text_value, uint32_t byte) {
    uint32_t index;
    if (!leap_scalar_boundary(text_value, byte) ||
        fuma_editor_project(editor_sources, (const unsigned char *)(intptr_t)text_value.data,
                            text_value.count, 1, &byte, 1, &index)) return 1;
    Value position = leap_number(index);
    return leap_set(memory, LEAP_KEY("текст"), text_value) ||
        leap_set(memory, LEAP_KEY("начало"), position) || leap_set(memory, LEAP_KEY("конец"), position);
}

static int leap_bytes_edit(Value memory, uint32_t begin, uint32_t end, Value insert, LeapSheetState *state) {
    Value old_text = path(memory, LEAP_KEY("текст"), 0);
    if (failed || insert.kind != TEXT || begin > end ||
        !leap_scalar_boundary(old_text, begin) || !leap_scalar_boundary(old_text, end))
        return 1;
    Value changed = begin == end && !insert.count ? old_text : splice_text(old_text, begin, end, insert);
    uint32_t caret = begin + insert.count;
    if (failed || leap_project_position(memory, changed, caret)) return 1;
    state->caret_byte = caret;
    state->explicit_caret = 1;
    return 0;
}

static int leap_hid_scalar_edit(Value memory, uint32_t key, LeapSheetState *state) {
    if (!state->visible) return 0;
    Value old_text = path(memory, LEAP_KEY("текст"), 0);
    uint32_t old = state->caret_byte;
    if (failed || !leap_scalar_boundary(old_text, old)) return 1;
    uint32_t next = old;
    if (key == 79) {
        if (next == old_text.count) return 0;
        do { ++next; } while (!leap_scalar_boundary(old_text, next));
    } else {
        if (!next) return 0;
        do { --next; } while (!leap_scalar_boundary(old_text, next));
    }
    if (key == 42) return leap_bytes_edit(memory, next, old, LEAP_KEY(""), state);
    return leap_bytes_edit(memory, next, next, LEAP_KEY(""), state);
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
    cells[input.data + 3] = leap_number(state->sheet_count);
    cells[input.data + 4] = LEAP_KEY("выбранный");
    cells[input.data + 5] = leap_number(state->selection);
    cells[input.data + 6] = LEAP_KEY("строка");
    cells[input.data + 7] = leap_number(row);
    cells[input.data + 8] = LEAP_KEY("действие");
    cells[input.data + 9] = leap_number(action);
    Value selected = path(canvas(input), LEAP_KEY("выбранный"), 0);
    if (failed || selected.kind != INT || selected.data < 0 || selected.data > state->sheet_count) return 1;
    state->selection = (uint32_t)selected.data;
    return 0;
}

static Value leap_assignment(Value action, uint32_t number) {
    Value assignment = reserve(OBJECT, 2);
    if (failed) return invalid();
    cells[assignment.data] = LEAP_KEY("номер");
    cells[assignment.data + 1] = leap_number(number);
    cells[assignment.data + 2] = LEAP_KEY("действие");
    cells[assignment.data + 3] = action;
    return assignment;
}

static Value leap_chord_initial(void) {
    Value state = reserve(OBJECT, 4);
    if (failed) return invalid();
    cells[state.data] = LEAP_KEY("буфер");
    cells[state.data + 1] = reserve(ARRAY, 0);
    cells[state.data + 2] = LEAP_KEY("команда");
    cells[state.data + 3] = leap_number(0);
    cells[state.data + 4] = LEAP_KEY("маска");
    cells[state.data + 5] = leap_number(0);
    cells[state.data + 6] = LEAP_KEY("буква");
    cells[state.data + 7] = leap_number(0);
    return state;
}

static Value leap_chord_input(Value input, Value state, Value event) {
    Value request = reserve(OBJECT, 3);
    if (failed) return invalid();
    cells[request.data] = LEAP_KEY("состояние");
    cells[request.data + 1] = state;
    cells[request.data + 2] = LEAP_KEY("событие");
    cells[request.data + 3] = event;
    cells[request.data + 4] = LEAP_KEY("раскладка");
    cells[request.data + 5] = path(input, LEAP_KEY("раскладка"), 0);
    return request;
}

static Value leap_apply_step(Value input, Value event, Value assignment, Value (*step)(Value), LeapSheetState *state) {
    Value old = path(input, LEAP_KEY("память"), 0);
    Value old_text = path(old, LEAP_KEY("текст"), 0);
    Value old_start = path(old, LEAP_KEY("начало"), 0);
    Value old_end = path(old, LEAP_KEY("конец"), 0);
    if (leap_set(input, LEAP_KEY("событие"), event) ||
        leap_set(input, LEAP_KEY("назначение"), assignment)) return invalid();
    Value result = step(input);
    if (failed ||
        leap_set(input, LEAP_KEY("память"), path(result, LEAP_KEY("память"), 0)) ||
        leap_set(input, LEAP_KEY("поиск"), path(result, LEAP_KEY("поиск"), 0)) ||
        leap_set(input, LEAP_KEY("последний"), path(result, LEAP_KEY("последний"), 0)))
        return invalid();
    Value memory = path(result, LEAP_KEY("память"), 0);
    Value next_text = path(memory, LEAP_KEY("текст"), 0);
    if (failed || next_text.kind != TEXT) return invalid();
    Value next_start = path(memory, LEAP_KEY("начало"), 0);
    Value next_end = path(memory, LEAP_KEY("конец"), 0);
    if (failed || old_text.kind != TEXT || old_start.kind != INT || next_start.kind != INT ||
        old_end.kind != INT || next_end.kind != INT) return invalid();
    if (old_start.data != next_start.data || old_end.data != next_end.data || !same_text(old_text, next_text)) {
        uint32_t index = (uint32_t)next_start.data;
        if (next_start.data < 0 || next_start.data > next_text.count ||
            fuma_editor_project(editor_sources, (const unsigned char *)(intptr_t)next_text.data,
                                next_text.count, 0, &index, 1, &state->caret_byte)) return invalid();
        state->explicit_caret = 1;
    }
    if (next_text.count >= LEAP_SHEET_STRIDE) {
        if (state->sheet_count != 1) return invalid();
        state->extended = 1;
    }
    return result;
}

static Value leap_disk_assignment(Value input, Value record, uint32_t number, Value (*canvas)(Value), LeapSheetState *state) {
    Value memory = path(input, LEAP_KEY("память"), 0);
    uint32_t kind = (uint32_t)cells[record.data].data;
    uint32_t first = (uint32_t)cells[record.data + 1].data, last = (uint32_t)cells[record.data + 2].data;
    if (failed) return invalid();
    const Value none = {0, 0, NIL};
    if (kind == 1) {
        if (leap_canvas(canvas, first, last, state)) return invalid();
    } else {
        if (kind != 2 && !state->visible) return invalid();
        if (path(input, LEAP_KEY("поиск"), 0).kind != NIL) return invalid();
        Value insertion = kind == 2 ? leap_scalar(first) : LEAP_KEY("");
        uint32_t begin = kind == 2 ? state->caret_byte : first;
        uint32_t end = kind == 4 ? last : begin;
        if ((kind == 4 && begin >= end) || leap_bytes_edit(memory, begin, end, insertion, state))
            return invalid();
        if (kind == 2) state->visible = 1;
    }
    return leap_assignment(none, number);
}

static uint32_t leap_sheet_offset(uint32_t sheet) {
    return 24 + LEAP_SHEET_STRIDE * sheet;
}

static int leap_hide_sheet(const unsigned char *seed, Value original, Value (*sheets)(Value), Value event, LeapSheetState *state) {
    Value list = reserve(ARRAY, state->sheet_count);
    Value request = reserve(OBJECT, 4);
    if (failed) return 1;
    for (uint32_t i = 0; i < state->sheet_count; ++i) {
        const unsigned char *sheet = seed + leap_sheet_offset(i);
        cells[list.data + i] = i == state->sheet ? original : text(sheet + 1, sheet[0]);
    }
    cells[request.data] = LEAP_KEY("событие");
    cells[request.data + 1] = event;
    cells[request.data + 2] = LEAP_KEY("листы");
    cells[request.data + 3] = list;
    cells[request.data + 4] = LEAP_KEY("лист");
    cells[request.data + 5] = leap_number(state->sheet);
    cells[request.data + 6] = LEAP_KEY("текст");
    cells[request.data + 7] = (Value){state->visible, 0, BOOL};
    Value result = sheets(request);
    Value visible = path(result, LEAP_KEY("текст"), 0);
    if (failed || visible.kind != BOOL) return 1;
    state->visible = (int)visible.data;
    return 0;
}

static uint64_t leap_base_bytes(const unsigned char *seed) {
    return leap_disk_word(seed + (seed[SHEET_EXTENDED_OFFSET] == LEAP_PATCH ? 472 : 24));
}

static Value leap_restore_range(const unsigned char *disk) {
    const unsigned char *seed = disk + LEAP_SECTOR;
    uint64_t size = leap_base_bytes(seed), length = leap_disk_word(seed + 24);
    if (size > LEAP_DISK_SIZE - LEAP_BODY || length > LEAP_DISK_SIZE - LEAP_BODY ||
        leap_disk_word(seed + 32) > length || seed[SHEET_CARET_OFFSET] || seed[471]) return invalid();
    Value base = text(disk + (LEAP_DISK_SIZE - size), (uint32_t)size);
    if (seed[SHEET_EXTENDED_OFFSET] == LEAP_RANGE) {
        if (!leap_disk_zeroes(seed + 40, SHEET_CARET_OFFSET - 40) ||
            !leap_disk_zeroes(seed + 472, LEAP_SECTOR - 472)) return invalid();
        return base;
    }
    uint64_t left = leap_disk_word(seed + 40), right = leap_disk_word(seed + 48);
    if (left > right || right > size || length < left + (size - right)) return invalid();
    uint64_t added = length - left - (size - right);
    if (added > SHEET_CARET_OFFSET - 56 ||
        !leap_disk_zeroes(seed + 56 + added, SHEET_CARET_OFFSET - 56 - added) ||
        !leap_disk_zeroes(seed + 480, LEAP_SECTOR - 480)) return invalid();
    return splice_text(base, (uint32_t)left, (uint32_t)right, text(seed + 56, (uint32_t)added));
}

static Value replay_leap_disk(const unsigned char *disk, Value input, Value (*step)(Value), Value (*canvas)(Value),
                              Value (*chord)(Value), Value (*sheets)(Value), LeapSheetState *state) {
    uint64_t reports = leap_disk_word(disk + 8);
    if (!same_text(text(disk, 8), LEAP_KEY("FUMAINP2")) || !reports || reports > 30) return invalid();

    const unsigned char *seed = disk + LEAP_SECTOR;
    uint64_t active = leap_disk_word(seed), total = leap_disk_word(seed + 8);
    if (!total || total > CANVAS_SHEET_LIMIT || active >= total || leap_disk_word(seed + 16) > 1 ||
        (seed[SHEET_EXTENDED_OFFSET] > 1 && seed[SHEET_EXTENDED_OFFSET] != LEAP_RANGE && seed[SHEET_EXTENDED_OFFSET] != LEAP_PATCH) || (seed[SHEET_EXTENDED_OFFSET] && total != 1) ||
        seed[CANVAS_SELECTION_OFFSET] > total) return invalid();
    int ranged = seed[SHEET_EXTENDED_OFFSET] >= LEAP_RANGE;
    uint32_t limit = seed[SHEET_EXTENDED_OFFSET] ? SHEET_EXTENDED_LIMIT : LEAP_SHEET_STRIDE - 1;
    for (uint32_t i = 0; i < total; ++i)
        if (!ranged && seed[leap_sheet_offset(i)] > limit) return invalid();
    *state = (LeapSheetState){
        .visible = seed[16], .extended = seed[SHEET_EXTENDED_OFFSET],
        .explicit_caret = ranged || seed[SHEET_CARET_OFFSET] != 0,
        .selection = seed[CANVAS_SELECTION_OFFSET], .sheet = (uint32_t)active, .sheet_count = (uint32_t)total,
    };
    const unsigned char *active_sheet = seed + leap_sheet_offset(state->sheet);
    Value original = ranged ? leap_restore_range(disk) : text(active_sheet + 1, active_sheet[0]);
    if (failed || original.kind != TEXT) return invalid();
    state->caret_byte = ranged ? (uint32_t)leap_disk_word(seed + 32) : seed[SHEET_CARET_OFFSET] ? (uint32_t)seed[SHEET_CARET_OFFSET] - 1 : original.count;
    Value memory = path(input, LEAP_KEY("память"), 0);
    Value events = leap_disk_events(disk, (uint32_t)reports);
    if (failed || leap_project_position(memory, original, state->caret_byte)) return invalid();

    const Value none = {0, 0, NIL};
    Value result = none;
    Value chord_state = leap_chord_initial();
    for (uint32_t i = 0; i < events.count; ++i) {
        Value event = cells[events.data + i];
        if (event.kind == ARRAY) {
            if (path(chord_state, LEAP_KEY("буфер"), 0).count ||
                path(chord_state, LEAP_KEY("маска"), 0).data) return invalid();
            Value assignment = leap_disk_assignment(input, event, (uint32_t)cells[event.data + 3].data, canvas, state);
            result = leap_apply_step(input, none, assignment, step, state);
        } else {
            Value answer = chord(leap_chord_input(input, chord_state, event));
            chord_state = path(answer, LEAP_KEY("состояние"), 0);
            Value downstream = path(answer, LEAP_KEY("дальше"), 0);
            Value insertion = path(answer, LEAP_KEY("вставка"), 0);
            if (failed || downstream.kind != ARRAY || insertion.kind != TEXT) return invalid();
            if (insertion.count) {
                if (!same_text(insertion, LEAP_KEY("\n")) || downstream.count ||
                    path(input, LEAP_KEY("поиск"), 0).kind != NIL) return invalid();
                uint32_t number = (uint32_t)path(event, LEAP_KEY("номер"), 0).data;
                state->visible = 1;
                Value memory = path(input, LEAP_KEY("память"), 0);
                if (leap_bytes_edit(memory, state->caret_byte, state->caret_byte, insertion, state))
                    return invalid();
                result = leap_apply_step(input, none, leap_assignment(none, number), step, state);
            }
            for (uint32_t j = 0; j < downstream.count; ++j) {
                Value forwarded = cells[downstream.data + j];
                Value key = path(forwarded, LEAP_KEY("клавиша"), 0);
                Value phase = path(forwarded, LEAP_KEY("фаза"), 0);
                if (failed) return invalid();
                if (key.data != 227 && key.data != 231 && same_text(phase, LEAP_KEY("вверх"))) continue;
                if (key.data == 41 && leap_hide_sheet(seed, original, sheets, forwarded, state)) return invalid();
                Value search = path(input, LEAP_KEY("поиск"), 0);
                if (key.data == 40 && search.kind == NIL) {
                    Value memory = path(input, LEAP_KEY("память"), 0);
                    if (leap_bytes_edit(memory, state->caret_byte, state->caret_byte, LEAP_KEY("\n"), state))
                        return invalid();
                    uint32_t number = (uint32_t)path(forwarded, LEAP_KEY("номер"), 0).data;
                    result = leap_apply_step(input, none, leap_assignment(none, number), step, state);
                    state->visible = 1;
                } else if (search.kind == NIL && (key.data == 42 || key.data == 79 || key.data == 80)) {
                    Value single = path(forwarded, LEAP_KEY("одиночнаяКлавиша"), 0);
                    Value memory = path(input, LEAP_KEY("память"), 0);
                    if (failed || single.kind != BOOL ||
                        (single.data && leap_hid_scalar_edit(memory, (uint32_t)key.data, state))) return invalid();
                    uint32_t number = (uint32_t)path(forwarded, LEAP_KEY("номер"), 0).data;
                    result = leap_apply_step(input, none, leap_assignment(none, number), step, state);
                } else if (search.kind == NIL && (key.data == 44 || key.data == 13)) {
                    // В FUMAINP2 эти HID-клавиши участвуют в аккорде.
                    // Литеральный текст поступает отдельными записями скаляров.
                    uint32_t number = (uint32_t)path(forwarded, LEAP_KEY("номер"), 0).data;
                    result = leap_apply_step(input, none, leap_assignment(none, number), step, state);
                } else {
                    result = leap_apply_step(input, forwarded, none, step, state);
                }
                if (failed) return invalid();
            }
        }
        if (failed) return invalid();
    }
    if (path(chord_state, LEAP_KEY("буфер"), 0).count || path(chord_state, LEAP_KEY("маска"), 0).data)
        return invalid();
    if (result.kind == NIL) {
        result = reserve(OBJECT, 1);
        if (failed) return invalid();
        cells[result.data] = LEAP_KEY("память");
        cells[result.data + 1] = memory;
    }
    return result;
}

static int stage_leap_snapshot(unsigned char *disk, Value result, LeapSheetState state) {
    const unsigned char *seed = disk + LEAP_SECTOR;
    unsigned char *snapshot = disk + 2 * LEAP_SECTOR;
    Value memory = path(result, LEAP_KEY("память"), 0);
    Value original = path(memory, LEAP_KEY("текст"), 0);
    Value start = path(memory, LEAP_KEY("начало"), 0), end = path(memory, LEAP_KEY("конец"), 0);
    if (failed || original.kind != TEXT || start.kind != INT || end.kind != INT ||
        original.count > LEAP_DISK_SIZE - LEAP_BODY) return 1;

    uint32_t count;
    if (editor_offsets(original, 0, &count) || start.data < 0 ||
        end.data < start.data || end.data >= count || !leap_scalar_boundary(original, state.caret_byte))
        return 1;

    // FUMAINP2 сохраняет каретку; полное выделение и шаблон следуют из отчётов.
    int existing = !leap_disk_zeroes(snapshot, LEAP_SECTOR);
    const uint32_t base = LEAP_BODY;
    uint32_t end_byte = LEAP_DISK_SIZE;
    if (seed[SHEET_EXTENDED_OFFSET] >= LEAP_RANGE) end_byte -= (uint32_t)leap_base_bytes(seed);
    if (original.count > SHEET_EXTENDED_LIMIT || seed[SHEET_EXTENDED_OFFSET] >= LEAP_RANGE) {
        if (state.sheet_count != 1) return 1;
        unsigned char header[LEAP_SECTOR] = {0};
        header[8] = 1;
        header[16] = (unsigned char)state.visible;
        header[CANVAS_SELECTION_OFFSET] = (unsigned char)state.selection;
        header[SHEET_EXTENDED_OFFSET] = LEAP_RANGE;
        leap_store_word(header + 24, original.count);
        leap_store_word(header + 32, state.caret_byte);
        const unsigned char *body = (const unsigned char *)(intptr_t)original.data;
        uint32_t written = original.count;
        if (written > (end_byte / LEAP_SECTOR) * LEAP_SECTOR - base) {
            // Ссылки на байты основания слева и справа от изменённого участка.
            const unsigned char *prior = disk + end_byte;
            uint32_t size = LEAP_DISK_SIZE - end_byte;
            uint32_t left = 0, right = size, stop = written;
            while (left < size && left < written && prior[left] == body[left]) ++left;
            while (right > left && stop > left && prior[right - 1] == body[stop - 1]) {
                --right;
                --stop;
            }
            if (stop - left > SHEET_CARET_OFFSET - 56) return 1;
            header[SHEET_EXTENDED_OFFSET] = LEAP_PATCH;
            leap_store_word(header + 40, left);
            leap_store_word(header + 48, right);
            for (uint32_t i = left; i < stop; ++i) header[56 + i - left] = body[i];
            written = 0;
        }
        uint32_t padding = base + (existing ? written : 0);
        if (!leap_disk_zeroes(disk + padding, end_byte - padding)) return 1;
        for (uint32_t i = 0; i < LEAP_SECTOR; ++i) {
            if (existing && snapshot[i] != header[i]) return 1;
            snapshot[i] = header[i];
        }
        for (uint32_t i = 0; i < written; ++i) {
            if (existing && disk[base + i] != body[i]) return 1;
            disk[base + i] = body[i];
        }
        return 0;
    }
    if (!leap_disk_zeroes(disk + base, LEAP_DISK_SIZE - base)) return 1;
    uint32_t length_byte = leap_sheet_offset(state.sheet), text_byte = length_byte + 1;
    for (uint32_t i = 0; i < LEAP_SECTOR; ++i) {
        unsigned char byte = seed[i];
        if (i == 16) byte = (unsigned char)state.visible;
        if (i == length_byte) byte = (unsigned char)original.count;
        if (i >= text_byte && i < text_byte + original.count)
            byte = ((const unsigned char *)(intptr_t)original.data)[i - text_byte];
        if (i >= text_byte + original.count && i < text_byte + seed[length_byte]) byte = 0;
        if (i == SHEET_CARET_OFFSET) byte = state.explicit_caret ? (unsigned char)(state.caret_byte + 1) : 0;
        if (i == CANVAS_SELECTION_OFFSET) byte = (unsigned char)state.selection;
        if (i == SHEET_EXTENDED_OFFSET) byte = (unsigned char)state.extended;
        if (existing && snapshot[i] != byte) return 1;
        snapshot[i] = byte;
    }
    return 0;
}

static int leap_replay_one(unsigned char *disk);
extern int fuma_leap_io(volatile uint32_t *device, uint64_t sector, unsigned char *data,
                        uint32_t bytes, uint32_t write);

int fuma_replay_graph(unsigned char *disk, volatile uint32_t *device) {
    uint32_t generation = device[0xfc / 4];
    uint64_t sectors = device[0x100 / 4];
    sectors |= (uint64_t)device[0x104 / 4] << 32;
    if (generation != device[0xfc / 4] || sectors < 8 || (sectors & 1)) return 1;
    unsigned char *previous = disk + 2 * LEAP_SECTOR;
    if (previous[SHEET_EXTENDED_OFFSET] != LEAP_PATCH ||
        !same_text(text(disk + LEAP_BODY, 8), LEAP_KEY("FUMAINP2"))) {
        int existing = !leap_disk_zeroes(previous, LEAP_SECTOR);
        if (sectors != 8 || leap_replay_one(disk)) return 1;
        if (existing) return 0;
        uint32_t bytes = LEAP_SECTOR;
        if (previous[SHEET_EXTENDED_OFFSET] == LEAP_RANGE)
            bytes += ((uint32_t)leap_disk_word(previous + 24) + LEAP_SECTOR - 1) & ~(LEAP_SECTOR - 1);
        return fuma_leap_io(device, 2, previous, bytes, 1);
    }

    const unsigned char *seed = disk + LEAP_SECTOR;
    if (seed[SHEET_EXTENDED_OFFSET] != LEAP_RANGE && seed[SHEET_EXTENDED_OFFSET] != LEAP_PATCH)
        return 1;
    uint64_t size = leap_base_bytes(seed);
    if (size > LEAP_DISK_SIZE - 5 * LEAP_SECTOR) return 1;
    uint32_t end = LEAP_DISK_SIZE - (uint32_t)size;
    if (!leap_disk_zeroes(disk + 5 * LEAP_SECTOR, end - 5 * LEAP_SECTOR)) return 1;

    unsigned char frame[LEAP_DISK_SIZE];
    for (uint32_t i = 0; i < LEAP_DISK_SIZE; ++i)
        frame[i] = i < LEAP_BODY || i >= end ? disk[i] : 0;
    uint32_t checkpoint = cursor;
    if (leap_replay_one(frame)) return 1;

    // Первая пара уже прочитана. Последующие пары занимают тот же буфер.
    unsigned char *pair = disk + LEAP_BODY;
    unsigned char *result = frame + 2 * LEAP_SECTOR;
    int64_t state = 0;
    uint64_t writable = 0;
    for (uint64_t sector = 3; sector < sectors; sector = sector == 3 ? 8 : sector + 2) {
        if (sector != 3 && fuma_leap_io(device, sector, pair, 2 * LEAP_SECTOR, 0)) return 1;
        cursor = checkpoint;
        int input = !leap_disk_zeroes(pair, LEAP_SECTOR);
        int ready = !leap_disk_zeroes(pair + LEAP_SECTOR, LEAP_SECTOR);
        if (sector >= INT64_MAX) return 1;
        Value request = reserve(OBJECT, 4);
        if (failed) return 1;
        cells[request.data] = LEAP_KEY("состояние");
        cells[request.data + 1] = (Value){state, 0, INT};
        cells[request.data + 2] = LEAP_KEY("ввод");
        cells[request.data + 3] = (Value){input, 0, BOOL};
        cells[request.data + 4] = LEAP_KEY("результат");
        cells[request.data + 5] = (Value){ready, 0, BOOL};
        cells[request.data + 6] = LEAP_KEY("адрес");
        cells[request.data + 7] = leap_number(sector + 1);
        Value decision = journal_next(request);
        if (failed || decision.kind != INT || decision.data < -1) return 1;
        state = decision.data;
        if (!input) continue;
        if (!ready) writable = sector + 1;
        for (uint32_t i = 0; i < LEAP_SECTOR; ++i) {
            frame[i] = pair[i];
            frame[LEAP_SECTOR + i] = result[i];
            result[i] = pair[LEAP_SECTOR + i];
        }
        leap_store_word(frame + LEAP_SECTOR + 472, size);
        // Предыдущая версия уже представлена байтами вне арены графа.
        cursor = checkpoint;
        if (leap_replay_one(frame) || result[SHEET_EXTENDED_OFFSET] != LEAP_PATCH) return 1;
    }
    if (state <= 0) return writable != 0;
    if ((uint64_t)state != writable) return 1;
    for (uint32_t i = 0; i < LEAP_SECTOR; ++i) pair[i] = result[i];
    return fuma_leap_io(device, (uint64_t)state, pair, LEAP_SECTOR, 1);
}

#undef LEAP_KEY
