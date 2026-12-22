// Проверочный кадр без системных библиотек. Атлас Canada1500, 30 пикселей на em.
enum { field = 510, stride = field + 32, height = 3 * 224 };
static unsigned char pixels[height][stride];

#include "растр-бустрофедона.h"

static int draw_page(const unsigned char *glyphs, unsigned count, unsigned top, unsigned expected) {
    if (raster_lines(glyphs,count,stride,0,(unsigned char *)pixels+top*stride,
                     stride,200*stride) != expected) return 1;
    // Окно начинается внутри строки. Последний байт каждой строки — защитный.
    static unsigned char window[43][stride+1];
    for (unsigned y=0;y<43;++y) window[y][stride] = 0xa5;
    if (raster_lines(glyphs,count,stride,29,(unsigned char *)window,
                     stride+1,sizeof window) != expected) return 1;
    for (unsigned y=0;y<43;++y) {
        if (window[y][stride] != 0xa5) return 1;
        for (unsigned x=0;x<stride;++x)
            if (window[y][x] != pixels[top+29+y][x]) return 1;
    }
    return 0;
}

static int check_blank(void) {
    const unsigned char sample[] = {33,255,255,33};
    static unsigned char buf[120][80];
    if (raster_lines(sample,4,80,0,(unsigned char *)buf,80,sizeof buf) != 3 ||
        raster_lines(page0,sizeof page0,90,0,0,0,0) <= 5 ||
        raster_lines(sample,4,80,0,(unsigned char *)buf,79,sizeof buf)) return 1;
    unsigned ink = 0;
    for (unsigned y=0;y<40;++y)
        for (unsigned x=0;x<80;++x) {
            if (buf[y+40][x] || buf[y][x] != buf[y+80][x]) return 1;
            ink += buf[y][x];
        }
    return !ink;
}

static int paint(void) {
    if (check_ranges() || metrics_atlas_len != 191*1600 || sizeof widths / sizeof *widths != 191) return 1;
    return check_blank() || draw_page(page0,sizeof page0,8,5) || draw_page(page1,sizeof page1,232,4) ||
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
