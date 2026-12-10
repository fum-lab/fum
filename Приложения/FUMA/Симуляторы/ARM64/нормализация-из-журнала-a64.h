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

static Value journal_normalization_row(PropertySpan source, Value code) {
    while (source.start < source.end) {
        const unsigned char *end = separator(source, '\n');
        PropertySpan row = {source.start, end};
        source.start = end == source.end ? end : end + 1;
        const unsigned char *separator_here = separator(row, ';');
        if (!same_text(text(row.start, (uint32_t)(separator_here - row.start)), code)) continue;
        PropertySpan fields[6];
        for (unsigned index = 0; index < 6; ++index) {
            separator_here = separator(row, ';');
            if (separator_here == row.end) return invalid();
            fields[index] = (PropertySpan){row.start, separator_here};
            row.start = separator_here + 1;
        }
        Value item = reserve(OBJECT, 3);
        if (failed) return item;
        cells[item.data] = UCD_KEY("код");
        cells[item.data + 1] = property_bytes(fields[0]);
        cells[item.data + 2] = UCD_KEY("класс");
        cells[item.data + 3] = property_bytes(fields[3]);
        cells[item.data + 4] = UCD_KEY("лексемы");
        cells[item.data + 5] = journal_normalization_tokens(fields[5]);
        return item;
    }
    return invalid();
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

int fuma_check_normalization_journal(const unsigned char *unicode, uint32_t unicode_size,
                                    const unsigned char *exclusions, uint32_t exclusion_size) {
    PropertySpan unicode_source = {unicode, unicode + unicode_size};
    PropertySpan exclusion_source = {exclusions, exclusions + exclusion_size};
    PropertyRange ranges[PROPERTY_BLOCK];
    uint32_t count;
    if (build_property_record(exclusion_source, PROPERTY_KINDS, 0, ranges, PROPERTY_BLOCK, &count))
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
    cells[rows.data] = journal_normalization_row(unicode_source, UCD_KEY("0041"));
    cells[rows.data + 1] = journal_normalization_row(unicode_source, UCD_KEY("030A"));
    cells[rows.data + 2] = journal_normalization_row(unicode_source, UCD_KEY("00C5"));
    const Value table_labels[] = {UCD_KEY("строки"), UCD_KEY("исключения")};
    Value table_values[] = {rows, intervals};
    Value tables = normalization_tables_main(journal_normalization_object(table_labels, table_values, 2));
    Value mark = path(path(tables, guest_int(1), 0), UCD_KEY("класс"), 0);
    Value composed = path(tables, guest_int(2), 0);
    Value pair = path(composed, UCD_KEY("композиция"), 0);
    Value decomposition = path(path(composed, UCD_KEY("декомпозиция"), 0), guest_int(2), 0);
    if (failed || mark.kind != ARRAY || pair.kind != ARRAY || decomposition.kind != ARRAY ||
        !equal(path(pair, guest_int(0), 0), guest_int(65)) ||
        !equal(path(pair, guest_int(1), 0), guest_int(778)))
        return 1;
    Value ccc = reserve(ARRAY, 1);
    Value forms = reserve(ARRAY, 2);
    Value composed_scalar = reserve(ARRAY, 1);
    if (failed) return 1;
    cells[ccc.data] = mark;
    cells[forms.data] = decomposition;
    cells[forms.data + 1] = decomposition;
    cells[composed_scalar.data] = path(pair, guest_int(2), 0);
    const Value labels[] = {UCD_KEY("версия"), UCD_KEY("форма"), UCD_KEY("скаляры"),
                            UCD_KEY("конец"), UCD_KEY("состояние"), UCD_KEY("раскрытия"),
                            UCD_KEY("ccc"), UCD_KEY("пары")};
    Value input[] = {
        UCD_KEY("17.0.0"), UCD_KEY("NFC"), decomposition, (Value){1, 0, BOOL}, (Value){0, 0, NIL},
        journal_normalization_object((Value[]){UCD_KEY("197")}, &forms, 1),
        journal_normalization_object((Value[]){UCD_KEY("0"), UCD_KEY("3")}, (Value[]){reserve(ARRAY, 0), ccc}, 2),
        journal_normalization_object((Value[]){UCD_KEY("65/778")}, cells + composed_scalar.data, 1)
    };
    Value nfc = normalization_main(journal_normalization_object(labels, input, 8));
    if (failed || !equal(path(nfc, UCD_KEY("выход"), 0), UCD_KEY("197,"))) return 1;
    input[1] = UCD_KEY("NFD");
    input[2] = composed_scalar;
    Value nfd = normalization_main(journal_normalization_object(labels, input, 8));
    return failed || !equal(path(nfd, UCD_KEY("выход"), 0), UCD_KEY("65,778,"));
}
