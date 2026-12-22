// Ввод процесса — размеры окна и завершённый жест. Вывод — поток кадров PPM.
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>
extern int fuma_check_graph(void);
extern int check_drag(void);
extern int64_t fum_sheet_drag(int64_t, int64_t, int64_t, int64_t);
extern unsigned sheet_text(unsigned, unsigned char *, unsigned, unsigned, unsigned *);

static unsigned char mask[2048*2048], rgb[480*480][3], row[2048][3];
static int render(unsigned page, unsigned w, unsigned h) {
    unsigned area[4], sw, sh;
    if (!sheet_text(page,mask,w,h,area)) return 1;
    char path[]="/0.ppm";
    path[1]+=(char)page;
    FILE *f=fopen(path,"rb");
    if (!f || fscanf(f,"P6 %u %u 255",&sw,&sh)!=2 || fgetc(f)!='\n' ||
        !sw || !sh || sw>480 || sh>480 || fread(rgb,3,sw*sh,f)!=sw*sh ||
        fgetc(f)!=EOF || fclose(f)) return 1;
    unsigned x0=area[0], y0=area[1], cw=area[2], ch=area[3];
    if (!cw || !ch) return 1;
    // Центральная обрезка с равномерным масштабом по обеим осям.
    unsigned wide=sw*ch>sh*cw;
    unsigned num=wide?sh:sw, den=wide?ch:cw;
    unsigned left=sw*den-cw*num, top=sh*den-ch*num;
    printf("P6\n%u %u\n255\n",w,h);
    for (unsigned y=0;y<h;++y) {
        for (unsigned x=0;x<w;++x) {
            if (x>=x0 && y>=y0) {
                unsigned u=(left+(2*(x-x0)+1)*num)/(2*den);
                unsigned v=(top+(2*(y-y0)+1)*num)/(2*den);
                for (unsigned k=0;k<3;++k) row[x][k]=rgb[v*sw+u][k];
            } else {
                row[x][0]=row[x][1]=row[x][2]=255-mask[y*w+x];
            }
        }
        if (fwrite(row,3,w,stdout)!=w) return 1;
    }
    return 0;
}
int main(void) {
    if (getpid()<=1 || fuma_check_graph() || check_drag()) return 1;
    int64_t page=0;
    unsigned w,h;
    int dx,dy,n;
    while ((n=scanf("%u%u%d%d",&w,&h,&dx,&dy))==4) {
        page=fum_sheet_drag(page,3,dx,dy);
        if (page<0 || page>=3 || render((unsigned)page,w,h)) return 1;
    }
    return n!=EOF || ferror(stdin) || fflush(stdout);
}
