// Последовательный вызов из потока интерфейса. Арена общая, состояние у вызывающего.
#include "жест-листа.h"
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
