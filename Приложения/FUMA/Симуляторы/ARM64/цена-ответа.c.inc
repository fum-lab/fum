// Стенд Apple VM. Скрытая таблица доступна только поставщику ответов.
static int64_t snapshot[512];

int fuma_check_graph_write(volatile int64_t *saved, uint32_t capacity) {
    if (capacity != 4096) return 1;
    volatile unsigned char *out = (volatile unsigned char *)saved;
    unsigned pos = 0, first = 2304;
    for (unsigned symmetry = 0; symmetry <= 1; ++symmetry)
    for (unsigned table = 0; table < 16; ++table) {
        if (symmetry && ((table >> 1) & 1) != ((table >> 2) & 1)) continue;
        for (unsigned mask = 0; mask < 16; ++mask)
        for (unsigned goal = 0; goal <= 5; ++goal) {
            for (unsigned i = 0; i < 4; ++i)
                snapshot[i] = mask & (1u << i) ? (table >> i) & 1 : 2;
            snapshot[4] = symmetry;
            snapshot[5] = goal;
            unsigned requests = 0;
            for (;;) {
                if (decide_once(snapshot, sizeof snapshot) || snapshot[10] == 3) return 2;
                const int64_t *decision = snapshot + 12;
                int64_t q = decision[5];
                // Для обеих постановок сохраняем первый выбор на общих таблицах.
                if (!requests && ((table >> 1) & 1) == ((table >> 2) & 1)) {
                    if (first >= capacity || (uint64_t)q > 4) return 8;
                    out[first++] = (unsigned char)q;
                }
                if (q == 4) {
                    int64_t answer = decision[6];
                    if (!goal) {
                        if (decision[4] != 3 && decision[4] != 4) return 3;
                        answer = 0;
                        for (unsigned i = 0; i < 4; ++i) {
                            int64_t bit = decision[0];
                            if (i & 1) bit ^= decision[1];
                            if (i & 2) bit ^= decision[2];
                            if (i == 3 && decision[4] == 4) bit ^= decision[3];
                            if ((uint64_t)bit > 1) return 4;
                            answer |= bit << i;
                        }
                    } else if ((uint64_t)answer > 1) return 5;
                    if (pos >= capacity) return 6;
                    out[pos++] = 16 * requests + answer;
                    break;
                }
                if ((uint64_t)q >= 4 || snapshot[q] != 2 || requests >= 4) return 7;
                snapshot[q] = (table >> q) & 1;
                ++requests;
            }
        }
    }
    return pos != 2304 || first != 3840;
}
