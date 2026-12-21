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

static Value property_range(PropertySpan code, PropertySpan name, PropertySpan field, Value kind) {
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
    cells[row.data + 5] = text(field.start, (uint32_t)(field.end - field.start));
    Value rows = reserve(ARRAY, 1);
    cells[rows.data] = row;
    Value input = reserve(OBJECT, 2);
    cells[input.data] = UCD_KEY("вид");
    cells[input.data + 1] = kind;
    cells[input.data + 2] = UCD_KEY("строки");
    cells[input.data + 3] = rows;
    return path(graph_main(input), (Value){0, 0, INT}, 0);
}

enum { PROPERTY_KINDS = 3, MAX_STRING_SCALARS = 64, PROPERTY_BLOCK = 256 };
typedef struct { uint32_t first, last, value; } PropertyRange;
typedef struct { uint32_t start, count; } PropertyRecord;
typedef struct { uint32_t block; PropertyRecord records[PROPERTY_KINDS]; } PropertyBlock;
static struct {
    PropertyBlock blocks[MAX_STRING_SCALARS];
    PropertyRange ranges[MAX_STRING_SCALARS * PROPERTY_KINDS * PROPERTY_BLOCK];
    uint32_t count, used, builds, hits;
} property_cache;

static Value property_kind(unsigned kind) {
    if (kind == 0) return UCD_KEY("GCB");
    if (kind == 1) return UCD_KEY("InCB");
    return kind == 2 ? UCD_KEY("ExtPict") : UCD_KEY("FCE");
}

static int property_number(Value value, unsigned kind) {
    if (kind >= 2) return value.kind == INT && value.data == 1 ? 1 : -1;
    if (value.kind != TEXT) return -1;
    return kind == 0 ? gcb_number(value) : incb_number(value);
}

static const unsigned char *separator(PropertySpan span, unsigned char byte) {
    const unsigned char *at = span.start;
    while (at < span.end && *at != byte) ++at;
    return at;
}

static int property_block_number(PropertySpan span) {
    uint32_t point = 0;
    if (span.end - span.start < 4 || span.end - span.start > 6) return -1;
    while (span.start < span.end) {
        unsigned char byte = *span.start++;
        if (byte >= '0' && byte <= '9') point = point * 16 + byte - '0';
        else if (byte >= 'A' && byte <= 'F') point = point * 16 + byte - 'A' + 10;
        else return -1;
    }
    return (int)(point / PROPERTY_BLOCK);
}

static uint64_t property_source_bytes;

static int build_property_record(PropertySpan source, unsigned kind, uint32_t block,
                                 PropertyRange *ranges, uint32_t capacity, uint32_t *count) {
    uint32_t used = 0;
    property_source_bytes += (uint64_t)(source.end - source.start);
    while (source.start < source.end) {
        const unsigned char *newline = separator(source, '\n');
        PropertySpan line = {source.start, newline};
        const unsigned char *comment = separator(line, '#');
        PropertySpan row = trim_property((PropertySpan){line.start, comment});
        source.start = newline == source.end ? newline : newline + 1;
        if (row.start == row.end) continue;
        const unsigned char *sep = separator(row, ';');
        if (sep == row.end) return 1;
        PropertySpan code = trim_property((PropertySpan){row.start, sep});
        const unsigned char *range_sep = separator(code, '.');
        int first_block = property_block_number((PropertySpan){code.start, range_sep});
        int last_block = first_block;
        if (range_sep < code.end) {
            if (code.end - range_sep < 3 || range_sep[1] != '.') return 1;
            last_block = property_block_number((PropertySpan){range_sep + 2, code.end});
        }
        if (first_block < 0 || last_block < first_block) return 1;
        if ((int)block < first_block || (int)block > last_block) continue;
        PropertySpan tail = {sep + 1, row.end};
        const unsigned char *field = separator(tail, ';');
        PropertySpan name = trim_property((PropertySpan){tail.start, field});
        PropertySpan value = trim_property((PropertySpan){field == tail.end ? field : field + 1, tail.end});
        const uint32_t mark = cursor;
        failed = 0;
        Value range = property_range(code, name, value, property_kind(kind));
        cursor = mark;
        if (failed) return 1;
        if (range.kind == NIL) continue;
        if (range.kind != ARRAY || range.count != 3) return 1;
        const Value *values = cells + range.data;
        if (values[0].kind != INT || values[1].kind != INT) return 1;
        const uint32_t first = (uint32_t)values[0].data, last = (uint32_t)values[1].data;
        if (first / PROPERTY_BLOCK > block || last / PROPERTY_BLOCK < block) continue;
        const int number = property_number(values[2], kind);
        if (number < 0 || used == capacity) return 1;
        uint32_t index = used++;
        while (index > 0 && ranges[index - 1].first > first) {
            ranges[index] = ranges[index - 1];
            --index;
        }
        ranges[index] = (PropertyRange){first, last, (uint32_t)number};
    }
    *count = used;
    return 0;
}

enum { PROPERTY_PAGE_BYTES = 4096, PROPERTY_UCD_VERSION = 0x110000 };
enum { UCD_COMPOSITION_PAGE = 4, UCD_EXPANSION_PAGE = 5 };
typedef struct {
    uint32_t version, block, kind, count;
    PropertyRange ranges[PROPERTY_BLOCK];
    unsigned char padding[PROPERTY_PAGE_BYTES - 4 * sizeof(uint32_t) -
                          PROPERTY_BLOCK * sizeof(PropertyRange)];
} PropertyPage;

_Static_assert(sizeof(PropertyPage) == PROPERTY_PAGE_BYTES, "UCD property page size");

