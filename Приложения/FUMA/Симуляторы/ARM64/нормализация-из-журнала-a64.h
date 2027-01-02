static Value journal_normalization_tokens(PropertySpan field) {
    PropertySpan tokens[19];
    uint32_t count = 0;
    while (field.start < field.end) {
        if (count == 19) return invalid();
        const unsigned char *end = separator(field, ' ');
        tokens[count++] = (PropertySpan){field.start, end};
        field.start = end == field.end ? end : end + 1;
    }
    Value result = reserve(ARRAY, count);
    for (uint32_t index = 0; index < count; ++index) {
        Value token = reserve(OBJECT, 2);
        if (failed) return invalid();
        cells[token.data] = UCD_KEY("текст");
        cells[token.data + 1] = text(tokens[index].start, (uint32_t)(tokens[index].end - tokens[index].start));
        cells[token.data + 2] = UCD_KEY("байты");
        cells[token.data + 3] = property_bytes(tokens[index]);
        cells[result.data + index] = token;
    }
    return result;
}

typedef struct { PropertySpan code, ccc, decomposition; } JournalNormalizationRow;

static int journal_next_normalization_row(PropertySpan *source, JournalNormalizationRow *result) {
    const unsigned char *end = separator(*source, '\n');
    PropertySpan row = {source->start, end};
    source->start = end == source->end ? end : end + 1;
    PropertySpan fields[6];
    for (unsigned index = 0; index < 6; ++index) {
        const unsigned char *field_end = separator(row, ';');
        if (field_end == row.end) return 1;
        fields[index] = (PropertySpan){row.start, field_end};
        row.start = field_end + 1;
    }
    *result = (JournalNormalizationRow){fields[0], fields[3], fields[5]};
    return 0;
}

static int journal_matches_pair(PropertySpan parts, Value first, Value second) {
    const unsigned char *split = separator(parts, ' ');
    return split != parts.end &&
        same_text(text(parts.start, (uint32_t)(split - parts.start)), first) &&
        same_text(text(split + 1, (uint32_t)(parts.end - split - 1)), second);
}

static Value journal_normalization_row(JournalNormalizationRow row) {
    Value item = reserve(OBJECT, 3);
    if (failed) return item;
    cells[item.data] = UCD_KEY("код");
    cells[item.data + 1] = property_bytes(row.code);
    cells[item.data + 2] = UCD_KEY("класс");
    cells[item.data + 3] = property_bytes(row.ccc);
    cells[item.data + 4] = UCD_KEY("лексемы");
    cells[item.data + 5] = journal_normalization_tokens(row.decomposition);
    return item;
}

static Value journal_normalization_object(const Value *labels, const Value *values, uint32_t count) {
    Value object = reserve(OBJECT, count);
    if (failed) return object;
    for (uint32_t index = 0; index < count; ++index) {
        cells[object.data + 2 * index] = labels[index];
        cells[object.data + 2 * index + 1] = values[index];
    }
    return object;
}

static Value journal_normalization_record(JournalNormalizationRow row, Value exclusions) {
    Value rows = reserve(ARRAY, 1);
    if (failed) return invalid();
    cells[rows.data] = journal_normalization_row(row);
    const Value labels[] = {UCD_KEY("строки"), UCD_KEY("исключения")};
    const Value values[] = {rows, exclusions};
    return path(normalization_tables_main(journal_normalization_object(labels, values, 2)), guest_int(0), 0);
}

enum { JOURNAL_MAX_DECOMPOSITION = 18 };
typedef struct { uint32_t scalar, ccc; } JournalNormalizationScalar;
typedef struct {
    JournalNormalizationScalar scalars[JOURNAL_MAX_DECOMPOSITION];
    uint32_t count;
} JournalDecomposition;

static Value journal_hex_scalar(uint32_t scalar, unsigned char code[6]) {
    unsigned width = scalar > 0xfffff ? 6 : scalar > 0xffff ? 5 : 4;
    for (unsigned index = width; index != 0; scalar >>= 4)
        code[--index] = "0123456789ABCDEF"[scalar & 15];
    return text(code, width);
}

static int journal_find_scalar(PropertySpan source, uint32_t scalar, JournalNormalizationRow *row) {
    unsigned char code[6];
    Value key = journal_hex_scalar(scalar, code);
    while (source.start < source.end) {
        if (journal_next_normalization_row(&source, row)) return -1;
        if (same_text(text(row->code.start, (uint32_t)(row->code.end - row->code.start)), key))
            return 1;
    }
    return 0;
}

