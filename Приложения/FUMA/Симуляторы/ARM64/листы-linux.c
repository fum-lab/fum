// Ввод — ширина, высота, dx, dy. С --phases за ними следует фаза события.
#include <stdint.h>
#include <stdio.h>
#include <unistd.h>
#include <termios.h>
extern int fuma_check_graph(void);
extern int check_drag(void);
#include <string.h>
#include "снимок-положения.h"
#include "движение-листа.h"
static unsigned char rgb[2048*2048][3], frame[2048*2048*3];
static int draw_page(SheetView *view,unsigned w,unsigned h,unsigned char *dst) {
    unsigned page=view->gesture.values[0];
    unsigned sw, sh;
    char path[]="/0.ppm";
    path[1]+=(char)page;
    FILE *f=fopen(path,"rb");
    if (!f || fscanf(f,"P6 %u %u 255",&sw,&sh)!=2 || fgetc(f)!='\n' ||
        !sw || !sh || sw>2048 || sh>2048 || fread(rgb,3,sw*sh,f)!=sw*sh ||
        fgetc(f)!=EOF || fclose(f)) return 0;
    return compose_sheet(view,w,h,&rgb[0][0],sw,sh,dst,3);
}
int main(int argc, char **argv) {
    int phases=0;
    const char *save=NULL,*restore=NULL;
    for (int i=1;i<argc;i++) {
        if (!strcmp(argv[i],"--phases") && !phases) phases=1;
        else if (!strcmp(argv[i],"--save") && !save && i+1<argc) save=argv[++i];
        else if (!strcmp(argv[i],"--restore") && !restore && i+1<argc) restore=argv[++i];
        else return 1;
    }
    if (getpid()<=1 || fuma_check_graph() || check_drag()) return 1;
    int live = isatty(STDIN_FILENO);
    if (live) {
        struct termios mode;
        if (tcgetattr(STDIN_FILENO, &mode)) return 1;
        cfmakeraw(&mode);
        if (tcsetattr(STDIN_FILENO, TCSANOW, &mode)) return 1;
        if (puts("FUMA:RGB01") == EOF || fflush(stdout)) return 1;
    }
    SheetView view={.gesture=fum_sheet_start(0,3)};
    unsigned char raw[VIEW_BYTES];
    if (restore) {
        FILE *f=fopen(restore,"rb");
        if (!f) return 1;
        int ok=fread(raw,1,sizeof raw,f)==sizeof raw && fgetc(f)==EOF && !ferror(f);
        if (fclose(f) || !ok || !view_decode(&view,raw)) return 1;
    }
    unsigned w,h;
    int dx,dy,n,phase=0;
    while ((n=scanf("%u%u%d%d",&w,&h,&dx,&dy))==4) {
        if (live && !w && !h && !dx && !dy) return 0;
        if (dx==SHEET_RELEASE) {
            int tail[4];
            if (scanf("%d%d%d%d",tail,tail+1,tail+2,tail+3)!=4 ||
                !sheet_release(w,h,&dx,&dy,tail)) return 1;
        }
        char kind='P';
        if (phases && scanf("%d",&phase)!=1) return 1;
        if (phases) {
            if (sheet_event(&view,phase,dx,dy)<0 || !draw_page(&view,w,h,frame)) return 1;
        } else if (live) {
            w=sheet_packet(&view,w,h,dx,dy,frame,draw_page,&kind);
            if (!w) return 1;
        } else if (!sheet_motion(&view,w,h,dx,dy,frame,draw_page)) return 1;
        printf("%c6\n%u %u\n255\n",kind,w,h);
        if (fwrite(frame,3,w*h,stdout)!=w*h) return 1;
        if (live && fflush(stdout)) return 1;
    }
    if (n!=EOF || ferror(stdin) || fflush(stdout)) return 1;
    if (save) {
        if (!view_encode(raw,&view)) return 1;
        FILE *f=fopen(save,"wbx");
        if (!f) return 1;
        int ok=fwrite(raw,1,sizeof raw,f)==sizeof raw;
        if (fclose(f) || !ok) return 1;
    }
    return 0;
}