static int build_property_page(PropertySpan source, unsigned kind, uint32_t block, PropertyPage *page) {
    for (uint32_t index = 0; index < PROPERTY_PAGE_BYTES; ++index)
        ((unsigned char *)page)[index] = 0;
    uint32_t count;
    if (kind >= PROPERTY_KINDS || block > 0x10ffff / PROPERTY_BLOCK ||
        build_property_record(source, kind, block, page->ranges, PROPERTY_BLOCK, &count))
        return 1;
    page->block = block;
    page->kind = kind;
    page->count = count;
    page->version = PROPERTY_UCD_VERSION;
    return 0;
}

static uint32_t property_page_builds, property_disk_hits;
static PropertyPage property_disk_pages[2 * PROPERTY_KINDS];
static uint32_t property_disk_page_count;

extern const PropertyPage *fuma_try_property_disk_page(unsigned kind, uint32_t block);
extern int fuma_publish_property_disk_page(const PropertyPage *page);
static unsigned property_disk_published, property_disk_enabled;
static uint32_t property_request_disk_block = UINT32_MAX;
static unsigned property_request_disk_published;

uint32_t fuma_property_disk_hits(void) { return property_disk_hits; }

int fuma_build_property_page(const unsigned char *start, const unsigned char *end,
                             unsigned kind, uint32_t block, PropertyPage *page) {
    if (property_disk_enabled) {
        const PropertyPage *cached = 0;
        for (uint32_t index = 0; index < property_disk_page_count; ++index) {
            const PropertyPage *candidate = &property_disk_pages[index];
            if (candidate->kind == kind && candidate->block == block) {
                cached = candidate;
                break;
            }
        }
        if (!cached) {
            const PropertyPage *candidate = fuma_try_property_disk_page(kind, block);
            if (candidate && candidate->version == PROPERTY_UCD_VERSION &&
                candidate->kind == kind && candidate->block == block &&
                candidate->count <= PROPERTY_BLOCK &&
                property_disk_page_count < sizeof(property_disk_pages) / sizeof(property_disk_pages[0])) {
                property_disk_pages[property_disk_page_count] = *candidate;
                cached = &property_disk_pages[property_disk_page_count++];
            }
        }
        if (cached) {
            *page = *cached;
            ++property_disk_hits;
            return 0;
        }
    }
    if (build_property_page((PropertySpan){start, end}, kind, block, page)) return 1;
    ++property_page_builds;
    if (property_disk_enabled && block == property_request_disk_block &&
        !(property_request_disk_published & (1U << kind))) {
        if (fuma_publish_property_disk_page(page)) return 1;
        property_request_disk_published |= 1U << kind;
    }
    if (property_disk_enabled && kind == 0 && block == 3 && !property_disk_published) {
        if (fuma_publish_property_disk_page(page)) return 1;
        property_disk_published = 1;
    }
    return 0;
}

extern const PropertyPage *fuma_fault_property_page(const unsigned char *start, const unsigned char *end,
                                                   unsigned kind, uint32_t block);

static int read_property_page(PropertySpan source, unsigned kind, uint32_t block,
                              PropertyRange *ranges, uint32_t capacity, uint32_t *count) {
    const PropertyPage *page = fuma_fault_property_page(source.start, source.end, kind, block);
    if (page->version != PROPERTY_UCD_VERSION || page->block != block ||
        page->kind != kind || page->count > capacity)
        return 1;
    for (uint32_t index = 0; index < page->count; ++index)
        ranges[index] = page->ranges[index];
    *count = page->count;
    return 0;
}

typedef int (*PropertyReader)(PropertySpan, unsigned, uint32_t, PropertyRange *, uint32_t, uint32_t *);

static int get_property_block(const PropertySpan *sources, uint32_t block, PropertyReader read_property) {
    for (uint32_t index = 0; index < property_cache.count; ++index) {
        if (property_cache.blocks[index].block == block) {
            ++property_cache.hits;
            return (int)index;
        }
    }
    if (property_cache.count == MAX_STRING_SCALARS) return -1;
    const uint32_t start = property_cache.used;
    PropertyBlock entry = {.block = block};
    for (unsigned kind = 0; kind < PROPERTY_KINDS; ++kind) {
        PropertyRecord *record = &entry.records[kind];
        record->start = property_cache.used;
        if (read_property(sources[kind], kind, block, property_cache.ranges + record->start,
                                  PROPERTY_BLOCK, &record->count) != 0) {
            property_cache.used = start;
            return -1;
        }
        property_cache.used += record->count;
    }
    ++property_cache.builds;
    const uint32_t index = property_cache.count++;
    property_cache.blocks[index] = entry;
    return (int)index;
}

static Value guest_int(uint32_t value) { return (Value){value, 0, INT}; }

typedef struct { uint32_t kind, block, sector, crc; } PropertyDiskSlot;

static Value property_disk_key(unsigned kind, uint32_t block) {
    // Блоки Unicode занимают меньше 2^13. Вид занимает старшие разряды ключа.
    return guest_int((kind << 13) | block);
}

static uint32_t select_property_disk_slot(const PropertyDiskSlot *catalog, uint32_t count,
                                        unsigned kind, uint32_t block) {
    if (count > 32 || (kind >= PROPERTY_KINDS && kind != UCD_COMPOSITION_PAGE && kind != UCD_EXPANSION_PAGE) ||
        block > 0x10ffff / PROPERTY_BLOCK)
        return 0;
    Value slots = reserve(ARRAY, count);
    for (uint32_t index = 0; index < count; ++index) {
        Value slot = reserve(OBJECT, 2);
        if (failed) return 0;
        cells[slot.data] = UCD_KEY("ключ");
        cells[slot.data + 1] = property_disk_key(catalog[index].kind, catalog[index].block);
        cells[slot.data + 2] = UCD_KEY("номер");
        cells[slot.data + 3] = guest_int(index + 1);
        cells[slots.data + index] = slot;
    }
    Value input = reserve(OBJECT, 2);
    if (failed) return 0;
    cells[input.data] = UCD_KEY("ключ");
    cells[input.data + 1] = property_disk_key(kind, block);
    cells[input.data + 2] = UCD_KEY("слоты");
    cells[input.data + 3] = slots;
    Value selected = path(catalog_main(input), UCD_KEY("номер"), 0);
    return !failed && selected.kind == INT && selected.data <= count ? (uint32_t)selected.data : 0;
}

