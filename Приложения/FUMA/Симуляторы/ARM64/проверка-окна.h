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

static int check_scroll(void) {
    static unsigned char first[160*241], next[160*241];
    unsigned rect[4];
    SheetView view={.gesture=fum_sheet_start(0,3)};
    if (!sheet_text(&view,first,160,241,rect) || rect[1]!=120) return 1;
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
    return !sheet_text(&view,next,160,241,rect) || view.scroll[0]!=0;
}
