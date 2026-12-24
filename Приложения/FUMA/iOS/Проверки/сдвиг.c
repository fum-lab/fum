#include "кадр-процесса.h"
#include <stdio.h>
#include <string.h>

// Сверяем пиксели на границе процесса FUMOS до передачи кадра в UIKit.
enum { w=160, h=241, row=3*w, size=row*h };
static unsigned char first[size], next[size], preview[size], result[size];
#define CHECK(test) do { if (!(test)) { fprintf(stderr,"FAIL %s\n",#test); return 1; } } while (0)
#define touch(s,p,n,x,y,u,v) sheet_contacts(s,p,n,(x)*256,(y)*256,(u)*256,(v)*256,w,h)
int main(void) {
    SheetContacts contacts={0};
    SheetInput input=touch(&contacts,0,1,20,40,0,0);
    CHECK(input.action==0);
    input=touch(&contacts,1,1,60,40,0,0);
    CHECK(input.action==1 && input.x==50040 && !input.y);
    input=touch(&contacts,2,1,20,40,0,0);
    CHECK(input.action==2 && !input.x && !input.y);
    touch(&contacts,0,1,20,40,0,0);
    input=touch(&contacts,2,1,22,41,0,0);
    CHECK(input.action==2 && input.x==32790 && input.y==32809);
    // Вход снаружи на один пиксель не нажимает клавишу и не ставит курсор.
    const int edges[][4]={{-1,40,0,40},{w,40,w-1,40},{20,-1,20,0},{20,h,20,h-1}};
    for (unsigned i=0;i<4;i++) {
        const int *p=edges[i];
        for (int end=0;end<=2;end+=2) {
            touch(&contacts,0,1,p[end],p[end+1],0,0);
            input=touch(&contacts,2,1,p[2-end],p[3-end],0,0);
            CHECK(input.action==2 && !input.x && !input.y && !contacts.count);
            int packet[]={p[2-end],p[3-end],p[2-end]-p[end],p[3-end]-p[end+1]};
            int dx=SHEET_RELEASE,dy=1;
            CHECK(sheet_release(w,h,&dx,&dy,packet) && !dx && !dy);
        }
        touch(&contacts,0,1,p[2],p[3],0,0);
        input=touch(&contacts,2,1,p[2],p[3],0,0);
        CHECK(input.action==2 && input.x==32768+p[2] && input.y==32768+p[3]);
        int packet[]={p[2],p[3],0,0};
        int dx=SHEET_RELEASE,dy=0;
        CHECK(sheet_release(w,h,&dx,&dy,packet) && dx==input.x && dy==input.y);
    }
    sheet_contacts(&contacts,0,1,-1,40*256,0,0,w,h);
    input=touch(&contacts,2,1,0,40,0,0);
    CHECK(input.action==2 && !input.x && !input.y);
    touch(&contacts,0,1,20,40,0,0);
    touch(&contacts,4,2,20,40,80,40);
    input=touch(&contacts,1,2,20,40,120,40);
    CHECK(input.action==1 && input.x==50020 && !input.y);
    input=touch(&contacts,2,2,80,40,20,40);
    CHECK(input.action==2 && !input.x && !input.y);
    CHECK(!touch(&contacts,2,1,20,40,0,0).action);
    SheetView view={.gesture=fum_sheet_start(0,3)};
    CHECK(fum_frame(&view,w,h,0,0,first));
    SheetView before;
    memcpy(&before,&view,sizeof view);
    // Сдвиг вправо сохраняет видимую каретку даже после второй фазы таймера.
    CHECK(fum_frame(&view,w,h,34816,34816,result));
    CHECK(memcmp(first,result,size));
    CHECK(!memcmp(&before,&view,sizeof view));
    CHECK(fum_frame(&view,w,h,50025,0,preview));
    for (unsigned i=0;i<size;i+=row)
        CHECK(!memcmp(preview+i+75,first+i,row-75));
    CHECK(!memcmp(&before,&view,sizeof view));
    CHECK(fum_frame(&view,w,h,25,0,result));
    CHECK(!memcmp(first,result,size));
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
    // Оба контакта пришли одним событием. Перестановка пальцев не меняет центр.
    input=touch(&contacts,0,2,100,40,140,60);
    CHECK(input.action==0 && contacts.count==2);
    input=touch(&contacts,1,2,115,60,75,40);
    CHECK(input.action==1 && fum_frame(&view,w,h,input.x,input.y,result));
    CHECK(!memcmp(preview,result,size) && !view.gesture.values[0]);
    // Новое начало без завершения прежнего жеста убирает его предпросмотр.
    for (int n=1;n<=2;n++) {
        input=touch(&contacts,0,n,100,40,140,60);
        CHECK(input.action==2 && !input.x && !input.y && contacts.count==n);
        CHECK(fum_frame(&view,w,h,input.x,input.y,result) && !memcmp(result,first,size));
        input=touch(&contacts,1,n,75,40,115,60);
        CHECK(input.action==1 && fum_frame(&view,w,h,input.x,input.y,result));
        CHECK(!memcmp(preview,result,size));
    }
    input=touch(&contacts,2,2,10,40,50,60);
    CHECK(input.action==2 && fum_frame(&view,w,h,input.x,input.y,result));
    CHECK(!memcmp(next,result,size) && view.gesture.values[0]==1);
    CHECK(!touch(&contacts,2,1,10,40,0,0).action);
    CHECK(touch(&contacts,0,3,10,40,50,60).action==2 && !contacts.count);
    CHECK(touch(&contacts,0,0,0,0,0,0).action==2 && !contacts.count);
    // Ввод после ручной прокрутки должен дать тот же кадр, что и ввод наверху.
    SheetView direct={.gesture=fum_sheet_start(0,3)},scrolled=direct;
    CHECK(fum_frame(&direct,w,h,35004,'a',first));
    CHECK(fum_frame(&scrolled,w,h,0,-200,next) && scrolled.scroll[0]>=40);
    CHECK(fum_frame(&scrolled,w,h,34816,34816,result) && scrolled.scroll[0]>=40);
    SheetView cut=scrolled,top={.gesture=fum_sheet_start(0,3)};
    CHECK(fum_frame(&top,w,h,35042,0,preview));
    CHECK(fum_frame(&cut,w,h,35042,0,result) && !cut.scroll[0] && cut.point[0]==1);
    CHECK(!memcmp(preview,result,size));
    CHECK(fum_frame(&scrolled,w,h,35004,'a',result) && !scrolled.scroll[0]);
    CHECK(!memcmp(first,result,size));
    puts("PASS FUMOS frame");
    return 0;
}
