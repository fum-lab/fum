static int journal_decide(int64_t *state, int input, int ready, int64_t address) {
    Value request = reserve(OBJECT, 4);
    if (failed) return 1;
    cells[request.data] = text("состояние", sizeof("состояние") - 1);
    cells[request.data + 1] = (Value){*state, 0, INT};
    cells[request.data + 2] = text("ввод", sizeof("ввод") - 1);
    cells[request.data + 3] = (Value){input, 0, BOOL};
    cells[request.data + 4] = text("результат", sizeof("результат") - 1);
    cells[request.data + 5] = (Value){ready, 0, BOOL};
    cells[request.data + 6] = text("адрес", sizeof("адрес") - 1);
    cells[request.data + 7] = (Value){address, 0, INT};
    Value decision = journal_next(request);
    if (failed || decision.kind != INT || decision.data < -1) return 1;
    *state = decision.data;
    return 0;
}
