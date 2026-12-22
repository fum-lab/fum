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
