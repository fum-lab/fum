#include "кадр-процесса.h"
__attribute__((visibility("hidden"))) extern const unsigned char photos[];
static const struct { unsigned offset, w, h; } images[]={
#include "photos.inc"
};
int fum_frame(SheetView *view, unsigned w, unsigned h, int dx, int dy, unsigned char *dst) {
    if (!view || !dst || w<2 || h<2 || w>2048 || h>2048) return 0;
    SheetView next = *view;
    int64_t page = sheet_event(&next, 0, dx, dy);
    if (page<0 || page>=3 || !compose_sheet(&next,w,h,photos+images[page].offset,
                                           images[page].w,images[page].h,dst,3)) return 0;
    *view = next;
    return 1;
}
