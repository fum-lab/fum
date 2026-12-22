// Ввод процесса — размеры окна и завершённый жест. Вывод — поток кадров PPM.
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>
extern int fuma_check_graph(void);
extern int check_drag(void);
extern int64_t fum_sheet_drag(int64_t, int64_t, int64_t, int64_t);
extern int compose_sheet(unsigned, unsigned, unsigned, const unsigned char *, unsigned, unsigned, unsigned char *, unsigned);
static unsigned char rgb[480*480][3], frame[2048*2048*3];
static int render(unsigned page, unsigned w, unsigned h) {
    unsigned sw, sh;
    char path[]="/0.ppm";
    path[1]+=(char)page;
    FILE *f=fopen(path,"rb");
    if (!f || fscanf(f,"P6 %u %u 255",&sw,&sh)!=2 || fgetc(f)!='\n' ||
        !sw || !sh || sw>480 || sh>480 || fread(rgb,3,sw*sh,f)!=sw*sh ||
        fgetc(f)!=EOF || fclose(f)) return 1;
    if (!compose_sheet(page,w,h,&rgb[0][0],sw,sh,frame,3)) return 1;
    printf("P6\n%u %u\n255\n",w,h);
    return fwrite(frame,3,w*h,stdout)!=w*h;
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