uint32_t fuma_select_property_disk_slot(const PropertyDiskSlot *catalog, uint32_t count,
                                        unsigned kind, uint32_t block) {
    // Поиск может быть вызван промахом страницы посреди графемного потока.
    const uint32_t mark = cursor;
    const int prior_failure = failed;
    failed = 0;
    const uint32_t selected = select_property_disk_slot(catalog, count, kind, block);
    cursor = mark;
    failed = prior_failure;
    return selected;
}

static Value block_value(const PropertyBlock *block) {
    Value object = reserve(OBJECT, PROPERTY_KINDS);
    if (failed) return object;
    for (unsigned kind = 0; kind < PROPERTY_KINDS; ++kind) {
        PropertyRecord record = block->records[kind];
        Value ranges = reserve(ARRAY, record.count);
        if (failed) return ranges;
        for (uint32_t index = 0; index < record.count; ++index) {
            PropertyRange range = property_cache.ranges[record.start + index];
            Value triple = reserve(ARRAY, 3);
            if (failed) return triple;
            cells[triple.data] = guest_int(range.first);
            cells[triple.data + 1] = guest_int(range.last);
            cells[triple.data + 2] = guest_int(range.value);
            cells[ranges.data + index] = triple;
        }
        cells[object.data + 2 * kind] = property_kind(kind);
        cells[object.data + 2 * kind + 1] = ranges;
    }
    return object;
}

static Value segment_input(const PropertySpan *sources, const uint32_t *points, uint32_t count,
                           PropertyReader read_property, Value state, int final, int stream) {
    if (count > MAX_STRING_SCALARS) return invalid();
    uint32_t indexes[MAX_STRING_SCALARS], keys[MAX_STRING_SCALARS], blocks = 0;
    for (uint32_t index = 0; index < count; ++index) {
        if (points[index] > 0x10ffff || (points[index] >= 0xd800 && points[index] <= 0xdfff))
            return invalid();
        uint32_t block = points[index] / PROPERTY_BLOCK;
        uint32_t seen = 0;
        while (seen < blocks && keys[seen] != block) ++seen;
        if (seen == blocks) keys[blocks++] = block;
    }
    if (property_cache.count + blocks > MAX_STRING_SCALARS)
        property_cache.count = property_cache.used = 0;
    for (uint32_t index = 0; index < blocks; ++index) {
        const int found = get_property_block(sources, keys[index], read_property);
        if (found < 0) return invalid();
        indexes[index] = (uint32_t)found;
    }
    Value scalars = reserve(ARRAY, count);
    for (uint32_t index = 0; index < count; ++index) cells[scalars.data + index] = guest_int(points[index]);
    Value tables = reserve(OBJECT, blocks);
    for (uint32_t index = 0; index < blocks; ++index) {
        const PropertyBlock *block = property_cache.blocks + indexes[index];
        cells[tables.data + 2 * index] = decimal_text(guest_int(block->block));
        cells[tables.data + 2 * index + 1] = block_value(block);
        if (failed) return invalid();
    }
    Value input = reserve(OBJECT, stream ? 5 : 3);
    if (failed) return input;
    cells[input.data] = UCD_KEY("версия");
    cells[input.data + 1] = UCD_KEY("17.0.0");
    cells[input.data + 2] = UCD_KEY("скаляры");
    cells[input.data + 3] = scalars;
    cells[input.data + 4] = UCD_KEY("страницы");
    cells[input.data + 5] = tables;
    if (stream) {
        cells[input.data + 6] = UCD_KEY("состояние");
        cells[input.data + 7] = state;
        cells[input.data + 8] = UCD_KEY("конец");
        cells[input.data + 9] = (Value){final, 0, BOOL};
    }
    return input;
}

static Value segment_string(const PropertySpan *sources, const uint32_t *points, uint32_t count,
                            PropertyReader read_property) {
    cursor = 0;
    failed = 0;
    Value input = segment_input(sources, points, count, read_property, (Value){0}, 0, 0);
    return failed ? input : segment_main(input);
}

typedef struct {
    uint32_t previous, next, delete_end;
} GraphemeEditBounds;

// Выход не меняется при отказе. Смещения относятся к тому же тексту,
// который сегментировал граф, и выражены в байтах UTF-8.
typedef struct {
    GraphemeEditBounds bounds;
    uint32_t previous;
    uint64_t boundaries;
    int found_delete_end;
    const uint32_t *requests;
    uint32_t *answers, requested, answered;
    int to_index;
    uint32_t first;
} EditScan;

static int scan_boundaries(Value offsets, uint32_t position, EditScan *scan) {
    if (failed || offsets.kind != ARRAY) return 1;
    for (uint32_t i = 0; i < offsets.count; ++i) {
        const Value item = cells[offsets.data + i];
        if (item.kind != INT || item.data < 0 || item.data > UINT32_MAX) return 1;
        const uint32_t offset = (uint32_t)item.data;
        if (scan->boundaries ? offset <= scan->previous : offset != 0) return 1;
        while (scan->answered < scan->requested &&
               (scan->requests ? scan->requests[scan->answered] : scan->first + scan->answered) <= (scan->to_index ? offset : scan->boundaries)) {
            if (scan->boundaries > UINT32_MAX) return 1;
            scan->answers[scan->answered++] = scan->to_index ? (uint32_t)scan->boundaries : offset;
        }
        if (offset < position) scan->bounds.previous = offset;
        if (!scan->found_delete_end && offset >= position) {
            scan->bounds.delete_end = offset;
            scan->found_delete_end = 1;
        }
        if (offset > position && scan->bounds.next == position) scan->bounds.next = offset;
        scan->previous = offset;
        ++scan->boundaries;
    }
    return 0;
}

