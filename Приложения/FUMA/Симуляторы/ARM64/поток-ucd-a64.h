// Байтовый адаптер начального журнала. Каждая запись передаётся графу FUMA.
typedef struct { const unsigned char *start; uint32_t length; } Span;
typedef struct { Span fields[15]; } Row;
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

static UcdCode read_row(const unsigned char **next, const unsigned char *end, Row *row) {
    const unsigned char *field = *next;
    unsigned count = 0;
    int excess_fields = 0;
    while (*next < end) {
        const unsigned char *at = (*next)++;
        unsigned char byte = *at;
        if (byte == ';' || byte == '\n') {
            if (count < 15)
                row->fields[count++] = (Span){field, (uint32_t)(at - field)};
            else
                excess_fields = 1;
            field = *next;
            if (byte == '\n')
                return count == 15 && !excess_fields ? UCD_OK : UCD_FIELDS;
        } else if (byte < 0x20 || byte > 0x7e) {
            return UCD_LINE;
        }
    }
    return UCD_LINE;
}

static UcdCode project_row(Row row, Value *result) {
    Span hex = row.fields[0];
    if (hex.length < 4 || hex.length > 6)
        return UCD_HEX;
    for (uint32_t i = 0; i < hex.length; ++i) {
        unsigned char ch = hex.start[i];
        if (!((ch >= '0' && ch <= '9') || (ch >= 'A' && ch <= 'F')))
            return UCD_HEX;
    }
    // Граница строки задана ASCII, а числовое значение вычисляет исходный граф.
    if (hex.length == 6 && (hex.start[0] > '1' || (hex.start[0] == '1' && hex.start[1] > '0')))
        return UCD_ORDER;

    cursor = 0;
    failed = 0;
    Value input = reserve(ARRAY, 15);
    Value bytes = reserve(ARRAY, hex.length);
    for (uint32_t i = 0; i < hex.length; ++i)
        cells[bytes.data + i] = (Value){hex.start[i], 0, INT};
    cells[input.data] = bytes;
    for (unsigned i = 1; i < 15; ++i)
        cells[input.data + i] = view(row.fields[i]);
    *result = graph_main(input);
    return failed ? UCD_CATEGORY : UCD_OK;
}

#define KEY(name) text(name, sizeof(name) - 1)

static int compare_row(Oracle *expected, Row source, Value result, uint32_t offset) {
    if (result.kind != OBJECT || (result.count != 10 && result.count != 11))
        return 0;
    Value point = path(result, KEY("кодоваяТочка"), 0);
    Value scalar = path(result, KEY("скаляр"), 0);
    if (oracle_number(expected, 4) != offset || point.kind != INT ||
        oracle_number(expected, 4) != point.data)
        return 0;
    uint32_t expected_scalar = oracle_number(expected, 4);
    if (expected_scalar == UINT32_MAX ? scalar.kind != NIL : scalar.kind != INT || scalar.data != expected_scalar)
        return 0;
    int graph_fields = result.count == 11;
    Value fields = graph_fields ? path(result, KEY("поля"), 0) : (Value){0, 0, NIL};
    if (graph_fields && (fields.kind != ARRAY || fields.count != 15))
        return 0;
    for (unsigned i = 0; i < 15; ++i) {
        Value raw = view(source.fields[i]);
        Value value = graph_fields ? cells[fields.data + i] : raw;
        if (value.kind != TEXT || !same_text(value, raw) || !oracle_field(expected, value))
            return 0;
    }

    Value keys[] = { KEY("имя"), KEY("категория"), KEY("классКомбинирования"),
        KEY("двунаправленныйКласс"), KEY("отражаемый"), KEY("верхнийРегистр"),
        KEY("нижнийРегистр"), KEY("титульныйРегистр") };
    for (unsigned i = 0; i < sizeof(keys) / sizeof(keys[0]); ++i)
        if (!oracle_field(expected, path(result, keys[i], 0)))
            return 0;
    return !expected->invalid && !failed;
}

static int compare_interval(Oracle *expected, uint32_t first, uint32_t last, Span label, Row row) {
    if (oracle_number(expected, 4) != first || oracle_number(expected, 4) != last ||
        !oracle_field(expected, view(label)))
        return 0;
    for (unsigned i = 2; i < 15; ++i)
        if (!oracle_field(expected, view(row.fields[i])))
            return 0;
    return !expected->invalid;
}

static int range_label(Span name, Value suffix, Span *label) {
    if (name.length <= suffix.count + 1 || name.start[0] != '<' ||
        !same_text(text(name.start + name.length - suffix.count, suffix.count), suffix))
        return 0;
    *label = (Span){name.start + 1, name.length - suffix.count - 1};
    return 1;
}

static int same_properties(Row first, Row last) {
    for (unsigned i = 2; i < 15; ++i)
        if (!same_text(view(first.fields[i]), view(last.fields[i])))
            return 0;
    return 1;
}

static UcdResult check_ucd(const unsigned char *source, uint32_t length, Tables *expected) {
    const unsigned char *next = source;
    const unsigned char *end = source + length;
    uint32_t row_count = 0, interval_count = 0, pair_count = 0;
    uint32_t previous = 0, first = 0, first_offset = 0;
    Span first_label = {0};
    Row first_row;
    int pending = 0;
    while (next < end) {
        uint32_t offset = (uint32_t)(next - source);
        Row row;
        Value result;
        UcdCode code = read_row(&next, end, &row);
        if (code == UCD_OK)
            code = project_row(row, &result);
        if (code != UCD_OK)
            return (UcdResult){code, offset};
        Value point_value = path(result, KEY("кодоваяТочка"), 0);
        uint32_t point = (uint32_t)point_value.data;
        if (point_value.kind != INT || (row_count && point <= previous))
            return (UcdResult){UCD_ORDER, offset};
        previous = point;
        ++row_count;
        if (expected && !compare_row(&expected->rows, row, result, offset))
            return (UcdResult){UCD_ORACLE, offset};
        Span label;
        if (pending) {
            if (!range_label(row.fields[1], KEY(", Last>"), &label) ||
                !same_text(view(first_label), view(label)) || !same_properties(first_row, row))
                return (UcdResult){UCD_RANGE, offset};
            if (expected && !compare_interval(&expected->intervals, first, point, first_label, first_row))
                return (UcdResult){UCD_ORACLE, offset};
            pending = 0;
            ++pair_count;
            ++interval_count;
        } else if (range_label(row.fields[1], KEY(", First>"), &label)) {
            pending = 1;
            first = point;
            first_offset = offset;
            first_label = label;
            first_row = row;
        } else if (range_label(row.fields[1], KEY(", Last>"), &label)) {
            return (UcdResult){UCD_RANGE, offset};
        } else {
            if (expected && !compare_interval(&expected->intervals, point, point, row.fields[1], row))
                return (UcdResult){UCD_ORACLE, offset};
            ++interval_count;
        }
    }
    if (pending)
        return (UcdResult){UCD_RANGE, first_offset};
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
