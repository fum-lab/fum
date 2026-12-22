// Общий вход графа строки-fumos. Блоки не разрывают скаляры UTF-8.
static Value decode_string_block(const unsigned char *bytes, uint32_t length) {
    Value input = reserve(OBJECT, 2), data = reserve(ARRAY, length);
    if (failed) return invalid();
    for (uint32_t i=0; i<length; ++i) cells[data.data+i] = (Value){bytes[i],0,INT};
    cells[input.data] = text("длина", sizeof("длина")-1);
    cells[input.data+1] = (Value){length,0,INT};
    cells[input.data+2] = text("байты", sizeof("байты")-1);
    cells[input.data+3] = data;
    return utf8_main(input);
}

static int decode_editor_block(const unsigned char *bytes, uint32_t length, uint32_t *offset,
                               uint32_t *points, uint32_t *count) {
    uint32_t start = *offset;
    if (start >= length) return 1;
    uint32_t end = length - start > 64 ? start + 64 : length;
    while (end < length && end > start && (bytes[end] & 0xc0) == 0x80) --end;
    if (end == start) return 1;
    uint32_t mark = cursor;
    Value decoded = decode_string_block(bytes + start, end - start);
    Value scalars = path(decoded, text("скаляры", sizeof("скаляры")-1), 0);
    if (failed || scalars.kind != ARRAY || scalars.count > end - start) return 1;
    for (uint32_t i = 0; i < scalars.count; ++i) {
        Value point = path(cells[scalars.data + i], (Value){0,0,INT}, 0);
        if (failed || point.kind != INT) return 1;
        points[i] = (uint32_t)point.data;
    }
    cursor = mark;
    *offset = end;
    *count = scalars.count;
    return 0;
}
