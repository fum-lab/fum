// Перевод двух байтовых диапазонов в данные графа. Результат не удерживает арену.
static int edit_ranges(const unsigned char *prior, uint32_t size,
                       const unsigned char *body, uint32_t length, uint32_t bounds[3]) {
    uint32_t checkpoint = cursor;
    Value request = reserve(ARRAY, 2);
    if (failed) return 1;
    for (unsigned i = 0; i < 2; ++i) {
        const unsigned char *bytes = i ? body : prior;
        Value item = reserve(ARRAY, i ? length : size);
        if (failed) return 1;
        for (uint32_t j = 0; j < item.count; ++j)
            cells[item.data + j] = (Value){bytes[j], 0, INT};
        cells[request.data + i] = item;
    }
    Value result = edit_bounds(request);
    if (failed || result.kind != ARRAY || result.count != 3) return 1;
    for (unsigned i = 0; i < 3; ++i) {
        Value index = cells[result.data + i];
        if (index.kind != INT || index.data < 0 || index.data > (i == 2 ? length : size)) return 1;
        bounds[i] = (uint32_t)index.data;
    }
#ifdef FUMA_MEASURE_EDIT_ARENA
    FUMA_MEASURE_EDIT_ARENA(cursor - checkpoint);
#endif
    cursor = checkpoint;
    return bounds[0] > bounds[1] || bounds[0] > bounds[2] || size - bounds[1] != length - bounds[2];
}
