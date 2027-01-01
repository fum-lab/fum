// Только для однопроцессорного стенда VZ с выключенной MMU.
// Один принятый запрос читателя задаёт один лист общей страницы.
#ifndef FUMA_VZ_SHARED_TICK
#define fuma_check_graph_write quota_page
#include "страница-квот-vz.h"
#undef fuma_check_graph_write
#else
static _Alignas(4096) uint64_t devices_q[512];
#endif

static _Alignas(4096) uint64_t root_q[512], middle_q[512], leaf_q[512];
static _Alignas(4096) volatile uint64_t shared_q[512];

#define READ_Q(reg) ({ uint64_t x; __asm__ volatile("mrs %0, " #reg : "=r"(x)); x; })
#define WRITE_Q(reg,v) __asm__ volatile("msr " #reg ", %0" :: "r"((uint64_t)(v)) : "memory")

#ifdef FUMA_VZ_SHARED_TICK
static int quota_shared(volatile int64_t *p) {
#else
int fuma_check_graph_write(volatile int64_t *p, uint32_t capacity) {
    if (quota_page(p, capacity)) return 1;
#endif
    unsigned n = p[261];
    // Поддерживается только профиль читателя уже размещённого кадра.
    if (n > 2) return 1;
    for (unsigned i = 0; i < n; ++i) {
        volatile int64_t *r = p+262+7*i;
        if (r[1]!=1 || r[2]!=p[1] || r[3]!=1 || r[4] || r[5]) return 1;
#ifndef FUMA_VZ_SHARED_TICK
        if (r[6]!=1) return 1;
#else
        if (r[6]<=0) return 1;
#endif
    }
    uint64_t control = READ_Q(sctlr_el1), base = READ_Q(ttbr0_el1);
    uint64_t tcr = READ_Q(tcr_el1), mair = READ_Q(mair_el1), par = READ_Q(par_el1);
    uintptr_t frame = (uintptr_t)shared_q, bank = frame >> 30;
    uintptr_t va = 511ULL << 30;
    uintptr_t sp;
    __asm__ volatile("mov %0, sp" : "=r"(sp));
    if ((control & 1) || bank >= 511 || (sp>>30)!=bank ||
        ((uintptr_t)quota_page>>30)!=bank ||
        ((uintptr_t)p>>30)!=bank) return 1;
#ifdef FUMA_VZ_SHARED_TICK
    if (!bank) return 1;
    // GIC Apple VM, блок 2 МиБ Device-nGnRnE, без исполнения.
    root_q[0] = (uintptr_t)devices_q | 3;
    devices_q[128] = 0x60000010000705ULL;
    leaf_q[0] = leaf_q[1] = 0;
#endif
    shared_q[0] = p[1];
    root_q[bank] = (bank << 30) | 0x701;
    root_q[511] = (uintptr_t)middle_q | 3;
    middle_q[0] = (uintptr_t)leaf_q | 3;
    for (unsigned i = 0; i < n; ++i)
        leaf_q[i] = frame | 0x60000000000783ULL; // RO EL1, PXN, UXN
    WRITE_Q(ttbr0_el1, (uintptr_t)root_q);
    WRITE_Q(mair_el1, 0x44);
    WRITE_Q(tcr_el1, ((READ_Q(id_aa64mmfr0_el1)&15)<<32) | 0x803519);
    __asm__ volatile("isb; dsb sy; tlbi vmalle1; dsb sy; isb" ::: "memory");
    WRITE_Q(sctlr_el1, control | 1);
    __asm__ volatile("isb" ::: "memory");
#ifdef FUMA_VZ_SHARED_TICK
    volatile int64_t *trace = p+480;
#else
    volatile int64_t *trace = p+496;
#endif
    trace[1] = frame;
    trace[2] = va;
    for (unsigned i = 0; i <= n; ++i) {
        uintptr_t address = va + 4096*i;
        __asm__ volatile("at s1e1r, %0; isb" :: "r"(address) : "memory");
        uint64_t result = READ_Q(par_el1);
        trace[3+i] = result;
        if (i<n && !(result&1)) trace[6+i] = *(volatile uint64_t *)address;
    }
#ifdef FUMA_VZ_SHARED_TICK
    int status = quota_run(p, 0);
#endif
    __asm__ volatile("dsb sy" ::: "memory");
    WRITE_Q(sctlr_el1, control);
    __asm__ volatile("isb; tlbi vmalle1; dsb sy; isb" ::: "memory");
    WRITE_Q(par_el1, par);
    WRITE_Q(ttbr0_el1, base);
    WRITE_Q(tcr_el1, tcr);
    WRITE_Q(mair_el1, mair);
    __asm__ volatile("isb" ::: "memory");
    trace[0] = 0x314d5146;
#ifdef FUMA_VZ_SHARED_TICK
    return status;
#else
    return 0;
#endif
}
#undef READ_Q
#undef WRITE_Q