static int edit_bounds_from_offsets(Value offsets, const uint32_t *points, uint32_t count,
                                    uint32_t position, GraphemeEditBounds *output) {
    uint32_t scalar_offset = 0;
    for (uint32_t i = 0; i < count && scalar_offset < position; ++i) {
        const uint32_t point = points[i];
        scalar_offset += 1 + (point >= 0x80) + (point >= 0x800) + (point >= 0x10000);
    }
    if (scalar_offset != position) return 1;
    if (failed || offsets.kind != ARRAY || offsets.count == 0) return 1;
    EditScan scan = {.bounds = {position, position, position}};
    if (scan_boundaries(offsets, position, &scan) || position > scan.previous) return 1;
    *output = scan.bounds;
    return 0;
}

static int segment_edit_bounds(const PropertySpan *sources, const uint32_t *points, uint32_t count,
                               PropertyReader read_property, uint32_t position, GraphemeEditBounds *output) {
    Value segmented = segment_string(sources, points, count, read_property);
    if (failed || segmented.kind != OBJECT) return 1;
    return edit_bounds_from_offsets(path(segmented, UCD_KEY("границы-utf8"), 0),
                                    points, count, position, output);
}

static Value decode_string_block(const unsigned char *bytes, uint32_t length) {
    Value input = reserve(OBJECT, 2);
    cells[input.data] = UCD_KEY("длина");
    cells[input.data + 1] = guest_int(length);
    cells[input.data + 2] = UCD_KEY("байты");
    cells[input.data + 3] = property_bytes((PropertySpan){bytes, bytes + length});
    return utf8_main(input);
}

static Value decode_string_bytes(const unsigned char *bytes, uint32_t length) {
    cursor = 0;
    failed = 0;
    return decode_string_block(bytes, length);
}

enum { MAX_EDIT_BYTES = 254 };

static Value segment_long_offsets(const PropertySpan *sources, const uint32_t *points,
                                  uint32_t count, PropertyReader read_property) {
    cursor = 0;
    failed = 0;
    Value state = {0, 0, NIL};
    Value offsets = reserve(ARRAY, count + 1);
    uint32_t used = 0;
    for (uint32_t start = 0; start < count;) {
        const uint32_t block = count - start > MAX_STRING_SCALARS ? MAX_STRING_SCALARS : count - start;
        Value input = segment_input(sources, points + start, block, read_property,
                                    state, start + block == count, 1);
        if (failed) return invalid();
        Value result = segment_stream_main(input);
        state = path(result, UCD_KEY("состояние"), 0);
        Value boundaries = path(result, UCD_KEY("границы-utf8"), 0);
        if (failed || boundaries.kind != ARRAY || boundaries.count > offsets.count - used) return invalid();
        for (uint32_t i = 0; i < boundaries.count; ++i)
            cells[offsets.data + used++] = cells[boundaries.data + i];
        start += block;
    }
    offsets.count = used;
    return offsets;
}

static int decode_editor_block(const unsigned char *bytes, uint32_t length, uint32_t *offset,
                               uint32_t *points, uint32_t *count) {
    uint32_t start = *offset;
    uint32_t end = length - start > MAX_STRING_SCALARS ? start + MAX_STRING_SCALARS : length;
    while (end < length && end > start && (bytes[end] & 0xc0) == 0x80) --end;
    if (end == start) return 1;
    uint32_t mark = cursor;
    Value decoded = decode_string_block(bytes + start, end - start);
    Value scalars = path(decoded, UCD_KEY("скаляры"), 0);
    if (failed || scalars.kind != ARRAY || scalars.count > end - start) return 1;
    for (uint32_t i = 0; i < scalars.count; ++i) {
        Value point = path(cells[scalars.data + i], guest_int(0), 0);
        if (failed || point.kind != INT) return 1;
        points[i] = (uint32_t)point.data;
    }
    cursor = mark;
    *offset = end;
    *count = scalars.count;
    return 0;
}

static int decode_editor_points(const unsigned char *bytes, uint32_t length,
                                uint32_t *points, uint32_t *output_count) {
    if (length > MAX_EDIT_BYTES) return 1;
    cursor = 0;
    failed = 0;
    uint32_t count = 0, offset = 0;
    while (offset < length) {
        uint32_t size;
        if (decode_editor_block(bytes, length, &offset, points + count, &size)) return 1;
        count += size;
    }
    *output_count = count;
    return 0;
}

static Value editor_offsets(const PropertySpan *sources, const uint32_t *points,
                            uint32_t count, PropertyReader read_property) {
    if (count > MAX_STRING_SCALARS)
        return segment_long_offsets(sources, points, count, read_property);
    Value segmented = segment_string(sources, points, count, read_property);
    if (failed || segmented.kind != OBJECT) return invalid();
    return path(segmented, UCD_KEY("границы-utf8"), 0);
}

