#include "кадр-процесса.h"
#include "движение-листа.h"
__attribute__((visibility("hidden"))) extern const unsigned char photos[];
static const struct { unsigned offset, w, h; } images[]={
#include "photos.inc"
};
static int draw_page(SheetView *v,unsigned w,unsigned h,unsigned char *dst) {
    unsigned page=v->gesture.values[0];
    return page<3 && compose_sheet(v,w,h,photos+images[page].offset,images[page].w,images[page].h,dst,3);
}
int fum_frame(SheetView *view, unsigned w, unsigned h, int dx, int dy, unsigned char *dst) {
    if (!view || !dst || w<2 || h<2 || w>2048 || h>2048) return 0;
    return sheet_motion(view,w,h,dx,dy,dst,draw_page);
}
