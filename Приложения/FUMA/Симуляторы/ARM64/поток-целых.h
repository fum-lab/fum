// Граф возвращает новое состояние из целых. Ссылки на временную арену не выходят.
static int stream_step(Value state, Value item) {
    uint32_t mark = cursor;
    Value request = reserve(ARRAY, 2);
    if (failed) return 1;
    cells[request.data] = state;
    cells[request.data + 1] = item;
    Value next = graph_main(request);
    int reject = failed || next.kind != ARRAY || next.count != state.count;
    for (uint32_t j = 0; !reject && j < next.count; ++j)
        if (cells[next.data + j].kind != INT) reject = 1;
    if (!reject)
        for (uint32_t j = 0; j < next.count; ++j)
            cells[state.data + j] = cells[next.data + j];
    cursor = mark;
    return reject;
}
