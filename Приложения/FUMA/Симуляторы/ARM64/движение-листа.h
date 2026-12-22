#pragma once
#include "положение-листа.h"
// 50000 + dx — пробный кадр по абсолютному смещению от начала жеста.
// Только обычное событие при отпускании изменяет состояние окна.
typedef int (*SheetDraw)(SheetView *,unsigned,unsigned,unsigned char *);
// Сравниваем вход до рисования. Само рисование меняет положение курсора.
static int sheet_same_view(const SheetView *lhs,const SheetView *rhs) {
    const unsigned char *a=(const unsigned char *)lhs,*b=(const unsigned char *)rhs;
    for (unsigned i=0;i<sizeof *lhs;i++) if (a[i]!=b[i]) return 0;
    return 1;
}
typedef struct {
    SheetView saved;
    unsigned width,height;
    SheetDraw renderer;
    unsigned char pixels[2048*2048*3];
} SheetLayer;
static int sheet_layer(SheetLayer *layer,SheetView *v,unsigned w,unsigned h,SheetDraw draw) {
    if (layer->renderer==draw && layer->width==w && layer->height==h &&
        sheet_same_view(&layer->saved,v)) return 1;
    layer->renderer=0;
    layer->saved=*v;
    if (!draw(v,w,h,layer->pixels)) return 0;
    layer->width=w;
    layer->height=h;
    layer->renderer=draw;
    return 2;
}
// Только консоль с запросом 60000 + dx принимает полосу вместо полного PPM.
static int sheet_strip;
static inline int sheet_console_preview(int *dx) {
    if (*dx<57952 || *dx>62048) return 0;
    *dx-=10000;
    return 1;
}
static int sheet_motion(SheetView *view,unsigned w,unsigned h,int dx,int dy,
                        unsigned char *dst,SheetDraw draw) {
    static int previous;
    // В окне фаза без каретки хранится отдельно от основного изображения.
    // Запоминаем вход рисования основного кадра до изменения состояния листа.
    static SheetView origin;
    static unsigned originWidth,originHeight;
    static SheetDraw originDraw;
    int alternate=dx==34816 && dy==34816;
    int fromOrigin=originDraw==draw && originWidth==w && originHeight==h;
    if (!alternate) originDraw=0;
    int last=previous;
    previous=sheet_strip=0;
    if (!w || !h || w>2048 || h>2048) return 0;
    int preview=dx>=47952 && dx<=52048;
    // Оба слоя принадлежат последовательному рисованию одного жеста.
    static SheetLayer current,side;
    if (!preview) current.renderer=side.renderer=0;
    if (preview) dx-=50000;
    SheetView next=*view;
    // Нулевой сдвиг — перерисовка при изменении размера или отмене.
    // Показываем каретку, сохраняя удержанные клавиши и шаблон поиска.
    if (!dx && !dy) next.hideCaret=0;
    else if (sheet_event(&next,0,dx,dy)<0) return 0;
    // Пока граф FUMA не выбрал ось, не показываем край соседнего листа.
    if (!preview || next.gesture.values[2]==0 || next.gesture.values[2]==2 || !dx) {
        if (!alternate) origin=next;
        if (!draw(&next,w,h,dst)) return 0;
        if (!alternate) {
            originWidth=w;
            originHeight=h;
            originDraw=draw;
        }
        if (!preview) *view=next;
        return 1;
    }
    // Направление соседнего листа, включая переход через край, определяет граф.
    next=*view;
    if (sheet_event(&next,0,dx<0?-2048:2048,0)<0) return 0;
    int neighbor=sheet_layer(&side,&next,w,h,draw);
    if (!neighbor) return 0;
    next=*view;
    // Как и у соседнего листа, при движении каретка видима независимо от таймера.
    next.hideCaret=0;
    int first=fromOrigin && sheet_same_view(&origin,&next);
    int base=sheet_layer(&current,&next,w,h,draw);
    if (!base) return 0;
    unsigned n=dx<0?-dx:dx;
    if (n>w) n=w;
    previous=dx<0?-(int)n:(int)n;
    if (first) sheet_strip=previous;
    else if (neighbor==1 && base==1 && last && (last<0)==(previous<0))
        sheet_strip=previous-last;
    for (unsigned j=0;j<h;j++) {
        unsigned char *p=dst+3*j*w;
        const unsigned char *q=side.pixels+3*j*w,*r=current.pixels+3*j*w;
        unsigned cut=3*(w-n);
        if (dx<0) {
            for (unsigned i=0;i<cut;i++) p[i]=r[3*n+i];
            for (unsigned i=0;i<3*n;i++) p[cut+i]=q[i];
        } else {
            for (unsigned i=0;i<cut;i++) p[3*n+i]=r[i];
            for (unsigned i=0;i<3*n;i++) p[i]=q[cut+i];
        }
    }
    return 1;
}
// Уплотняем только открытый край. Строки идут вперёд, источник не затирается.
static inline unsigned sheet_packet(unsigned char *dst,unsigned w,unsigned h,int enabled,char *kind) {
    *kind='P';
    if (!enabled || !sheet_strip) return w;
    unsigned n=sheet_strip<0?-sheet_strip:sheet_strip;
    if (n>=w) return w;
    *kind=sheet_strip<0?'L':'R';
    for (unsigned y=0;y<h;y++) {
        unsigned start=3*(y*w+(sheet_strip<0?w-n:0));
        for (unsigned i=0;i<3*n;i++) dst[y*3*n+i]=dst[start+i];
    }
    return n;
}
