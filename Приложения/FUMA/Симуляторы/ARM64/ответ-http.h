// Преобразование UTF-8 в Value. Разделитель, поля и размеры проверяет границы.fuma.
static Value http_chunks(const unsigned char *p, uint32_t length) {
    uint32_t first = cursor;
    for (uint32_t at = 0; at < length;) {
        uint32_t begin = at;
        for (unsigned n = 0; n < 4096 && at < length; ++n) {
            unsigned width = utf8_scalar_width(p + at, length - at);
            if (!width) return invalid();
            at += width;
        }
        if (cursor == CELL_LIMIT) return invalid();
        cells[cursor++] = text(p + begin, at - begin);
    }
    return (Value){first, cursor - first, ARRAY};
}

static Value http_lines(const unsigned char *p, uint32_t length) {
    uint32_t count = 0;
    for (uint32_t i = 0; i < length; ++i) count += p[i] == 10;
    Value input = reserve(ARRAY, 2), lines = reserve(ARRAY, count);
    if (failed) return invalid();
    cells[input.data] = lines;
    uint32_t start = 0, index = 0;
    for (uint32_t i = 0; i < length; ++i) {
        if (p[i] != 10) continue;
        unsigned cr = i > start && p[i - 1] == 13;
        Value pair = reserve(ARRAY, 2);
        if (failed) return invalid();
        cells[lines.data + index++] = pair;
        cells[pair.data] = http_chunks(p + start, i - start - cr);
        if (failed) return invalid();
        cells[pair.data + 1] = text(p + i - cr, cr);
        start = i + 1;
    }
    cells[input.data + 1] = http_chunks(p + start, length - start);
    return input;
}

// Возвращаем срезы исходного ответа только после побайтной сверки с выдачей графа.
static int http_ranges(Value result, const unsigned char *p, uint32_t length, uint32_t *out) {
    if (result.kind != ARRAY || result.count != 2) return 1;
    Value status = cells[result.data], body = cells[result.data + 1];
    if (status.kind != TEXT || status.count > length || body.kind != ARRAY ||
        !same_text(status, text(p, status.count))) return 1;
    uint32_t offset = length;
    for (uint32_t i = body.count; i; --i) {
        Value line = cells[body.data + i - 1];
        if (line.kind != TEXT || line.count > offset) return 1;
        offset -= line.count;
        if (!same_text(line, text(p + offset, line.count))) return 1;
        if (i > 1 && (!offset || p[--offset] != 10)) return 1;
    }
    if (offset < status.count) return 1;
    out[2] = status.count;
    out[3] = offset;
    out[4] = length - offset;
    return 0;
}

int fuma_check_graph_write(unsigned char *disk, uint32_t size) {
    if (size != 18 * 4096) return 1;
    uint32_t *header = (uint32_t *)disk, *out = (uint32_t *)(disk + 17 * 4096);
    uint32_t length = header[1];
    if (header[0] != 0x31494846 || length > 65537) return 1;
    for (uint32_t i = 8 + length; i < size; ++i) if (disk[i]) return 1;
    cursor = failed = 0;
    Value input = http_lines(disk + 8, length);
    Value result = failed ? invalid() : graph_main(input);
    if (!failed && http_ranges(result, disk + 8, length, out)) return 1;
    out[1] = failed;
    out[0] = 0x314f4846;
    return 0;
}
