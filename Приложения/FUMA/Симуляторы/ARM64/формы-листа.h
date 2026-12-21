// Мост между формами графа FUMA и байтовой записью листа.
typedef struct {
    unsigned char record[256], caret, previous;
    uint32_t count, source[61], visual[61];
} SheetForms;

static int project_sheet(const PropertySpan *sources, const unsigned char *bytes,
                         uint32_t length, SheetForms *out) {
    if (length > 60 || fuma_editor_grapheme_offsets(sources, bytes, length,
            out->source, 61, &out->count) || !out->count) return 1;
    cursor = failed = 0;
    Value items = reserve(ARRAY, out->count - 1), input = reserve(OBJECT, 2);
    if (failed) return 1;
    for (uint32_t i = 0; i < items.count; ++i)
        cells[items.data + i] = text(bytes + out->source[i], out->source[i+1] - out->source[i]);
    cells[input.data] = UCD_KEY("графемы");
    cells[input.data+1] = items;
    cells[input.data+2] = UCD_KEY("братиславский");
#ifdef FUMA_SHEET_LATN
    const int latin = 1;
#else
    const int latin = 0;
#endif
    cells[input.data+3] = (Value){latin, 0, BOOL};
    Value forms = sheet_forms(input);
    if (failed || forms.kind != ARRAY || forms.count != out->count) return 1;
    uint32_t used = 0;
    for (uint32_t i = 0; i < forms.count; ++i) {
        out->visual[i] = used;
        Value form = cells[forms.data + i];
        if (form.kind != TEXT || form.count > 254 - used ||
            (i + 1 == forms.count && form.count)) return 1;
        const unsigned char *p = (const unsigned char *)(intptr_t)form.data;
        for (uint32_t k = 0; k < form.count; ++k) out->record[1 + used++] = p[k];
    }
    out->record[0] = used;
    return 0;
}

const unsigned char *fuma_sheet_forms(const PropertySpan *sources,
                                      const unsigned char *record, uint32_t caret) {
    static SheetForms out;
    if (project_sheet(sources, record + 1, record[0], &out)) return 0;
    out.previous = 0;
    uint32_t i = out.count - 1;
    if (caret) {
        i = 0;
        while (i < out.count && out.source[i] != caret - 1) ++i;
        if (i == out.count) return 0;
    }
    out.caret = out.visual[i] + 1;
    if (i) out.previous = out.visual[i-1] + 1;
    return out.record;
}
