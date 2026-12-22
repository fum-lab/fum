// Те же графы выбора и курсора, что в ОкноТекстаFUMA и РендерСтрокиMetal.
// После растра арена свободна. Границы строки уже скопированы в RasterChoice.
#define LABEL(s) text(s,sizeof(s)-1)
#define NUM(n) (Value){(n),0,INT}
static Value cursor_input(Value *fields,unsigned count) {
    Value obj=reserve(OBJECT,count);
    if (!failed) for (unsigned i=0;i<2*count;i++) cells[obj.data+i]=fields[i];
    return obj;
}

// Контур FUMA в полупикселях. Линии и квадратичные дуги замыкаются перед заливкой.
static int cursor_shape(Value commands, RasterChoice *r, int origin, unsigned char *mask,
                        unsigned pitch, int width, int height) {
    int x[64], y[64], n=0, left=0, right=0;
    if (failed || commands.kind!=ARRAY) return 0;
    for (unsigned i=0;i<commands.count;i++) {
        Value row=cells[commands.data+i];
        if (row.kind!=ARRAY || !row.count) return 0;
        Value *p=cells+row.data;
        for (unsigned k=0;k<row.count;k++)
            if (p[k].kind!=INT || p[k].data < -256 || p[k].data>256) return 0;
        int op=p[0].data;
        if (op==3 && row.count==1) break;
        if ((op==0 || op==1) && row.count==3 && n<64) {
            x[n]=p[1].data; y[n]=p[2].data; n++;
        } else if (op==2 && row.count==5 && n && n<=60) {
            int a=x[n-1], b=y[n-1];
            for (int t=1;t<=4;t++) {
                int s=4-t;
                x[n]=(s*s*a+2*s*t*p[1].data+t*t*p[3].data)/16;
                y[n]=(s*s*b+2*s*t*p[2].data+t*t*p[4].data)/16; n++;
            }
        } else return 0;
    }
    for (int i=0;i<n;i++) {
        if (x[i]<left) left=x[i];
        if (x[i]>right) right=x[i];
    }
    for (int j=0;j<40;j++) {
        int row=r->top+j, py=2*(40-j)-1;
        if (row<0 || row>=height) continue;
        for (int k=left/2-1;k<=right/2;k++) {
            int col=origin+r->direction*k-(r->direction<0), px=2*k+1, inside=0;
            if (col<0 || col>=width) continue;
            for (int i=0,l=n-1;i<n;l=i++)
                if ((y[i]>py)!=(y[l]>py) &&
                    (((px-x[i])*(y[l]-y[i]) < (x[l]-x[i])*(py-y[i])) == (y[l]>y[i]))) inside^=1;
            if (inside) mask[row*pitch+col]=255;
        }
    }
    return 1;
}

static int sheet_cursor(RasterChoice *r, unsigned char *mask,unsigned pitch,unsigned width,unsigned height,
                        unsigned hideCaret) {
    if (!r->direction) return 1;
    cursor=failed=0;
    if (r->tap) {
        Value positions=reserve(ARRAY,r->length+1);
        if (failed) return 0;
        for (unsigned i=0;i<=r->length;i++) cells[positions.data+i]=NUM(r->positions[i]);
        int logical=r->direction*((int)r->x-r->origin)-(r->direction<0);
        Value fields[]={LABEL("x"),NUM(logical),LABEL("y"),NUM(r->y),LABEL("верх"),NUM(r->top),
                        LABEL("низ"),NUM(r->top+40),LABEL("позиции"),positions};
        Value selection=pick_main(cursor_input(fields,5));
        if (failed) return 0;
        if (selection.kind==NIL) return 1;
        Value start=path(selection,LABEL("начало"),0);
        if (failed || start.kind!=INT || start.data<0 || start.data>r->length) return 0;
        r->point=r->first+start.data+1;
    }
    unsigned index=r->point-1;
    Value fields[]={LABEL("графем"),NUM(r->total),LABEL("начало"),NUM(index),LABEL("конец"),NUM(index),
                    LABEL("режим"),LABEL("наведение")};
    Value marks=marks_main(cursor_input(fields,4));
    Value at=path(marks,LABEL("вставка"),0), cut=path(marks,LABEL("удалить"),0);
    if (failed || at.kind!=INT || at.data<r->first || at.data>r->first+r->length) return 0;
    unsigned local=at.data-r->first;
    int origin=r->origin+r->direction*(int)r->positions[local];
    unsigned advance=local<r->length ? r->positions[local+1]-r->positions[local] : 0;
    if (cut.kind==ARRAY && cut.count==2 && cells[cut.data].data==at.data) {
        for (int y=r->top+6;y<r->top+36;y++) for (unsigned k=0;k<advance;k++) {
            int x=origin+r->direction*(int)k-(r->direction<0);
            if ((unsigned)x>=width || (unsigned)y>=height) continue;
            unsigned char *ink=mask+y*pitch+x;
            if (*ink<85) *ink=85;
        }
    }
    if (hideCaret) return 1;
    Value shape[]={LABEL("продвижение"),NUM(advance),LABEL("верх"),NUM(38),LABEL("размер"),NUM(30),
                   LABEL("низЦели"),NUM(5),LABEL("нижнийПредел"),NUM(1)};
    return cursor_shape(caret_main(cursor_input(shape,5)),r,origin,mask,pitch,width,height);
}
#undef NUM
#undef LABEL
