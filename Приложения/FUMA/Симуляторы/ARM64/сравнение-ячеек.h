// FUMA: выпустить-сравнение-ячеек [1,2]
static int equal(Value left, Value right) {
    typedef struct { uint32_t a, b, count, next, object; } Pair;
    static Pair pending[CELL_LIMIT];
    uint32_t top = 0;
    for (;;) {
        if (left.kind != right.kind || left.count != right.count) return 0;
        Pair pair;
        if (left.kind == ARRAY || left.kind == OBJECT) {
            uint32_t object = left.kind == OBJECT;
            uint32_t stride = object ? 2 : 1;
            if (left.data < 0 || left.data > cursor || left.count > (cursor - left.data) / stride ||
                right.data < 0 || right.data > cursor || right.count > (cursor - right.data) / stride) return 0;
            pair = (Pair){(uint32_t)left.data, (uint32_t)right.data, left.count, 0, object};
        } else {
            if (left.kind == TEXT ? !same_text(left, right) : left.kind == INVALID || left.data != right.data) return 0;
            pair = (Pair){0};
        }
        if (!pair.count) {
            if (!top) return 1;
            pair = pending[--top];
        }
        uint32_t i = pair.next++, j = i;
        if (pair.object) {
            j = 0;
            while (j < pair.count && !same_text(cells[pair.b + 2*j], cells[pair.a + 2*i])) ++j;
            if (j == pair.count) return 0;
            i = 2*i + 1;
            j = 2*j + 1;
        }
        if (pair.next < pair.count) {
            if (top == CELL_LIMIT) { graph_error(GRAPH_CELL_SHORTAGE); return 0; }
            pending[top++] = pair;
        }
        left = cells[pair.a + i];
        right = cells[pair.b + j];
    }
}