// Состояние графа версии 1 содержит скаляры, постоянные строки и пару координат.
// Между вызовами декодер переиспользует всю арену.
static int stream_edit_bytes(const PropertySpan *sources, const unsigned char *bytes,
                             uint32_t length, PropertyReader read_property, uint32_t position,
                             GraphemeEditBounds *output, uint32_t *count_out, EditScan scan) {
    if (position > length || (position < length && (bytes[position] & 0xc0) == 0x80)) return 1;
    Value saved[22], state = {0, 0, NIL};
    uint32_t used = 0;
    uint32_t end = 0;
    while (end < length) {
        uint32_t points[MAX_STRING_SCALARS], count;
        cursor = 0;
        failed = 0;
        if (decode_editor_block(bytes, length, &end, points, &count)) return 1;
        cursor = used;
        for (uint32_t n = 0; n < used; ++n) cells[n] = saved[n];
        Value input = segment_input(sources, points, count, read_property, state, end == length, 1);
        if (failed) return 1;
        Value result = segment_stream_main(input);
        if (scan_boundaries(path(result, UCD_KEY("границы-utf8"), 0), position, &scan)) return 1;
        if (end == length) break;
        state = path(result, UCD_KEY("состояние"), 0);
        if (failed || state.kind != OBJECT || state.count != 10) return 1;
        used = 2 * state.count;
        for (uint32_t n = 0; n < 2 * state.count; ++n) {
            Value value = cells[state.data + n];
            if (value.kind == ARRAY) {
                if (value.count != 2 || used != 20) return 1;
                saved[20] = cells[value.data];
                saved[21] = cells[value.data + 1];
                value.data = 20;
                used = 22;
            } else if (value.kind > TEXT) return 1;
            saved[n] = value;
        }
        state.data = 0;
    }
    if (!scan.boundaries || scan.previous != length || scan.answered != scan.requested) return 1;
    if (count_out) {
        if (scan.boundaries > UINT32_MAX) return 1;
        *count_out = (uint32_t)scan.boundaries;
    }
    if (output) *output = scan.bounds;
    return 0;
}

static int segment_edit_bytes(const PropertySpan *sources, const unsigned char *bytes,
                              uint32_t length, PropertyReader read_property, uint32_t position,
                              GraphemeEditBounds *output) {
    uint32_t points[MAX_EDIT_BYTES], count;
    if (length > MAX_EDIT_BYTES) return stream_edit_bytes(sources, bytes, length, read_property, position, output, 0,
        (EditScan){.bounds = {position, position, position}});
    if (position > length || decode_editor_points(bytes, length, points, &count)) return 1;
    Value offsets = editor_offsets(sources, points, count, read_property);
    return edit_bounds_from_offsets(offsets, points, count, position, output);
}

static void select_editor_sources(const PropertySpan *sources) {
    static PropertySpan prior[PROPERTY_KINDS];
    for (unsigned kind = 0; kind < PROPERTY_KINDS; ++kind) {
        if (sources[kind].start != prior[kind].start || sources[kind].end != prior[kind].end) {
            property_cache.count = property_cache.used = 0;
            break;
        }
    }
    for (unsigned kind = 0; kind < PROPERTY_KINDS; ++kind) prior[kind] = sources[kind];
}

// Диапазоны источника неизменяемы в течение жизни образа.
int fuma_editor_grapheme_bounds(const PropertySpan *sources, const unsigned char *bytes,
                               uint32_t length, uint32_t position, GraphemeEditBounds *output) {
    select_editor_sources(sources);
    return segment_edit_bytes(sources, bytes, length, build_property_record, position, output);
}

// Публикует полный ряд границ UTF-8 после успешной сегментации.
int fuma_editor_grapheme_offsets(const PropertySpan *sources, const unsigned char *bytes,
                                uint32_t length, uint32_t *output, uint32_t capacity,
                                uint32_t *output_count) {
    uint32_t points[MAX_EDIT_BYTES], count;
    select_editor_sources(sources);
    // Без буфера нужен только счёт границ, включая начальную и конечную.
    if (!output && length > MAX_EDIT_BYTES)
        return stream_edit_bytes(sources, bytes, length, build_property_record, 0, 0, output_count, (EditScan){0});
    if (decode_editor_points(bytes, length, points, &count)) return 1;
    Value offsets = editor_offsets(sources, points, count, build_property_record);
    if (failed || offsets.kind != ARRAY || offsets.count == 0 || (output && offsets.count > capacity)) return 1;
    uint32_t previous = 0;
    for (uint32_t i = 0; i < offsets.count; ++i) {
        Value item = cells[offsets.data + i];
        if (item.kind != INT || item.data < 0 || item.data > length ||
            (i == 0 ? item.data != 0 : item.data <= previous))
            return 1;
        previous = (uint32_t)item.data;
    }
    if (previous != length) return 1;
    for (uint32_t i = 0; output && i < offsets.count; ++i)
        output[i] = (uint32_t)cells[offsets.data + i].data;
    *output_count = offsets.count;
    return 0;
}

#include "разметка-холста.h"

// Рабочее окно поиска принадлежит вызывающему и отбрасывается при отказе.
int fuma_editor_window(const PropertySpan *sources, const unsigned char *bytes,
                       uint32_t length, uint32_t first, uint32_t size, uint32_t *offsets) {
    if (!size || first > UINT32_MAX - (size - 1)) return 1;
    select_editor_sources(sources);
    EditScan scan = {.answers = offsets, .requested = size, .first = first};
    return stream_edit_bytes(sources, bytes, length, build_property_record, 0, 0, 0, scan);
}
// Упорядоченные номера границ переводятся в байты, байты округляются вправо.
// До успешного возврата рабочие ответы остаются внутри адаптера.
int fuma_editor_project(const PropertySpan *sources, const unsigned char *bytes,
                        uint32_t length, int to_index, const uint32_t *requests,
                        uint32_t size, uint32_t *answers) {
    if (!size || size > 3) return 1;
    for (uint32_t i = 1; i < size; ++i) if (requests[i] < requests[i - 1]) return 1;
    uint32_t local[3];
    EditScan scan = {.requests = requests, .answers = local, .requested = size, .to_index = to_index};
    select_editor_sources(sources);
    if (length > MAX_EDIT_BYTES) {
        if (stream_edit_bytes(sources, bytes, length, build_property_record, 0, 0, 0, scan)) return 1;
    } else {
        uint32_t points[MAX_EDIT_BYTES], count;
        if (decode_editor_points(bytes, length, points, &count)) return 1;
        Value offsets = editor_offsets(sources, points, count, build_property_record);
        if (scan_boundaries(offsets, 0, &scan) || !scan.boundaries || scan.previous != length ||
            scan.answered != size) return 1;
    }
    for (uint32_t i = 0; i < size; ++i) answers[i] = local[i];
    return 0;
}

