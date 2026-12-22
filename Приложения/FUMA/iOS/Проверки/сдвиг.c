#include "кадр-процесса.h"
#include <stdio.h>
#include <string.h>

// Сверяем пиксели на границе процесса FUMOS до передачи кадра в UIKit.
enum { w=160, h=241, row=3*w, size=row*h };
static unsigned char first[size], next[size], preview[size], result[size];
#define CHECK(test) do { if (!(test)) { fprintf(stderr,"FAIL %s\n",#test); return 1; } } while (0)
int main(void) {
    SheetView view={.gesture=fum_sheet_start(0,3)};
    CHECK(fum_frame(&view,w,h,0,0,first));
    SheetView before;
    memcpy(&before,&view,sizeof view);
    CHECK(fum_frame(&view,w,h,50000-7,-7,preview));
    CHECK(!memcmp(first,preview,size));
    CHECK(fum_frame(&view,w,h,50000-14,-10,preview));
    CHECK(!memcmp(first+row*10,preview,row*110));
    CHECK(fum_frame(&view,w,h,50000,-17,preview));
    CHECK(!memcmp(&before,&view,sizeof view));
    CHECK(memcmp(first,preview,row*103));
    CHECK(!memcmp(first+row*17,preview,row*103));
    CHECK(fum_frame(&view,w,h,0,-17,result));
    CHECK(view.scroll[0]==17 && !memcmp(preview,result,size));
    CHECK(fum_frame(&view,w,h,0,17,result));
    CHECK(!memcmp(first,result,size));
    CHECK(fum_frame(&view,w,h,50000-25,-17,preview));
    CHECK(fum_frame(&view,w,h,0,0,result));
    CHECK(!memcmp(first,result,size));
    CHECK(fum_frame(&view,w,h,-90,0,next));
    CHECK(view.gesture.values[0]==1 && memcmp(first,next,size));
    for (unsigned y=0;y<h;y++) {
        unsigned i=y*row;
        CHECK(!memcmp(preview+i,first+i+75,row-75));
        CHECK(!memcmp(preview+i+row-75,next+i,75));
    }
    CHECK(fum_frame(&view,w,h,90,0,result));
    CHECK(!memcmp(first,result,size));
    puts("PASS FUMOS frame");
    return 0;
}
