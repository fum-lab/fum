#include "положение-листа.h"
#include "курсор-листа.h"
#include "клавиатура-листа.h"
int sheet_contact_route(int phase,int count,int previous,int moved,int distance) {
    cursor=failed=0;
    Value input=reserve(ARRAY,5);
    if (failed) return -1;
    const int args[]={phase,count,previous,moved,distance};
    for (unsigned i=0;i<5;i++) cells[input.data+i]=(Value){args[i],0,INT};
    Value route=contact_main(input);
    return failed || route.kind!=INT || route.data<0 || route.data>7 ? -1 : (int)route.data;
}
// Один кадр за раз, как и для арены графов и маски.
static RasterChoice choice;
static unsigned editorWidth,editorHeight;
static unsigned laneWidth;
static unsigned sheet_text(SheetView *view, unsigned char *mask, unsigned w, unsigned h, unsigned *rect) {
    if (!view || view->gesture.values[0]<0 || view->gesture.values[0]>=3) return 0;
    unsigned page=view->gesture.values[0];
    WindowAreas a;
    if (!window_areas(w,h,&a)) return 0;
    laneWidth=0;
    if (view->typingTimes) {
        cursor=failed=0;
        Value args=reserve(ARRAY,3);
        if (failed) return 0;
        cells[args.data]=(Value){a.tw,0,INT};
        cells[args.data+1]=(Value){a.x,0,INT};
        cells[args.data+2]=(Value){a.w,0,INT};
        Value lane=typing_lane_main(args);
        if (failed || lane.kind!=ARRAY || lane.count!=4) return 0;
        const Value *p=cells+lane.data;
        for (unsigned j=0;j<4;j++) if (p[j].kind!=INT || p[j].data<0 || p[j].data>w) return 0;
        if (p[0].data+p[1].data>(a.y?w:p[2].data) || p[2].data+p[3].data>w) return 0;
        a.tw=p[0].data; laneWidth=p[1].data; a.x=p[2].data; a.w=p[3].data;
    }
    editorWidth=a.tw; editorHeight=a.th;
    int touch=view->tap && view->x>=a.x && view->y>=a.y;
    if (touch && !sheet_keyboard(view,a,0,w,0)) return 0;
    const unsigned char *data = page==0 ? page0 : page==1 ? page1 : page2;
    unsigned sizes[] = {sizeof page0,sizeof page1,sizeof page2};
    SheetText *edited=&view->text[page];
    if (edited->edited) { data=edited->bytes; sizes[page]=edited->length; }
    unsigned oldPoint=view->point[page]?view->point[page]:1;
    unsigned changed=0;
    if (view->key && !sheet_edit(view,page,data,sizes[page],&changed)) return 0;
    if (touch) view->baseHID=view->baseScalar=view->transforming=0;
    if (edited->edited) { data=edited->bytes; sizes[page]=edited->length; }
    choice.point=view->point[page]?view->point[page]:1;
    choice.tap=0;
    choice.top=-1;
    int resized=view->caretHeight[page] &&
        (view->caretWidth[page]!=a.tw || view->caretHeight[page]!=a.th);
    int follow=changed || oldPoint!=choice.point || (resized && !view->dy && !view->tap);
    unsigned lines=raster_choice(data,sizes[page],a.tw,0,0,0,0,
                                 follow ? &choice : 0);
    if (!lines) return 0;
    cursor=failed=0;
    Value input=reserve(ARRAY,6);
    if (failed) return 0;
    const int64_t args[]={view->scroll[page],view->gesture.values[2],view->dy,lines,a.th,choice.top};
    for (unsigned i=0;i<6;i++) cells[input.data+i]=(Value){args[i],0,INT};
    Value offset=scroll_main(input);
    if (failed || offset.kind!=INT || offset.data<0 || offset.data>40LL*lines) return 0;
    choice.tap=view->tap && view->x<a.tw && view->y<a.th;
    choice.x=view->x; choice.y=view->y;
    choice.editing=edited->editing;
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
    edited->editing=choice.editing;
    view->point[page]=choice.point;
    view->scroll[page]=offset.data;
    int visible=choice.direction && choice.top>=0 && (unsigned)choice.top+40<=a.th;
    view->caretWidth[page]=visible?a.tw:0;
    view->caretHeight[page]=visible?a.th:0;
    view->dy=0;
    rect[0]=a.x; rect[1]=a.y; rect[2]=a.w; rect[3]=a.h;
    return 1;
}

