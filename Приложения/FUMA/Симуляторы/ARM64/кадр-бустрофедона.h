// Проверочный кадр без системных библиотек. Атлас Canada1500, 30 пикселей на em.
enum { field = 510, stride = field + 32, height = 3 * 224 };
static unsigned char pixels[height][stride];

static int draw_page(const unsigned char *glyphs, unsigned count, unsigned top, unsigned expected) {
    cursor = failed = 0;
    Value steps = reserve(ARRAY, count), spaces = reserve(ARRAY, count);
    if (failed) return 1;
    for (unsigned i = 0; i < count; ++i) {
        unsigned code = glyphs[i];
        if (code != 255 && code >= 191) return 1;
        cells[steps.data+i] = code == 255 ? (Value){0,0,NIL} : (Value){30*widths[code],0,INT};
        cells[spaces.data+i] = (Value){code == 0,0,BOOL};
    }
#define KEY(s) text(s, sizeof(s)-1)
    Value fields[] = {KEY("продвижения"), steps, KEY("пробелы"), spaces,
                      KEY("ширина"), {field,0,INT}, KEY("масштаб"), {1000,0,INT}};
#undef KEY
    Value input = reserve(OBJECT, 4);
    if (failed) return 1;
    for (unsigned i = 0; i < 8; ++i) cells[input.data+i] = fields[i];
    Value lines = graph_main(input);
    if (failed || lines.kind != ARRAY || lines.count != expected || lines.count > 5) return 1;
    int previous = 0;
    for (unsigned i = 0; i < lines.count; ++i) {
        Value row = cells[lines.data+i];
        if (row.kind != ARRAY || row.count != 5) return 1;
        const Value *v = cells + row.data;
        int x = v[2].data, direction = v[4].data;
        if (x != previous || v[0].data < 0 || v[1].data > count ||
            v[0].data >= v[1].data || direction != (i%2 ? -1 : 1)) return 1;
        previous = v[3].data;
        int advance = 0;
        for (unsigned j = v[0].data; j < v[1].data; ++j) {
            unsigned code = glyphs[j];
            if (code >= 191) return 1;
            const unsigned char *mask = metrics_atlas + code*1600;
            int origin = 16 + x + direction*(advance/1000);
            for (int y = 0; y < 40; ++y) {
                unsigned char *line = pixels[top+40*i+y];
                for (int k = 0; k < 40; ++k) {
                    int column = origin + direction*(k-4) - (direction < 0);
                    unsigned char ink = mask[40*y+k];
                    if (ink && (unsigned)column >= stride) return 1;
                    if (ink && ink > line[column]) line[column] = ink;
                }
            }
            advance += cells[steps.data+j].data;
        }
    }
    return 0;
}

static int paint(void) {
    if (check_ranges() || metrics_atlas_len != 191*1600 || sizeof widths / sizeof *widths != 191) return 1;
    return draw_page(page0,sizeof page0,8,5) || draw_page(page1,sizeof page1,232,4) ||
           draw_page(page2,sizeof page2,456,5);
}

#ifdef PRINT_FRAME
#include <stdio.h>
int main(void) {
    if (paint()) return 1;
    printf("P5\n%d %d\n255\n",stride,height);
    for (int y=0;y<height;++y)
        for (int x=0;x<stride;++x) putchar(255-pixels[y][x]);
    return ferror(stdout);
}
#endif
