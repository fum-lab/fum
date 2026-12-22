// RGB для потока PPM и BGRX для VirtIO GPU. Размеры источника ограничены декодером.
int compose_sheet(unsigned page, unsigned w, unsigned h, const unsigned char *rgb,
                         unsigned sw, unsigned sh, unsigned char *dst, unsigned channels) {
    static unsigned char mask[2048*2048];
    unsigned area[4];
    if (!w || !h || w>2048 || h>2048 || !rgb || !dst || !sw || !sh || sw>480 || sh>480 ||
        (channels!=3 && channels!=4) || !sheet_text(page,mask,w,h,area)) return 0;
    unsigned x0=area[0], y0=area[1], cw=area[2], ch=area[3];
    if (!cw || !ch) return 0;
    unsigned wide=sw*ch>sh*cw;
    unsigned num=wide?sh:sw, den=wide?ch:cw;
    unsigned left=sw*den-cw*num, top=sh*den-ch*num;
    for (unsigned y=0;y<h;++y) {
        for (unsigned x=0;x<w;++x) {
            unsigned char *pixel=dst+(y*w+x)*channels;
            if (x>=x0 && y>=y0) {
                unsigned u=(left+(2*(x-x0)+1)*num)/(2*den);
                unsigned v=(top+(2*(y-y0)+1)*num)/(2*den);
                const unsigned char *src=rgb+3*(v*sw+u);
                pixel[0]=src[channels==4?2:0];
                pixel[1]=src[1];
                pixel[2]=src[channels==4?0:2];
            } else {
                pixel[0]=pixel[1]=pixel[2]=255-mask[y*w+x];
            }
            if (channels==4) pixel[3]=255;
        }
    }
    return 1;
}
