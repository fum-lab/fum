// Только измерительный образ. Массивы графа, запросов и маски приходят из inputs.h.
#include <stddef.h>
#include <stdint.h>
#include <arm_acle.h>

extern uint64_t fuma_guest_evaluate(const uint8_t *, size_t, const uint8_t *, size_t,
                                    void *, size_t, uint8_t *, size_t);

static uint64_t ticks(void) {
    __isb(15);
    return __arm_rsr64("cntvct_el0");
}

// Проверяются все биты, включая граничные разделители каждой порции.
static uint64_t measure(unsigned width, void *memory, size_t capacity) {
    uint8_t *query = width == 3 ? query3 : query9;
    size_t size = width == 3 ? query3_len : query9_len;
    uint8_t reply[32];
    if (size < 2 || expected_len != 55) return 0;
    uint64_t start = ticks();
    for (unsigned part = 0; part < 27 / width; ++part) {
        query[size - 2] = '0' + part;
        uint64_t length = fuma_guest_evaluate(search_graph, search_graph_len, query, size,
                                              memory, capacity, reply, sizeof reply);
        if (length != 2 * width + 1 || reply[0] != '[' || reply[2 * width] != ']') return 0;
        for (unsigned i = 1; i < 2 * width; ++i)
            if (reply[i] != expected[2 * width * part + i]) return 0;
    }
    return ticks() - start;
}

uint64_t fuma_search_time(const uint8_t *command, size_t size, const uint8_t *input,
                          size_t length, void *memory, size_t capacity, uint8_t *out, size_t limit) {
    (void)input;
    uint64_t report[21];
    if (size != 1 || command[0] != 'T' || length || limit < sizeof report) return 0;
    report[0] = __arm_rsr64("cntfrq_el0");
    for (unsigned round = 0; round < 10; ++round) {
        for (unsigned k = 0; k < 2; ++k) {
            unsigned index = (round + k) % 2;
            uint64_t duration = measure(index ? 9 : 3, memory, capacity);
            if (!duration) return 0;
            report[1 + 2 * round + index] = duration;
        }
    }
    __builtin_memcpy(out, report, sizeof report);
    return sizeof report;
}
