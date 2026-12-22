#include "кадр-процесса.h"
#include "движение-листа.h"
int sheet_contact_route(int,int,int,int,int);
static int contact_delta(int d) {
    d/=SHEET_UNIT;
    return d < -2048 ? -2048 : d > 2048 ? 2048 : d;
}
SheetInput sheet_contacts(SheetContacts *s,int phase,int count,int x,int y,
                          int x2,int y2,unsigned w,unsigned h) {
    const int limit=65536*SHEET_UNIT;
    if (x < -limit || x>limit || y < -limit || y>limit ||
        x2 < -limit || x2>limit || y2 < -limit || y2>limit) {
        phase=3; x=y=0;
    } else if (count==2) { x=(x+x2)/2; y=(y+y2)/2; }
    int dx=contact_delta(x-s->x),dy=contact_delta(y-s->y);
    int ax=dx<0?-dx:dx,ay=dy<0?-dy:dy;
    int route=sheet_contact_route(phase,count,s->count,s->moved,ax>ay?ax:ay);
    switch (route) {
        case 0: return (SheetInput){0};
        case 1: case 2:
            *s=(SheetContacts){x,y,count,0};
            return (SheetInput){route==2?2:0,0,0};
        case 3: case 4:
            s->moved=route==4;
            return (SheetInput){1,50000+dx,dy};
    }
    int tap=route==5 && sheet_inside(w,h,s->x,s->y,SHEET_UNIT) && sheet_inside(w,h,x,y,SHEET_UNIT);
    *s=(SheetContacts){0};
    if (tap)
        return (SheetInput){2,32768+x/SHEET_UNIT,32768+y/SHEET_UNIT};
    if (route==6) return (SheetInput){2,dx,dy};
    return (SheetInput){route==7 || route==5 ? 2 : -1,0,0};
}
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
