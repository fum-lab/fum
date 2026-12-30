// FUMA: выпустить-обход-ячеек input
static inline int graph_walk_input(Value v) {
    static struct { uint32_t next, end, step; } pending[CELL_LIMIT];
    uint32_t top = 0;
    for (;;) {
        if (v.kind == ARRAY || v.kind == OBJECT) {
            uint32_t width = v.kind == OBJECT ? 2 : 1;
            if (v.data < 0 || v.data > cursor || v.count > (cursor - v.data) / width) return 0;
            uint32_t count = v.count * width;
            if (count) {
                uint32_t step = width, first = (uint32_t)v.data + step - 1;
                if (count > step) {
                    if (top == CELL_LIMIT) { graph_error(GRAPH_CELL_SHORTAGE); return 0; }
                    pending[top].next = first + step;
                    pending[top].end = (uint32_t)v.data + count;
                    pending[top++].step = step;
                }
                v = cells[first];
                continue;
            }
        } else {
        }
        if (!top) return 1;
        uint32_t i = top - 1;
        v = cells[pending[i].next];
        pending[i].next += pending[i].step;
        if (pending[i].next >= pending[i].end) --top;
    }
}