static int journal_expand_scalar(PropertySpan source, uint32_t scalar, int compatibility,
                                 unsigned depth, JournalDecomposition *result) {
    if (depth == JOURNAL_MAX_DECOMPOSITION || scalar > 0x10ffff ||
        (scalar >= 0xd800 && scalar <= 0xdfff)) return 1;
    JournalNormalizationRow selected;
    int found = journal_find_scalar(source, scalar, &selected);
    if (found < 0) return 1;
    uint32_t children[JOURNAL_MAX_DECOMPOSITION];
    uint32_t count = 0, ccc = 0;
    if (found) {
        uint32_t mark = cursor;
        Value record = journal_normalization_record(selected, reserve(ARRAY, 0));
        Value klass = path(record, UCD_KEY("класс"), 0);
        Value decomposition = path(record, UCD_KEY("декомпозиция"), 0);
        if (klass.kind == ARRAY) ccc = (uint32_t)path(klass, guest_int(2), 0).data;
        if (decomposition.kind == ARRAY) {
            Value tag = path(decomposition, guest_int(1), 0);
            Value points = path(decomposition, guest_int(2), 0);
            if (points.kind != ARRAY || points.count > JOURNAL_MAX_DECOMPOSITION) return 1;
            if (compatibility || tag.kind == NIL) count = points.count;
            for (uint32_t i = 0; i < count; ++i)
                children[i] = (uint32_t)cells[points.data + i].data;
        }
        cursor = mark;
        if (failed) return 1;
    }
    for (uint32_t i = 0; i < count; ++i)
        if (journal_expand_scalar(source, children[i], compatibility, depth + 1, result)) return 1;
    if (count != 0) return 0;
    if (result->count == JOURNAL_MAX_DECOMPOSITION) return 1;
    result->scalars[result->count++] = (JournalNormalizationScalar){scalar, ccc};
    return 0;
}

typedef struct { uint32_t first, second; Value result; } JournalCompositionPair;
typedef struct {
    PropertySpan unicode, exclusions;
    JournalCompositionPair cached[MAX_STRING_SCALARS];
    uint32_t count, searches, hits;
} JournalComposition;

enum {
    COMPOSITION_DISK_COLD = 1, COMPOSITION_DISK_REPLAY = 2,
    COMPOSITION_PAGE_RECIPE = 1
};
typedef struct { uint64_t id, version, length, crc; } JournalQuery;

static int journal_compose_sources(const JournalQuery *queries, uint64_t count, PropertyRange *key) {
    unsigned found = 0;
    key->value = COMPOSITION_PAGE_RECIPE;
    for (uint64_t i = 0; i < count; ++i) {
        const JournalQuery *entry = queries + i;
        if (entry->version != PROPERTY_UCD_VERSION) continue;
        if (entry->id == 1) {
            key->first = (uint32_t)entry->crc;
            found |= 1;
        }
        if (entry->id == 12) {
            key->last = (uint32_t)entry->crc;
            found |= 2;
        }
    }
    return found == 3;
}

static int journal_pair_precedes(PropertyRange left, PropertyRange right) {
    return left.first < right.first || (left.first == right.first && left.last < right.last);
}

static int journal_load_compositions(JournalComposition *lookup, PropertyRange sources) {
    const PropertyPage *page = fuma_try_property_disk_page(UCD_COMPOSITION_PAGE, 0);
    if (!page || page->version != PROPERTY_UCD_VERSION || page->kind != UCD_COMPOSITION_PAGE ||
        page->block != 0 || !page->count || page->count > MAX_STRING_SCALARS ||
        page->ranges[0].first != sources.first || page->ranges[0].last != sources.last ||
        page->ranges[0].value != sources.value) return 0;
    for (uint32_t i = 1; i <= page->count; ++i) {
        PropertyRange pair = page->ranges[i];
        if (pair.first > 0x10ffff || pair.last > 0x10ffff ||
            (pair.value > 0x10ffff && pair.value != UINT32_MAX) ||
            (i > 1 && !journal_pair_precedes(page->ranges[i - 1], pair))) return 0;
        Value result = pair.value == UINT32_MAX ? (Value){0, 0, NIL} : guest_int(pair.value);
        lookup->cached[i - 1] = (JournalCompositionPair){pair.first, pair.last, result};
    }
    lookup->count = page->count;
    return 1;
}

