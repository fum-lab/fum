// FUMA: выпустить-чтение-контейнеров [1,2]
static Value json_value(BlockLine *line) {
    unsigned tail = CELL_LIMIT, base, object, stride;
    Value item;
    for (;;) {
        json_space(line);
        if (line->p == line->end) return graph_error(GRAPH_SCHEMA_ERROR);
        if (*line->p != '[' && *line->p != '{') {
            item = json_scalar(line);
            if (failed) return item;
            goto complete;
        }
        object = *line->p++ == '{';
        base = tail;
        json_space(line);
        if (take_byte(line, object ? '}' : ']')) goto close_container;
    next_item:
        stride = object ? 2 : 1;
        if (tail - cursor < stride) return graph_error(GRAPH_CELL_SHORTAGE);
        if (object) {
            Value key;
            if (!block_string(line, &key)) return graph_error(GRAPH_SCHEMA_ERROR);
            --tail;
            if (!json_key(tail, key)) return graph_error(GRAPH_INPUT_LIMIT);
            for (unsigned i = tail + stride; i < base; i += stride)
                if (json_same_key(i, tail)) return graph_error(GRAPH_DUPLICATE_KEY);
            cells[tail] = key;
            json_space(line);
            if (!take_byte(line, ':')) return graph_error(GRAPH_SCHEMA_ERROR);
        }
        cells[--tail] = graph_value(base, object, INVALID);
        continue;
    close_container: {
        unsigned count = base - tail;
        for (unsigned i = 0; i < count / 2; ++i) {
            Value tmp = cells[tail + i];
            cells[tail + i] = cells[base - 1 - i];
            cells[base - 1 - i] = tmp;
        }
        item = reserve(object ? OBJECT : ARRAY, count / (object ? 2 : 1));
        if (failed) return item;
        for (unsigned i = 0; i < count; ++i) cells[item.data + i] = cells[tail + i];
        tail = base;
    }
    complete:
        if (tail == CELL_LIMIT) return item;
        base = (unsigned)cells[tail].data;
        object = cells[tail].count;
        cells[tail] = item;
        json_space(line);
        if (take_byte(line, object ? '}' : ']')) goto close_container;
        if (!take_byte(line, ',')) return graph_error(GRAPH_SCHEMA_ERROR);
        json_space(line);
        goto next_item;
    }
}
