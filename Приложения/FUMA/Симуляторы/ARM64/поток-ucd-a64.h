// Байтовый адаптер начального журнала. Порция содержит перекрытие и одну новую запись.
typedef struct { const unsigned char *start; uint32_t length; } Span;
enum { UCD_FIELDS_PER_ROW = 15 };
typedef struct {
    Span fields[UCD_FIELDS_PER_ROW];
    uint32_t offset, count;
    int complete;
} Row;
typedef struct { const unsigned char *next, *end; int invalid; } Oracle;
typedef enum { UCD_OK, UCD_LINE, UCD_FIELDS, UCD_HEX, UCD_ORDER, UCD_CATEGORY,
               UCD_RANGE, UCD_ORACLE } UcdCode;
typedef struct { UcdCode code; uint32_t offset; } UcdResult;

typedef struct { Oracle rows, intervals; } Tables;

static uint32_t oracle_number(Oracle *oracle, unsigned width) {
    if ((uint64_t)(oracle->end - oracle->next) < width) {
        oracle->invalid = 1;
        return 0;
    }
    uint32_t value = 0;
    for (unsigned i = 0; i < width; ++i)
        value |= (uint32_t)*oracle->next++ << (8 * i);
    return value;
}

static int oracle_field(Oracle *oracle, Value field) {
    uint32_t length = oracle_number(oracle, 2);
    if (oracle->invalid || (uint64_t)(oracle->end - oracle->next) < length)
        return 0;
    Value expected = text(oracle->next, length);
    oracle->next += length;
    return field.kind == TEXT && same_text(field, expected);
}

static Value view(Span field) { return text(field.start, field.length); }

#define KEY(name) text(name, sizeof(name) - 1)

static Row read_row(const unsigned char **next, const unsigned char *end,
                    const unsigned char *source) {
    Row row = {.offset = (uint32_t)(*next - source), .complete = 1};
    const unsigned char *field = *next;
    while (*next < end) {
        const unsigned char *at = (*next)++;
        unsigned char byte = *at;
        if (byte == ';' || byte == '\n') {
            if (row.count < UCD_FIELDS_PER_ROW)
                row.fields[row.count] = (Span){field, (uint32_t)(at - field)};
            ++row.count;
            field = *next;
            if (byte == '\n')
                return row;
        } else if (byte < 0x20 || byte > 0x7e) {
            row.complete = 0;
        }
    }
    row.complete = 0;
    return row;
}

static Value raw_row(const Row *row) {
    if (!row)
        return (Value){0, 0, NIL};

    // Разметка графа читает поля только после проверок строки и числа полей.
    uint32_t count = row->count;
    if (count > UCD_FIELDS_PER_ROW)
        count = UCD_FIELDS_PER_ROW + 1;
    Value fields = reserve(ARRAY, count);
    if (count == UCD_FIELDS_PER_ROW && row->complete) {
        Span code = row->fields[0];
        // Разметка графа различает длины 4…6 и отбрасывает всё за границей.
        uint32_t length = code.length > 6 ? 7 : code.length;
        Value bytes = reserve(ARRAY, length);
        for (uint32_t i = 0; i < length; ++i)
            cells[bytes.data + i] = (Value){code.start[i], 0, INT};
        cells[fields.data] = bytes;
        for (unsigned i = 1; i < UCD_FIELDS_PER_ROW; ++i)
            cells[fields.data + i] = view(row->fields[i]);
    }
    Value object = reserve(OBJECT, 3);
    cells[object.data] = KEY("смещение");
    cells[object.data + 1] = (Value){row->offset, 0, INT};
    cells[object.data + 2] = KEY("строка");
    cells[object.data + 3] = (Value){row->complete, 0, BOOL};
    cells[object.data + 4] = KEY("поля");
    cells[object.data + 5] = fields;
    return object;
}

static Value fold_row(const Row *previous, const Row *row, int last) {
    cursor = 0;
    failed = 0;
    Value input = reserve(OBJECT, 2);
    Value rows = reserve(ARRAY, 2);
    cells[rows.data] = raw_row(previous);
    cells[rows.data + 1] = raw_row(row);
    cells[input.data] = KEY("строки");
    cells[input.data + 1] = rows;
    cells[input.data + 2] = KEY("конец");
    cells[input.data + 3] = (Value){last, 0, BOOL};
    return graph_main(input);
}

static int compare_row(Oracle *expected, const Row *source, Value result) {
    if (result.kind != ARRAY || result.count != 3)
        return 0;
    const Value *row = &cells[result.data];
    Value point = row[0];
    Value scalar = row[1];
    Value fields = row[2];
    if (oracle_number(expected, 4) != source->offset || point.kind != INT ||
        oracle_number(expected, 4) != point.data)
        return 0;
    uint32_t expected_scalar = oracle_number(expected, 4);
    if (expected_scalar == UINT32_MAX ? scalar.kind != NIL : scalar.kind != INT || scalar.data != expected_scalar)
        return 0;
    if (fields.kind != ARRAY || fields.count != UCD_FIELDS_PER_ROW)
        return 0;
    for (unsigned i = 0; i < UCD_FIELDS_PER_ROW; ++i) {
        Value field = cells[fields.data + i];
        if (field.kind != TEXT || !same_text(field, view(source->fields[i])) || !oracle_field(expected, field))
            return 0;
    }
    const unsigned selected[] = {1, 2, 3, 4, 9, 12, 13, 14};
    for (unsigned i = 0; i < sizeof(selected) / sizeof(selected[0]); ++i)
        if (!oracle_field(expected, cells[fields.data + selected[i]]))
            return 0;
    return !expected->invalid;
}

