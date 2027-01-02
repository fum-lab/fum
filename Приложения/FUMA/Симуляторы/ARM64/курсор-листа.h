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

static Value sheet_marks(unsigned count,unsigned index,unsigned editing,Value operation) {
    Value fields[]={LABEL("графем"),NUM(count),LABEL("начало"),NUM(index),LABEL("конец"),NUM(index),
                    LABEL("режим"),editing?LABEL("правка"):LABEL("наведение"),LABEL("операция"),operation};
    return marks_main(cursor_input(fields,5));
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
        r->editing=0;
    }
    unsigned index=r->point-1;
    Value marks=sheet_marks(r->total,index,r->editing,(Value){0,0,NIL});
    Value at=path(marks,LABEL("вставка"),0), cut=path(marks,LABEL("удалить"),0);
    if (failed || at.kind!=INT || at.data<r->first || at.data>r->first+r->length) return 0;
    unsigned local=at.data-r->first;
    int origin=r->origin+r->direction*(int)r->positions[local];
    unsigned advance=local<r->length ? r->positions[local+1]-r->positions[local] : 0;
    if (cut.kind==ARRAY && cut.count==2) {
        int previous=cells[cut.data].data+1==at.data;
        int top=previous?r->previousY:r->top;
        int left=previous?r->previousX:origin;
        int direction=previous?r->previousDirection:r->direction;
        unsigned span=previous?r->previousWidth:advance;
        for (int y=top+6;y<top+36;y++) for (unsigned k=0;k<span;k++) {
            int x=left+direction*(int)k-(direction<0);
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
// Состояние аккорда живёт до отпускания клавиш, без ссылок в арену графа.
static int sheet_route(SheetView *v,unsigned event,unsigned cp,unsigned *replacement) {
    unsigned hid=event&255, flags=(event>>8)&15;
    int typed=!(event&4096) && !(flags&10) && cp>=32 && hid!=255;
    Value nil={0,0,NIL};
    Value state[]={LABEL("основа"),v->baseHID?NUM(v->baseHID):nil,
                   LABEL("преобразование"),(Value){v->transforming,0,BOOL}};
    Value key[]={LABEL("клавиша"),NUM(hid),LABEL("фаза"),!hid?LABEL("потеря-фокуса"):
                 (event&4096)?LABEL("вверх"):LABEL("вниз"),LABEL("модификаторы"),NUM(flags)};
    Value input[]={LABEL("событие"),cursor_input(key,3),LABEL("состояние"),cursor_input(state,2),
                   LABEL("введённая-основа"),typed?NUM(hid):nil,
                   LABEL("последнее-направление"),v->lastDirection[0]?text(v->lastDirection,3):nil};
    Value result=route_main(cursor_input(input,4)), next=path(result,LABEL("состояние"),0);
    Value base=path(next,LABEL("основа"),0), active=path(next,LABEL("преобразование"),0);
    Value route=path(result,LABEL("маршрут"),0), direction=path(result,LABEL("направление"),0);
    if (failed || active.kind!=BOOL || route.kind!=TEXT) return -1;
    v->baseHID=base.kind==INT?base.data:0;
    v->transforming=active.data;
    if (!v->baseHID) v->baseScalar=v->lastDirection[0]=0;
    else if (typed && v->baseHID==hid) { v->baseScalar=cp; v->lastDirection[0]=0; }
    if (!same_text(route,LABEL("Keyboard"))) return 0;
    if (direction.kind!=TEXT || !v->baseScalar) return 1;
    if (same_text(direction,LABEL("повтор"))) {
        *replacement=v->lastScalar;
        return *replacement?2:1;
    }
    if (direction.count!=3) return -1;
    Value held=path(sheet_components(),decimal_text(NUM(v->baseScalar)),1);
    if (held.kind!=ARRAY) return 1;
    Value args[]={LABEL("основа"),reserve(ARRAY,0),LABEL("удерживается"),held,
                  LABEL("направление"),direction,LABEL("знаки"),sheet_signs(),
                  LABEL("опция"),path(sheet_option(),decimal_text(NUM(v->baseHID)),1)};
    Value sign=path(compose_main(cursor_input(args,5)),LABEL("знак"),0);
    if (failed) return -1;
    if (sign.kind!=TEXT || !sign.count || sign.count>4) return 1;
    const unsigned char *bytes=(const unsigned char *)(intptr_t)sign.data;
    if (ldml_grapheme_width(bytes,sign.count)!=sign.count) return 1;
    uint32_t offset=0,points[64],count;
    if (decode_editor_block(bytes,sign.count,&offset,points,&count) || count!=1) return 1;
    *replacement=points[0];
    v->lastScalar=*replacement;
    for (unsigned j=0;j<3;j++) v->lastDirection[j]=((const unsigned char *)(intptr_t)direction.data)[j];
    return 3;
}

// Результат поиска принадлежит листу. Ссылки на ячейки графа живут один вызов.
static int sheet_leap(SheetView *view,unsigned page,Value memory,Value command,unsigned event) {
    SheetSearch *s=&view->search;
    Value nil={0,0,NIL};
    Value fields[]={LABEL("направление"),NUM(s->direction),LABEL("начало"),NUM(s->origin),
                    LABEL("конец"),NUM(s->origin),LABEL("шаблон"),text(s->pattern,s->length),
                    LABEL("совпадение"),s->match?NUM(s->match-1):nil};
    Value search=s->direction?cursor_input(fields,5):nil;
    unsigned hid=event&255;
    Value key[]={LABEL("номер"),NUM(1),LABEL("клавиша"),NUM(hid),LABEL("модификаторы"),NUM((event>>8)&15),
                 LABEL("фаза"),!hid?LABEL("потеря-фокуса"):(event&4096)?LABEL("вверх"):LABEL("вниз")};
    Value args[]={LABEL("событие"),cursor_input(key,4),LABEL("команды"),sheet_commands(),LABEL("поиск"),search};
    Value op=path(key_main(cursor_input(args,3)),LABEL("команда"),0);
    if (failed) return -1;
    if (op.kind==NIL && (!s->direction || (event&4096))) return s->direction!=0;
    Value input[]={LABEL("память"),memory,LABEL("назначение"),command,LABEL("команда"),op,LABEL("поиск"),search};
    Value result=leap_main(cursor_input(input,4));
    Value after=path(result,LABEL("поиск"),0);
    Value mark=path(path(result,LABEL("назначение"),0),LABEL("действие"),0);
    if (failed) return -1;
    if (after.kind==OBJECT) {
        Value pattern=path(after,LABEL("шаблон"),0), match=path(after,LABEL("совпадение"),0);
        Value origin=path(after,LABEL("начало"),0), direction=path(after,LABEL("направление"),0);
        if (failed || pattern.kind!=TEXT || origin.kind!=INT || direction.kind!=INT) return -1;
        if (pattern.count>sizeof s->pattern) return 1;
        s->direction=direction.data;
        s->origin=origin.data;
        s->match=match.kind==INT?match.data+1:0;
        s->length=pattern.count;
        for (unsigned j=0;j<s->length;j++) s->pattern[j]=((const unsigned char *)(intptr_t)pattern.data)[j];
    } else s->direction=0;
    if (mark.kind==OBJECT) {
        Value start=path(mark,LABEL("начало"),1);
        if (start.kind==INT) {
            view->point[page]=start.data+1;
            view->text[page].editing=0;
        }
    }
    return failed?-1:1;
}

static Value sheet_typing_counts(const SheetView *view,unsigned page) {
    Value a=reserve(ARRAY,6);
    if (!failed) for (unsigned i=0;i<6;i++) cells[a.data+i]=NUM(view->typingCounts[page][i]);
    return a;
}

// Привязка только для подтверждённой правки открытого листа.
static Value sheet_sample(const SheetView *view,unsigned position,unsigned field) {
    if (!view->typingSample) return LABEL("");
    Value input=reserve(ARRAY,2);
    if (failed) return LABEL("");
    cells[input.data]=text(view->typingSample,view->typingLength);
    cells[input.data+1]=NUM(position);
    Value pair=typing_sample_main(input);
    if (failed || pair.kind!=ARRAY || pair.count!=2 || cells[pair.data+field].kind!=TEXT)
        return LABEL("");
    return cells[pair.data+field];
}

static void sheet_typing_event(SheetView *view,unsigned page,unsigned position,const unsigned char *bytes,unsigned n,
                               unsigned count,unsigned cutStart,int replace) {
    cursor=failed=0;
    uint64_t now=view->typingClock();
    if (view->typingTimes) {
        uint64_t *times=view->typingTimes[page];
        unsigned capacity=sizeof view->typingTimes[page]/sizeof *times;
        if (count>capacity) return;
        Value before=reserve(ARRAY,count), edit=reserve(ARRAY,6);
        if (failed) return;
        for (unsigned j=0;j<count;j++) cells[before.data+j]=NUM(times[j]);
        Value fields[]={before,NUM(position),NUM(cutStart),text(bytes,n),{replace,0,BOOL},NUM(now)};
        for (unsigned j=0;j<6;j++) cells[edit.data+j]=fields[j];
        Value after=typing_times_main(edit);
        if (failed || after.kind!=ARRAY || after.count>capacity) return;
        for (unsigned j=0;j<after.count;j++)
            if (cells[after.data+j].kind!=INT || cells[after.data+j].data<0) return;
        for (unsigned j=0;j<after.count;j++) times[j]=cells[after.data+j].data;
        cursor=failed=0;
    }
    Value target=sheet_sample(view,position,0);
    Value state=sheet_typing_counts(view,page), input=reserve(ARRAY,8);
    if (failed) return;
    uint64_t last=view->typingLast[page], dt=last && now>=last ? now-last : 0;
    Value args[]={state,n?LABEL("ввод"):LABEL("удаление"),text(bytes,n),target,
                  {target.count!=0,0,BOOL},{0,0,BOOL},{0,0,BOOL},NUM(dt)};
    for (unsigned i=0;i<8;i++) cells[input.data+i]=args[i];
    Value next=typing_step_main(input);
    if (failed || next.kind!=ARRAY || next.count!=6) return;
    for (unsigned i=0;i<6;i++)
        if (cells[next.data+i].kind!=INT || cells[next.data+i].data<0) return;
    for (unsigned i=0;i<6;i++) view->typingCounts[page][i]=cells[next.data+i].data;
    if (n) view->typingLast[page]=now;
}

static int sheet_edit(SheetView *view,unsigned page,const unsigned char *data,unsigned length,
                      unsigned *changed) {
    unsigned event=view->key, hid=event&255, cp=view->scalar;
    view->key=view->scalar=0;
    cursor=failed=0;
    unsigned replacement=0;
    int route=sheet_route(view,event,cp,&replacement);
    if (route<0) return 0;
    if (route==1) return 1;
    int control=!hid || hid==227 || hid==231 || hid==41;
    if (!route && !control && ((event&4096) || (event&512) || ((event&2048) && !view->search.direction))) return 1;
    if (route>=2) { cp=replacement; hid=255; }
    unsigned char bytes[4];
    unsigned n=0;
    Value operation=LABEL("вставить");
    if (control) operation=LABEL("");
    else if (hid==42) operation=LABEL("удалить-назад");
    else if (hid==80) operation=LABEL("влево");
    else if (hid==79) operation=LABEL("вправо");
    else {
        if (hid==40 || hid==88) cp=10;
        if ((cp>=32 && cp<=126) || cp==10) bytes[n++]=cp;
        else if ((cp>=0x410 && cp<=0x44f) || cp==0x401 || cp==0x451 || sheet_symbol(cp)>=0) {
            if (cp>=2048) {
                if (cp>=65536) {
                    bytes[n++]=0xf0|(cp>>18);
                    bytes[n++]=0x80|((cp>>12)&63);
                } else bytes[n++]=0xe0|(cp>>12);
                bytes[n++]=0x80|((cp>>6)&63);
            } else bytes[n++]=0xc0|(cp>>6);
            bytes[n++]=0x80|(cp&63);
        } else { view->baseHID=view->baseScalar=0; return 1; }
    }
    cursor=failed=0;
    unsigned i=view->point[page] ? view->point[page]-1 : 0;
    SheetText *out=&view->text[page];
    Value memory[]={LABEL("номер"),NUM(0),LABEL("текст"),text(data,length),
                    LABEL("начало"),NUM(route==3 && i ? i-1 : i),LABEL("конец"),NUM(i),
                    LABEL("режимКурсора"),out->editing?LABEL("правка"):LABEL("наведение")};
    Value action[]={LABEL("операция"),operation,LABEL("текст"),text(bytes,n),
                    LABEL("заменитьВыделение"),(Value){1,0,BOOL}};
    Value command[]={LABEL("номер"),NUM(1),LABEL("действие"),cursor_input(action,route==3?3:n?2:1)};
    Value input[]={LABEL("память"),cursor_input(memory,5),LABEL("назначение"),cursor_input(command,2)};
    if (control || view->search.direction)
        return sheet_leap(view,page,input[1],input[3],event)>=0;
    Value count=ldml_grapheme_count(text(data,length));
    if (failed || count.kind!=INT) return 0;
    Value marks=sheet_marks(count.data,i,out->editing,operation);
    Value mode=path(marks,LABEL("следующийРежим"),0);
    if (failed || mode.kind!=TEXT) return 0;
    if (hid==42) {
        Value deletion[]={LABEL("операция"),operation,LABEL("цельУдаления"),path(marks,LABEL("удалить"),0)};
        command[3]=cursor_input(deletion,2);
        input[3]=cursor_input(command,2);
    }
    Value result=edit_main(cursor_input(input,2));
    Value after=path(result,LABEL("память"),0);
    Value content=path(after,LABEL("текст"),0), pos=path(after,LABEL("начало"),0);
    if (failed || content.kind!=TEXT || pos.kind!=INT || pos.data<0 || pos.data>content.count) return 0;
    if (content.count>sizeof out->bytes) { view->baseHID=view->baseScalar=0; return 1; }
    out->editing=same_text(mode,LABEL("правка"));
    // data может указывать в out->bytes. Сравниваем до записи каждого байта.
    *changed=length!=content.count;
    for (unsigned j=0;j<content.count;j++) {
        unsigned char byte=((const unsigned char *)(intptr_t)content.data)[j];
        if (!*changed && data[j]!=byte) *changed=1;
        out->bytes[j]=byte;
    }
    out->length=content.count;
    out->edited=1;
    view->point[page]=pos.data+1;
    if (*changed && view->typingClock && (n || hid==42)) {
        Value cut=path(marks,LABEL("удалить"),0);
        unsigned cutStart=cut.kind==ARRAY && cut.count==2 ? cells[cut.data].data : pos.data;
        sheet_typing_event(view,page,i,bytes,n,count.data,cutStart,route==3);
    }
    return 1;
}
#undef NUM
#undef LABEL
