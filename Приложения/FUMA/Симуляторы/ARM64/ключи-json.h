// Отдельный ключ сравнения. Старший байт хранит канонический класс.
enum { KEY_CAPACITY = 2 * sizeof json_bytes };
static unsigned json_key_cursor, key_points[KEY_CAPACITY], key_tmp[KEY_CAPACITY];
static struct { unsigned start, length; } key_span[2 * INPUT_MAX_NODES];

static unsigned key_expand(unsigned c, unsigned *out) {
    if (c >= 0xac00 && c <= 0xd7a3) {
        unsigned s = c - 0xac00;
        out[0] = 0x1100 + s / 588;
        out[1] = 0x1161 + s / 28 % 21;
        if (!(s % 28)) return 2;
        out[2] = 0x11a7 + s % 28;
        return 3;
    }
    unsigned lo = 0, hi = sizeof json_nfd / sizeof json_nfd[0];
    while (lo < hi) {
        unsigned mid = (lo + hi) / 2;
        if (json_nfd[mid].code < c) lo = mid + 1;
        else if (json_nfd[mid].code > c) hi = mid;
        else {
            unsigned n = 0;
            while (n < 4 && json_nfd[mid].parts[n]) {
                out[n] = json_nfd[mid].parts[n];
                ++n;
            }
            return n;
        }
    }
    out[0] = c;
    return 1;
}

// Устойчивое слияние в пределах одной серии комбинируемых знаков.
static void key_order(unsigned start, unsigned end) {
    for (unsigned step = 1; step < end - start; step *= 2) {
        for (unsigned a = start; a + step < end; a += 2 * step) {
            unsigned mid = a + step, b = mid + step < end ? mid + step : end;
            unsigned l = a, r = mid;
            for (unsigned i = a; i < b; ++i)
                key_tmp[i] = r == b || (l < mid && (key_points[l] >> 24) <= (key_points[r] >> 24))
                    ? key_points[l++] : key_points[r++];
            for (unsigned i = a; i < b; ++i) key_points[i] = key_tmp[i];
        }
    }
}

static int json_key(unsigned slot, Value key) {
    const unsigned char *bytes = (const unsigned char *)(intptr_t)key.data;
    unsigned start = json_key_cursor, run = start;
    for (unsigned i = 0; i < key.count;) {
        unsigned w = utf8_scalar_width(bytes + i, key.count - i);
        if (!w) return 0;
        unsigned c = bytes[i++] & (w == 1 ? 127u : 127u >> w);
        for (unsigned j = 1; j < w; ++j) c = (c << 6) | (bytes[i++] & 63u);
        unsigned parts[4], n = key_expand(c, parts);
        if (n > KEY_CAPACITY - json_key_cursor) return 0;
        for (unsigned j = 0; j < n; ++j) {
            if (!(parts[j] >> 24)) {
                key_order(run, json_key_cursor);
                run = json_key_cursor + 1;
            }
            key_points[json_key_cursor++] = parts[j];
        }
    }
    key_order(run, json_key_cursor);
    key_span[slot].start = start;
    key_span[slot].length = json_key_cursor - start;
    return 1;
}

static int json_same_key(unsigned a, unsigned b) {
    if (key_span[a].length != key_span[b].length) return 0;
    for (unsigned i = 0; i < key_span[a].length; ++i)
        if (key_points[key_span[a].start + i] != key_points[key_span[b].start + i]) return 0;
    return 1;
}
