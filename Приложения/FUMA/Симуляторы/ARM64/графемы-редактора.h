typedef struct { const unsigned char *start, *end; } PropertySpan;
extern int fuma_editor_grapheme_offsets(const PropertySpan *sources, const unsigned char *bytes,
                                       uint32_t length, uint32_t *output, uint32_t capacity,
                                       uint32_t *output_count);

#define FUMA_EDITOR_PROPERTY(name, file) \
    extern const unsigned char name##_start[], name##_end[]; \
    __asm__ (".pushsection .rodata\n" \
             #name "_start:\n.incbin \"" file "\"\n" \
             #name "_end:\n.popsection\n");
FUMA_EDITOR_PROPERTY(fuma_editor_gcb, FUMA_EDITOR_GCB)
FUMA_EDITOR_PROPERTY(fuma_editor_incb, FUMA_EDITOR_INCB)
FUMA_EDITOR_PROPERTY(fuma_editor_emoji, FUMA_EDITOR_EMOJI)
#undef FUMA_EDITOR_PROPERTY

enum { EDITOR_OFFSET_CAPACITY = 255 };

static int editor_offsets(Value value, uint32_t *offsets, uint32_t *count) {
    static const PropertySpan sources[] = {
        {fuma_editor_gcb_start, fuma_editor_gcb_end},
        {fuma_editor_incb_start, fuma_editor_incb_end},
        {fuma_editor_emoji_start, fuma_editor_emoji_end},
    };
    return value.kind != TEXT || fuma_editor_grapheme_offsets(sources,
        (const unsigned char *)(intptr_t)value.data, value.count, offsets, EDITOR_OFFSET_CAPACITY, count);
}

static inline Value editor_grapheme_count(Value value) {
    uint32_t offsets[EDITOR_OFFSET_CAPACITY], count;
    if (editor_offsets(value, offsets, &count))
        return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    return (Value){count - 1, 0, INT};
}

static inline Value replace_editor_graphemes(Value value, Value start, Value end, Value insert,
                                             Value selection, int has_selection, int with_edit) {
    if (start.kind != INT || end.kind != INT || insert.kind != TEXT || selection.kind != INT)
        return invalid();
    uint32_t offsets[EDITOR_OFFSET_CAPACITY], count;
    if (editor_offsets(value, offsets, &count))
        return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    if (start.data < 0 || end.data < start.data || selection.data < end.data || selection.data >= count)
        return graph_error(GRAPH_REQUIRED_RANGE_ERROR);

    if (insert.count >= EDITOR_OFFSET_CAPACITY) return graph_error(GRAPH_EDITOR_TEXT_ERROR);

    uint32_t begin_byte = offsets[start.data], end_byte = offsets[end.data];
    uint32_t insert_end = begin_byte + insert.count;
    uint32_t selection_end = insert_end + offsets[selection.data] - end_byte;
    Value joined = splice_text(value, begin_byte, end_byte, insert);
    if (joined.kind == INVALID) return joined;
    if (editor_offsets(joined, offsets, &count)) return graph_error(GRAPH_EDITOR_TEXT_ERROR);
    uint32_t position = 0, selection_position = 0;
    while (offsets[position] < insert_end) ++position;
    while (offsets[selection_position] < selection_end) ++selection_position;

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
