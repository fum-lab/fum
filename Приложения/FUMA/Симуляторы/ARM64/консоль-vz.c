#include <stdint.h>
// VirtIO Console. Каждый запрос занимает один дескриптор до ответа устройства.
// Вход — размеры окна и сдвиг, выход — целый кадр PPM от общего графа FUMA.
typedef struct {
    uint64_t address;
    uint32_t length;
    uint16_t flags, next;
} Descriptor;
typedef struct {
    Descriptor desc[4];
    volatile uint16_t flags, available, ring[4];
    volatile uint16_t usedFlags, used;
    volatile uint32_t entries[8];
    volatile uint16_t *notify;
} Queue;
static _Alignas(64) Queue queues[2];
#define REG(type, off) (*(volatile type *)(common+(off)))
static inline void fence(void) { __asm__ volatile("dsb sy" ::: "memory"); }
static void address(volatile unsigned char *common,unsigned offset,volatile void *p) {
    REG(uint32_t,offset)=(uintptr_t)p;
    REG(uint32_t,offset+4)=(uintptr_t)p>>32;
}
static int setup(volatile unsigned char *common, uintptr_t base, unsigned stride, unsigned length) {
    for(unsigned i=0;i<2;i++) {
        Queue *q=&queues[i];
        REG(uint16_t,22)=i;
        if(REG(uint16_t,24)<4) return 0;
        REG(uint16_t,24)=4;
        address(common,32,q->desc);
        address(common,40,&q->flags);
        address(common,48,&q->usedFlags);
        uint64_t off=(uint64_t)REG(uint16_t,30)*stride;
        if(off+2>length || (off&1)) return 0;
        q->notify=(volatile uint16_t *)(base+off);
        REG(uint16_t,28)=1;
        if(REG(uint16_t,28)!=1) return 0;
    }
    fence();
    REG(uint8_t,20)=15;
    fence();
    return REG(uint8_t,20)==15;
}
static int transfer(unsigned tx,void *buf,unsigned len) {
    Queue *q=&queues[tx];
    uint16_t n=q->available;
    q->desc[0]=(Descriptor){(uintptr_t)buf,len,tx?0:2,0};
    q->ring[n&3]=0;
    fence();
    q->available=(uint16_t)(n+1);
    fence();
    *q->notify=tx;
    fence();
    while(q->used==n) {
        if(tx) { __asm__ volatile("yield"); continue; }
        // IRQ замаскированы. WFI возвращается при ожидающем прерывании таймера.
        uint64_t ticks;
        __asm__ volatile("mrs %0,cntfrq_el0":"=r"(ticks));
        __asm__ volatile("msr cntv_tval_el0,%0; msr cntv_ctl_el0,%1; isb; wfi; msr cntv_ctl_el0,xzr; isb"
                         :: "r"(ticks/100), "r"(1UL) : "memory");
    }
    fence();
    if(q->used!=(uint16_t)(n+1) || q->entries[2*(n&3)]!=0) return -1;
    unsigned got=q->entries[2*(n&3)+1];
    if(got>len) return -1;
    return tx?(int)len:(int)got;
}

#include "положение-листа.h"
__attribute__((visibility("hidden"))) extern const unsigned char photos[];
static const struct { unsigned offset, w, h; } images[]={
#include "photos.inc"
};
static unsigned char pixels[2048*2048*3];
static int command(char *line,int *args) {
    for(int i=0;i<4;i++) {
        int neg=*line=='-';
        if(neg) line++;
        if(*line<'0' || *line>'9') return 0;
        int n=0;
        while(*line>='0' && *line<='9') {
            n=n*10+(*line++-'0');
            if(n>65536) return 0;
        }
        args[i]=neg?-n:n;
        if(*line++!=(i==3?'\n':' ')) return 0;
    }
    return 1;
}
static char *number(char *p,unsigned n) {
    if(n>=10) p=number(p,n/10);
    *p++='0'+n%10;
    return p;
}
int console_main(volatile unsigned char *common,uintptr_t base,unsigned stride,unsigned length){
    if(!setup(common,base,stride,length)) return 1;
    char data[64]="FUMA:READY\n";
    if(transfer(1,data,11)!=11) return 1;
    static SheetView view;
    view.gesture=fum_sheet_start(0,3);
    int pos=0;
    for(;;) {
        char buf[64];
        int n=transfer(0,buf,sizeof buf);
        if(n<=0) return 1;
        for(int i=0;i<n;i++) {
            if(pos>=63) return 1;
            data[pos++]=buf[i];
            if(buf[i]!='\n') continue;
            data[pos]=0;
            pos=0;
            int args[4];
            if(!command(data,args)) return 1;
            unsigned w=args[0],h=args[1];
            if(!w&&!h&&!args[2]&&!args[3]) return transfer(1,"FUMA:OK\n",8)!=8;
            if(w<2||h<2||w>2048||h>2048) return 1;
            int64_t page=sheet_event(&view,0,args[2],args[3]);
            if(page<0||page>=3) return 1;
            if(!compose_sheet(&view,w,h,photos+images[page].offset,images[page].w,images[page].h,pixels,3)) return 1;
            char header[24]="P6\n";
            char *p=number(header+3,w);
            *p++=' ';
            p=number(p,h);
            *p++='\n'; *p++='2'; *p++='5'; *p++='5'; *p++='\n';
            if(transfer(1,header,p-header)<0) return 1;
            for(unsigned k=0;k<3*w*h;) {
                unsigned size=3*w*h-k;
                if(size>65536) size=65536;
                if(transfer(1,pixels+k,size)<0) return 1;
                k+=size;
            }
        }
    }
}
void *memcpy(void *dst,const void *src, unsigned long n) {
  unsigned char *p=dst;
  const unsigned char *q=src;
  while(n--) *p++=*q++;
  return dst;
}
