// Стенд одного vCPU с выделенным GIC. Время выдачи измеряется в тактах CNTVCT.
#define fuma_check_graph_write quota_page
#include "страница-квот-vz.h"
#undef fuma_check_graph_write
extern void fuma_quota_tick(uint64_t ticks, volatile int64_t *trace);

int fuma_check_graph_write(volatile int64_t *p, uint32_t capacity) {
    if (quota_page(p, capacity)) return 1;
    uint64_t count = p[261];
    if (count > 2) return 1;
    for (unsigned i = 0; i < count; ++i)
        if (p[268+7*i] <= 0) return 1;
    for (unsigned i = 0; i < count; ++i)
        fuma_quota_tick(p[268+7*i], p+498+5*i);
    p[497] = count;
    p[496] = 0x31545146; // FQT1
    return 0;
}
