// Привязка стенда к странице virtio-blk ARM64. Слова little-endian по 8 байт.
// Вход и выход занимают по половине страницы. Граф получает копию входа.
static Value quota_words(volatile int64_t *p, unsigned n) {
    Value a = reserve(ARRAY, n);
    if (!failed)
        for (unsigned i = 0; i < n; ++i)
            cells[a.data+i] = (Value){p[i], 0, INT};
    return a;
}

static int quota_copy(volatile int64_t *p, Value a, unsigned n) {
    if (a.kind != ARRAY || a.count != n) return 1;
    for (unsigned i = 0; i < n; ++i) {
        Value v = cells[a.data+i];
        if (v.kind != INT) return 1;
        p[i] = v.data;
    }
    return 0;
}

int fuma_check_graph_write(volatile int64_t *p, uint32_t capacity) {
    if (capacity != 4096 || p[0] != 0x314a5146) return 1;
    uint64_t n = p[6];
    if (n > (256-7)/7) return 1;
    cursor = 0;
    failed = 0;
    Value input = reserve(ARRAY, 3);
    Value budget = quota_words(p+2, 4);
    Value rows = reserve(ARRAY, n);
    if (failed) return 1;
    cells[input.data] = (Value){p[1], 0, INT};
    cells[input.data+1] = budget;
    cells[input.data+2] = rows;
    for (unsigned i = 0; i < n; ++i) {
        volatile int64_t *r = p+7+7*i;
        Value item = quota_words(r, 4);
        Value amount = quota_words(r+3, 4);
        if (failed) return 1;
        cells[item.data+3] = amount;
        cells[rows.data+i] = item;
    }
    Value out = graph_main(input);
    if (failed || out.kind != ARRAY || out.count != 3) return 1;
    Value log = cells[out.data+1];
    if (log.kind != ARRAY || log.count > n) return 1;
    volatile int64_t *q = p+256;
    for (unsigned i = 0; i < 256; ++i) q[i] = 0;
    if (quota_copy(q+1, cells[out.data], 4)) return 1;
    q[5] = log.count;
    for (unsigned i = 0; i < log.count; ++i) {
        Value item = cells[log.data+i];
        if (item.kind != ARRAY || item.count != 4) return 1;
        volatile int64_t *r = q+6+7*i;
        for (unsigned j = 0; j < 3; ++j) {
            Value v = cells[item.data+j];
            if (v.kind != INT) return 1;
            r[j] = v.data;
        }
        if (quota_copy(r+3, cells[item.data+3], 4)) return 1;
    }
    q[0] = 0x31525146;
    return 0;
}