#ifdef FUMA_A64_EDITOR_GRAPHEMES
#include "формы-листа.h"
#endif

// Координаты относятся к сетке растрового редактора. Щелчок по правой
// половине ячейки ставит каретку после знака.
int fuma_editor_click(const PropertySpan *sources, const unsigned char *bytes,
                      uint32_t length, uint32_t x, uint32_t y, uint32_t *output) {
    if (x >= SHEET_TEXT_FRAME_WIDTH || y >= SHEET_TEXT_FRAME_HEIGHT)
        return 1;
#ifdef FUMA_SHEET_LATN
    SheetForms projection;
    int projected = !project_sheet(sources, bytes, length, &projection);
    if (projected) {
        bytes = projection.record + 1;
        length = projection.record[0];
    }
#endif
    const uint32_t row = y < SHEET_TEXT_Y ? 0 : (y - SHEET_TEXT_Y) / SHEET_TEXT_LINE_HEIGHT;
    const uint32_t column = x <= SHEET_TEXT_X ? 0 :
        (x - SHEET_TEXT_X + SHEET_TEXT_CELL_WIDTH / 2) / SHEET_TEXT_CELL_WIDTH;
    const uint32_t columns = (SHEET_TEXT_FRAME_WIDTH - SHEET_TEXT_X) / SHEET_TEXT_CELL_WIDTH;
    uint32_t position = 0, current_row = 0, current_column = 0;
    while (position < length) {
        const unsigned char first = bytes[position];
        if (first != '\n' && current_column == columns) {
            if (current_row == row) break;
            ++current_row;
            current_column = 0;
        }
        if (current_row == row && (current_column >= column || first == '\n')) break;
        ++position;
        while (position < length && (bytes[position] & 0xc0) == 0x80) ++position;
        if (first == '\n') {
            ++current_row;
            current_column = 0;
        } else {
            ++current_column;
        }
    }

    GraphemeEditBounds bounds;
    uint32_t before, after;
#ifdef FUMA_SHEET_LATN
    if (projected) {
        uint32_t i = 0;
        while (i + 1 < projection.count && projection.visual[i+1] <= position) ++i;
        uint32_t j = i + 1 < projection.count ? i + 1 : i;
        bounds.previous = projection.visual[i];
        bounds.delete_end = projection.visual[j];
        before = projection.source[i];
        after = projection.source[j];
    } else
#endif
    {
        if (fuma_editor_grapheme_bounds(sources, bytes, length, position, &bounds)) return 1;
        before = bounds.previous;
        after = bounds.delete_end;
    }
    // Внутренний стык скаляров принадлежит одной графеме. Выбираем
    // ближайшую её границу в знакоместах, при равенстве — начало.
    uint32_t left = 0, right = 0;
    for (uint32_t i = bounds.previous; i < bounds.delete_end; ++i) {
        if ((bytes[i] & 0xc0) == 0x80) continue;
        if (i < position) ++left;
        else ++right;
    }
    *output = right && left <= right ? before : after;
    return 0;
}

static int one_cluster(Value result, uint32_t points, uint32_t bytes) {
    if (failed || result.kind != OBJECT) return 0;
    Value scalars = path(result, UCD_KEY("границы"), 0);
    Value utf8 = path(result, UCD_KEY("границы-utf8"), 0);
    return !failed && scalars.kind == ARRAY && scalars.count == 2 &&
        utf8.kind == ARRAY && utf8.count == 2 &&
        equal(cells[scalars.data], guest_int(0)) && equal(cells[scalars.data + 1], guest_int(points)) &&
        equal(cells[utf8.data], guest_int(0)) && equal(cells[utf8.data + 1], guest_int(bytes));
}

static int check_property_pages(const PropertySpan *sources) {

    for (uint32_t index = 0; index < property_cache.count; ++index) {
        const PropertyBlock *block = property_cache.blocks + index;
        for (unsigned kind = 0; kind < PROPERTY_KINDS; ++kind) {
            const PropertyRecord record = block->records[kind];
            const PropertyPage *page = fuma_fault_property_page(sources[kind].start, sources[kind].end,
                                                               kind, block->block);
            if (page->version != PROPERTY_UCD_VERSION || page->block != block->block ||
                page->kind != kind || page->count != record.count)
                return 1;
            const unsigned char *expected = (const unsigned char *)(property_cache.ranges + record.start);
            const unsigned char *actual = (const unsigned char *)page->ranges;
            const uint32_t bytes = record.count * sizeof(PropertyRange);
            for (uint32_t offset = 0; offset < bytes; ++offset)
                if (actual[offset] != expected[offset]) return 1;
            for (uint32_t offset = bytes; offset < PROPERTY_PAGE_BYTES - 4 * sizeof(uint32_t); ++offset)
                if (actual[offset] != 0) return 1;
        }
    }
    static PropertyPage rejected;
    return build_property_page(sources[0], PROPERTY_KINDS, 0, &rejected) && rejected.version == 0 ? 0 : 1;
}