// Координата центра пикселя в исходнике, с восемью дробными битами.
// За краями повторяем крайний пиксель. Размер каждой оси не превышает 2048.
static unsigned photo_axis(unsigned pos,unsigned crop,unsigned num,unsigned den,unsigned size) {
    unsigned center=((crop+(2*pos+1)*num)*128u+den/2)/den;
    unsigned last=(size-1)*256u;
    if (center<=128) return 0;
    return center-128<last ? center-128 : last;
}

// RGB для потока PPM и BGRX для VirtIO GPU. Размеры источника ограничены декодером.
int compose_sheet(SheetView *view, unsigned w, unsigned h, const unsigned char *rgb,
                         unsigned sw, unsigned sh, unsigned char *dst, unsigned channels) {
    static unsigned char mask[2048*2048];
    unsigned area[4];
    if (!w || !h || w>2048 || h>2048 || !rgb || !dst || !sw || !sh || sw>2048 || sh>2048 ||
        (channels!=3 && channels!=4) || !sheet_text(view,mask,w,h,area)) return 0;
    unsigned cw=area[2], ch=area[3];
    if (!cw || !ch) return 0;
    cursor=failed=0;
    Value dimensions=reserve(ARRAY,4);
    if (failed) return 0;
    const unsigned sizes[]={w,h,sw,sh};
    for (unsigned i=0;i<4;i++) cells[dimensions.data+i]=(Value){sizes[i],0,INT};
    Value scale=canvas_scale_main(dimensions);
    if (failed || scale.kind!=ARRAY || scale.count!=4) return 0;
    const Value *p=cells+scale.data;
    for (unsigned i=0;i<4;i++)
        if (p[i].kind!=INT || p[i].data<(i<2?1:0) || p[i].data>(i<2?2048:2048*2048)) return 0;
    unsigned num=p[0].data, den=p[1].data, left=p[2].data, top=p[3].data;
    static unsigned columns[2048];
    for (unsigned x=0;x<w;x++) columns[x]=photo_axis(x,left,num,den,sw);
    for (unsigned y=0;y<h;++y) {
        unsigned v=photo_axis(y,top,num,den,sh);
        unsigned row=v>>8, fy=v&255;
        const unsigned char *a=rgb+3*row*sw, *b=row+1<sh?a+3*sw:a;
        for (unsigned x=0;x<w;++x) {
            unsigned char *pixel=dst+(y*w+x)*channels;
            if (x>=editorWidth || y>=editorHeight) {
                unsigned u=columns[x], col=u>>8, fx=u&255;
                unsigned l=3*col, r=col+1<sw?l+3:l;
                for (unsigned k=0;k<3;k++) {
                    unsigned upper=a[l+k]*(256-fx)+a[r+k]*fx;
                    unsigned lower=b[l+k]*(256-fx)+b[r+k]*fx;
                    pixel[channels==4?2-k:k]=(upper*(256-fy)+lower*fy+32768)>>16;
                }
            } else {
                pixel[0]=pixel[1]=pixel[2]=255-mask[y*w+x];
            }
            if (channels==4) pixel[3]=255;
        }
    }
    if (!sheet_keyboard(view,(WindowAreas){0,0,area[0],area[1],cw,ch},dst,w,channels)) return 0;
    unsigned page=view->gesture.values[0];
    if (laneWidth>6 && view->typingTimes && page<3) {
        for (unsigned i=0;i<choice.visibleCount;i++) {
            unsigned start=choice.visible[i].start,end=choice.visible[i].end;
            if (end<=start || end>1024) continue;
            cursor=failed=0;
            Value stamps=reserve(ARRAY,end-start);
            if (failed) return 0;
            for (unsigned j=start;j<end;j++)
                cells[stamps.data+j-start]=(Value){view->typingTimes[page][j],0,INT};
            Value report=typing_speed_main(stamps);
            sheet_report(report,editorWidth+3,choice.visible[i].top+4,laneWidth-6,dst,w,channels);
        }
    }
    return 1;
}