static int compare_interval(Oracle *expected, Value result) {
    if (result.kind != ARRAY || result.count != 16)
        return 0;
    const Value *fields = &cells[result.data];
    for (unsigned i = 0; i < 2; ++i)
        if (fields[i].kind != INT || oracle_number(expected, 4) != fields[i].data)
            return 0;
    for (unsigned i = 2; i < 16; ++i)
        if (!oracle_field(expected, fields[i]))
            return 0;
    return !expected->invalid;
}

static UcdCode refusal_code(Value refusal) {
    if (refusal.kind == TEXT) {
        if (same_text(refusal, KEY("line"))) return UCD_LINE;
        if (same_text(refusal, KEY("fields"))) return UCD_FIELDS;
        if (same_text(refusal, KEY("hex"))) return UCD_HEX;
        if (same_text(refusal, KEY("order"))) return UCD_ORDER;
        if (same_text(refusal, KEY("range"))) return UCD_RANGE;
    }
    return UCD_ORACLE;
}

static UcdResult check_ucd(const unsigned char *source, uint32_t length, Tables *expected) {
    const unsigned char *next = source;
    const unsigned char *end = source + length;
    uint32_t row_count = 0, interval_count = 0, pair_count = 0;
    Row previous;
    while (next < end) {
        Row row = read_row(&next, end, source);
        Value packet = fold_row(row_count ? &previous : 0, &row, next == end);
        // После разметки полей граф записи проверяет ключ категории и предел кода.
        if (failed == GRAPH_MISSING_KEY_ERROR)
            return (UcdResult){UCD_CATEGORY, row.offset};
        if (failed == GRAPH_REQUIRED_RANGE_ERROR)
            return (UcdResult){UCD_ORDER, row.offset};
        if (failed || packet.kind != ARRAY || packet.count != 3 ||
            cells[packet.data].kind != NIL || cells[packet.data + 2].kind != NIL)
            return (UcdResult){UCD_ORACLE, row.offset};
        Value result = cells[packet.data + 1];
        Value refusal = path(result, KEY("отказ"), 1);
        if (refusal.kind != NIL) {
            Value offset = path(result, KEY("смещение"), 0);
            if (offset.kind != INT || offset.data != row.offset)
                return (UcdResult){UCD_ORACLE, row.offset};
            return (UcdResult){refusal_code(refusal), (uint32_t)offset.data};
        }
        Value record = path(result, KEY("строка"), 0);
        Value interval = path(result, KEY("интервал"), 0);
        if (failed || (expected && !compare_row(&expected->rows, &row, record)))
            return (UcdResult){UCD_ORACLE, row.offset};
        if (interval.kind != NIL) {
            if (expected && !compare_interval(&expected->intervals, interval))
                return (UcdResult){UCD_ORACLE, row.offset};
            ++interval_count;
            if (interval.kind == ARRAY && interval.count == 16 &&
                cells[interval.data].data < cells[interval.data + 1].data)
                ++pair_count;
        }
        previous = row;
        ++row_count;
    }
    if (!row_count)
        return (UcdResult){UCD_LINE, 0};
    if (expected && (expected->rows.next != expected->rows.end ||
        expected->intervals.next != expected->intervals.end ||
        row_count != 40575 || interval_count != 40555 || pair_count != 20))
        return (UcdResult){UCD_ORACLE, length};
    return (UcdResult){UCD_OK, length};
}

#define PREFIX "0041;LATIN CAPITAL LETTER A;Lu;0;L;;;;;N;;;;0061;\n"
#define CHECK_BAD(tail, expected_code) do { \
    static const unsigned char sample[] = PREFIX tail; \
    UcdResult result = check_ucd(sample, sizeof(sample) - 1, 0); \
    if (result.code != expected_code || result.offset != sizeof(PREFIX) - 1) return 1; \
} while (0)

static int check_addressed_fixtures(Oracle fixtures) {
    while (fixtures.next < fixtures.end) {
        uint32_t length = oracle_number(&fixtures, 4);
        uint32_t code = oracle_number(&fixtures, 4);
        uint32_t offset = oracle_number(&fixtures, 4);
        if (fixtures.invalid || (uint64_t)(fixtures.end - fixtures.next) < length)
            return 0;
        UcdResult actual = check_ucd(fixtures.next, length, 0);
        if (actual.code != code || actual.offset != offset)
            return 0;
        fixtures.next += length;
    }
    return 1;
}

int fuma_check_ucd(const unsigned char *source, uint64_t length,
                   const unsigned char *rows, const unsigned char *rows_end,
                   const unsigned char *intervals, const unsigned char *intervals_end,
                   const unsigned char *fixtures, const unsigned char *fixtures_end) {
    Tables expected = {{rows, rows_end, 0}, {intervals, intervals_end, 0}};
    if (length != 2198209 || check_ucd(source, (uint32_t)length, &expected).code != UCD_OK)
        return 1;
    CHECK_BAD("0042;TOO FEW\n", UCD_FIELDS);
    CHECK_BAD("0042;TRUNCATED", UCD_LINE);
    CHECK_BAD("004G;BAD HEX;Lu;0;L;;;;;N;;;;;\n", UCD_HEX);
    CHECK_BAD("0041;DUPLICATE;Lu;0;L;;;;;N;;;;;\n", UCD_ORDER);
    CHECK_BAD("0042;UNKNOWN CATEGORY;XX;0;L;;;;;N;;;;;\n", UCD_CATEGORY);
    CHECK_BAD("0042;<RANGE, Last>;Lu;0;L;;;;;N;;;;;\n", UCD_RANGE);
    CHECK_BAD("0042;<RANGE, First>;Lu;0;L;;;;;N;;;;;\n", UCD_RANGE);
    return check_addressed_fixtures((Oracle){fixtures, fixtures_end, 0}) ? 0 : 1;
}
