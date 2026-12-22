#pragma once
#include "положение-листа.h"

// Страница после завершённого кадра. Слова little-endian, без адресов и выравнивания ABI.
enum { VIEW_BYTES=4096 };
static inline void view_put(unsigned char *p, uint32_t v) {
    for (unsigned i=0;i<4;i++) p[i]=(unsigned char)(v>>(8*i));
}
static inline uint32_t view_get(const unsigned char *p) {
    uint32_t v=0;
    for (unsigned i=0;i<4;i++) v|=(uint32_t)p[i]<<(8*i);
    return v;
}
// FNV-1a обнаруживает случайную порчу.
static inline uint32_t view_sum(const unsigned char *p) {
    uint32_t v=2166136261u;
    for (unsigned i=0;i<40;i++) v=(v^p[i])*16777619u;
    if (p[7]=='2') for (unsigned i=44;i<56;i++) v=(v^p[i])*16777619u;
    if (p[7]>='3') for (unsigned i=44;i<VIEW_BYTES;i++) v=(v^p[i])*16777619u;
    return v;
}
static inline int view_valid(const SheetView *v) {
    const int64_t *a=v->gesture.values;
    if (v->dy || a[0]<0 || a[0]>=3 || a[1]!=3 || a[2]<0 || a[2]>3) return 0;
    for (unsigned i=3;i<5;i++)
        if (a[i]<-1000000000 || a[i]>1000000000 || (a[2]>=2 && a[i])) return 0;
    if (v->tap || v->key) return 0;
    for (unsigned i=0;i<3;i++) if (v->text[i].length>sizeof v->text[i].bytes) return 0;
    for (unsigned i=0;i<3;i++) if (v->scroll[i]>65536u*40 || v->point[i]>4097) return 0;
    return 1;
}
static inline int view_encode(unsigned char *p,const SheetView *v) {
    if (!view_valid(v)) return 0;
    for (unsigned i=0;i<8;i++) p[i]="FUMAVW01"[i];
    for (unsigned i=0;i<5;i++) view_put(p+8+4*i,(uint32_t)v->gesture.values[i]);
    for (unsigned i=0;i<3;i++) view_put(p+28+4*i,v->scroll[i]);
    for (unsigned i=44;i<VIEW_BYTES;i++) p[i]=0;
    for (unsigned i=0;i<3;i++) if (v->point[i]) {
        p[7]='2';
        view_put(p+44+4*i,v->point[i]);
    }
    for (unsigned i=0;i<3;i++) if (v->text[i].edited) {
        p[7]='4';
        unsigned char *slot=p+56+i*1028;
        view_put(slot,(v->text[i].length+1)|(v->text[i].editing?0x80000000u:0));
        for (unsigned j=0;j<v->text[i].length;j++) slot[4+j]=v->text[i].bytes[j];
    }
    view_put(p+40,view_sum(p));
    return 1;
}
static inline int view_decode(SheetView *v,const unsigned char *p) {
    for (unsigned i=0;i<7;i++) if (p[i]!="FUMAVW0"[i]) return 0;
    if (p[7]<'1' || p[7]>'4') return 0;
    if (view_get(p+40)!=view_sum(p)) return 0;
    for (unsigned i=p[7]>='3'?56+3*1028:p[7]=='2'?56:44;i<VIEW_BYTES;i++) if (p[i]) return 0;
    SheetView next={0};
    if (p[7]>='3') for (unsigned i=0;i<3;i++) {
        const unsigned char *slot=p+56+i*1028;
        unsigned n=view_get(slot);
        if (p[7]=='4') {
            next.text[i].editing=n>>31;
            n&=0x7fffffffu;
            if (!n && next.text[i].editing) return 0;
        }
        if (n>sizeof next.text[i].bytes+1) return 0;
        next.text[i].edited=n!=0;
        next.text[i].length=n ? n-1 : 0;
        for (unsigned j=0;j<1024;j++) {
            if (j<next.text[i].length) next.text[i].bytes[j]=slot[4+j];
            else if (slot[4+j]) return 0;
        }
    }
    for (unsigned i=0;i<3;i++) next.point[i]=view_get(p+44+4*i);
    next.dy=0;
    for (unsigned i=0;i<5;i++) next.gesture.values[i]=(int32_t)view_get(p+8+4*i);
    for (unsigned i=0;i<3;i++) next.scroll[i]=view_get(p+28+4*i);
    if (!view_valid(&next)) return 0;
    *v=next;
    return 1;
}
