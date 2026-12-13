// Контрольный алгоритм из c24020447.
static int baseline(const unsigned char *a, uint32_t n, const unsigned char *b, uint32_t m, uint32_t out[3]) {
    uint32_t l = 0, r = n, stop = m;
    while (l < n && l < m && a[l] == b[l]) ++l;
    while (r > l && stop > l && a[r-1] == b[stop-1]) { --r; --stop; }
    out[0] = l; out[1] = r; out[2] = stop;
    return 0;
}
