typedef struct { const unsigned char *start, *end; } PropertySpan;
#define UCD_KEY(name) text(name, sizeof(name) - 1)

static PropertySpan trim_property(PropertySpan span) {
    while (span.start < span.end && (*span.start == ' ' || *span.start == '\t')) ++span.start;
    while (span.start < span.end && (span.end[-1] == ' ' || span.end[-1] == '\t')) --span.end;
    return span;
}

static Value property_bytes(PropertySpan span) {
    Value bytes = reserve(ARRAY, (uint32_t)(span.end - span.start));
    if (failed) return bytes;
    for (uint32_t i = 0; i < bytes.count; ++i)
        cells[bytes.data + i] = (Value){span.start[i], 0, INT};
    return bytes;
}

static Value property_range(PropertySpan code, PropertySpan name) {
    const unsigned char *split = code.start;
    while (split < code.end && *split != '.') ++split;
    PropertySpan first = {code.start, split};
    PropertySpan last = first;
    if (split != code.end) {
        if (code.end - split < 3 || split[1] != '.') return invalid();
        last = (PropertySpan){split + 2, code.end};
    }
    Value limits = reserve(ARRAY, 2);
    cells[limits.data] = property_bytes(first);
    cells[limits.data + 1] = property_bytes(last);
    Value row = reserve(OBJECT, 3);
    cells[row.data] = UCD_KEY("границы");
    cells[row.data + 1] = limits;
    cells[row.data + 2] = UCD_KEY("имя");
    cells[row.data + 3] = text(name.start, (uint32_t)(name.end - name.start));
    cells[row.data + 4] = UCD_KEY("значение");
    cells[row.data + 5] = UCD_KEY("");
    Value rows = reserve(ARRAY, 1);
    cells[rows.data] = row;
    Value input = reserve(OBJECT, 2);
    cells[input.data] = UCD_KEY("вид");
    cells[input.data + 1] = UCD_KEY("GCB");
    cells[input.data + 2] = UCD_KEY("строки");
    cells[input.data + 3] = rows;
    return path(graph_main(input), (Value){0, 0, INT}, 0);
}

typedef struct {
    int ready;
    uint32_t point;
    Value property;
    uint32_t builds, hits;
} PropertyCache;

static int request_gcb(PropertyCache *cache, const unsigned char *source, uint32_t length,
                       uint32_t point, Value *property) {
    if (cache->ready && cache->point == point) {
        ++cache->hits;
        *property = cache->property;
        return 0;
    }
    const unsigned char *end = source + length;
    Value found = UCD_KEY("Other");
    while (source < end) {
        const unsigned char *start = source;
        while (source < end && *source != '\n') ++source;
        const unsigned char *stop = start;
        while (stop < source && *stop != '#') ++stop;
        PropertySpan row = trim_property((PropertySpan){start, stop});
        if (source < end) ++source;
        if (row.start == row.end) continue;
        const unsigned char *sep = row.start;
        while (sep < row.end && *sep != ';') ++sep;
        if (sep == row.end) return 1;
        cursor = 0;
        failed = 0;
        Value range = property_range(trim_property((PropertySpan){row.start, sep}),
                                     trim_property((PropertySpan){sep + 1, row.end}));
        if (failed || range.kind != ARRAY || range.count != 3) return 1;
        if (cells[range.data].data <= point && point <= cells[range.data + 1].data) {
            found = cells[range.data + 2];
            break;
        }
    }
    // Имена значений GCB — неизменяемые строки выпущенного графа.
    cache->point = point;
    cache->property = found;
    cache->ready = 1;
    ++cache->builds;
    *property = found;
    return 0;
}

int fuma_check_gcb(const unsigned char *source, uint32_t length) {
    PropertyCache cache = {0};
    Value property;
    for (unsigned attempt = 0; attempt < 3; ++attempt) {
        if (attempt == 2) cache.ready = 0;
        if (request_gcb(&cache, source, length, 0x030a, &property) != 0 ||
            property.kind != TEXT || !same_text(property, UCD_KEY("Extend"))) return 1;
    }
    if (request_gcb(&cache, source, length, 0x0041, &property) != 0 ||
        property.kind != TEXT || !same_text(property, UCD_KEY("Other"))) return 1;
    return cache.builds == 3 && cache.hits == 1 ? 0 : 1;
}
