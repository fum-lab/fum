static void check_start_view(SheetView *view) {
    volatile unsigned char *p=(volatile unsigned char *)view;
    for (unsigned i=0;i<sizeof *view;i++) p[i]=0;
    view->gesture=fum_sheet_start(0,3);
}
// Границы краски внутри клавиши на чёрной подложке.
static int check_caption(unsigned char *frame,unsigned pitch,unsigned channels,
                         unsigned x,unsigned y,unsigned w,unsigned h,unsigned limit) {
    unsigned first=w,last=0;
    for (unsigned j=2;j<h-2;j++) for (unsigned i=2;i<w-2;i++) {
        if (frame[((y+j)*pitch+x+i)*channels]>=180) continue;
        if (i<first) first=i;
        if (i>last) last=i;
    }
    return first>=last || last-first>limit || first+last+4<w || first+last>w+2;
}
// Зеркальные знаки должны сохранять сопоставимую площадь штрихов при уменьшении.
static int check_small_arrows(void) {
    unsigned char frame[24*13*3];
    for (unsigned h=4;h<=13;h++) {
        unsigned ink[2]={0,0};
        for (unsigned side=0;side<2;side++) {
            SheetCaption box={0,0,24,h,1,1,{side?'>':'<'}};
            for (unsigned i=0;i<sizeof frame;i++) frame[i]=255;
            if (!sheet_caption(&box,frame,24,3)) return 1;
            for (unsigned i=0;i<24*h;i++) ink[side]+=255-frame[3*i];
        }
        if (!ink[0] || 4*ink[0]<3*ink[1] || 4*ink[1]<3*ink[0]) return 1;
    }
    return 0;
}
static int check_keyboard(void) {
    if (check_small_arrows()) return 1;
    static unsigned char frame[400*801*4];
    static const unsigned char black[3]={0,0,0};
    // Семь столбцов, точка отсчёта (61,726). Старший бит строки — левый.
    const unsigned char dark[]={0x0c,0x3f,0x01,0x03,0x31,0x61,0x61,0x3f};
    const unsigned char light[]={0x61,0x00,0x7e,0x78,0x00,0x1e,0x1c,0x00};
    SheetView v;
    check_start_view(&v);
    for (unsigned channels=3;channels<=4;channels++) {
        if (!compose_sheet(&v,400,801,black,1,1,frame,channels)) return 1;
        if (check_caption(frame,400,channels,7,742,58,25,42) ||
            check_caption(frame,400,channels,334,742,59,25,42)) return 1;
        for (unsigned y=0;y<8;y++) {
            unsigned row=(726+y)*400;
            for (unsigned c=0;c<3;c++) {
                if (frame[(row+71)*channels+c]<190 || frame[(row+78)*channels+c]) return 1;
                for (unsigned x=0;x<7;x++) {
                    unsigned pixel=frame[(row+61+x)*channels+c],bit=64u>>x;
                    if (((dark[y]&bit) && pixel>100) || ((light[y]&bit) && pixel<145)) return 1;
                }
            }
        }
    }
    static unsigned char wide[864*320*3];
    for (unsigned i=0;i<sizeof wide;i++) wide[i]=0;
    if (!sheet_keyboard(&v,(WindowAreas){0,0,0,0,864,320},wide,864,3)) return 1;
    return check_caption(wide,864,3,7,229,130,40,44) ||
           check_caption(wide,864,3,726,229,131,40,44) ||
           check_caption(wide,864,3,770,102,87,40,32);
}
static int check_pointer(void) {
    // Проверяем все дополнительные маски, в том числе номера 255 и выше.
    if (sheet_glyph_count!=191+FUM_SHEET_SYMBOLS) return 1;
    for (unsigned i=191;i<sheet_glyph_count;i++) {
        unsigned ink=0;
        for (unsigned j=0;j<1600;j++) ink+=metrics_atlas[i*1600+j];
        if (!ink || !widths[i] || sheet_symbol(sheet_symbols[i-191])!=(int)i) return 1;
    }
    static unsigned char buf[400*400];
    unsigned rect[4];
    SheetView v;
    check_start_view(&v);
    // «Вода…» и «мной.». После сгиба пятая строка читается справа налево.
    const unsigned samples[][3]={{20,20,1},{353,180,89},{20,60,22},{20,20,1}};
    for (unsigned i=0;i<sizeof samples/sizeof samples[0];i++) {
        unsigned x=samples[i][0],y=samples[i][1];
        if (!sheet_tap(&v,32768+x,32768+y) ||
            !sheet_text(&v,buf,400,801,rect) || v.point[0]!=samples[i][2] || v.tap) return 1;
        unsigned gray=0;
        for (unsigned k=0;k<12;k++) gray+=buf[y*400+(i==1?356-k:16+k)]==85;
        if (!gray ||
            !sheet_text(&v,buf,400,801,rect) || v.point[0]!=samples[i][2]) return 1;
    }
    const unsigned events[][3]={{4,97,2},{4096+4,97,2},{2048+4,97,2},{42,0,1}};
    for (unsigned i=0;i<4;i++) {
        v.key=events[i][0]; v.scalar=events[i][1];
        if (!sheet_text(&v,buf,400,801,rect) || v.point[0]!=events[i][2] || v.key ||
            v.text[0].length!=sizeof page0+(i<3)) return 1;
    }
    for (unsigned i=0;i<sizeof page0;i++) if (v.text[0].bytes[i]!=page0[i]) return 1;
    // a, правый Command, E (↑), I (повтор ↑), потеря фокуса, Command перед E.
    const unsigned chord[][4]={{4,'a',2,'a'},{2048+231,0,2,'a'},{2048+8,'e',2,'A'},
                               {2048+12,'i',3,'A'},{4096,0,3,'A'},{2048+227,0,3,'A'},{2048+8,'e',3,'A'}};
    for (unsigned i=0;i<sizeof chord/sizeof chord[0];i++) {
        v.key=chord[i][0]; v.scalar=chord[i][1];
        if (!sheet_text(&v,buf,400,801,rect) || v.point[0]!=chord[i][2] ||
            v.text[0].length!=sizeof page0+chord[i][2]-1 ||
            v.text[0].bytes[0]!=chord[i][3] || (i>=3 && v.text[0].bytes[1]!='A') ||
            (i>=4 && (v.baseHID || v.transforming))) return 1;
    }
    check_start_view(&v);
    // Удерживаем A, выбираем нижний вариант через C, повторяем запятой.
    const unsigned down[][2]={{4,'a'},{2048+227,0},{2048+6,'c'},{2048+54,','}};
    for (unsigned i=0;i<4;i++) {
        v.key=down[i][0]; v.scalar=down[i][1];
        if (!sheet_text(&v,buf,400,801,rect) || v.point[0]!=2+(i==3) ||
            v.text[0].bytes[0]!=(i<2?'a':'@') || (i==3 && v.text[0].bytes[1]!='@')) return 1;
    }
    check_start_view(&v);
    // Надстрочная и подстрочная n, четырёхбайтовая q и обе позиции цифры 2.
    const unsigned indices[][4]={{17,'n',18,0x207f},{17,'n',55,0x2099},{20,'q',21,0x107a5},
                                 {31,'2',21,0xb2},{31,'2',25,0x2082}};
    const int invalidScalars[]={-1,0xd800,0xdfff,0x110000};
    for (unsigned i=0;i<4;i++) {
        check_start_view(&v);
        v.scalar='a';
        if (!sheet_key_packet(&v,35000+4096+255,invalidScalars[i]) || v.key!=4096+255 || v.scalar) return 1;
    }
    for (unsigned j=0;j<5;j++) {
        check_start_view(&v);
        if (!sheet_key_packet(&v,35000+255,indices[j][3])) return 1;
        if (v.key!=255 || v.scalar!=indices[j][3] || !sheet_text(&v,buf,400,801,rect)) return 1;
        uint32_t directPos=0,directPoints[64],directCount;
        if (v.point[0]!=2 || decode_editor_block(v.text[0].bytes,v.text[0].length,&directPos,directPoints,&directCount) ||
            directCount<2 || directPoints[0]!=indices[j][3]) return 1;
        check_start_view(&v);
        const unsigned keys[]={indices[j][0],2048+227,2048+indices[j][2],4096,42};
        for (unsigned i=0;i<5;i++) {
            v.key=keys[i]; v.scalar=i==0?indices[j][1]:0;
            if (!sheet_text(&v,buf,400,801,rect)) return 1;
            if (i==2) {
                uint32_t pos=0,points[64],count;
                if (v.point[0]!=2 || decode_editor_block(v.text[0].bytes,v.text[0].length,&pos,points,&count) ||
                    count<2 || points[0]!=indices[j][3] || points[1]!=0x412) return 1;
                if (j<2) {
                    unsigned top=0,bottom=0;
                    for (unsigned y=0;y<40;y++) for (unsigned x=16;x<25;x++)
                        if (buf[y*400+x]>120) { if (y<20) top++; else bottom++; }
                    if (j==0 ? top<10 || bottom : bottom<10 || top) return 1;
                }
            }
        }
        if (v.point[0]!=1 || v.text[0].length!=sizeof page0) return 1;
    }
    // Умножение, деление и минус занимают одну графему при разной длине UTF-8.
    const unsigned bases[]={11,28,19};
    const unsigned char expected[][3]={{0xc3,0x97},{0xc3,0xb7},{0xe2,0x88,0x92}};
    for (unsigned j=0;j<3;j++) {
        check_start_view(&v);
        unsigned n=j==2?3:2;
        const unsigned keys[]={bases[j],2048+227,2048+54,4096,42};
        for (unsigned i=0;i<5;i++) {
            v.key=keys[i]; v.scalar=i==0?'a'+bases[j]-4:0;
            if (!sheet_text(&v,buf,400,801,rect)) return 1;
            if (i==2) {
                if (v.point[0]!=2 || v.text[0].length!=sizeof page0+n) return 1;
                for (unsigned k=0;k<n;k++) if (v.text[0].bytes[k]!=expected[j][k]) return 1;
                // Центр, диагональ, перекладина, верхняя и нижняя точки.
                if (buf[18*400+26]<120 || (buf[13*400+22]>100)!=(j==0) ||
                    (buf[18*400+21]>100)!=(j!=0) || (buf[11*400+26]>100)!=(j==1) ||
                    (buf[24*400+26]>100)!=(j==1)) return 1;
            }
        }
        if (v.point[0]!=1 || v.text[0].length!=sizeof page0) return 1;
        for (unsigned k=0;k<sizeof page0;k++) if (v.text[0].bytes[k]!=page0[k]) return 1;
    }
    check_start_view(&v);
    // Вода качнула облака. Уточнение, удаление, отмена, фиксация и поиск назад.
    const unsigned leap[][3]={{2048+231,0,1},{2048+255,0x43e,2},{2048+255,0x431,14},
                              {2048+42,0,2},{2048+41,0,1},{4096+231,0,1},
                              {2048+231,0,1},{2048+255,0x43e,2},{2048+255,0x431,14},
                              {4096+231,0,14},{2048+227,0,14},{2048+255,0x43e,2},
                              {4096,0,14}};
    for (unsigned i=0;i<sizeof leap/sizeof leap[0];i++) {
        v.key=leap[i][0]; v.scalar=leap[i][1];
        if (!sheet_text(&v,buf,400,801,rect) || v.point[0]!=leap[i][2] || v.text[0].edited) return 1;
    }
    if (v.search.direction) return 1;
    if (check_keyboard()) return 1;
    // В поле 48 пикселей помещаются три a. Четвёртая открывает обратную строку.
    check_start_view(&v);
    v.text[0].edited=1; v.text[0].length=3;
    for (unsigned j=0;j<3;j++) v.text[0].bytes[j]='a';
    v.point[0]=3; v.key=4; v.scalar='a';
    if (!sheet_text(&v,buf,80,400,rect) || v.point[0]!=4) return 1;
    unsigned wrapped=0;
    for (unsigned y=6;y<36;y++) for (unsigned x=46;x<61;x++) wrapped+=buf[y*80+x]==85;
    if (wrapped<40) return 1;
    // Указание на первую букву прямой и обратной строки. Метка остаётся
    // на введённом знаке в обеих фазах, удаление восстанавливает все байты.
    for (unsigned reverse=0;reverse<2;reverse++) {
        check_start_view(&v);
        if (!sheet_tap(&v,32768+samples[reverse][0],32768+samples[reverse][1]) ||
            !sheet_text(&v,buf,400,801,rect)) return 1;
        if (!sheet_tap(&v,32768+78,32768+728) || !sheet_text(&v,buf,400,801,rect) ||
            v.point[0]!=samples[reverse][2] || v.text[0].edited || v.tap) return 1;
        if (!sheet_tap(&v,32768+66,32768+728)) return 1;
        for (unsigned phase=0;phase<2;phase++) {
            v.hideCaret=phase;
            if (!sheet_text(&v,buf,400,801,rect) || v.point[0]!=samples[reverse][2]+1) return 1;
            if (v.baseHID || v.text[0].length!=sizeof page0+1 ||
                v.text[0].bytes[reverse?sizeof page0-sizeof("мной.")+1:0]!='a') return 1;
            unsigned gray=0;
            for (unsigned y=6;y<36;y++) for (unsigned k=0;k<10;k++)
                gray+=buf[(160*reverse+y)*400+(reverse?356-k:16+k)]==85;
            if (gray<40) return 1;
        }
        if (!sheet_tap(&v,32768+374,32768+675) || !sheet_text(&v,buf,400,801,rect) ||
            v.text[0].length!=sizeof page0 || v.point[0]!=samples[reverse][2]) return 1;
        for (unsigned i=0;i<sizeof page0;i++) if (v.text[0].bytes[i]!=page0[i]) return 1;
    }
    return 0;
}

