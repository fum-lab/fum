
extern int fuma_editor_nfd(PropertySpan unicode, PropertySpan grapheme, unsigned char *output,
                           uint32_t capacity, uint32_t *length);
extern const unsigned char editor_unicode_start[], editor_unicode_end[];
__asm__ (".pushsection .rodata\neditor_unicode_start:\n.incbin \"" FUMA_EDITOR_UNICODE
         "\"\neditor_unicode_end:\n.popsection\n");

typedef struct { unsigned char *bytes; uint32_t length; } EditorNfd;

static int editor_nfd(Value glyph, EditorNfd *key) {
    const unsigned char *bytes = (const unsigned char *)(intptr_t)glyph.data;
    const PropertySpan source = {editor_unicode_start, editor_unicode_end};
    // Граф UCD работает в своей арене. Редактор занимает только фактический выход.
    key->bytes = (unsigned char *)(cells + cursor);
    if (fuma_editor_nfd(source, (PropertySpan){bytes, bytes + glyph.count},
                        key->bytes, (CELL_LIMIT - cursor) * sizeof(Value), &key->length)) return 1;
    return reserve(TEXT, (key->length + sizeof(Value) - 1) / sizeof(Value)).kind == INVALID;
}

extern int fuma_editor_window(const PropertySpan *, const unsigned char *, uint32_t,
                              uint32_t, uint32_t, uint32_t *);

typedef struct {
    Value value;
    uint32_t offsets[EDITOR_OFFSET_CAPACITY], count, first, size;
} EditorWindow;

static int editor_window_init(EditorWindow *window, Value value) {
    window->value = value;
    window->first = window->size = 0;
    if (value.count >= EDITOR_OFFSET_CAPACITY) return editor_offsets(value, 0, &window->count);
    if (editor_offsets(value, window->offsets, &window->count)) return 1;
    window->size = window->count;
    return 0;
}

static int editor_glyph(EditorWindow *window, uint32_t i, Value *glyph) {
    if (i >= window->count - 1) return 1;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)window->value.data;
    if (i < window->first || i + 1 >= window->first + window->size) {
        window->first = i / (EDITOR_OFFSET_CAPACITY - 1) * (EDITOR_OFFSET_CAPACITY - 1);
        window->size = window->count - window->first;
        if (window->size > EDITOR_OFFSET_CAPACITY) window->size = EDITOR_OFFSET_CAPACITY;
        if (fuma_editor_window(editor_sources, bytes, window->value.count,
                               window->first, window->size, window->offsets)) return 1;
    }
    const uint32_t *pair = window->offsets + (i - window->first);
    *glyph = text(bytes + pair[0], pair[1] - pair[0]);
    return 0;
}

static const KeyboardRow *keyboard_lookup(Value glyph) {
    for (uint32_t i = 0; i < sizeof(keyboard_rows) / sizeof(*keyboard_rows); ++i) {
        const KeyboardRow *row = &keyboard_rows[i];
        if (same_text(text(row->bytes, row->length), glyph)) return row;
    }
    return 0;
}

static uint32_t editor_next_nfd_scalar(const EditorNfd *key, uint32_t *offset) {
    uint32_t value = 0;
    while (*offset < key->length && key->bytes[*offset] != ',') {
        value = value * 10 + key->bytes[*offset] - '0';
        ++*offset;
    }
    ++*offset;
    return value;
}

static const KeyboardRow *keyboard_scalar(uint32_t scalar) {
    for (uint32_t i = 0; i < sizeof(keyboard_rows) / sizeof(*keyboard_rows); ++i)
        if (keyboard_rows[i].scalar == scalar) return &keyboard_rows[i];
    return 0;
}

static Value editor_range(uint32_t first, uint32_t last) {
    Value range = reserve(ARRAY, 2);
    if (range.kind != INVALID) {
        cells[range.data] = (Value){first, 0, INT};
        cells[range.data + 1] = (Value){last, 0, INT};
    }
    return range;
}

