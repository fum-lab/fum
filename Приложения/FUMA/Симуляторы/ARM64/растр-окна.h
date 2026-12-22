// Границы в пикселях. Координаты отсчитываются от верхнего левого угла.
typedef struct { unsigned tw, th, x, y, w, h; } WindowAreas;
static int window_areas(unsigned width, unsigned height_px, WindowAreas *out) {
    cursor = failed = 0;
    Value input = reserve(OBJECT, 2);
    if (failed || !out) return 0;
    cells[input.data] = text("ширина", sizeof("ширина")-1);
    cells[input.data+1] = (Value){width,0,INT};
    cells[input.data+2] = text("высота", sizeof("высота")-1);
    cells[input.data+3] = (Value){height_px,0,INT};
    Value bounds = window_main(input);
    if (failed || bounds.kind != ARRAY || bounds.count != 6) return 0;
    const Value *p = cells + bounds.data;
    for (unsigned i=0; i<6; ++i)
        if (p[i].kind != INT || p[i].data < 0 || p[i].data > 16384) return 0;
    WindowAreas a = {p[0].data,p[1].data,p[2].data,p[3].data,p[4].data,p[5].data};
    if (a.x+a.w != width || a.y+a.h != height_px ||
        a.tw > width || a.th > height_px || (a.x<a.tw && a.y<a.th) ||
        a.tw*a.th+a.w*a.h != width*height_px) return 0;
    *out = a;
    return 1;
}
static unsigned window_text(const unsigned char *data, unsigned length, unsigned scroll,
                            unsigned char *dst, unsigned pitch, unsigned capacity,
                            unsigned width, unsigned rows, WindowAreas *areas) {
    if (!dst || !pitch || pitch<width || rows>capacity/pitch ||
        !window_areas(width,rows,areas)) return 0;
    return raster_utf8(data,length,areas->tw,scroll,dst,pitch,pitch*areas->th);
}
