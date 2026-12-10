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
    JournalNormalizationScalar scalars[MAX_STRING_SCALARS];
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
    if (result->count == MAX_STRING_SCALARS) return 1;
    result->scalars[result->count++] = (JournalNormalizationScalar){scalar, ccc};
    return 0;
}

static Value journal_decomposition_pages(const JournalDecomposition *result) {
    Value labels[MAX_STRING_SCALARS + 1], values[MAX_STRING_SCALARS + 1];
    uint32_t pages = 0;
    int needs_jamo = 0, has_jamo = 0;
    for (uint32_t i = 0; i < result->count; ++i) {
        uint32_t scalar = result->scalars[i].scalar;
        uint32_t block = scalar / PROPERTY_BLOCK;
        if (scalar >= 0xac00 && scalar <= 0xd7a3) needs_jamo = 1;
        if (block == 0x11) has_jamo = 1;
        uint32_t first = 0;
        while (result->scalars[first].scalar / PROPERTY_BLOCK != block) ++first;
        if (first != i) continue;
        uint32_t classes[PROPERTY_BLOCK] = {0};
        for (uint32_t j = i; j < result->count; ++j) {
            JournalNormalizationScalar item = result->scalars[j];
            if (item.scalar / PROPERTY_BLOCK == block) classes[item.scalar % PROPERTY_BLOCK] = item.ccc;
        }
        uint32_t count = 0;
        for (uint32_t index = 0; index < PROPERTY_BLOCK; ++index)
            if (classes[index]) ++count;
        Value entries = reserve(ARRAY, count);
        if (failed) return invalid();
        uint32_t entry = 0;
        for (uint32_t index = 0; index < PROPERTY_BLOCK; ++index) {
            if (!classes[index]) continue;
            Value row = reserve(ARRAY, 3);
            if (failed) return invalid();
            Value point = guest_int(block * PROPERTY_BLOCK + index);
            cells[row.data] = point;
            cells[row.data + 1] = point;
            cells[row.data + 2] = guest_int(classes[index]);
            cells[entries.data + entry++] = row;
        }
        labels[pages] = decimal_text(guest_int(block));
        values[pages++] = entries;
    }
    if (needs_jamo && !has_jamo) {
        // Алгоритмическое раскрытие в графе выдаёт Jamo с CCC=0.
        labels[pages] = decimal_text(guest_int(0x11));
        values[pages++] = reserve(ARRAY, 0);
    }
    return journal_normalization_object(labels, values, pages);
}

typedef struct { uint32_t first, second; Value result; } JournalCompositionPair;
typedef struct {
    PropertySpan unicode, exclusions;
    JournalCompositionPair cached[MAX_STRING_SCALARS];
    uint32_t count, searches, hits;
} JournalComposition;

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

static Value normalize_journal_block(PropertySpan source, const uint32_t *scalars,
                                     uint32_t count, int compatibility, JournalComposition *composition) {
    cursor = 0;
    failed = 0;
    JournalDecomposition decomposition = {0};
    if (count > MAX_STRING_SCALARS) return invalid();
    for (uint32_t i = 0; i < count; ++i)
        if (journal_expand_scalar(source, scalars[i], compatibility, 0, &decomposition)) return invalid();
    Value points = reserve(ARRAY, decomposition.count);
    if (failed) return invalid();
    for (uint32_t i = 0; i < decomposition.count; ++i)
        cells[points.data + i] = guest_int(decomposition.scalars[i].scalar);
    const Value labels[] = {UCD_KEY("версия"), UCD_KEY("форма"), UCD_KEY("скаляры"),
                            UCD_KEY("конец"), UCD_KEY("состояние"), UCD_KEY("раскрытия"),
                            UCD_KEY("ccc"), UCD_KEY("пары")};
    ValueLookup pairs = {composition, journal_lookup_composition};
    Value input[] = {
        UCD_KEY("17.0.0"), compatibility ? (composition ? UCD_KEY("NFKC") : UCD_KEY("NFKD")) :
            (composition ? UCD_KEY("NFC") : UCD_KEY("NFD")),
        points, (Value){1, 0, BOOL}, (Value){0, 0, NIL},
        reserve(OBJECT, 0), journal_decomposition_pages(&decomposition),
        composition ? (Value){(intptr_t)&pairs, 0, LOOKUP} : reserve(OBJECT, 0)
    };
    Value output = normalization_main(journal_normalization_object(labels, input, 8));
    return failed ? invalid() : path(output, UCD_KEY("выход"), 0);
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

int fuma_check_normalization_journal(const unsigned char *unicode, uint32_t unicode_size,
                                    const unsigned char *exclusions, uint32_t exclusion_size) {
    PropertySpan unicode_source = {unicode, unicode + unicode_size};
    PropertySpan exclusion_source = {exclusions, exclusions + exclusion_size};
    JournalComposition lookup = {.unicode = unicode_source, .exclusions = exclusion_source};
    const uint32_t chain[] = {0x41, 0x030a, 0x0301};
    if (check_journal_composition(&lookup, chain, 3, 0, UCD_KEY("506,")) || !lookup.searches) return 1;
    const uint32_t searches = lookup.searches, hits = lookup.hits;
    if (check_journal_composition(&lookup, chain, 3, 0, UCD_KEY("506,")) ||
        lookup.searches != searches || lookup.hits <= hits) return 1;
    if (check_journal_composition(&lookup, (uint32_t[]){0x1100, 0x1161, 0x11a8}, 3, 0,
            UCD_KEY("44033,")) || lookup.searches != searches) return 1;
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
           normalize_journal_block(unicode_source,
               (uint32_t[]){0xfdfa, 0xfdfa, 0xfdfa, 0xfdfa}, 4, 1, 0).kind != INVALID;
}
