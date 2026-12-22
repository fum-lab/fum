// После генерации graph_main для бустрофедона. Один вызов за раз.
// Атлас Canada1500, 30 пикселей на em. Номера 0..190, перевод строки 255.
// Результат — полное число строк или 0 при ошибке. Без буфера только измеряем.
static unsigned raster_lines(const unsigned char *glyphs, unsigned count,
                             unsigned width, unsigned scroll, unsigned char *out,
                             unsigned pitch, unsigned bytes) {
    if ((!glyphs && count) || width <= 32 || width > 16416 ||
        (out && (pitch < width || bytes < pitch)) || (!out && bytes)) return 0;
    unsigned field = width - 32;
    cursor = failed = 0;
    Value steps = reserve(ARRAY, count), spaces = reserve(ARRAY, count);
    if (failed) return 0;
    for (unsigned i = 0; i < count; ++i) {
        unsigned code = glyphs[i];
        if (code != 255 && code >= 191) return 0;
        cells[steps.data+i] = code == 255 ? (Value){0,0,NIL} : (Value){30*widths[code],0,INT};
        cells[spaces.data+i] = (Value){code == 0,0,BOOL};
    }
#define KEY(s) text(s, sizeof(s)-1)
    Value fields[] = {KEY("продвижения"), steps, KEY("пробелы"), spaces,
                      KEY("ширина"), {field,0,INT}, KEY("масштаб"), {1000,0,INT}};
#undef KEY
    Value input = reserve(OBJECT, 4);
    if (failed) return 0;
    for (unsigned i = 0; i < 8; ++i) cells[input.data+i] = fields[i];
    Value lines = graph_main(input);
    if (failed || lines.kind != ARRAY || !lines.count) return 0;
    if (!out) return lines.count;
    unsigned rows = bytes / pitch;
    for (unsigned y = 0; y < rows; ++y)
        for (unsigned x = 0; x < width; ++x) out[y*pitch+x] = 0;
    for (unsigned i = scroll/40; i < lines.count; ++i) {
        Value row = cells[lines.data+i];
        if (row.kind != ARRAY || row.count != 5) return 0;
        const Value *v = cells + row.data;
        int x = v[2].data, direction = v[4].data;
        if (v[0].data < 0 || v[1].data > count || v[0].data > v[1].data ||
            x < 0 || (unsigned)x > field || (direction != 1 && direction != -1)) return 0;
        int top = (int)(40*i) - (int)scroll;
        if (top >= 0 && (unsigned)top >= rows) break;
        int64_t advance = 0;
        for (unsigned j = v[0].data; j < v[1].data; ++j) {
            unsigned code = glyphs[j];
            if (code >= 191) return 0;
            const unsigned char *mask = metrics_atlas + code*1600;
            int origin = 16 + x + direction*(advance/1000);
            for (int y = 0; y < 40; ++y) {
                if ((unsigned)(top+y) >= rows) continue;
                unsigned char *line = &out[(unsigned)(top+y)*pitch];
                for (int k = 0; k < 40; ++k) {
                    int column = origin + direction*(k-4) - (direction < 0);
                    if ((unsigned)column >= width) continue;
                    unsigned char ink = mask[40*y+k];
                    if (ink > line[column]) line[column] = ink;
                }
            }
            advance += cells[steps.data+j].data;
        }
    }
    return lines.count;
}
