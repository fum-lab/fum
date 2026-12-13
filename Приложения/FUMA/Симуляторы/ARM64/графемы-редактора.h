typedef struct { const unsigned char *start, *end; } PropertySpan;
extern int fuma_editor_grapheme_offsets(const PropertySpan *sources, const unsigned char *bytes,
                                       uint32_t length, uint32_t *output, uint32_t capacity,
                                       uint32_t *output_count);

#ifdef __APPLE__
#define FUMA_EDITOR_SECTION ".pushsection __TEXT,__const\n"
#define FUMA_EDITOR_PREFIX "_"
#else
#define FUMA_EDITOR_SECTION ".pushsection .rodata\n"
#define FUMA_EDITOR_PREFIX ""
#endif
#define FUMA_EDITOR_PROPERTY(name, file) \
    extern const unsigned char name##_start[], name##_end[]; \
    __asm__ (FUMA_EDITOR_SECTION \
             FUMA_EDITOR_PREFIX #name "_start:\n.incbin \"" file "\"\n" \
             FUMA_EDITOR_PREFIX #name "_end:\n.popsection\n");
FUMA_EDITOR_PROPERTY(fuma_editor_gcb, FUMA_EDITOR_GCB)
FUMA_EDITOR_PROPERTY(fuma_editor_incb, FUMA_EDITOR_INCB)
FUMA_EDITOR_PROPERTY(fuma_editor_emoji, FUMA_EDITOR_EMOJI)
FUMA_EDITOR_PROPERTY(editor_unicode, FUMA_EDITOR_UNICODE)
#undef FUMA_EDITOR_PROPERTY
#undef FUMA_EDITOR_PREFIX
#undef FUMA_EDITOR_SECTION

enum { EDITOR_OFFSET_CAPACITY = 255 };

static const PropertySpan editor_sources[] = {
    {fuma_editor_gcb_start, fuma_editor_gcb_end},
    {fuma_editor_incb_start, fuma_editor_incb_end},
    {fuma_editor_emoji_start, fuma_editor_emoji_end},
};
extern int fuma_editor_project(const PropertySpan *, const unsigned char *, uint32_t, int,
                               const uint32_t *, uint32_t, uint32_t *);

static int editor_offsets(Value value, uint32_t *offsets, uint32_t *count) {
    return value.kind != TEXT || fuma_editor_grapheme_offsets(editor_sources,
        (const unsigned char *)(intptr_t)value.data, value.count, offsets, EDITOR_OFFSET_CAPACITY, count);
}

static inline Value editor_grapheme_count(Value value) {
    uint32_t count;
    if (editor_offsets(value, 0, &count))
        return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    return (Value){count - 1, 0, INT};
}

static inline Value replace_editor_graphemes(Value value, Value start, Value end, Value insert,
                                             Value selection, int has_selection, int with_edit) {
    if (start.kind != INT || end.kind != INT || insert.kind != TEXT || selection.kind != INT)
        return invalid();
    if (value.kind != TEXT) return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    const uint32_t indices[] = {(uint32_t)start.data, (uint32_t)end.data, (uint32_t)selection.data};
    uint32_t bytes[3];
    if (start.data < 0 || end.data < start.data || selection.data < end.data || selection.data > value.count ||
        fuma_editor_project(editor_sources, (const unsigned char *)(intptr_t)value.data,
                            value.count, 0, indices, 3, bytes)) {
        uint32_t count;
        if (editor_offsets(value, 0, &count)) return graph_error(GRAPH_EDITOR_TEXT_ERROR);
        return graph_error(GRAPH_REQUIRED_RANGE_ERROR);
    }
    const uint32_t begin_byte = bytes[0], end_byte = bytes[1];
    if (insert.count > UINT32_MAX - (value.count - (end_byte - begin_byte)))
        return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    Value joined = splice_text(value, begin_byte, end_byte, insert);
    if (joined.kind == INVALID) return joined;
    const uint32_t insert_end = begin_byte + insert.count;
    const uint32_t targets[] = {insert_end, insert_end + (bytes[2] - end_byte)};
    uint32_t positions[2];
    if (fuma_editor_project(editor_sources, (const unsigned char *)(intptr_t)joined.data,
                            joined.count, 1, targets, 2, positions))
        return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    const uint32_t position = positions[0], selection_position = positions[1];

    Value result = reserve(OBJECT, 2 + has_selection + with_edit);
    if (result.kind == INVALID) return result;
    uint32_t field = (uint32_t)result.data;
    cells[field++] = text("текст", sizeof("текст") - 1);
    cells[field++] = joined;
    cells[field++] = text("позиция", sizeof("позиция") - 1);
    cells[field++] = (Value){position, 0, INT};
    if (has_selection) {
        cells[field++] = text("конецВыделения", sizeof("конецВыделения") - 1);
        cells[field++] = (Value){selection_position, 0, INT};
    }
    if (with_edit) {
        Value edit = reserve(OBJECT, 3);
        if (edit.kind == INVALID) return edit;
        cells[field++] = text("правка", sizeof("правка") - 1);
        cells[field] = edit;
        cells[edit.data] = text("началоБайт", sizeof("началоБайт") - 1);
        cells[edit.data + 1] = (Value){begin_byte, 0, INT};
        cells[edit.data + 2] = text("конецБайт", sizeof("конецБайт") - 1);
        cells[edit.data + 3] = (Value){end_byte, 0, INT};
        cells[edit.data + 4] = text("байтовВставки", sizeof("байтовВставки") - 1);
        cells[edit.data + 5] = (Value){insert.count, 0, INT};
    }
    return result;
}

#include "поиск-графем-редактора.h"