static int journal_publish_compositions(const JournalComposition *lookup, PropertyRange sources) {
    PropertyPage page = {.version = PROPERTY_UCD_VERSION, .kind = UCD_COMPOSITION_PAGE,
                         .count = lookup->count};
    page.ranges[0] = sources;
    for (uint32_t i = 0; i < lookup->count; ++i) {
        JournalCompositionPair item = lookup->cached[i];
        PropertyRange pair = {item.first, item.second,
                              item.result.kind == NIL ? UINT32_MAX : (uint32_t)item.result.data};
        uint32_t position = i + 1;
        while (position > 1 && journal_pair_precedes(pair, page.ranges[position - 1])) {
            page.ranges[position] = page.ranges[position - 1];
            --position;
        }
        page.ranges[position] = pair;
    }
    return fuma_publish_property_disk_page(&page);
}

static int journal_decimal_scalar(PropertySpan span, uint32_t *scalar) {
    if (span.start == span.end || span.end - span.start > 7) return 1;
    uint32_t result = 0;
    while (span.start != span.end) {
        unsigned char digit = *span.start++;
        if (digit < '0' || digit > '9') return 1;
        result = result * 10 + digit - '0';
    }
    if (result > 0x10ffff) return 1;
    *scalar = result;
    return 0;
}

static Value journal_compose_candidate(PropertySpan exclusions, JournalNormalizationRow row) {
    int block = property_block_number(row.code);
    if (block < 0) return invalid();
    PropertyRange ranges[PROPERTY_BLOCK];
    uint32_t count;
    if (build_property_record(exclusions, PROPERTY_KINDS, (uint32_t)block, ranges, PROPERTY_BLOCK, &count))
        return invalid();
    const uint32_t mark = cursor;
    Value intervals = reserve(ARRAY, count);
    if (failed) return invalid();
    for (uint32_t i = 0; i < count; ++i) {
        Value interval = reserve(ARRAY, 2);
        if (failed) return invalid();
        cells[interval.data] = guest_int(ranges[i].first);
        cells[interval.data + 1] = guest_int(ranges[i].last);
        cells[intervals.data + i] = interval;
    }
    Value record = journal_normalization_record(row, intervals);
    Value pair = path(record, UCD_KEY("композиция"), 0);
    Value result = pair.kind == NIL ? pair : path(pair, guest_int(2), 0);
    cursor = mark;
    return failed ? invalid() : result;
}

static Value journal_search_composition(JournalComposition *context, uint32_t first, uint32_t second) {
    unsigned char first_code[6], second_code[6];
    Value left = journal_hex_scalar(first, first_code);
    Value right = journal_hex_scalar(second, second_code);
    PropertySpan source = context->unicode;
    while (source.start < source.end) {
        JournalNormalizationRow row;
        if (journal_next_normalization_row(&source, &row)) return invalid();
        if (!journal_matches_pair(row.decomposition, left, right)) continue;
        Value result = journal_compose_candidate(context->exclusions, row);
        if (result.kind != NIL) return result;
    }
    return (Value){0, 0, NIL};
}

static Value journal_lookup_composition(void *context, Value key) {
    JournalComposition *lookup = context;
    const unsigned char *start = (const unsigned char *)(intptr_t)key.data;
    PropertySpan span = {start, start + key.count};
    const unsigned char *split = separator(span, '/');
    uint32_t first, second;
    if (failed || split == span.end || journal_decimal_scalar((PropertySpan){start, split}, &first) ||
        journal_decimal_scalar((PropertySpan){split + 1, span.end}, &second)) return invalid();
    for (uint32_t i = 0; i < lookup->count; ++i) {
        JournalCompositionPair entry = lookup->cached[i];
        if (first == entry.first && second == entry.second) {
            ++lookup->hits;
            return entry.result;
        }
    }
    ++lookup->searches;
    Value result = journal_search_composition(lookup, first, second);
    if (result.kind != INVALID && lookup->count < MAX_STRING_SCALARS)
        lookup->cached[lookup->count++] = (JournalCompositionPair){first, second, result};
    return result;
}

typedef struct { uint32_t block; Value intervals; } JournalClassPage;
typedef struct {
    PropertySpan source;
    int compatibility;
    uint32_t last_scalar, page_count, searches;
    int has_last;
    JournalDecomposition current;
    Value expansion;
    JournalClassPage pages[JOURNAL_MAX_DECOMPOSITION];
} JournalExpansion;

static int journal_lookup_number(Value key, uint32_t *number) {
    const unsigned char *start = (const unsigned char *)(intptr_t)key.data;
    return journal_decimal_scalar((PropertySpan){start, start + key.count}, number);
}

