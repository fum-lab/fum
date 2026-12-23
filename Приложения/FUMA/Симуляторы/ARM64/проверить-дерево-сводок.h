// Гостевой стенд хранит таблицы. Все значения вычисляет узел FUMA.
enum { tree_size = 1u << 20 };
static uint8_t summaries[2 * tree_size][8];

static Value tree_number(unsigned n) { return (Value){n, 0, INT}; }

static Value read_summary(unsigned node) {
    Value rows = reserve(ARRAY, 4);
    for (unsigned i = 0; i < 4; ++i) {
        Value row = reserve(ARRAY, 2);
        if (failed) return invalid();
        cells[rows.data + i] = row;
        for (unsigned j = 0; j < 2; ++j)
            cells[row.data + j] = tree_number(summaries[node][2*i+j]);
    }
    return rows;
}

static int update_summary(unsigned node, unsigned mask) {
    cursor = failed = 0;
    Value args = reserve(ARRAY, node >= tree_size ? 1 : 3);
    if (node >= tree_size) cells[args.data] = tree_number(mask);
    else {
        cells[args.data] = read_summary(2*node);
        cells[args.data+1] = read_summary(2*node+1);
        cells[args.data+2] = tree_number(1);
    }
    Value result = graph_main(args);
    if (failed || result.kind != ARRAY || result.count != 4) return 0;
    for (unsigned i = 0; i < 4; ++i) {
        Value row = cells[result.data+i];
        if (row.kind != ARRAY || row.count != 2) return 0;
        for (unsigned j = 0; j < 2; ++j) {
            Value value = cells[row.data+j];
            if (value.kind != INT || value.data < 0 || value.data > 255) return 0;
            summaries[node][2*i+j] = (uint8_t)value.data;
        }
    }
    return 1;
}

static unsigned tree_mask(unsigned i) {
    return 1 + 2*(i&1) + 8*((i>>1)&1) + 32*((i>>2)&1);
}

static int check_all_properties(void) {
    if (fuma_check_graph()) return 1;
    for (unsigned i = 0; i < tree_size; ++i)
        if (!update_summary(tree_size+i, tree_mask(i))) return 2;
    for (unsigned i = tree_size-1; i; --i)
        if (!update_summary(i, 0)) return 3;
    const unsigned index = 0xaaaaa;
    for (unsigned step = 0; step < 3; ++step) {
        unsigned node = tree_size + index;
        if (step && !update_summary(node, step == 1 ? 32 : tree_mask(index))) return 4;
        for (unsigned level = 0; level < 20; ++level) {
            node >>= 1;
            if (step && !update_summary(node, 0)) return 5;
            for (unsigned j = 0; j < 8; ++j)
                if (summaries[node][j] != expected_path[step != 1][level][j])
                    return 10 + 20*step + level;
        }
    }
    return 0;
}
