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

static int journal_select_rows(PropertySpan source, Value first, Value second, JournalNormalizationRow *rows) {
    unsigned found = 0;
    while (source.start < source.end && found != 7) {
        const unsigned char *end = separator(source, '\n');
        PropertySpan row = {source.start, end};
        source.start = end == source.end ? end : end + 1;
        PropertySpan fields[6];
        for (unsigned index = 0; index < 6; ++index) {
            const unsigned char *field_end = separator(row, ';');
            if (field_end == row.end) return 1;
            fields[index] = (PropertySpan){row.start, field_end};
            row.start = field_end + 1;
        }
        Value code = text(fields[0].start, (uint32_t)(fields[0].end - fields[0].start));
        PropertySpan parts = fields[5];
        const unsigned char *split = separator(parts, ' ');
        unsigned index;
        if (same_text(code, first)) index = 0;
        else if (same_text(code, second)) index = 1;
        else if (split != parts.end &&
                 same_text(text(parts.start, (uint32_t)(split - parts.start)), first) &&
                 same_text(text(split + 1, (uint32_t)(parts.end - split - 1)), second)) index = 2;
        else continue;
        rows[index] = (JournalNormalizationRow){fields[0], fields[3], fields[5]};
        found |= 1U << index;
    }
    return found == 7 ? 0 : 1;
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

static int check_journal_normalization_pair(PropertySpan unicode_source, PropertySpan exclusion_source,
                                            Value first, Value second, Value expected_nfc, Value expected_nfd) {
    JournalNormalizationRow selected[3];
    if (journal_select_rows(unicode_source, first, second, selected)) return 1;
    const int first_block = property_block_number(selected[0].code);
    const int second_block = property_block_number(selected[1].code);
    const int composed_block = property_block_number(selected[2].code);
    if (first_block < 0 || second_block < 0 || composed_block < 0) return 1;
    PropertyRange ranges[PROPERTY_BLOCK];
    uint32_t count;
    if (build_property_record(exclusion_source, PROPERTY_KINDS, (uint32_t)composed_block, ranges, PROPERTY_BLOCK, &count))
        return 1;
    cursor = 0;
    failed = 0;
    Value intervals = reserve(ARRAY, count);
    for (uint32_t index = 0; index < count; ++index) {
        Value interval = reserve(ARRAY, 2);
        if (failed) return 1;
        cells[interval.data] = guest_int(ranges[index].first);
        cells[interval.data + 1] = guest_int(ranges[index].last);
        cells[intervals.data + index] = interval;
    }
    Value rows = reserve(ARRAY, 3);
    if (failed) return 1;
    for (unsigned index = 0; index < 3; ++index)
        cells[rows.data + index] = journal_normalization_row(selected[index]);
    const Value table_labels[] = {UCD_KEY("строки"), UCD_KEY("исключения")};
    Value table_values[] = {rows, intervals};
    Value tables = normalization_tables_main(journal_normalization_object(table_labels, table_values, 2));
    Value mark = path(path(tables, guest_int(1), 0), UCD_KEY("класс"), 0);
    Value composed = path(tables, guest_int(2), 0);
    Value pair = path(composed, UCD_KEY("композиция"), 0);
    Value mapping = path(composed, UCD_KEY("декомпозиция"), 0);
    Value decomposition = path(mapping, guest_int(2), 0);
    if (failed || mark.kind != ARRAY || (pair.kind != ARRAY && pair.kind != NIL) ||
        decomposition.kind != ARRAY || decomposition.count != 2)
        return 1;
    Value ccc = reserve(ARRAY, 1);
    Value forms = reserve(ARRAY, 2);
    Value composed_scalar = reserve(ARRAY, 1);
    if (failed) return 1;
    cells[ccc.data] = mark;
    cells[forms.data] = decomposition;
    cells[forms.data + 1] = decomposition;
    Value scalar = path(mapping, guest_int(0), 0);
    cells[composed_scalar.data] = scalar;
    Value ccc_labels[] = {decimal_text(guest_int((uint32_t)second_block)),
                          decimal_text(guest_int((uint32_t)first_block))};
    Value ccc_values[] = {ccc, reserve(ARRAY, 0)};
    Value ccc_pages = journal_normalization_object(ccc_labels, ccc_values, first_block == second_block ? 1 : 2);
    Value pair_parts = reserve(ARRAY, 2);
    if (failed) return 1;
    cells[pair_parts.data] = decimal_text(path(decomposition, guest_int(0), 0));
    cells[pair_parts.data + 1] = decimal_text(path(decomposition, guest_int(1), 0));
    Value pair_key = join_text(UCD_KEY("/"), pair_parts);
    Value pairs = journal_normalization_object(&pair_key, &scalar, pair.kind == ARRAY ? 1 : 0);
    const Value labels[] = {UCD_KEY("версия"), UCD_KEY("форма"), UCD_KEY("скаляры"),
                            UCD_KEY("конец"), UCD_KEY("состояние"), UCD_KEY("раскрытия"),
                            UCD_KEY("ccc"), UCD_KEY("пары")};
    Value input[] = {
        UCD_KEY("17.0.0"), UCD_KEY("NFC"), decomposition, (Value){1, 0, BOOL}, (Value){0, 0, NIL},
        journal_normalization_object((Value[]){decimal_text(scalar)}, &forms, 1),
        ccc_pages, pairs
    };
    Value nfc = normalization_main(journal_normalization_object(labels, input, 8));
    if (failed || !equal(path(nfc, UCD_KEY("выход"), 0), expected_nfc)) return 1;
    input[1] = UCD_KEY("NFD");
    input[2] = composed_scalar;
    Value nfd = normalization_main(journal_normalization_object(labels, input, 8));
    return failed || !equal(path(nfd, UCD_KEY("выход"), 0), expected_nfd);
}

int fuma_check_normalization_journal(const unsigned char *unicode, uint32_t unicode_size,
                                    const unsigned char *exclusions, uint32_t exclusion_size) {
    PropertySpan unicode_source = {unicode, unicode + unicode_size};
    PropertySpan exclusion_source = {exclusions, exclusions + exclusion_size};
    return check_journal_normalization_pair(unicode_source, exclusion_source,
               UCD_KEY("0041"), UCD_KEY("030A"), UCD_KEY("197,"), UCD_KEY("65,778,")) ||
           check_journal_normalization_pair(unicode_source, exclusion_source,
               UCD_KEY("0065"), UCD_KEY("0301"), UCD_KEY("233,"), UCD_KEY("101,769,")) ||
           check_journal_normalization_pair(unicode_source, exclusion_source,
               UCD_KEY("0915"), UCD_KEY("093C"), UCD_KEY("2325,2364,"), UCD_KEY("2325,2364,"));
}