static Value journal_lookup_expansion(void *context, Value key) {
    JournalExpansion *lookup = context;
    uint32_t scalar;
    if (failed || journal_lookup_number(key, &scalar)) return invalid();
    if (!lookup->has_last || lookup->last_scalar != scalar) {
        lookup->current.count = 0;
        lookup->page_count = 0;
        ++lookup->searches;
        if (journal_expand_scalar(lookup->source, scalar, lookup->compatibility, 0, &lookup->current))
            return invalid();
    } else if (lookup->expansion.kind != INVALID) {
        return lookup->expansion;
    }
    Value expansion = {0, 0, NIL};
    if (lookup->current.count != 1 || lookup->current.scalars[0].scalar != scalar) {
        Value points = reserve(ARRAY, lookup->current.count);
        expansion = reserve(ARRAY, 2);
        if (failed) return invalid();
        for (uint32_t i = 0; i < lookup->current.count; ++i)
            cells[points.data + i] = guest_int(lookup->current.scalars[i].scalar);
        cells[expansion.data] = points;
        cells[expansion.data + 1] = points;
    }
    lookup->has_last = 1;
    lookup->last_scalar = scalar;
    lookup->expansion = expansion;
    return expansion;
}

static Value journal_lookup_classes(void *context, Value key) {
    JournalExpansion *lookup = context;
    uint32_t block;
    if (failed || !lookup->has_last || journal_lookup_number(key, &block)) return invalid();
    for (uint32_t i = 0; i < lookup->page_count; ++i)
        if (lookup->pages[i].block == block) return lookup->pages[i].intervals;

    uint32_t classes[PROPERTY_BLOCK] = {0};
    uint32_t count = 0;
    for (uint32_t i = 0; i < lookup->current.count; ++i) {
        JournalNormalizationScalar item = lookup->current.scalars[i];
        if (item.scalar / PROPERTY_BLOCK != block || !item.ccc) continue;
        uint32_t index = item.scalar % PROPERTY_BLOCK;
        if (!classes[index]) ++count;
        classes[index] = item.ccc;
    }
    // У Jamo из алгоритмического раскрытия CCC=0, даже если их не было в строке UnicodeData.
    Value intervals = reserve(ARRAY, count);
    uint32_t entry = 0;
    for (uint32_t i = 0; i < PROPERTY_BLOCK; ++i) {
        if (!classes[i]) continue;
        Value row = reserve(ARRAY, 3);
        if (failed) return invalid();
        Value point = guest_int(block * PROPERTY_BLOCK + i);
        cells[row.data] = point;
        cells[row.data + 1] = point;
        cells[row.data + 2] = guest_int(classes[i]);
        cells[intervals.data + entry++] = row;
    }
    if (!failed && lookup->page_count < JOURNAL_MAX_DECOMPOSITION)
        lookup->pages[lookup->page_count++] = (JournalClassPage){block, intervals};
    return intervals;
}

static Value normalize_journal_step(JournalExpansion *expansion, const uint32_t *scalars,
                                    uint32_t count, JournalComposition *composition,
                                    Value state, int final) {
    if (count > MAX_STRING_SCALARS) return invalid();
    Value points = reserve(ARRAY, count);
    if (failed) return invalid();
    for (uint32_t i = 0; i < count; ++i) cells[points.data + i] = guest_int(scalars[i]);
    const Value labels[] = {UCD_KEY("версия"), UCD_KEY("форма"), UCD_KEY("скаляры"),
                            UCD_KEY("конец"), UCD_KEY("состояние"), UCD_KEY("раскрытия"),
                            UCD_KEY("ccc"), UCD_KEY("пары")};
    ValueLookup pairs = {LOOKUP_STABLE, composition, journal_lookup_composition};
    expansion->page_count = 0;
    expansion->expansion = (Value){0, 0, INVALID};
    ValueLookup decompositions = {LOOKUP_STABLE, expansion, journal_lookup_expansion};
    ValueLookup classes = {LOOKUP_STABLE, expansion, journal_lookup_classes};
    Value input[] = {
        UCD_KEY("17.0.0"), expansion->compatibility ? (composition ? UCD_KEY("NFKC") : UCD_KEY("NFKD")) :
            (composition ? UCD_KEY("NFC") : UCD_KEY("NFD")),
        points, (Value){final, 0, BOOL}, state,
        (Value){(intptr_t)&decompositions, 0, LOOKUP}, (Value){(intptr_t)&classes, 0, LOOKUP},
        composition ? (Value){(intptr_t)&pairs, 0, LOOKUP} : reserve(OBJECT, 0)
    };
    return normalization_main(journal_normalization_object(labels, input, 8));
}

