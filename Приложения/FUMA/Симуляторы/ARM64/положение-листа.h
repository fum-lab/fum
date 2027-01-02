#pragma once
#include "жест-листа.h"

// Три листа сборника. Положение принадлежит окну, а не арене графа.
typedef struct {
    unsigned length, edited, editing;
    unsigned char bytes[1024];
} SheetText;
typedef struct {
    int direction;
    unsigned origin, match, length;
    unsigned char pattern[1024];
} SheetSearch;
typedef struct {
    FumSheetState gesture;
    unsigned scroll[3];
    int64_t dy;
    unsigned point[3]; // Номер графемы плюс один, ноль до первого указания.
    unsigned tap, x, y, hideCaret;
    unsigned key, scalar;
    unsigned shift, heldShift[2];
    unsigned baseHID, baseScalar, transforming, lastScalar;
    unsigned char lastDirection[3];
    SheetSearch search;
    SheetText text[3];
    // Только текущий сеанс. Без привязки часов наблюдатель отключён.
    uint64_t (*typingClock)(void);
    uint64_t (*typingTimes)[1024];
    const char *typingSample;
    unsigned typingLength;
    uint64_t typingLast[3];
    int64_t typingCounts[3][6];
    // Размер области, в которой строка курсора была видна. Не входит в снимок.
    unsigned caretWidth[3], caretHeight[3];
} SheetView;

// Промежуточные кадры могут быть пропущены. Сохраняем размах всего жеста.
enum { SHEET_RELEASE=53000 };
int sheet_contact_route(int,int,int,int,int);
static inline int sheet_inside(unsigned w,unsigned h,int64_t x,int64_t y,unsigned unit) {
    return w<=2048 && h<=2048 && x>=0 && y>=0 && x<w*unit && y<h*unit;
}
static inline int sheet_release(unsigned w,unsigned h,int *dx,int *dy,const int tail[4]) {
    int peak=*dy,x=tail[0],y=tail[1];
    if (peak<0 || peak>2048 || tail[2]<-peak || tail[2]>peak ||
        tail[3]<-peak || tail[3]>peak) return 0;
    int route=sheet_contact_route(2,1,1,0,peak);
    if (route==6) { *dx=tail[2]; *dy=tail[3]; return 1; }
    if (route!=5) return 0;
    *dx=*dy=0;
    if (sheet_inside(w,h,x,y,1) && sheet_inside(w,h,(int64_t)x-tail[2],(int64_t)y-tail[3],1)) {
        *dx=32768+x; *dy=32768+y;
    }
    return 1;
}

static inline int sheet_tap(SheetView *view, int dx, int dy) {
    if (dx<32768 || dx>=34816 || dy<32768 || dy>=34816) return 0;
    view->tap=1; view->x=dx-32768; view->y=dy-32768;
    return 1;
}

static inline int sheet_key_code(int dx) {
    return dx>=35000 && dx<35000+8192;
}

static inline int sheet_key_packet(SheetView *view, int dx, int dy) {
    // 8 бит HID, 4 бита модификаторов, бит отпускания. dy — символ раскладки.
    if (!sheet_key_code(dx)) return 0;
    view->key=dx==35000 ? 4096 : dx-35000;
    view->scalar=(unsigned)dy<=0x10ffff && (dy<0xd800 || dy>0xdfff) ? dy : 0;
    return 1;
}

static inline int64_t sheet_event(SheetView *view, int phase, int dx, int dy) {
    // Вторая фаза того же кадра. Не передаём таймер в граф жестов.
    view->hideCaret=!phase && dx==34816 && dy==34816;
    if (view->hideCaret) return view->gesture.values[0];
    if (!phase && sheet_key_packet(view,dx,dy)) {
        int move=fum_sheet_navigation(view->key,view->heldShift,&dx,&dy);
        if (move<0) return -1;
        if (!(view->key&255)) view->shift=0;
        if (!move) return view->gesture.values[0];
        view->key=view->scalar=0;
        if (move==2) return view->gesture.values[0];
    }
    // Вне диапазона смещений окна в обеих координатах — абсолютное указание.
    if (phase || !sheet_tap(view,dx,dy)) {
        int64_t pending = phase == 1 && view->gesture.values[2] == 0 ? view->gesture.values[4] : 0;
        int64_t page = fum_sheet_event(&view->gesture,phase,dx,dy);
        if (page < 0) return page;
        view->dy = pending + dy;
        // Пока граф лишь накапливает движение, аккорд и поиск остаются активны.
        if (phase>=2 || view->gesture.values[2]<=1) return page;
    }
    view->search.direction=0;
    view->baseHID=view->baseScalar=view->transforming=0;
    view->lastDirection[0]=0;
    return view->gesture.values[0];
}

int compose_sheet(SheetView *, unsigned, unsigned, const unsigned char *, unsigned, unsigned, unsigned char *, unsigned);
