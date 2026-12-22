// Последовательный вызов из потока интерфейса. Один завершённый жест.
#include "жест-листа.h"
int64_t fum_sheet_drag(int64_t sheet, int64_t count, int64_t dx, int64_t dy) {
    cursor = 0;
    failed = 0;
    Value state = reserve(ARRAY, 5), event = reserve(ARRAY, 3);
    if (failed) return -1;
    const int64_t start[] = {sheet, count, 3, 0, 0};
    const int64_t drag[] = {0, dx, dy};
    for (unsigned i = 0; i < 5; i++) cells[state.data+i] = (Value){start[i], 0, INT};
    for (unsigned i = 0; i < 3; i++) cells[event.data+i] = (Value){drag[i], 0, INT};
    if (stream_step(state, event)) return -1;
    int64_t result = cells[state.data].data;
    return result >= 0 && result < count ? result : -1;
}
