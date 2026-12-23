// Вход одного вызова. Текстовые значения живут до следующего разбора.
#include "строка-json.h"

enum { GRAPH_DUPLICATE_KEY = 20, GRAPH_INPUT_LIMIT = 21 };
static unsigned char json_bytes[262144];
#include "ключи-json.h"
static Value json_fields[2 * INPUT_MAX_NODES];

static void json_space(BlockLine *line) {
    skip_space(line);
    while (line->p < line->end && *line->p == '\n') {
        ++line->p;
        skip_space(line);
    }
}

static Value json_integer(BlockLine *line) {
    int negative = *line->p == '-';
    line->p += negative;
    if (line->p == line->end || *line->p < '0' || *line->p > '9')
        return graph_error(GRAPH_SCHEMA_ERROR);
    uint64_t magnitude = 0, limit = (uint64_t)INT64_MAX + negative;
    int zero = *line->p == '0';
    do {
        unsigned digit = *line->p++ - '0';
        if (magnitude > (limit - digit) / 10) return graph_error(GRAPH_SCHEMA_ERROR);
        magnitude = magnitude * 10 + digit;
    } while (!zero && line->p < line->end && *line->p >= '0' && *line->p <= '9');
    int64_t number = magnitude > INT64_MAX ? INT64_MIN :
        negative ? -(int64_t)magnitude : (int64_t)magnitude;
    return (Value){number, 0, INT};
}

static Value json_value(BlockLine *line, unsigned depth, unsigned *remaining, unsigned start) {
    if (depth > INPUT_MAX_DEPTH || !*remaining) return graph_error(GRAPH_STRUCTURE_ERROR);
    --*remaining;
    json_space(line);
    if (line->p == line->end) return graph_error(GRAPH_SCHEMA_ERROR);
    unsigned first = *line->p;
    if (first == '"') {
        Value string;
        if (!block_string(line, &string)) return graph_error(GRAPH_SCHEMA_ERROR);
        return string;
    }
    if (first == 't' || first == 'f' || first == 'n') {
        const char *word = first == 't' ? "true" : first == 'f' ? "false" : "null";
        while (*word) {
            if (line->p == line->end || *line->p++ != *word++) return graph_error(GRAPH_SCHEMA_ERROR);
        }
        return (Value){first == 't', 0, first == 'n' ? NIL : BOOL};
    }
    if (first != '[' && first != '{') return json_integer(line);

    int object = first == '{';
    unsigned close = object ? '}' : ']', used = start;
    ++line->p;
    json_space(line);
    if (!take_byte(line, close)) {
        for (;;) {
            if (used + 1 + object > 2 * INPUT_MAX_NODES) return graph_error(GRAPH_STRUCTURE_ERROR);
            if (object) {
                Value key;
                if (!block_string(line, &key)) return graph_error(GRAPH_SCHEMA_ERROR);
                if (!json_key(used, key)) return graph_error(GRAPH_INPUT_LIMIT);
                for (unsigned i = start; i < used; i += 2)
                    if (json_same_key(i, used)) return graph_error(GRAPH_DUPLICATE_KEY);
                json_fields[used++] = key;
                json_space(line);
                if (!take_byte(line, ':')) return graph_error(GRAPH_SCHEMA_ERROR);
            }
            Value item = json_value(line, depth + 1, remaining, used);
            if (failed) return item;
            json_fields[used++] = item;
            json_space(line);
            if (take_byte(line, close)) break;
            if (!take_byte(line, ',')) return graph_error(GRAPH_SCHEMA_ERROR);
            json_space(line);
        }
    }
    Value result = reserve(object ? OBJECT : ARRAY, (used - start) / (1 + object));
    if (!failed)
        for (unsigned i = start; i < used; ++i) cells[result.data + i - start] = json_fields[i];
    return result;
}

static Value graph_json_input(Value source) {
    if (source.kind != TEXT) return graph_error(GRAPH_SCHEMA_ERROR);
    const unsigned char *bytes = (const unsigned char *)(intptr_t)source.data;
    // Текстовый вход проверяется до закрытого разбора JSON.
    for (unsigned i = 0; i < source.count;) {
        unsigned width = utf8_scalar_width(bytes + i, source.count - i);
        if (!width) return graph_error(GRAPH_INPUT_TYPE_ERROR);
        i += width;
    }
    if (source.count > sizeof json_bytes) return graph_error(GRAPH_INPUT_LIMIT);
    for (unsigned i = 0; i < source.count; ++i) json_bytes[i] = bytes[i];
    BlockLine line = {json_bytes, json_bytes + source.count};
    unsigned remaining = INPUT_MAX_NODES, before = cursor;
    json_key_cursor = 0;
    Value result = json_value(&line, 0, &remaining, 0);
    json_space(&line);
    if (failed || line.p != line.end) {
        cursor = before;
        return graph_error(GRAPH_SCHEMA_ERROR);
    }
    return result;
}
