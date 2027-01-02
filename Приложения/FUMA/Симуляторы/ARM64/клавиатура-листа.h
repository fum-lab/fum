#define LABEL(s) text(s,sizeof(s)-1)
#define NUM(n) (Value){(n),0,INT}
// Вёрстка строки использует ту же арену, что и раскладка. Сначала сохраняем
// прямоугольники с текстом, затем выводим их целиком поверх клавиш.
typedef struct {
    unsigned x,y,w,h,enabled,length;
    unsigned char text[16];
} SheetCaption;
// Для мелких надписей один выходной пиксель перекрывает больше 2×2 точек.
// В целых долях его сторона равна 40, сторона исходного пикселя равна h.
static unsigned caption_ink(const unsigned char *line,unsigned stride,unsigned width,
                            unsigned i,unsigned j,unsigned h) {
    unsigned x0=i*40,y0=j*40;
    if (h>=20) {
        unsigned u=x0/h;
        const unsigned char *p=line+(y0/h)*stride+u;
        unsigned neighbor=u+1<width?p[1]+p[stride+1]:0;
        return (p[0]+p[stride]+neighbor)/4;
    }
    unsigned sum=0;
    for (unsigned y=y0/h;y*h<y0+40;y++) {
        unsigned top=y*h>y0?y*h:y0;
        unsigned bottom=(y+1)*h<y0+40?(y+1)*h:y0+40;
        for (unsigned x=x0/h;x<width && x*h<x0+40;x++) {
            unsigned left=x*h>x0?x*h:x0;
            unsigned right=(x+1)*h<x0+40?(x+1)*h:x0+40;
            sum+=line[y*stride+x]*(right-left)*(bottom-top);
        }
    }
    return (sum+800)/1600;
}
static int sheet_caption_text(const SheetCaption *box,unsigned char *dst,unsigned pitch,unsigned channels,
                              const unsigned char *bytes,unsigned stride) {
    static unsigned char line[2048*40];
    if (stride>2048 || raster_utf8(bytes,box->length,stride,0,line,stride,stride*40)!=1) return 0;
    unsigned left=stride,right=0;
    for (unsigned j=0;j<40;j++) for (unsigned i=0;i<stride;i++) {
        if (!line[j*stride+i]) continue;
        if (i<left) left=i;
        if (i>=right) right=i+1;
    }
    if (left>=right || box->w<=2) return 1;
    unsigned width=right-left;
    unsigned h=box->h<26?box->h:26;
    if (width*h>(box->w-2)*40) h=(box->w-2)*40/width;
    if (!h) return 1;
    unsigned w=(width*h+39)/40;
    unsigned ox=box->x+(box->w-w)/2,oy=box->y+(box->h-h)/2;
    for (unsigned j=0;j<h;j++) for (unsigned i=0;i<w;i++) {
        unsigned ink=caption_ink(line+left,stride,width,i,j,h);
        unsigned char *q=dst+((oy+j)*pitch+ox+i)*channels;
        for (unsigned c=0;c<3;c++) q[c]=q[c]*(255-(box->enabled?ink:ink/2))/255;
    }
    return 1;
}
static int sheet_caption(const SheetCaption *box,unsigned char *dst,unsigned pitch,unsigned channels) {
    return sheet_caption_text(box,dst,pitch,channels,box->text,240);
}
static void sheet_plate(unsigned char *dst,unsigned pitch,unsigned channels,unsigned face,
                        unsigned l,unsigned t,unsigned r,unsigned b) {
    for (unsigned j=t;j<b;j++) for (unsigned k=l;k<r;k++) {
        unsigned u=k-l<r-1-k?k-l:r-1-k,z=j-t<b-1-j?j-t:b-1-j;
        if (u+z<2) continue;
        unsigned char *q=dst+(j*pitch+k)*channels;
        for (unsigned c=0;c<3;c++) q[c]=(q[c]+5*face)/6;
    }
}
// Прямоугольники и раскладку выдаёт FUMA. Один обход для касания и кадра.
static int sheet_report(Value report,unsigned x,unsigned top,unsigned w,unsigned char *dst,unsigned pitch,unsigned channels) {
    unsigned char bytes[256];
    if (failed || report.kind!=TEXT || !report.count || report.count>sizeof bytes) return 0;
    for (unsigned i=0;i<report.count;i++) bytes[i]=((const unsigned char *)(intptr_t)report.data)[i];
    SheetCaption box={x,top,w,32,1,report.count,{0}};
    sheet_plate(dst,pitch,channels,255,x,top,x+w,top+32);
    return sheet_caption_text(&box,dst,pitch,channels,bytes,2048);
}
static int sheet_keyboard(SheetView *v,WindowAreas a,unsigned char *dst,unsigned pitch,unsigned channels) {
    if (a.w<200 || a.h<100) return 1;
    unsigned w=a.w-12,h=w*20/58;
    if (h>a.h*2/3) h=a.h*2/3;
    unsigned x=a.x+6,y=a.y+a.h-6-h;
    cursor=failed=0;
    Value layout=sheet_layout(),labels=sheet_labels();
    unsigned saved=cursor;
    SheetCaption boxes[64];
    unsigned shifted=v->shift || v->heldShift[0] || v->heldShift[1];
    unsigned count=0;
    for (unsigned i=0;i<64;i++) {
        cursor=saved;
        Value row=key_rect_main(NUM(i));
        if (failed || row.kind!=ARRAY || row.count!=6) return 0;
        Value *p=cells+row.data;
        unsigned l=x+p[1].data*w/58+1,r=x+(p[1].data+p[3].data)*w/58-1;
        unsigned t=y+p[2].data*h/20+1,b=y+(p[2].data+p[4].data)*h/20-1;
        if (l>=r || t>=b || r>x+w || b>y+h) return 0;
        if (!dst && (v->x<l || v->x>=r || v->y<t || v->y>=b)) continue;
        unsigned hid=p[0].kind==INT?p[0].data:0,cp=0;
        Value caption=path(labels,hid?decimal_text(p[0]):LABEL("fn"),1);
        if (hid && (caption.kind!=TEXT || hid==44)) {
            Value ev[]={LABEL("номер"),NUM(1), LABEL("фаза"),LABEL("вниз"),LABEL("клавиша"),p[0],LABEL("модификаторы"),NUM(shifted)};
            Value args[]={LABEL("событие"),cursor_input(ev,4),LABEL("раскладка"),layout};
            Value action=path(layout_main(cursor_input(args,2)),LABEL("действие"),0);
            if (action.kind==OBJECT) caption=path(action,LABEL("текст"),1);
            if (caption.kind==TEXT && caption.count==1) cp=*(const unsigned char *)(intptr_t)caption.data;
        }
        if (failed) return 0;
        int shift=hid==225 || hid==229;
        int enabled=shift || cp || hid==40 || hid==42 || (hid>=79 && hid<=82) || hid==44;
        if (!dst) {
            v->tap=0;
            if (shift) v->shift^=1;
            else if (enabled) {
                if (sheet_event(v,0,35000+hid+256*shifted,hid==44?32:cp)<0) return 0;
                v->shift=0;
            }
            return 1;
        }
        if (hid==44) caption=LABEL("_");
        if (hid==42) caption=LABEL("del");
        if (hid==40) caption=LABEL("ret");
        if (hid==57) caption=LABEL("caps");
        if (hid==224) caption=LABEL("ctl");
        if (hid==226 || hid==230) caption=LABEL("opt");
        if (hid==227 || hid==231) caption=LABEL("cmd");
        if (hid>=79 && hid<=82) caption=text(&"><v^"[hid-79],1);
        unsigned face=shift && shifted?155:255;
        sheet_plate(dst,pitch,channels,face,l,t,r,b);
        if (caption.kind!=TEXT || !caption.count) continue;
        const unsigned char *s=(const unsigned char *)(intptr_t)caption.data;
        SheetCaption *box=&boxes[count++];
        if (caption.count>sizeof box->text) return 0;
        box->x=l; box->y=t; box->w=r-l; box->h=b-t;
        box->enabled=enabled; box->length=caption.count;
        for (unsigned n=0;n<box->length;n++) box->text[n]=s[n];
    }
    for (unsigned i=0;i<count;i++) if (!sheet_caption(&boxes[i],dst,pitch,channels)) return 0;
    unsigned page=v->gesture.values[0];
    if (!v->typingClock || page>=3) return 1;
    unsigned top=a.y+6;
    for (unsigned row=0;row<2 && top+32<=y;row++) {
        if (!row && !v->typingSample) continue;
        if (row && !v->typingCounts[page][0] && !v->typingCounts[page][1]) continue;
        cursor=failed=0;
        Value report=row ? typing_report_main(sheet_typing_counts(v,page)) :
            sheet_sample(v,v->point[page]?v->point[page]-1:0,1);
        if (sheet_report(report,x,top,w,dst,pitch,channels)) top+=36;
    }
    return 1;
}
#undef NUM
#undef LABEL
