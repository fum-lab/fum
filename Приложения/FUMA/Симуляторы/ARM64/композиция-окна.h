#include "положение-листа.h"
#include "курсор-листа.h"
static unsigned sheet_text(SheetView *view, unsigned char *mask, unsigned w, unsigned h, unsigned *rect) {
    if (!view || view->gesture.values[0]<0 || view->gesture.values[0]>=3) return 0;
    unsigned page=view->gesture.values[0];
    const unsigned char *data = page==0 ? page0 : page==1 ? page1 : page2;
    unsigned sizes[] = {sizeof page0,sizeof page1,sizeof page2};
    SheetText *edited=&view->text[page];
    if (edited->edited) { data=edited->bytes; sizes[page]=edited->length; }
    if (view->key && !sheet_edit(view,page,data,sizes[page])) return 0;
    if (edited->edited) { data=edited->bytes; sizes[page]=edited->length; }
    WindowAreas a;
    if (!window_areas(w,h,&a)) return 0;
    unsigned lines=raster_utf8(data,sizes[page],a.tw,0,0,0,0);
    if (!lines) return 0;
    cursor=failed=0;
    Value input=reserve(ARRAY,5);
    if (failed) return 0;
    const int64_t args[]={view->scroll[page],view->gesture.values[2],view->dy,lines,a.th};
    for (unsigned i=0;i<5;i++) cells[input.data+i]=(Value){args[i],0,INT};
    Value offset=scroll_main(input);
    if (failed || offset.kind!=INT || offset.data<0 || offset.data>40LL*lines) return 0;
    static RasterChoice choice;
    choice.tap=view->tap && view->x<a.tw && view->y<a.th;
    choice.x=view->x; choice.y=view->y;
    choice.point=view->point[page] ? view->point[page] : 1;
    choice.direction=0;
    if (!raster_choice(data,sizes[page],a.tw,offset.data,mask,w,w*a.th,&choice) ||
        !sheet_cursor(&choice,mask,w,a.tw,a.th,view->hideCaret)) return 0;
    // Указание за пределами букв не должно гасить прежнюю метку на один кадр.
    if (choice.tap && choice.point && choice.point==view->point[page]) {
        choice.direction=choice.tap=0;
        if (!raster_choice(data,sizes[page],a.tw,offset.data,mask,w,w*a.th,&choice) ||
            !sheet_cursor(&choice,mask,w,a.tw,a.th,view->hideCaret)) return 0;
    }
    view->tap=0;
    view->point[page]=choice.point;
    view->scroll[page]=offset.data;
    view->dy=0;
    rect[0]=a.x; rect[1]=a.y; rect[2]=a.w; rect[3]=a.h;
    return 1;
}

// RGB для потока PPM и BGRX для VirtIO GPU. Размеры источника ограничены декодером.
int compose_sheet(SheetView *view, unsigned w, unsigned h, const unsigned char *rgb,
                         unsigned sw, unsigned sh, unsigned char *dst, unsigned channels) {
    static unsigned char mask[2048*2048];
    unsigned area[4];
    if (!w || !h || w>2048 || h>2048 || !rgb || !dst || !sw || !sh || sw>480 || sh>480 ||
        (channels!=3 && channels!=4) || !sheet_text(view,mask,w,h,area)) return 0;
    unsigned x0=area[0], y0=area[1], cw=area[2], ch=area[3];
    if (!cw || !ch) return 0;
    unsigned wide=sw*ch>sh*cw;
    unsigned num=wide?sh:sw, den=wide?ch:cw;
    unsigned left=sw*den-cw*num, top=sh*den-ch*num;
    for (unsigned y=0;y<h;++y) {
        for (unsigned x=0;x<w;++x) {
            unsigned char *pixel=dst+(y*w+x)*channels;
            if (x>=x0 && y>=y0) {
                unsigned u=(left+(2*(x-x0)+1)*num)/(2*den);
                unsigned v=(top+(2*(y-y0)+1)*num)/(2*den);
                const unsigned char *src=rgb+3*(v*sw+u);
                pixel[0]=src[channels==4?2:0];
                pixel[1]=src[1];
                pixel[2]=src[channels==4?0:2];
            } else {
                pixel[0]=pixel[1]=pixel[2]=255-mask[y*w+x];
            }
            if (channels==4) pixel[3]=255;
        }
    }
    return 1;
}
