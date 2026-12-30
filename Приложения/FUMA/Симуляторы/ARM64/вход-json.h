// Вход одного вызова. Текстовые значения живут до следующего разбора.
#include "строка-json.h"

enum { GRAPH_DUPLICATE_KEY = 20, GRAPH_INPUT_LIMIT = 21 };
static unsigned char json_bytes[262144];
#include "ключи-json.h"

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

static Value json_scalar(BlockLine *line) {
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
    return json_integer(line);
}

#include "контейнеры-json.h"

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
    unsigned before = cursor;
    json_key_cursor = 0;
    Value result = json_value(&line);
    json_space(&line);
    if (failed || line.p != line.end) {
        cursor = before;
        return graph_error(GRAPH_SCHEMA_ERROR);
    }
    return result;
}
