// Последовательный вызов из потока интерфейса. Арена общая, состояние у вызывающего.
#include "жест-листа.h"
int fum_sheet_navigation(unsigned key, unsigned held[2], int *dx, int *dy) {
    cursor=failed=0;
    Value input=reserve(ARRAY,5);
    if (failed) return -1;
    unsigned args[]={key&255,!!(key&1024),!!(key&4096),held[0],held[1]};
    for (unsigned i=0;i<5;i++) cells[input.data+i]=(Value){args[i],0,INT};
    Value result=navigation_main(input);
    if (failed || result.kind!=ARRAY || result.count!=5) return -1;
    Value *p=cells+result.data;
    for (unsigned i=0;i<2;i++)
        if (p[i].kind!=INT || p[i].data<INT32_MIN || p[i].data>INT32_MAX) return -1;
    for (unsigned i=2;i<5;i++) if (p[i].kind!=INT || (uint64_t)p[i].data>1) return -1;
    held[0]=p[2].data;
    held[1]=p[3].data;
    if (p[4].data) return 2;
    *dx=p[0].data;
    *dy=p[1].data;
    return *dx || *dy;
}
int64_t fum_sheet_event(FumSheetState *saved, int64_t phase, int64_t dx, int64_t dy) {
    if (!saved) return -1;
    cursor = 0;
    failed = 0;
    Value state = reserve(ARRAY, 5), event = reserve(ARRAY, 3);
    if (failed) return -1;
    const int64_t drag[] = {phase, dx, dy};
    for (unsigned i = 0; i < 5; i++) cells[state.data+i] = (Value){saved->values[i], 0, INT};
    for (unsigned i = 0; i < 3; i++) cells[event.data+i] = (Value){drag[i], 0, INT};
    if (stream_step(state, event)) return -1;
    int64_t result = cells[state.data].data;
    if (result < 0 || result >= saved->values[1] || cells[state.data+1].data != saved->values[1]) return -1;
    for (unsigned i = 0; i < 5; i++) saved->values[i] = cells[state.data+i].data;
    return result;
}

int64_t fum_sheet_drag(int64_t sheet, int64_t count, int64_t dx, int64_t dy) {
    FumSheetState state = fum_sheet_start(sheet, count);
    return fum_sheet_event(&state, 0, dx, dy);
}