static Value editor_component_candidate(Value glyph, uint32_t byte, uint32_t i,
                                        uint32_t component, Value start, Value direction) {
    uint32_t saved = cursor;
    EditorNfd key;
    if (editor_nfd(glyph, &key)) return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    const KeyboardRow *direct = keyboard_lookup(glyph);
    Value codes = reserve(ARRAY, 0);
    for (uint32_t offset = 0; offset < key.length;) {
        uint32_t scalar = editor_next_nfd_scalar(&key, &offset);
        Value cell = reserve(ARRAY, 1);
        if (failed) return invalid();
        cells[cell.data] = (Value){scalar, 0, INT};
        ++codes.count;
        const KeyboardRow *logical = direct ? 0 : keyboard_scalar(scalar);
        if (logical) {
            Value suffix = reserve(ARRAY, logical->count);
            if (failed) return invalid();
            for (uint32_t j = 0; j < logical->count; ++j)
                cells[suffix.data + j] = (Value){logical->ids[j], 0, INT};
            codes.count += logical->count;
        }
    }
    if (direct) {
        Value suffix = reserve(ARRAY, direct->count);
        if (failed) return invalid();
        for (uint32_t j = 0; j < direct->count; ++j)
            cells[suffix.data + j] = (Value){direct->ids[j], 0, INT};
        codes.count += direct->count;
    }
    Value record = reserve(OBJECT, 3), records = reserve(ARRAY, 1), input = reserve(OBJECT, 4);
    if (failed) return invalid();
    cells[record.data] = text("компоненты", sizeof("компоненты") - 1);
    cells[record.data + 1] = codes;
    cells[record.data + 2] = text("графемы", sizeof("графемы") - 1);
    cells[record.data + 3] = editor_range(i, i + 1);
    cells[record.data + 4] = text("байты", sizeof("байты") - 1);
    cells[record.data + 5] = editor_range(byte, byte + glyph.count);
    cells[records.data] = record;
    cells[input.data] = text("компонент", sizeof("компонент") - 1);
    cells[input.data + 1] = (Value){component, 0, INT};
    cells[input.data + 2] = text("графемы", sizeof("графемы") - 1);
    cells[input.data + 3] = records;
    cells[input.data + 4] = text("позиция", sizeof("позиция") - 1);
    cells[input.data + 5] = start;
    cells[input.data + 6] = text("направление", sizeof("направление") - 1);
    cells[input.data + 7] = direction;
    Value hit = editor_component_main(input);
    cursor = saved;
    if (failed) return invalid();
    return hit.kind == OBJECT ? (Value){i, 0, INT} : hit;
}

static inline Value find_editor_graphemes(Value subject, Value needle, Value start, Value direction) {
    if (subject.kind != TEXT || needle.kind != TEXT || start.kind != INT || direction.kind != INT)
        return invalid();
    EditorWindow document, pattern;
    if (editor_window_init(&document, subject) || editor_window_init(&pattern, needle))
        return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    const uint32_t count = document.count, pattern_count = pattern.count;
    if (start.data < 0 || start.data >= count || (direction.data != 1 && direction.data != -1))
        return graph_error(GRAPH_RANGE_ERROR);
    Value missing = {0, 0, NIL};
    if (pattern_count == 1 || pattern_count > count) return missing;

    EditorNfd query_key;
    const unsigned char *query = (const unsigned char *)(intptr_t)needle.data;
    uint32_t width = query[0] < 0x80 ? 1 : (query[0] < 0xe0 ? 2 : (query[0] < 0xf0 ? 3 : 4));
    if (needle.count == width) {
        uint32_t saved = cursor;
        if (editor_nfd(needle, &query_key)) return graph_error(GRAPH_EDITOR_TEXT_ERROR);
        uint32_t offset = 0;
        uint32_t component = editor_next_nfd_scalar(&query_key, &offset);
        cursor = saved;
        if (offset == query_key.length) {
            const KeyboardRow *logical = keyboard_lookup(needle);
            if (logical && logical->count == 1) component = logical->ids[0];
            for (int64_t i = start.data + direction.data; i >= 0 && i < count - 1; i += direction.data) {
                Value glyph;
                if (editor_glyph(&document, (uint32_t)i, &glyph)) return graph_error(GRAPH_EDITOR_TEXT_ERROR);
                Value hit = editor_component_candidate(glyph, document.offsets[(uint32_t)i - document.first],
                                                       (uint32_t)i, component, start, direction);
                if (hit.kind != NIL) return hit;
            }
            return missing;
        }
    }

    for (int64_t i = start.data + direction.data; i >= 0 && i < count - 1; i += direction.data) {
        if (i > count - pattern_count) continue;
        uint32_t j = 0;
        for (; j + 1 < pattern_count; ++j) {
            Value left, right;
            if (editor_glyph(&document, (uint32_t)i + j, &left) || editor_glyph(&pattern, j, &right))
                return graph_error(GRAPH_EDITOR_TEXT_ERROR);
            if (same_text(left, right)) continue;
            uint32_t saved = cursor;
            EditorNfd left_key;
            if (editor_nfd(left, &left_key) || editor_nfd(right, &query_key))
                return graph_error(GRAPH_EDITOR_TEXT_ERROR);
            int equal = same_text(text(left_key.bytes, left_key.length), text(query_key.bytes, query_key.length));
            cursor = saved;
            if (!equal) break;
        }
        if (j + 1 == pattern_count) return (Value){i, 0, INT};
    }
    return missing;
}
