#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <time.h>
#include "граф-json-a64.h"
#include "edge.inc"
static uint32_t peak;
#define FUMA_MEASURE_EDIT_ARENA(n) do { if ((n) > peak) peak = (n); } while (0)
#include "границы-правки.h"

// Контрольный алгоритм из c24020447.
static int baseline(const unsigned char *a, uint32_t n, const unsigned char *b, uint32_t m, uint32_t out[3]) {
    uint32_t l = 0, r = n, stop = m;
    while (l < n && l < m && a[l] == b[l]) ++l;
    while (r > l && stop > l && a[r-1] == b[stop-1]) { --r; --stop; }
    out[0] = l; out[1] = r; out[2] = stop;
    return 0;
}

static uint64_t now(void) {
    struct timespec t;
    if (clock_gettime(CLOCK_MONOTONIC, &t)) exit(2);
    return (uint64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}

int main(int argc, char **argv) {
    unsigned char a[2048], b[2048];
    uint32_t x[3], y[3];
    for (unsigned i = 0; i < sizeof a; ++i) a[i] = b[i] = (unsigned char)i;
    if (argc == 2 && !strcmp(argv[1], "check")) {
        for (unsigned n = 0; n <= 32; ++n) for (unsigned m = 0; m <= 32; ++m)
            for (unsigned j = 0; j <= m; ++j) {
                b[j] ^= 1;
                baseline(a,n,b,m,x);
                if (edit_ranges(a,n,b,m,y) || memcmp(x,y,sizeof x)) return 1;
                b[j] ^= 1;
            }
        // Меняем исполнителя после каждой правки, продолжаем с восстановленных байтов.
        static const char *states[] = {"aaa","aa","aaa","aXa","a","", "ёж","ёлка","ёлка"};
        static const uint32_t expected[][3] = {
            {2,3,2},{2,2,3},{1,2,2},{1,3,1},{0,1,0},{0,0,4},{3,4,8},{8,8,8}
        };
        for (unsigned first = 0; first < 2; ++first) {
            memcpy(a, states[0], 3);
            unsigned n = 3;
            for (unsigned i = 0; i < sizeof expected / sizeof *expected; ++i) {
                const unsigned char *next = (const unsigned char *)states[i+1];
                unsigned m = (unsigned)strlen(states[i+1]);
                if (((first+i)%2 ? baseline : edit_ranges)(a,n,next,m,x)
                    || memcmp(x,expected[i],sizeof x)) return 2;
                memmove(a+x[2],a+x[1],n-x[1]);
                memcpy(a+x[0],next+x[0],x[2]-x[0]);
                n = n-x[1]+x[2];
                if (n != m || memcmp(a,next,n)) return 3;
            }
        }
        cursor = CELL_LIMIT - 2;
        if (!edit_ranges(a,3,b,3,x) || !failed || cursor != CELL_LIMIT - 2) {
            fprintf(stderr,"Отказ оставил занятые ячейки: %u\n",cursor-(CELL_LIMIT-2));
            return 4;
        }
        cursor = 0;
        failed = 0;
        if (edit_ranges(a,3,b,3,x) || cursor || baseline(a,3,b,3,y) || memcmp(x,y,sizeof x)) return 5;
        puts("OK");
        return 0;
    }
    if (argc != 3) return 2;
    unsigned n = (unsigned)atoi(argv[2]);
    if (!n || n > sizeof a) return 2;
    int (*volatile run)(const unsigned char *,uint32_t,const unsigned char *,uint32_t,uint32_t *) =
        !strcmp(argv[1],"C") ? baseline : edit_ranges;
    uint64_t times[7];
    for (int k = -1; k < 7; ++k) {
        uint64_t start = now();
        for (unsigned i = 0; i < 1000; ++i) {
            unsigned j = (i * 37) % n;
            b[j] ^= 1;
            if (run(a,n,b,n,x) || x[0] != j || x[1] != j+1 || x[2] != j+1) return 1;
            b[j] ^= 1;
        }
        uint64_t elapsed = now() - start;
        if (k >= 0) times[k] = elapsed;
    }
    for (int i=0;i<7;i++) for (int j=i+1;j<7;j++) if (times[j]<times[i]) {
        uint64_t tmp=times[i]; times[i]=times[j]; times[j]=tmp;
    }
    struct rusage usage;
    if (getrusage(RUSAGE_SELF,&usage)) return 2;
    printf("%s %u %.1f ns arena=%zu B maxrss=%ld\n",argv[1],n,times[3]/1000.,peak*sizeof(Value),usage.ru_maxrss);
}
