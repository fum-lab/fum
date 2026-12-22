#define LABEL(s) text(s,sizeof(s)-1)
#define NUM(n) (Value){(n),0,INT}
// Прямоугольники и раскладку выдаёт FUMA. Один обход для касания и кадра.
static int sheet_keyboard(SheetView *v,WindowAreas a,unsigned char *dst,unsigned pitch,unsigned channels) {
    if (a.w<200 || a.h<100) return 1;
    unsigned w=a.w-12,h=w*20/58;
    if (h>a.h*2/3) h=a.h*2/3;
    unsigned x=a.x+6,y=a.y+a.h-6-h;
    cursor=failed=0;
    Value layout=sheet_layout(),labels=sheet_labels();
    unsigned saved=cursor;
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
            Value ev[]={LABEL("номер"),NUM(1), LABEL("фаза"),LABEL("вниз"),LABEL("клавиша"),p[0],LABEL("модификаторы"),NUM(v->shift)};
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
                if (sheet_event(v,0,35000+hid+256*v->shift,hid==44?32:cp)<0) return 0;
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
        unsigned face=shift && v->shift?155:255;
        for (unsigned j=t;j<b;j++) for (unsigned k=l;k<r;k++) {
            unsigned u=k-l<r-1-k?k-l:r-1-k,z=j-t<b-1-j?j-t:b-1-j;
            if (u+z<2) continue;
            unsigned char *q=dst+(j*pitch+k)*channels;
            for (unsigned c=0;c<3;c++) q[c]=(q[c]+5*face)/6;
        }
        if (caption.kind!=TEXT || !caption.count) continue;
        const unsigned char *s=(const unsigned char *)(intptr_t)caption.data;
        unsigned step=(r-l-2)/caption.count;
        if (step>b-t) step=b-t;
        if (step>26) step=26;
        for (unsigned n=0;n<caption.count;n++) {
            if (s[n]<32 || s[n]>126) continue;
            const unsigned char *glyph=metrics_atlas+(s[n]-32)*1600;
            unsigned ox=l+(r-l-step*caption.count)/2+n*step,oy=t+(b-t-step)/2;
            for (unsigned j=0;j<step;j++) for (unsigned k=0;k<step;k++) {
                unsigned u=k*40/step,z=j*40/step;
                unsigned ink=(glyph[z*40+u]+glyph[z*40+u+1]+glyph[(z+1)*40+u]+glyph[(z+1)*40+u+1])/4;
                unsigned char *q=dst+((oy+j)*pitch+ox+k)*channels;
                for (unsigned c=0;c<3;c++) q[c]=q[c]*(255-(enabled?ink:ink/2))/255;
            }
        }
    }
    return 1;
}
#undef NUM
#undef LABEL