static int check_window(unsigned w, unsigned h, unsigned tw, unsigned th) {
    static unsigned char buf[802*570];
    unsigned pitch = w+1;
    for (unsigned i=0;i<pitch*h;++i) buf[i]=0xa5;
    WindowAreas areas;
    if (!window_text(page0,sizeof page0,0,buf,pitch,sizeof buf,w,h,&areas)) return 1;
    unsigned ink=0;
    for (unsigned y=0;y<h;++y)
        for (unsigned x=0;x<pitch;++x) {
            unsigned pixel=buf[y*pitch+x];
            if (x<tw && y<th) ink+=pixel;
            else if (pixel!=0xa5) return 1;
        }
    return !ink || areas.tw!=tw || areas.th!=th;
}

// Восемь переносов ставят курсор на девятую строку. Сверяем обе фазы
// по пикселям, без чтения служебного признака видимости каретки.
static int check_resize_cursor(void) {
    static unsigned char on[400*400],off[400*400];
    SheetView v;
    unsigned rect[4];
    check_start_view(&v);
    for (unsigned i=0;i<8;i++) {
        v.key=40;
        if (!sheet_text(&v,on,400,801,rect)) return 1;
    }
    if (v.point[0]!=9 || v.scroll[0] || rect[1]!=400) return 1;
    unsigned count=0;
    for (unsigned step=0;step<2;step++) {
        unsigned height=step?481:801,top=step?200:320;
        v.hideCaret=0;
        if (!sheet_text(&v,on,400,height,rect) || v.scroll[0]!=320-top) return 1;
        v.hideCaret=1;
        if (!sheet_text(&v,off,400,height,rect) || v.point[0]!=9) return 1;
        unsigned ink=0;
        for (unsigned i=0;i<400*rect[1];i++) if (on[i]!=off[i]) {
            if (i/400<top || i/400>=top+40) return 1;
            ink++;
        }
        if (!ink || (step && ink!=count)) return 1;
        count=ink;
    }
    v.hideCaret=0;
    v.gesture.values[2]=2;
    v.dy=160;
    if (!sheet_text(&v,on,400,481,rect) || v.scroll[0]) return 1;
    if (!sheet_text(&v,on,400,521,rect) || v.scroll[0]) return 1;
    v.key=4;
    v.scalar='a';
    return !sheet_text(&v,on,400,521,rect) || v.scroll[0]!=100 ||
           v.point[0]!=10 || v.text[0].bytes[8]!='a';
}
static int check_spaces(unsigned char *on, unsigned char *off) {
    SheetView v;
    unsigned rect[4];
    check_start_view(&v);
    v.text[0].edited=1;
    v.text[0].length=0;
    // Проверяем каретку и метку по обе стороны двух сгибов.
    for (unsigned i=1;i<=38;i++) {
        v.hideCaret=0; v.key=44; v.scalar=32;
        if (!sheet_text(&v,on,160,241,rect) || v.point[0]!=i+1 || v.text[0].length!=i) return 1;
        v.hideCaret=1;
        if (!sheet_text(&v,off,160,241,rect)) return 1;
        unsigned ink=0,gray=0;
        for (unsigned k=0;k<160*rect[1];k++) {
            ink+=on[k]!=off[k];
            gray+=off[k]==85;
        }
        if (!ink || !gray) return 1;
    }
    return 0;
}
static int check_scroll(void) {
    if (check_resize_cursor()) return 1;
    static unsigned char first[160*241], next[160*241];
    if (check_spaces(first,next)) return 1;
    unsigned rect[4];
    SheetView view;
    check_start_view(&view);
    if (!sheet_text(&view,first,160,241,rect) || rect[1]!=120) return 1;
    if (sheet_event(&view,0,35081,0)!=0 || !sheet_text(&view,next,160,241,rect) || view.scroll[0]!=60 ||
        sheet_event(&view,0,35081+4096,0)!=0 || !sheet_text(&view,next,160,241,rect) || view.scroll[0]!=60 ||
        sheet_event(&view,0,35082,0)!=0 || !sheet_text(&view,next,160,241,rect) || view.scroll[0]) return 1;
    view.gesture.values[2]=2;
    view.dy=-17;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=17 || view.dy) return 1;
    unsigned changed=0;
    for (unsigned i=0;i<160*(120-17);i++) {
        if (first[i+160*17]!=next[i]) return 1;
        changed|=first[i]!=next[i];
    }
    if (!changed || !sheet_text(&view,next,160,241,rect) || view.scroll[0]!=17) return 1;
    view.dy=-60000;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]<=17) return 1;
    unsigned bottom=view.scroll[0], ink=0;
    for (unsigned i=160*80;i<160*120;i++) ink|=next[i];
    if (!ink) return 1;
    view.dy=-40;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=bottom) return 1;
    view.dy=60000;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]) return 1;
    view.dy=-60000;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=bottom) return 1;
    // Мигание и отпускание не возвращают страницу к месту ввода.
    view.hideCaret=1;
    view.key=4096+4;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=bottom) return 1;
    view.hideCaret=0;
    // Удаление в режиме наведения сохраняет номер позиции.
    SheetView cut;
    check_start_view(&cut);
    cut.scroll[0]=bottom;
    cut.key=42;
    if (!sheet_text(&cut,next,160,241,rect) || cut.point[0]!=1 ||
        cut.text[0].length!=sizeof page0-2 || cut.scroll[0]) return 1;
    view.key=4; view.scalar='a';
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0] || view.point[0]!=2) return 1;
    // Аккорд меняет регистр без изменения длины и номера позиции.
    view.scroll[0]=40;
    view.key=2048+227;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=40) return 1;
    view.key=2048+8;
    if (!sheet_text(&view,next,160,241,rect) || view.point[0]!=2 ||
        view.text[0].bytes[0]!='A' || view.scroll[0]) return 1;
    // Четвёртая строка выходит за три видимые строки на 40 пикселей.
    check_start_view(&view);
    view.text[0].edited=1;
    view.text[0].length=5;
    for (unsigned i=0;i<5;i++) view.text[0].bytes[i]=i%2?10:'a';
    view.point[0]=6;
    view.key=40;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=40 || view.point[0]!=7) return 1;
    view.key=80;
    if (!sheet_text(&view,next,160,241,rect) || view.scroll[0]!=40) return 1;
    view.gesture.values[2]=2;
    view.dy=60000;
    return !sheet_text(&view,next,160,241,rect) || view.scroll[0]!=0;
}
