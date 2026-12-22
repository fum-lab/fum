// События исполняет граф FUMA. Стенд переставляет их и сравнивает снимки.
static int64_t left_state[1024], right_state[1024];

static int deliver(int64_t *s, int kind, int address, int bit) {
    s[512] = kind;
    s[513] = address;
    s[514] = bit;
    s[515] = 7;
    s[516] = kind == 3 ? 7 : 0;
    return pending_once(s, 8192);
}

int fuma_check_graph_write(volatile int64_t *saved, uint32_t capacity) {
    if (capacity != 4096) return 1;
    volatile unsigned char *out = (volatile unsigned char *)saved;
    for (unsigned key = 0; key < 81 * 6; ++key) {
        int64_t *a = left_state, *b = right_state;
        unsigned digits = key;
        for (unsigned i = 0; i < 4; ++i, digits /= 3) a[i] = digits % 3;
        if (a[1] != 2 && a[2] != 2 && a[1] != a[2]) continue;
        a[4] = 1;
        a[5] = digits;
        a[22] = 4;
        a[23] = 7;
        if (deliver(a,0,0,0)) return 2;
        int64_t q = a[17];
        if (q == 4) continue;
        if ((uint64_t)q >= 4 || deliver(a,2,0,0) || a[22] != q) return 3;
        int64_t sent[24];
        for (unsigned i = 0; i < 24; ++i) sent[i] = a[i];
        for (int bit = 0; bit <= 1; ++bit) {
            for (unsigned i = 0; i < 24; ++i) a[i] = b[i] = sent[i];
            if (deliver(a,1,0,0) || a[22] != q || (uint64_t)a[17] >= 4) return 4;
            out[key] = 1 + q + 4 * a[17];
            if (deliver(a,3,q,bit) || deliver(b,3,q,bit) || deliver(b,1,0,0)) return 5;
            for (unsigned i = 0; i < 512; ++i) if (a[i] != b[i]) return 6;
            for (unsigned i = 0; i < 4; ++i)
                if (a[i] != (i == q ? bit : sent[i])) return 7;
            if (a[4] || a[5] != digits || a[22] != 4 || a[23] != 7) return 8;
            // Пересчёт без производных полей, ожидания и промежуточных событий.
            for (unsigned i = 0; i < 24; ++i) b[i] = 0;
            for (unsigned i = 0; i < 4; ++i) b[i] = i == q ? bit : sent[i];
            b[5] = digits;
            b[22] = 4;
            b[23] = 7;
            if (deliver(b,0,0,0)) return 9;
            for (unsigned i = 0; i < 512; ++i) if (a[i] != b[i]) return 10;
            unsigned slot = 512 + 2 * key + bit;
            if ((uint64_t)a[17] < 4) out[slot] = 1 + a[17];
            else if (a[17] != 4) return 11;
            else if (digits) {
                if ((uint64_t)a[18] > 1) return 12;
                out[slot] = 16 + a[18];
            } else {
                if (a[16] != 3 && a[16] != 4) return 13;
                unsigned code = 16;
                for (int i = 0; i < a[16]; ++i) {
                    if ((uint64_t)a[12+i] > 1) return 14;
                    code |= (unsigned)a[12+i] << i;
                }
                out[slot] = code;
            }
        }
    }
    return 0;
}