typedef struct { uint64_t ticks, source_bytes, blocks, frames, disk_hits; } PropertyMeasurement;
typedef struct {
    uint64_t magic, frequency;
    PropertyMeasurement phases[2][3];
    unsigned char padding[512 - 2 * sizeof(uint64_t) - 6 * sizeof(PropertyMeasurement)];
} PropertyMeasurements;

_Static_assert(sizeof(PropertyMeasurements) == 512, "UCD measurements sector size");
static PropertyMeasurements property_measurements;

const PropertyMeasurements *fuma_property_measurements(void) { return &property_measurements; }

static uint64_t property_counter(void) {
#ifdef FUMA_HOSTED_CLOCK
    struct timespec time;
    if (clock_gettime(CLOCK_MONOTONIC, &time)) return 0;
    return (uint64_t)time.tv_sec * 1000000000 + (uint64_t)time.tv_nsec;
#else
    uint64_t value;
#ifdef __riscv
    __asm__ volatile ("rdtime %0" : "=r"(value) :: "memory");
#elif defined(__aarch64__)
    __asm__ volatile ("isb; mrs %0, CNTVCT_EL0" : "=r"(value) :: "memory");
#elif defined(__x86_64__)
    uint32_t low, high;
    __asm__ volatile ("lfence; rdtsc" : "=a"(low), "=d"(high) :: "memory");
    value = ((uint64_t)high << 32) | low;
#else
#error Unsupported guest counter
#endif
    return value;
#endif
}

static int measure_ring(const PropertySpan *sources, const uint32_t *ring, PropertyReader read_property,
                        PropertyMeasurement *measurement) {
    const uint64_t source_bytes = property_source_bytes;
    const uint32_t blocks = property_cache.builds, frames = property_page_builds, hits = property_disk_hits;
    const uint64_t started = property_counter();
    const Value result = segment_string(sources, ring, 2, read_property);
    const uint64_t elapsed = property_counter() - started;
    *measurement = (PropertyMeasurement){elapsed, property_source_bytes - source_bytes,
        property_cache.builds - blocks, property_page_builds - frames, property_disk_hits - hits};
    return one_cluster(result, 2, 3) && elapsed != 0;
}

static int check_segment_requests(const PropertySpan *sources, PropertyReader read_property,
                                  uint32_t frames_per_block) {
    const uint32_t ring[] = {0x0041, 0x030a};
    const uint32_t emoji[] = {0x1f469, 0x200d, 0x1f4bb};
    const uint32_t indic[] = {0x0915, 0x094d, 0x0915};
    property_cache.count = property_cache.used = property_cache.builds = property_cache.hits = 0;
    property_page_builds = 0;
    const uint32_t initial_disk_hits = property_disk_hits;
    PropertyMeasurement *phases = property_measurements.phases[frames_per_block != 0];
    if (!measure_ring(sources, ring, read_property, &phases[0]) ||
        property_cache.builds != 2 || property_cache.hits != 0 || property_page_builds + property_disk_hits - initial_disk_hits != 2 * frames_per_block) return 1;
    if (!measure_ring(sources, ring, read_property, &phases[1]) ||
        property_cache.builds != 2 || property_cache.hits != 2 || property_page_builds + property_disk_hits - initial_disk_hits != property_cache.builds * frames_per_block) return 1;
    property_cache.count = property_cache.used = 0;
    if (!measure_ring(sources, ring, read_property, &phases[2]) ||
        property_cache.builds != 4 || property_cache.hits != 2) return 1;
    if (!one_cluster(segment_string(sources, emoji, 3, read_property), 3, 11) ||
        !one_cluster(segment_string(sources, indic, 3, read_property), 3, 9)) return 1;
    if (property_cache.builds != 7 || property_page_builds + property_disk_hits - initial_disk_hits != 7 * frames_per_block) return 1;
    const uint32_t clusters[] = {0x0041, 0x030a, 0x0042};
    GraphemeEditBounds edit;
    if (segment_edit_bounds(sources, clusters, 3, read_property, 3, &edit) ||
        edit.previous != 0 || edit.next != 4 || edit.delete_end != 3 ||
        segment_edit_bounds(sources, clusters, 3, read_property, 1, &edit) ||
        edit.previous != 0 || edit.next != 3 || edit.delete_end != 3 ||
        !segment_edit_bounds(sources, clusters, 3, read_property, 2, &edit) ||
        !segment_edit_bounds(sources, clusters, 3, read_property, 5, &edit) ||
        edit.previous != 0 || edit.next != 3 || edit.delete_end != 3)
        return 1;
    unsigned char long_cluster[66];
    long_cluster[0] = 'A';
    for (uint32_t i = 1; i < 65; i += 2) {
        long_cluster[i] = 0xcc;
        long_cluster[i + 1] = 0x8a;
    }
    long_cluster[65] = 'B';
    if (segment_edit_bytes(sources, long_cluster, sizeof(long_cluster), read_property, 63, &edit) ||
        edit.previous != 0 || edit.next != 65 || edit.delete_end != 65 ||
        !segment_edit_bytes(sources, long_cluster, sizeof(long_cluster), read_property, 64, &edit) ||
        edit.previous != 0 || edit.next != 65 || edit.delete_end != 65)
        return 1;
    unsigned char full_strip[MAX_EDIT_BYTES];
    for (uint32_t i = 0; i < sizeof(full_strip); ++i) full_strip[i] = 'A';
    full_strip[64] = 0xcc;
    full_strip[65] = 0x8a;
    if (segment_edit_bytes(sources, full_strip, sizeof(full_strip), read_property, 64, &edit) ||
        edit.previous != 63 || edit.next != 66 || edit.delete_end != 66 ||
        segment_edit_bytes(sources, full_strip, sizeof(full_strip), read_property, 254, &edit) ||
        edit.previous != 253 || edit.next != 254 || edit.delete_end != 254)
        return 1;
    unsigned char document[516];
    for (uint32_t i = 0; i < sizeof(document); ++i) document[i] = 'A';
    for (uint32_t i = 254; i < 514; i += 2) {
        document[i] = 0xcc;
        document[i + 1] = 0x8a;
    }
    if (segment_edit_bytes(sources, document, sizeof(document), read_property, 256, &edit) ||
        edit.previous != 253 || edit.next != 514 || edit.delete_end != 514 ||
        !segment_edit_bytes(sources, document, sizeof(document), read_property, 255, &edit) ||
        segment_edit_bytes(sources, document, sizeof(document), read_property, 514, &edit) ||
        edit.previous != 253 || edit.next != 515 || edit.delete_end != 514)
        return 1;
    // Пятая и шестая строки пересекают одну графему за пределом первого блока.
    uint32_t hit = 0;
    if (read_property == build_property_record &&
        (fuma_editor_click(sources, document, sizeof(document), SHEET_TEXT_X,
                           SHEET_TEXT_Y + 4 * SHEET_TEXT_LINE_HEIGHT, &hit) || hit != 253 ||
         fuma_editor_click(sources, document, sizeof(document), SHEET_TEXT_X,
                           SHEET_TEXT_Y + 5 * SHEET_TEXT_LINE_HEIGHT, &hit) || hit != 514)) return 1;
    if (read_property == build_property_record) {
        const uint32_t indices[] = {253, 254, 256}, targets[] = {254, 514, 515};
        uint32_t projected[3];
        if (fuma_editor_project(sources, document, sizeof(document), 0, indices, 3, projected) ||
            projected[0] != 253 || projected[1] != 514 || projected[2] != 516 ||
            fuma_editor_project(sources, document, sizeof(document), 1, targets, 3, projected) ||
            projected[0] != 254 || projected[1] != 254 || projected[2] != 255 ||
            !fuma_editor_project(sources, document, sizeof(document), 0, targets, 3, projected) ||
            projected[0] != 254 || projected[1] != 254 || projected[2] != 255) return 1;
    }
    uint32_t total = 0;
    if (read_property == build_property_record &&
        (fuma_editor_grapheme_offsets(sources, document, sizeof(document), 0, 0, &total) || total != 257))
        return 1;
    document[515] = 0xff;
    total = 77;
    if (read_property == build_property_record &&
        (!fuma_editor_grapheme_offsets(sources, document, sizeof(document), 0, 0, &total) || total != 77))
        return 1;
    if (read_property == build_property_record &&
        (!fuma_editor_click(sources, document, sizeof(document), SHEET_TEXT_X, SHEET_TEXT_Y, &hit) ||
         hit != 514)) return 1;
    if (!segment_edit_bytes(sources, document, sizeof(document), read_property, 1, &edit))
        return 1;
    long_cluster[64] = 'x';
    if (!segment_edit_bytes(sources, long_cluster, sizeof(long_cluster), read_property, 63, &edit))
        return 1;
    return 0;
}

