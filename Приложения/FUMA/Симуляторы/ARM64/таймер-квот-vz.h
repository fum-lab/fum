// Стенд одного vCPU с выделенным GIC. Время выдачи измеряется в тактах CNTVCT.
#define fuma_check_graph_write quota_page
#include "страница-квот-vz.h"
#undef fuma_check_graph_write
#define graph_main quota_ticks
#include "квант.h"
#undef graph_main
extern void fuma_quota_tick(uint64_t ticks, volatile int64_t *trace);

int fuma_check_graph_write(volatile int64_t *p, uint32_t capacity) {
    if (quota_page(p, capacity)) return 1;
    uint64_t count = p[261];
    if (count > 2) return 1;
    unsigned started = 0;
    int64_t granted = 0, spent = 0;
    for (unsigned i = 0; i < count; ++i) {
        int64_t request = p[268+7*i];
        int64_t words[] = {granted, spent, request};
        cursor = 0;
        Value input = quota_words(words, 3);
        if (failed) return 1;
        Value ticks = quota_ticks(input);
        if (failed || ticks.kind != INT || ticks.data < 0 || ticks.data > request) return 1;
        if (ticks.data == 0) continue;
        volatile int64_t *trace = p+498+5*i;
        fuma_quota_tick(ticks.data, trace);
        granted = request;
        spent = (uint64_t)trace[2] - (uint64_t)trace[0];
        ++started;
    }
    p[497] = started;
    p[496] = 0x32545146; // FQT2
    return 0;
}
