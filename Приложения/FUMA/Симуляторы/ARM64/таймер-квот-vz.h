// Стенд одного vCPU с выделенным GIC. Время выдачи измеряется в тактах CNTVCT.
#if defined(FUMA_VZ_CONTEXT) && defined(FUMA_VZ_SHARED_TICK)
#error "Select one quota workload"
#endif
#define FUMA_QUOTA_STREAM
#define fuma_check_graph_write quota_page
#include "страница-квот-vz.h"
#undef fuma_check_graph_write
#define graph_main quota_ticks
#include "квант.h"
#undef graph_main
#ifdef FUMA_VZ_CONTEXT
#define graph_main quota_transition
#include "переход.h"
#undef graph_main
enum { TRACE_WORDS = 10 };
// Один контекст на адрес журнала и корень в пределах загрузочного окна ARM64.
static int64_t contexts[1+15*35][3];
extern void fuma_quota_context_tick(uint64_t ticks, volatile int64_t *trace, int64_t *context);
#else
#ifdef FUMA_VZ_SHARED_TICK
enum { TRACE_WORDS = 6 };
extern void fuma_quota_shared_tick(uint64_t ticks, volatile int64_t *trace, uintptr_t address);
#else
enum { TRACE_WORDS = 5 };
extern void fuma_quota_tick(uint64_t ticks, volatile int64_t *trace);
#endif
#endif

static int quota_run(volatile int64_t *p, int64_t incoming) {
    uint64_t count = p[261];
    // Журнал заканчивается перед сводкой. Подробные замеры занимают свободный хвост.
    if (count > (507-262)/7) return 1;
    unsigned available = (507-262-7*count)/TRACE_WORDS;
    unsigned traces = count < available ? count : available;
    unsigned started = 0;
    int64_t granted = 0, spent = incoming;
    for (unsigned i = 0; i <= count; ++i) {
        // Последний вызов с нулевой заявкой снимает непогашенный остаток.
        int64_t request = i == count ? 0 : p[268+7*i];
        int64_t words[] = {granted, spent, request};
        cursor = 0;
        Value input = quota_words(words, 3);
        if (failed) return 1;
        Value result = quota_ticks(input);
        int64_t pair[2];
        if (failed || quota_copy(pair, result, 2)) return 1;
        if (pair[0] < 0 || pair[0] > request || pair[1] < 0 || (pair[0] && pair[1])) return 1;
        granted = pair[0];
        spent = pair[1];
        if (!granted) continue;
        int64_t local[TRACE_WORDS];
        volatile int64_t *trace = i < traces ? p+507-TRACE_WORDS*traces+TRACE_WORDS*i : local;
#ifdef FUMA_VZ_CONTEXT
        uint64_t parent = p[263+7*i];
        if (!parent || parent > sizeof contexts / sizeof contexts[0]) return 1;
        int64_t *state = contexts[parent-1];
        int64_t previous[] = {state[0], state[1], state[2]};
        fuma_quota_context_tick(granted, trace, state);
        int64_t stopped[] = {trace[3], trace[8], trace[9]};
        cursor = 0;
        Value transition = reserve(ARRAY, 4);
        if (failed) return 1;
        cells[transition.data] = quota_words(previous, 3);
        cells[transition.data+1] = quota_words(trace+5, 3);
        cells[transition.data+2] = quota_words(stopped, 3);
        cells[transition.data+3] = quota_words(state, 3);
        if (failed) return 1;
        Value valid = quota_transition(transition);
        if (failed || valid.kind != BOOL || valid.data != 1) return 1;
#else
#ifdef FUMA_VZ_SHARED_TICK
        fuma_quota_shared_tick(granted, trace, p[482]+4096*i);
#else
        fuma_quota_tick(granted, trace);
#endif
#endif
        uint64_t elapsed = (uint64_t)trace[2] - (uint64_t)trace[0];
        if (elapsed > INT64_MAX) return 1;
        spent = elapsed;
        ++started;
    }
    p[508] = started;
    p[509] = spent;
    p[510] = traces;
#ifdef FUMA_VZ_CONTEXT
    p[507] = 0x34545146; // FQT4
#else
#ifdef FUMA_VZ_SHARED_TICK
    p[507] = 0x35545146; // FQT5
#else
    p[507] = 0x33545146; // FQT3
#endif
#endif
    return 0;
}

#ifdef FUMA_VZ_SHARED_TICK
#include "общий-кадр-квот-vz.h"
#endif
static int quota_job(volatile int64_t *p, uint32_t capacity) {
#ifdef FUMA_VZ_CONTEXT
    // Новый журнал заново нумерует адреса родителей.
    if (35*(capacity/4096) >= sizeof contexts / sizeof contexts[0]) return 1;
    for (unsigned i = 0; i <= 35*(capacity/4096); ++i)
        for (unsigned j = 0; j < 3; ++j) contexts[i][j] = 0;
#endif
    if (quota_page(p, capacity)) return 1;
#ifdef FUMA_VZ_SHARED_TICK
    if (capacity != 4096) return 1;
    return quota_shared(p);
#else
    int64_t debt = 0;
    for (unsigned page = 0; page < capacity/4096; ++page) {
        volatile int64_t *base = p+512*page;
        if (quota_run(base, debt)) return 1;
        debt = base[509];
    }
    return 0;
#endif
}

int fuma_check_graph_write(volatile int64_t *p, uint32_t capacity) {
    if (!capacity || capacity % 4096) return 1;
    if (p[0] != 0x31425146) return quota_job(p, capacity);
    // FQB1 — каждая страница есть самостоятельный вход. Проверить границы до IRQ.
    for (unsigned page = 0; page < capacity/4096; ++page) {
        volatile int64_t *base = p+512*page;
        if (base[0] != 0x31425146 || (uint64_t)base[6] > (256-7)/7) return 1;
    }
    for (unsigned page = 0; page < capacity/4096; ++page)
        if (quota_job(p+512*page, 4096)) return 1;
    return 0;
}