int fuma_check_graphemes(const unsigned char *gcb_source, uint32_t gcb_length,
                         const unsigned char *incb_source, uint32_t incb_length,
                         const unsigned char *emoji_source, uint32_t emoji_length) {
    property_measurements.magic = 0x31304d4455435546; // FUCUDM01
#if defined(FUMA_HOSTED_CLOCK)
    property_measurements.frequency = 1000000000;
#elif defined(__aarch64__)
    __asm__ volatile ("mrs %0, CNTFRQ_EL0" : "=r"(property_measurements.frequency));
#endif
    const PropertySpan sources[] = {{gcb_source,gcb_source + gcb_length},
        {incb_source,incb_source + incb_length}, {emoji_source,emoji_source + emoji_length}};
    if (check_segment_requests(sources, build_property_record, 0) || check_property_pages(sources))
        return 1;
    property_disk_enabled = 1;
    if (check_segment_requests(sources, read_property_page, PROPERTY_KINDS)) return 1;
    const unsigned char bytes[] = {'A', 0xcc, 0x8a, 'B'};
    GraphemeEditBounds edit;
    uint32_t offsets[4] = {99, 99, 99, 99}, count = 77;
    if (!fuma_editor_grapheme_offsets(sources, bytes, sizeof(bytes), offsets, 2, &count) ||
        count != 77 || offsets[0] != 99 || offsets[1] != 99 ||
        fuma_editor_grapheme_offsets(sources, bytes, sizeof(bytes), offsets, 4, &count) ||
        count != 3 || offsets[0] != 0 || offsets[1] != 3 || offsets[2] != 4 || offsets[3] != 99)
        return 1;
    if (fuma_editor_grapheme_offsets(sources, bytes, 0, offsets, 4, &count) ||
        count != 1 || offsets[0] != 0)
        return 1;
    unsigned char strip[MAX_EDIT_BYTES];
    uint32_t full[MAX_EDIT_BYTES + 1];
    for (uint32_t i = 0; i < MAX_EDIT_BYTES; ++i) strip[i] = 'x';
    if (fuma_editor_grapheme_offsets(sources, strip, sizeof(strip), full, MAX_EDIT_BYTES + 1, &count) ||
        count != MAX_EDIT_BYTES + 1)
        return 1;
    for (uint32_t i = 0; i < count; ++i)
        if (full[i] != i) return 1;

    return fuma_editor_grapheme_bounds(sources, bytes, sizeof(bytes), 1, &edit) ||
        edit.previous != 0 || edit.next != 3 || edit.delete_end != 3;
}

#include "нормализация-из-журнала-a64.h"
