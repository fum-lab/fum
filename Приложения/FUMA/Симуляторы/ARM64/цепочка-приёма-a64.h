// Перенос живых массивов состояния внутри арены. Строки профиля — литералы.
static Value retain_snapshot_state(Value state, uint32_t base) {
    const uint32_t start = cursor;
    Value root = reserve(ARRAY, 1);
    if (failed) return invalid();
    cells[root.data] = state;
    for (uint32_t i = start; i < cursor; ++i) {
        Value v = cells[i];
        if (v.kind == TEXT) {
            uintptr_t p = (uintptr_t)v.data;
            if (p >= (uintptr_t)cells && p < (uintptr_t)(cells + CELL_LIMIT)) return invalid();
        } else if (v.kind == ARRAY) {
            if (v.data < 0 || v.data > start || v.count > start - v.data) return invalid();
            Value copy = reserve(ARRAY, v.count);
            if (failed) return invalid();
            for (uint32_t j = 0; j < v.count; ++j) cells[copy.data + j] = cells[v.data + j];
            cells[i].data = base + (copy.data - start);
        } else if (v.kind != BOOL && v.kind != INT && v.kind != NIL) return invalid();
    }
    for (uint32_t i = start; i < cursor; ++i) cells[base + (i - start)] = cells[i];
    cursor = base + (cursor - start);
    return cells[base];
}

// Снимок передаётся как неизменяемый блок байтов вне арены.
static Value snapshot_stream(Value input) {
    if (failed || input.kind != ARRAY || input.count != 3) return invalid();
    Value bytes = cells[input.data], live = input;
    if (bytes.kind != TEXT) return invalid();
    const uint32_t base = cursor;
    while (!failed) {
        Value state = cells[live.data + 1], meta = cells[live.data + 2];
        if (meta.kind != ARRAY || meta.count != 6) return invalid();
        Value *m = cells + meta.data;
        if (m[1].kind != INT || m[2].kind != INT || m[3].kind != INT ||
            m[3].data != bytes.count || m[1].data < 0 || m[1].data > bytes.count ||
            m[2].data <= 0 || m[2].data > bytes.count - m[1].data) return invalid();
        Value part = reserve(ARRAY, (uint32_t)m[2].data);
        Value request = reserve(ARRAY, 6);
        if (failed) break;
        const uint8_t *src = (const uint8_t *)(intptr_t)bytes.data + m[1].data;
        for (uint32_t i = 0; i < part.count; ++i) cells[part.data + i] = (Value){src[i], 0, INT};
        Value *r = cells + request.data;
        r[0] = state; r[1] = m[0]; r[2] = m[1]; r[3] = part; r[4] = m[3]; r[5] = m[4];
        Value answer = receive_snapshot(request);
        if (failed) break;
        if (answer.kind != ARRAY || answer.count != 3) return invalid();
        Value event = reserve(ARRAY, 2);
        if (failed) break;
        cells[event.data] = meta;
        cells[event.data + 1] = answer;
        Value next = continue_snapshot(event);
        if (failed) break;
        if (next.kind != ARRAY || next.count != 3 || cells[next.data].kind != BOOL) return invalid();
        if (!cells[next.data].data) {
            cells[event.data] = cells[answer.data];
            cells[event.data + 1] = cells[answer.data + 2];
            return retain_snapshot_state(event, base);
        }
        live = retain_snapshot_state(next, base);
    }
    cursor = base;
    return graph_error(failed);
}

#ifdef FUMA_ASSEMBLE_SNAPSHOTS
// В каждой паре сохраняется тот же блок TEXT, с которого читалась арена.
static Value assemble_snapshots(Value input) {
    if (failed) return invalid();
    Value plan = start_snapshots(input);
    if (failed || plan.kind != ARRAY || plan.count != 2) return invalid();
    Value requests = cells[plan.data + 1];
    if (requests.kind != ARRAY) return invalid();
    Value batch = reserve(ARRAY, 2);
    Value pairs = reserve(ARRAY, requests.count);
    if (failed) return invalid();
    cells[batch.data] = cells[plan.data];
    cells[batch.data + 1] = pairs;
    for (uint32_t i = 0; i < requests.count; ++i) {
        Value request = cells[requests.data + i];
        Value answer = snapshot_stream(request);
        if (failed) return invalid();
        Value pair = reserve(ARRAY, 2);
        if (failed) return invalid();
        cells[pair.data] = cells[request.data];
        cells[pair.data + 1] = answer;
        cells[pairs.data + i] = pair;
    }
    return finish_snapshots(batch);
}
#endif
