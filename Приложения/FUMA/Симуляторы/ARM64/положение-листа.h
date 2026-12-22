#pragma once
#include "жест-листа.h"

// Три листа сборника. Положение принадлежит окну, а не арене графа.
typedef struct {
    FumSheetState gesture;
    unsigned scroll[3];
    int64_t dy;
} SheetView;

static inline int64_t sheet_event(SheetView *view, int phase, int dx, int dy) {
    int64_t pending = phase == 1 && view->gesture.values[2] == 0 ? view->gesture.values[4] : 0;
    int64_t page = fum_sheet_event(&view->gesture,phase,dx,dy);
    if (page >= 0) view->dy = pending + dy;
    return page;
}

int compose_sheet(SheetView *, unsigned, unsigned, const unsigned char *, unsigned, unsigned, unsigned char *, unsigned);