static Value normalize_with_journal_expansion(JournalExpansion *expansion, const uint32_t *scalars,
                                              uint32_t count, JournalComposition *composition) {
    cursor = 0;
    failed = 0;
    Value output = normalize_journal_step(expansion, scalars, count, composition, (Value){0, 0, NIL}, 1);
    return failed ? invalid() : path(output, UCD_KEY("выход"), 0);
}

static Value normalize_journal_block(PropertySpan source, const uint32_t *scalars,
                                     uint32_t count, int compatibility, JournalComposition *composition) {
    JournalExpansion expansion = {.source = source, .compatibility = compatibility};
    return normalize_with_journal_expansion(&expansion, scalars, count, composition);
}

static int journal_load_expansion(JournalExpansion *expansion, uint32_t scalar, uint32_t source_crc) {
    const uint32_t block = scalar / PROPERTY_BLOCK;
    const PropertyPage *page = fuma_try_property_disk_page(UCD_EXPANSION_PAGE, block);
    if (!page || page->version != PROPERTY_UCD_VERSION || page->kind != UCD_EXPANSION_PAGE ||
        page->block != block || !page->count || page->count > JOURNAL_MAX_DECOMPOSITION ||
        page->ranges[0].first != source_crc || page->ranges[0].last != scalar ||
        page->ranges[0].value != COMPOSITION_PAGE_RECIPE) return 0;
    for (uint32_t i = 0; i < page->count; ++i) {
        PropertyRange entry = page->ranges[i + 1];
        if (entry.first > 0x10ffff || (entry.first >= 0xd800 && entry.first <= 0xdfff) ||
            entry.last > 255 || entry.value) return 0;
        expansion->current.scalars[i] = (JournalNormalizationScalar){entry.first, entry.last};
    }
    expansion->current.count = page->count;
    expansion->last_scalar = scalar;
    expansion->has_last = 1;
    return 1;
}

static int journal_publish_expansion(const JournalExpansion *expansion, uint32_t source_crc) {
    if (!expansion->has_last || expansion->compatibility || !expansion->current.count) return 1;
    uint32_t scalar = expansion->last_scalar;
    PropertyPage page = {.version = PROPERTY_UCD_VERSION, .kind = UCD_EXPANSION_PAGE,
                         .block = scalar / PROPERTY_BLOCK, .count = expansion->current.count};
    page.ranges[0] = (PropertyRange){source_crc, scalar, COMPOSITION_PAGE_RECIPE};
    for (uint32_t i = 0; i < expansion->current.count; ++i) {
        JournalNormalizationScalar entry = expansion->current.scalars[i];
        page.ranges[i + 1] = (PropertyRange){entry.scalar, entry.ccc, 0};
    }
    return fuma_publish_property_disk_page(&page);
}

static int check_recursive_journal_decomposition(PropertySpan source, const uint32_t *scalars,
                                                 uint32_t count, int compatibility, Value expected) {
    Value output = normalize_journal_block(source, scalars, count, compatibility, 0);
    return failed || !equal(output, expected);
}

static int check_journal_composition(JournalComposition *lookup, const uint32_t *scalars,
                                     uint32_t count, int compatibility, Value expected) {
    Value output = normalize_journal_block(lookup->unicode, scalars, count, compatibility, lookup);
    return failed || !equal(output, expected);
}

static int check_repeated_ligature(Value output, uint32_t count) {
    Value expected = UCD_KEY("1589,1604,1609,32,1575,1604,1604,1607,32,1593,1604,1610,1607,32,1608,1587,1604,1605,");
    if (failed || output.kind != TEXT || output.count != count * expected.count) return 1;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)output.data;
    for (uint32_t i = 0; i < count; ++i)
        if (!same_text(text(bytes + i * expected.count, expected.count), expected)) return 1;
    return 0;
}

static int check_long_journal_decomposition(PropertySpan source) {
    uint32_t scalars[MAX_STRING_SCALARS];
    for (uint32_t i = 0; i < MAX_STRING_SCALARS; ++i) scalars[i] = 0xfdfa;
    Value output = normalize_journal_block(source, scalars, MAX_STRING_SCALARS, 1, 0);
    return check_repeated_ligature(output, MAX_STRING_SCALARS);
}

typedef struct { const unsigned char *bytes; uint64_t length; } JournalResource;
typedef struct {
    uint32_t count;
    uint32_t scalar_boundaries[MAX_STRING_SCALARS + 1], byte_boundaries[MAX_STRING_SCALARS + 1];
    Value normalized, refusal, refusal_offset;
} JournalStringResult;

