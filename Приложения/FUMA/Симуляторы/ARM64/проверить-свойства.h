// Эталон полного перебора. Биты 0–3 и 4–7 обозначают две группы.
static int check_all_properties(void) {
    int status = fuma_check_graph();
    if (status) return status;
    static const unsigned endpoints[16][2] = {
        {0,1},{0,2},{1,2},{0,3},{1,3},{2,3},
        {4,5},{4,6},{5,6},{4,7},{5,7},{6,7},
        {0,4},{0,5},{1,4},{1,5}
    };
    unsigned cuts[256], slot[256];
    for (unsigned x = 0; x < 256; ++x) {
        unsigned mask = 0, parity = 0;
        for (unsigned i = 0; i < 16; ++i) {
            unsigned a = x >> endpoints[i][0], b = x >> endpoints[i][1];
            mask |= ((a ^ b) & 1u) << i;
        }
        for (unsigned i = 0; i < 8; ++i) parity ^= (x >> i) & 1u;
        cuts[x] = mask;
        slot[x] = 2 * ((x & 3u) | ((x >> 2) & 12u)) + parity;
    }
    for (unsigned m = 0; m < 65536; ++m) {
        unsigned best[32];
        for (unsigned k = 0; k < 32; ++k) best[k] = 17;
        for (unsigned x = 0; x < 256; ++x) {
            unsigned cost = 0;
            for (unsigned bits = m & cuts[x]; bits; bits &= bits - 1) ++cost;
            if (cost < best[slot[x]]) best[slot[x]] = cost;
        }
        cursor = failed = 0;
        Value input = reserve(ARRAY, 3);
        if (failed) return 17;
        cells[input.data] = (Value){m & 63u, 0, INT};
        cells[input.data + 1] = (Value){(m >> 6) & 63u, 0, INT};
        cells[input.data + 2] = (Value){m >> 12, 0, INT};
        Value result = graph_main(input);
        if (failed || result.kind != ARRAY || result.count != 16) return 18;
        for (unsigned i = 0; i < 16; ++i) {
            Value row = cells[result.data + i];
            if (row.kind != ARRAY || row.count != 2) return 19;
            for (unsigned j = 0; j < 2; ++j) {
                unsigned k = 2*i + j;
                Value value = cells[row.data + j];
                if (value.kind != INT || value.data != best[k]) return 32 + 32*m + k;
            }
        }
    }
    return 0;
}
