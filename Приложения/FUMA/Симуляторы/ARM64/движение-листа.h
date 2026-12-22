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
static int sheet_motion(SheetView *view,unsigned w,unsigned h,int dx,int dy,
                        unsigned char *dst,SheetDraw draw) {
    if (!w || !h || w>2048 || h>2048) return 0;
    int preview=dx>=47952 && dx<=52048;
    // Буфер соседнего листа принадлежит последовательному рисованию одного жеста.
    static SheetView saved;
    static unsigned width,height;
    static SheetDraw renderer;
    if (!preview) renderer=0;
    if (preview) dx-=50000;
    SheetView next=*view;
    // Нулевой сдвиг — перерисовка при изменении размера или отмене.
    // Показываем каретку, сохраняя удержанные клавиши и шаблон поиска.
    if (!dx && !dy) next.hideCaret=0;
    else if (sheet_event(&next,0,dx,dy)<0) return 0;
    // Пока граф FUMA не выбрал ось, не показываем край соседнего листа.
    if (!preview || next.gesture.values[2]==0 || next.gesture.values[2]==2 || !dx) {
        if (!draw(&next,w,h,dst)) return 0;
        if (!preview) *view=next;
        return 1;
    }
    // Направление соседнего листа, включая переход через край, определяет граф.
    static unsigned char side[2048*2048*3];
    next=*view;
    if (sheet_event(&next,0,dx<0?-2048:2048,0)<0) return 0;
    if (renderer!=draw || width!=w || height!=h || !sheet_same_view(&saved,&next)) {
        renderer=0;
        saved=next;
        if (!draw(&next,w,h,side)) return 0;
        width=w;
        height=h;
        renderer=draw;
    }
    next=*view;
    // Как и у соседнего листа, при движении каретка видима независимо от таймера.
    next.hideCaret=0;
    if (!draw(&next,w,h,dst)) return 0;
    unsigned n=dx<0?-dx:dx;
    if (n>w) n=w;
    for (unsigned j=0;j<h;j++) {
        unsigned char *p=dst+3*j*w,*q=side+3*j*w;
        unsigned cut=3*(w-n);
        if (dx<0) {
            for (unsigned i=0;i<cut;i++) p[i]=p[3*n+i];
            for (unsigned i=0;i<3*n;i++) p[cut+i]=q[i];
        } else {
            for (unsigned i=cut;i;i--) p[3*n+i-1]=p[i-1];
            for (unsigned i=0;i<3*n;i++) p[i]=q[cut+i];
        }
    }
    return 1;
}