enum { JOURNAL_STRING_OK, JOURNAL_STRING_FAILED, JOURNAL_STRING_REFUSED };

static int journal_string_request(const PropertySpan *properties, PropertySpan unicode,
                                  const unsigned char *bytes, uint32_t length, int compatibility,
                                  JournalComposition *composition, JournalExpansion *expansion,
                                  JournalStringResult *result) {
    *result = (JournalStringResult){0};
    Value decoded = decode_string_bytes(bytes, length);
    if (failed) return JOURNAL_STRING_FAILED;
    Value refusal = path(decoded, UCD_KEY("отказ"), 1);
    if (refusal.kind == TEXT) {
        result->refusal = refusal;
        result->refusal_offset = path(decoded, UCD_KEY("смещение"), 0);
        return failed ? JOURNAL_STRING_FAILED : JOURNAL_STRING_REFUSED;
    }
    Value scalars = path(decoded, UCD_KEY("скаляры"), 0);
    if (scalars.kind != ARRAY || scalars.count > MAX_STRING_SCALARS) return JOURNAL_STRING_FAILED;
    uint32_t points[MAX_STRING_SCALARS];
    for (uint32_t i = 0; i < scalars.count; ++i) {
        Value point = path(path(scalars, guest_int(i), 0), guest_int(0), 0);
        if (point.kind != INT) return JOURNAL_STRING_FAILED;
        points[i] = (uint32_t)point.data;
    }
    Value segmented = segment_string(properties, points, scalars.count, read_property_page);
    Value scalar_bounds = path(segmented, UCD_KEY("границы"), 0);
    Value byte_bounds = path(segmented, UCD_KEY("границы-utf8"), 0);
    if (failed || scalar_bounds.kind != ARRAY || byte_bounds.kind != ARRAY ||
        scalar_bounds.count != byte_bounds.count || scalar_bounds.count > MAX_STRING_SCALARS + 1)
        return JOURNAL_STRING_FAILED;
    // Нормализация начинает новую арену. Границы копируются до её запуска.
    for (uint32_t i = 0; i < scalar_bounds.count; ++i) {
        Value scalar = cells[scalar_bounds.data + i], byte = cells[byte_bounds.data + i];
        if (scalar.kind != INT || byte.kind != INT) return JOURNAL_STRING_FAILED;
        result->scalar_boundaries[i] = (uint32_t)scalar.data;
        result->byte_boundaries[i] = (uint32_t)byte.data;
    }
    result->normalized = expansion ? normalize_with_journal_expansion(expansion, points, scalars.count, composition) :
        normalize_journal_block(unicode, points, scalars.count, compatibility, composition);
    if (failed || result->normalized.kind != TEXT) return JOURNAL_STRING_FAILED;
    result->count = scalar_bounds.count;
    return JOURNAL_STRING_OK;
}

static int check_journal_request_disk(const PropertySpan *properties, JournalComposition *composition,
                                      unsigned mode, PropertyRange sources) {
    const unsigned char bytes[] = {0xc7, 0xba};
    JournalExpansion expansion = {.source = composition->unicode};
    int composition_replay = (mode & 3) == COMPOSITION_DISK_REPLAY;
    int expansion_replay = ((mode >> 2) & 3) == COMPOSITION_DISK_REPLAY;
    uint32_t expected_builds = mode >> 4;
    if (journal_load_compositions(composition, sources) != composition_replay ||
        journal_load_expansion(&expansion, 0x01fa, sources.first) != expansion_replay) return 1;
    property_request_disk_block = 1;
    property_cache.count = property_cache.used = 0;
    uint32_t builds = property_page_builds, hits = property_disk_hits;
    uint32_t pair_searches = 0, pair_hits = 0;
    for (unsigned attempt = 0; attempt < 2; ++attempt) {
        JournalStringResult result;
        if (journal_string_request(properties, composition->unicode, bytes, sizeof(bytes), 0,
                composition, &expansion, &result) ||
            result.count != 2 || result.scalar_boundaries[0] != 0 || result.scalar_boundaries[1] != 1 ||
            result.byte_boundaries[0] != 0 || result.byte_boundaries[1] != 2 ||
            !equal(result.normalized, UCD_KEY("506,")) || expansion.searches != (uint32_t)!expansion_replay ||
            property_cache.count != 1 || property_cache.blocks[0].block != 1 ||
            property_page_builds - builds != expected_builds ||
            property_disk_hits - hits != PROPERTY_KINDS - expected_builds)
            return 1;
        if (attempt) {
            if (composition->searches != pair_searches || composition->hits <= pair_hits) return 1;
        } else {
            pair_searches = composition->searches;
            pair_hits = composition->hits;
            if (pair_searches != (composition_replay ? 0U : 2U)) return 1;
        }
    }
    property_request_disk_block = UINT32_MAX;
    if (!composition_replay && journal_publish_compositions(composition, sources)) return 1;
    return expansion_replay ? 0 : journal_publish_expansion(&expansion, sources.first);
}

