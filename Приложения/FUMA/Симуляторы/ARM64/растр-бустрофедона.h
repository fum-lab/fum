// После генерации graph_main для бустрофедона. Один вызов за раз.
// Атлас Canada1500, 30 пикселей на em. Базовые номера 0..190.
enum { sheet_glyph_count=sizeof widths/sizeof *widths, sheet_newline=65535 };
_Static_assert(sheet_glyph_count<=sheet_newline && sizeof metrics_atlas==sheet_glyph_count*1600,"atlas");
// Результат — полное число строк или 0 при ошибке. Без буфера только измеряем.
typedef struct {
    unsigned tap, x, y, point, first, length, total;
    int origin, direction, top;
    int previousX, previousY, previousDirection;
    unsigned previousWidth, editing;
    unsigned positions[4097];
    unsigned visibleCount;
    struct { unsigned start,end,top; } visible[2048/40];
} RasterChoice;
static unsigned raster_lines(const uint16_t *glyphs, unsigned count,
                             unsigned width, unsigned scroll, unsigned char *out,
                             unsigned pitch, unsigned bytes, RasterChoice *choice) {
    if ((!glyphs && count) || width <= 32 || width > 16416 ||
        (out && (pitch < width || bytes < pitch)) || (!out && bytes)) return 0;
    unsigned field = width - 32;
    cursor = failed = 0;
    Value steps = reserve(ARRAY, count), spaces = reserve(ARRAY, count);
    if (failed) return 0;
    for (unsigned i = 0; i < count; ++i) {
        unsigned code = glyphs[i];
        if (code != sheet_newline && code >= sheet_glyph_count) return 0;
        cells[steps.data+i] = code == sheet_newline ? (Value){0,0,NIL} : (Value){30*widths[code],0,INT};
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
    if (!out && !choice) return lines.count;
    unsigned rows = out ? bytes / pitch : 0;
    if (choice) choice->previousWidth=0;
    if (choice && out) choice->visibleCount=0;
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
        if (out && top >= 0 && (unsigned)top >= rows) break;
        if (out && choice && top>=0 && (unsigned)top+40<=rows && choice->visibleCount<2048/40) {
            unsigned k=choice->visibleCount++;
            choice->visible[k].start=v[0].data;
            choice->visible[k].end=v[1].data;
            choice->visible[k].top=top;
        }
        int64_t advance = 0;
        int capture = choice && (choice->tap ?
            ((int)choice->y>=top && (int)choice->y<top+40) :
            (choice->point>v[0].data && (choice->point<=v[1].data ||
             (choice->point==v[1].data+1 && (v[1].data==count || glyphs[v[1].data]==sheet_newline)))));
        if (!out) {
            if (!capture) continue;
            choice->top=top;
            return lines.count;
        }
        if (capture) {
            choice->first=v[0].data; choice->length=v[1].data-v[0].data;
            choice->total=count; choice->top=top; choice->origin=16+x;
            choice->direction=direction; choice->positions[0]=0;
        }
        for (unsigned j = v[0].data; j < v[1].data; ++j) {
            unsigned code = glyphs[j];
            if (code >= sheet_glyph_count) return 0;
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
            // После мягкого переноса удаляемая буква и штрих находятся на разных строках.
            if (choice && j+2==choice->point) {
                choice->previousX=origin;
                choice->previousY=top;
                choice->previousDirection=direction;
                choice->previousWidth=advance/1000-direction*(origin-16-x);
            }
            if (capture) choice->positions[j+1-choice->first]=advance/1000;
        }
    }
    return lines.count;
}

#include "блок-utf8.h"

// Сначала проверяем весь текст. Ошибка декодирования не затрагивает кадр.
static unsigned raster_choice(const unsigned char *bytes, unsigned length,
                            unsigned width, unsigned scroll, unsigned char *out,
                            unsigned pitch, unsigned capacity, RasterChoice *choice) {
    static uint16_t glyphs[4096];
    if (!bytes && length) return 0;
    uint32_t offset = 0, used = 0;
    cursor = failed = 0;
    while (offset < length) {
        uint32_t points[64], count;
        if (decode_editor_block(bytes,length,&offset,points,&count) ||
            count > sizeof glyphs/sizeof *glyphs - used) return 0;
        for (uint32_t i=0; i<count; ++i) {
            uint32_t point = points[i];
            if (point == 10) glyphs[used++] = sheet_newline;
            else if (point >= 32 && point <= 126) glyphs[used++] = point - 32;
            else if (point >= 0x400 && point <= 0x45f) glyphs[used++] = 95 + point - 0x400;
#ifdef FUM_SHEET_SYMBOLS
            else if (sheet_symbol(point)>=0) glyphs[used++]=sheet_symbol(point);
#endif
            else return 0;
        }
    }
    return raster_lines(glyphs,used,width,scroll,out,pitch,capacity,choice);
}
static unsigned raster_utf8(const unsigned char *bytes, unsigned length,
                            unsigned width, unsigned scroll, unsigned char *out,
                            unsigned pitch, unsigned capacity) {
    return raster_choice(bytes,length,width,scroll,out,pitch,capacity,0);
}
