_Static_assert((int)GRAPH_CELL_SHORTAGE != (int)GRAPH_STRUCTURE_ERROR, "Разные причины отказа");

// Граница арены ARM64. Новый запрос строит граф FUMA из сохранённого входа.
static Value receive_snapshot(Value request) {
    if (failed) return graph_error(failed);
    const uint32_t base = cursor;
    for (;;) {
        const uint32_t mark = cursor;
        Value answer = graph_main(request);
        if (!failed) return answer;
        if (failed != GRAPH_CELL_SHORTAGE) break;
        cursor = mark;
        failed = 0;
        Value event = reserve(ARRAY, 2);
        if (failed) break;
        cells[event.data] = request;
        static const char reason[] = "нехватка-ячеек";
        cells[event.data + 1] = text(reason, sizeof reason - 1);
        Value decision = retry_snapshot(event);
        if (failed) break;
        if (decision.kind != ARRAY || decision.count != 2 ||
            cells[decision.data].kind != BOOL) {
            graph_error(GRAPH_OUTPUT_TYPE_ERROR);
            break;
        }
        if (!cells[decision.data].data) {
            graph_error(GRAPH_CELL_SHORTAGE);
            break;
        }
        request = cells[decision.data + 1];
    }
    cursor = base;
    return graph_error(failed);
}