static int check_journal_string_request(const PropertySpan *properties, PropertySpan unicode,
                                        JournalComposition *composition) {
    const unsigned char nfc[] = "A\xcc\x8a\xcc\x81\xf0\x9f\x91\xa9\xe2\x80\x8d\xf0\x9f\x92\xbb";
    const unsigned char nfkd[] = "\xef\xac\x83\xea\xb0\x81\xcc\x81";
    const unsigned char truncated[] = {0x41, 0xe2, 0x82};
    JournalStringResult result;
    if (journal_string_request(properties, unicode, nfc, sizeof(nfc) - 1, 0, composition, 0, &result) ||
        result.count != 3 || result.scalar_boundaries[0] != 0 || result.byte_boundaries[0] != 0 ||
        result.scalar_boundaries[1] != 3 || result.byte_boundaries[1] != 5 ||
        result.scalar_boundaries[2] != 6 || result.byte_boundaries[2] != 16 ||
        !equal(result.normalized, UCD_KEY("506,128105,8205,128187,"))) return 1;
    const uint32_t warm_builds = property_cache.builds, warm_hits = property_cache.hits;
    const uint32_t warm_searches = composition->searches, warm_pair_hits = composition->hits;
    if (journal_string_request(properties, unicode, nfc, sizeof(nfc) - 1, 0, composition, 0, &result) ||
        !equal(result.normalized, UCD_KEY("506,128105,8205,128187,")) ||
        property_cache.builds != warm_builds || property_cache.hits <= warm_hits ||
        composition->searches != warm_searches || composition->hits <= warm_pair_hits) return 1;
    if (journal_string_request(properties, unicode, nfkd, sizeof(nfkd) - 1, 1, 0, 0, &result) ||
        result.count != 3 || result.scalar_boundaries[0] != 0 || result.byte_boundaries[0] != 0 ||
        result.scalar_boundaries[1] != 1 || result.byte_boundaries[1] != 3 ||
        result.scalar_boundaries[2] != 3 || result.byte_boundaries[2] != 8 ||
        !equal(result.normalized, UCD_KEY("102,102,105,4352,4449,4520,769,"))) return 1;
    enum { LIGATURES = 21 };
    unsigned char long_utf8[LIGATURES * 3];
    for (uint32_t i = 0; i < LIGATURES; ++i) {
        long_utf8[3 * i] = 0xef;
        long_utf8[3 * i + 1] = 0xb7;
        long_utf8[3 * i + 2] = 0xba;
    }
    if (journal_string_request(properties, unicode, long_utf8, sizeof(long_utf8), 1, 0, 0, &result) ||
        result.count != LIGATURES + 1 || check_repeated_ligature(result.normalized, LIGATURES)) return 1;
    for (uint32_t i = 0; i < result.count; ++i)
        if (result.scalar_boundaries[i] != i || result.byte_boundaries[i] != i * 3) return 1;
    const uint32_t builds = property_cache.builds, hits = property_cache.hits;
    const uint32_t searches = composition->searches, pair_hits = composition->hits;
    return journal_string_request(properties, unicode, truncated, sizeof(truncated), 0, composition, 0, &result)
               != JOURNAL_STRING_REFUSED ||
           result.count || result.normalized.kind != NIL || !equal(result.refusal, UCD_KEY("обрыв")) ||
           !equal(result.refusal_offset, guest_int(1)) || property_cache.builds != builds ||
           property_cache.hits != hits || composition->searches != searches || composition->hits != pair_hits;
}

