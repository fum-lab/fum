#pragma once
#include <stdint.h>

// Состояние графа «перелистнуть» принадлежит одному потоку жестов.
// Лист, число листов, режим, накопленные смещения X и Y.
typedef struct { int64_t values[5]; } FumSheetState;
static inline FumSheetState fum_sheet_start(int64_t sheet, int64_t count) {
    return (FumSheetState){{sheet, count, 3, 0, 0}};
}
// Фазы 0–4 — начало, продолжение, конец, отмена, инерция.
// Возвращает лист или -1 с сохранением прежнего состояния.
int fum_sheet_navigation(unsigned key, unsigned held[2], int *dx, int *dy);
int64_t fum_sheet_event(FumSheetState *state, int64_t phase, int64_t dx, int64_t dy);
int64_t fum_sheet_drag(int64_t sheet, int64_t count, int64_t dx, int64_t dy);