int fuma_check_normalization_journal(const JournalResource *sources, unsigned disk_mode,
                                     const JournalQuery *queries, uint64_t query_count) {
    const PropertySpan properties[] = {
        {sources[0].bytes, sources[0].bytes + sources[0].length},
        {sources[1].bytes, sources[1].bytes + sources[1].length},
        {sources[2].bytes, sources[2].bytes + sources[2].length}
    };
    PropertySpan unicode_source = {sources[3].bytes, sources[3].bytes + sources[3].length};
    PropertySpan exclusion_source = {sources[4].bytes, sources[4].bytes + sources[4].length};
    JournalComposition lookup = {.unicode = unicode_source, .exclusions = exclusion_source};
    PropertyRange composition_sources = {0};
    const uint32_t chain[] = {0x41, 0x030a, 0x0301};
    if (disk_mode) {
        if (!journal_compose_sources(queries, query_count, &composition_sources) ||
            check_journal_request_disk(properties, &lookup, disk_mode, composition_sources)) return 1;
    } else {
        if (check_journal_composition(&lookup, chain, 3, 0, UCD_KEY("506,")) || !lookup.searches) return 1;
        const uint32_t searches = lookup.searches, hits = lookup.hits;
        if (check_journal_composition(&lookup, chain, 3, 0, UCD_KEY("506,")) ||
            lookup.searches != searches || lookup.hits <= hits) return 1;
    }
    const uint32_t searches = lookup.searches;
    if (check_journal_composition(&lookup, (uint32_t[]){0x1100, 0x1161, 0x11a8}, 3, 0,
            UCD_KEY("44033,")) || lookup.searches != searches) return 1;
    if (check_journal_string_request(properties, unicode_source, &lookup)) return 1;
    return check_journal_composition(&lookup, (uint32_t[]){0x41, 0x030a}, 2, 0, UCD_KEY("197,")) ||
           check_journal_composition(&lookup, (uint32_t[]){0x65, 0x0301}, 2, 0, UCD_KEY("233,")) ||
           check_journal_composition(&lookup, (uint32_t[]){0x0915, 0x093c}, 2, 0, UCD_KEY("2325,2364,")) ||
           check_journal_composition(&lookup, (uint32_t[]){0x41, 0x0305, 0x030a}, 3, 0, UCD_KEY("65,773,778,")) ||
           check_journal_composition(&lookup, (uint32_t[]){0xfb03, 0x41, 0x030a}, 3, 1, UCD_KEY("102,102,105,197,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x00c5}, 1, 0,
               UCD_KEY("65,778,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x00e9}, 1, 0,
               UCD_KEY("101,769,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x0958}, 1, 0,
               UCD_KEY("2325,2364,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x01fa}, 1, 0,
               UCD_KEY("65,778,769,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x212b}, 1, 0,
               UCD_KEY("65,778,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x1e69}, 1, 0,
               UCD_KEY("115,803,775,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0xfb03}, 1, 0,
               UCD_KEY("64259,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0xfb03}, 1, 1,
               UCD_KEY("102,102,105,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0x01fa, 0x0323}, 2, 0,
               UCD_KEY("65,803,778,769,")) ||
           check_recursive_journal_decomposition(unicode_source, (uint32_t[]){0xfb03, 0xac01, 0x0301}, 3, 1,
               UCD_KEY("102,102,105,4352,4449,4520,769,")) ||
           check_recursive_journal_decomposition(unicode_source, 0, 0, 0, UCD_KEY("")) ||
           normalize_journal_block(unicode_source, 0, MAX_STRING_SCALARS + 1, 0, 0).kind != INVALID ||
           normalize_journal_block(unicode_source, (uint32_t[]){0xd800}, 1, 0, 0).kind != INVALID ||
           check_long_journal_decomposition(unicode_source);
}

int fuma_editor_nfd(PropertySpan unicode, PropertySpan grapheme, unsigned char *output,
                    uint32_t capacity, uint32_t *length) {
    uint32_t scalars[MAX_STRING_SCALARS], count, offset = 0, used = 0;
    uint32_t size = (uint32_t)(grapheme.end - grapheme.start);
    JournalExpansion expansion = {.source = unicode};
    Value state = {0, 0, NIL};
    cursor = 0;
    failed = 0;
    // Открытая последовательность знаков остаётся в арене до конца графемы.
    do {
        count = 0;
        if (size && decode_editor_block(grapheme.start, size, &offset, scalars, &count)) return 1;
        Value result = normalize_journal_step(&expansion, scalars, count, 0, state, offset == size);
        Value part = path(result, UCD_KEY("выход"), 0);
        if (failed || part.kind != TEXT || part.count > capacity - used) return 1;
        const unsigned char *bytes = (const unsigned char *)(intptr_t)part.data;
        for (uint32_t i = 0; i < part.count; ++i) output[used++] = bytes[i];
        if (offset == size) break;
        state = path(result, UCD_KEY("состояние"), 0);
        if (failed || state.kind != OBJECT) return 1;
    } while (offset < size);
    *length = used;
    return 0;
}
