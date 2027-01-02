#include <stdint.h>

typedef enum { NIL, BOOL, INT, TEXT, ARRAY, OBJECT, INVALID, LOOKUP } Kind;
#if defined(FUMA_RASTER_ARENA) && !defined(FUMA_SITE_SOURCES)
// Только внутренняя арена растрового выпуска. Полезная нагрузка остаётся
// 64-разрядной, длина и вид вместе занимают второе слово.
#define FUMA_COMPACT_RASTER
enum { RASTER_COUNT_MAX = UINT32_MAX >> 3 };
_Static_assert(LOOKUP < 8, "kind");
typedef struct __attribute__((packed, aligned(4))) {
    int64_t data;
    uint32_t count : 29;
    Kind kind : 3;
} Value;
_Static_assert(sizeof(Value) == 12, "raster cell");
#else
typedef struct {
    int64_t data;
    uint32_t count;
    Kind kind;
#ifdef FUMA_SITE_SOURCES
    // Метка принадлежит вхождению. Значение и сравнение от неё не зависят.
    uint32_t origin;
#endif
} Value;
#endif
typedef struct {
    enum { LOOKUP_STABLE, LOOKUP_BORROWED_TEXT_ARRAY } lifetime;
    void *context;
    Value (*get)(void *context, Value key);
} ValueLookup;

#ifndef FUMA_GRAPH_CELL_LIMIT
#ifdef FUMA_COMPACT_RASTER
#define FUMA_GRAPH_CELL_LIMIT ((512u * 1024u) / sizeof(Value))
#else
#define FUMA_GRAPH_CELL_LIMIT 32768
#endif
#endif
enum { CELL_LIMIT = FUMA_GRAPH_CELL_LIMIT };
static Value cells[CELL_LIMIT];
static uint32_t cursor;
static int failed;

#ifdef FUMA_SITE_SOURCES
#define FUMA_INPUT UINT32_MAX
#define FUMA_PARTS (UINT32_MAX - 1u)

// Новое вычисленное значение ещё не связано с производителем.
static inline Value graph_value(int64_t data, uint32_t count, Kind kind) {
    Value value = {0};
    value.data = data;
    value.count = count;
    value.kind = kind;
    return value;
}

// Целый вход и результат вызова закрывают прежние метки поддерева.
static inline Value graph_part(Value container, uint32_t offset) {
    Value part = cells[container.data + offset];
    if (container.origin != FUMA_PARTS) part.origin = container.origin;
    return part;
}
#else
// В обычном выпуске сохраняем исходные литералы и прямые обращения к ячейкам.
#ifdef FUMA_COMPACT_RASTER
static inline Value graph_value(int64_t data, uint32_t count, Kind kind);
#else
#define graph_value(d,c,k) ((Value){(d),(c),(k)})
#endif
#define graph_part(a,i) cells[(a).data + (i)]
#endif

enum { GRAPH_VALUE_ERROR = 1, GRAPH_INPUT_TYPE_ERROR, GRAPH_OUTPUT_TYPE_ERROR,
       GRAPH_ASCII_PROFILE_ERROR, GRAPH_RANGE_ERROR, GRAPH_MISSING_KEY_ERROR,
       GRAPH_REQUIRED_RANGE_ERROR, GRAPH_DIVISION_ERROR, GRAPH_LDML_TEXT_ERROR,
       GRAPH_EDITOR_TEXT_ERROR, GRAPH_LINE_ERROR, GRAPH_PATH_ERROR, GRAPH_TYPE_ERROR,
       GRAPH_SCHEMA_ERROR, GRAPH_SCALAR_INDEX_ERROR, GRAPH_INTEGER_TYPE_ERROR,
       GRAPH_STRING_TYPE_ERROR, GRAPH_DEPENDENCY_CYCLE,
       // 19–21 заняты проверкой структуры входа и чтением JSON.
       GRAPH_CELL_SHORTAGE = 22 };

static inline Value graph_error(int code) {
    if (!failed)
        failed = code;
    return graph_value(0, 0, INVALID);
}

#ifdef FUMA_COMPACT_RASTER
static inline Value graph_value(int64_t data, uint32_t count, Kind kind) {
    if (count > RASTER_COUNT_MAX) return graph_error(GRAPH_RANGE_ERROR);
    return (Value){data, count, kind};
}
#endif
static Value invalid(void) { return graph_error(GRAPH_VALUE_ERROR); }

static inline uint64_t integer_magnitude(int64_t x) {
    return x < 0 ? 0 - (uint64_t)x : (uint64_t)x;
}

// Сортируем только свежий массив конструктора, не затрагивая аргументы графа.
static inline void order_integer_set(Value *items) {
    uint32_t used = 0;
    Value *values = cells + items->data;
    for (uint32_t i = 0; i < items->count; ++i) {
        Value item = values[i];
        if (item.kind != INT) { *items = invalid(); return; }
        uint32_t j = used;
        while (j) {
            int64_t previous = values[j - 1].data;
            if (integer_magnitude(previous) < integer_magnitude(item.data) ||
                (integer_magnitude(previous) == integer_magnitude(item.data) && previous <= item.data))
                break;
            --j;
        }
        if (j && values[j - 1].data == item.data) continue;
        for (uint32_t k = used; k > j; --k) values[k] = values[k - 1];
        values[j] = item;
        ++used;
    }
    items->count = used;
}

static Value reserve(Kind kind, uint32_t count) {
    uint32_t width = kind == OBJECT ? 2 : 1;
    if (count > (CELL_LIMIT - cursor) / width)
        return graph_error(GRAPH_CELL_SHORTAGE);
    Value result = graph_value(cursor, count, kind);
    cursor += count * width;
    return result;
}

// До границы остаются все внешние привязки. Для шага свёртки там же
// остаётся вход. Для ссылочных полей результата сохраняем арену.
static inline void retain_flat_result(uint32_t floor, Value *state) {
    if (failed || floor == cursor) return;
    if (state->kind == NIL || state->kind == BOOL || state->kind == INT) {
        cursor = floor;
        return;
    }
    if (state->kind != ARRAY || state->data < floor) return;
    uint32_t start = (uint32_t)state->data;
    if (start == floor && state->count == cursor - floor) return;
    for (uint32_t i = 0; i < state->count; ++i) {
        Kind kind = cells[start + i].kind;
        if (kind != NIL && kind != BOOL && kind != INT) return;
    }
    // Области могут пересекаться. Копируем к меньшим адресам слева направо.
    if (start != floor)
        for (uint32_t i = 0; i < state->count; ++i)
            cells[floor + i] = cells[start + i];
    state->data = floor;
    cursor = floor + state->count;
}

#ifdef FUMA_RASTER_ARENA
// Граница сдвигается только между завершёнными шагами. Массив, целиком
// созданный до неё, не может ссылаться на более поздние неизменяемые данные.
static inline int independent_cell(Value v, uint32_t floor) {
    return v.kind == BOOL || v.kind == INT || v.kind == NIL ||
        (v.kind == ARRAY && v.data + v.count <= floor);
}

// Свидетельство принадлежит одной свёртке. В [floor, flat) нет ссылок.
typedef struct { uint32_t floor, flat; } FoldArena;

// Быстрый путь для вложенных массивов в арене растеризатора. Сначала
// проверяем весь порядок размещения без записи. Потом сдвигаем влево
// детей раньше родителя. Глубина ограничивает только расход стека
// оптимизации. При отказе сохраняем весь шаг, как и для общих ссылок.
static int pack_fold_array(Value *node, FoldArena *arena, uint32_t limit,
                           uint32_t *position, unsigned levels, int move) {
    uint32_t floor = arena->floor;
    if (!levels || node->kind != ARRAY || node->data < floor ||
        node->data > limit || node->count > limit - node->data) return 0;
    uint32_t start = (uint32_t)node->data;
    if (start < *position) return 0;
    // Проверки адреса и порядка обязательны и для знакомого диапазона.
    if (!move && start + node->count <= arena->flat) {
        *position = start + node->count;
        return 1;
    }
    // Первый проход уже проверил порядок и границы всех ссылок.
    // Если массив начинается прямо в позиции записи, перед ним
    // нет места для непустых переносимых детей. Пустые дети
    // могут указывать только на ту же границу. Адреса сохраняются.
    if (move && start == *position) {
        *position += node->count;
        return 1;
    }
    for (uint32_t i = 0; i < node->count; ++i) {
        Value *part = &cells[start + i];
        if (independent_cell(*part, floor)) continue;
        if (!pack_fold_array(part, arena, start, position, levels - 1, move))
            return 0;
    }
    if (!move) {
        *position = start + node->count;
    } else {
        if (*position < arena->flat) arena->flat = *position;
        node->data = *position;
        for (uint32_t i = 0; i < node->count; ++i)
            cells[(*position)++] = cells[start + i];
    }
    return 1;
}

static inline void retain_fold_step(FoldArena *arena, uint32_t step, Value *state) {
    if (failed || step == cursor) return;
    if (state->kind != ARRAY || state->data < step) {
        arena->flat = arena->floor;
        retain_flat_result(arena->floor, state);
        return;
    }
    // Вход и захваченные значения размещены до начала свёртки.
    // После шага единственная живая точка входа в её область — состояние.
    enum { fold_pack_levels = 4 };
    uint32_t end = arena->floor;
    if (!pack_fold_array(state, arena, cursor, &end, fold_pack_levels, 0)) {
        arena->floor = arena->flat = cursor;
        return;
    }
    uint32_t next = arena->floor;
    pack_fold_array(state, arena, cursor, &next, fold_pack_levels, 1);
    cursor = next;
    if (arena->flat > cursor) arena->flat = cursor;
    while (arena->flat < cursor) {
        Kind kind = cells[arena->flat].kind;
        if (kind != BOOL && kind != INT && kind != NIL) break;
        ++arena->flat;
    }
}
#endif

static inline int truth(Value value) {
    if (value.kind != BOOL)
        graph_error(GRAPH_TYPE_ERROR);
    return value.kind == BOOL && value.data != 0;
}

static inline Value text(const void *bytes, uint32_t length) {
    return graph_value((intptr_t)bytes, length, TEXT);
}

static inline uint32_t utf8_scalar_width(const unsigned char *bytes, uint32_t length) {
    unsigned first = bytes[0];
    if (first < 0x80) return 1;
    unsigned width = first < 0xc2 ? 0 : first <= 0xdf ? 2 : first <= 0xef ? 3 : first <= 0xf4 ? 4 : 0;
    if (width == 0 || width > length)
        return 0;
    for (unsigned i = 1; i < width; ++i)
        if ((bytes[i] & 0xc0) != 0x80)
            return 0;
    if ((first == 0xe0 && bytes[1] < 0xa0) || (first == 0xed && bytes[1] >= 0xa0) ||
        (first == 0xf0 && bytes[1] < 0x90) || (first == 0xf4 && bytes[1] >= 0x90))
        return 0;
    return width;
}

// Считаем байты закрытого JSON без выделения буфера для результата.
static inline int graph_count_leaf(Value v, uint32_t *remaining) {
    uint32_t n = 0;
    switch (v.kind) {
    case NIL: n = 4; break;
    case BOOL: n = v.data ? 4 : 5; break;
    case INT: {
        uint64_t x = integer_magnitude(v.data);
        n = v.data < 0;
        do { ++n; x /= 10; } while (x);
        break;
    }
    case TEXT: {
        const unsigned char *p = (const unsigned char *)(intptr_t)v.data;
        if (v.count > *remaining) return 0;
        n = 2;
        for (uint32_t i = 0; i < v.count; ++i) {
            switch (p[i]) {
            case 34: case 92: case 8: case 9: case 10: case 12: case 13: n += 2; break;
            default: n += p[i] < 32 ? 6 : 1;
            }
        }
        break;
    }
    default: return 0;
    }
    if (n > *remaining) return 0;
    *remaining -= n;
    return 1;
}

#include "обход-ячеек.h"

static inline Value graph_json_bytes(Value v) {
    const uint32_t limit = 1048576;
    uint32_t remaining = limit;
    if (!graph_walk_json(v, &remaining)) return invalid();
    return graph_value(limit - remaining, 0, INT);
}

static inline Value graph_length(Value value) {
    if (value.kind == ARRAY || value.kind == OBJECT) return graph_value(value.count, 0, INT);
    if (value.kind != TEXT) return graph_error(GRAPH_TYPE_ERROR);
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    uint32_t count = 0;
    for (uint32_t at = 0; at < value.count; ++count) {
        uint32_t width = utf8_scalar_width(bytes + at, value.count - at);
        if (!width) return invalid();
        at += width;
    }
    return graph_value(count, 0, INT);
}

static inline Value text_scalar_at(Value value, Value index) {
    if (value.kind != TEXT) return graph_error(GRAPH_STRING_TYPE_ERROR);
    if (index.kind != INT) return graph_error(GRAPH_INTEGER_TYPE_ERROR);
    if (index.data < 0 || index.data >= value.count) return graph_error(GRAPH_SCALAR_INDEX_ERROR);
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    for (uint32_t at = 0; at < value.count;) {
        uint32_t width = utf8_scalar_width(bytes + at, value.count - at);
        if (!width) return invalid();
        if (index.data-- == 0) return text(bytes + at, width);
        at += width;
    }
    return graph_error(GRAPH_SCALAR_INDEX_ERROR);
}

static inline Value text_scalars(Value value) {
    if (value.kind != TEXT) return invalid();
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    uint32_t start = cursor;
    for (uint32_t at = 0; at < value.count;) {
        uint32_t width = utf8_scalar_width(bytes + at, value.count - at);
        if (!width || cursor == CELL_LIMIT) {
            cursor = start;
            return invalid();
        }
        uint32_t scalar = bytes[at] & (width == 1 ? 127u : 127u >> width);
        for (uint32_t i = 1; i < width; ++i)
            scalar = (scalar << 6) | (bytes[at + i] & 63u);
        cells[cursor++] = graph_value(scalar, 0, INT);
        at += width;
    }
    return graph_value(start, cursor - start, ARRAY);
}

static int same_text(Value left, Value right) {
    if (left.count != right.count)
        return 0;
    const unsigned char *a = (const unsigned char *)(intptr_t)left.data;
    const unsigned char *b = (const unsigned char *)(intptr_t)right.data;
    for (uint32_t i = 0; i < left.count; ++i)
        if (a[i] != b[i])
            return 0;
    return 1;
}

#if defined(FUMA_COPY_TRACE) && defined(FUMA_RASTER_ARENA) && defined(FUMA_COPY_OBSERVE)
static inline void copy_read(Value root, Value read, uint32_t index);
#endif
static Value borrowed_path_step(Value value, Value key, int optional, int *missing) {
    *missing = 0;
    if (value.kind == LOOKUP && key.kind == TEXT) {
        const ValueLookup *lookup = (const ValueLookup *)(intptr_t)value.data;
        Value result = lookup->get(lookup->context, key);
        if (result.kind == NIL) {
            if (!optional) return graph_error(GRAPH_MISSING_KEY_ERROR);
            *missing = 1;
        }
        return result;
    }
    if (value.kind == ARRAY && key.kind == INT) {
        if (key.data >= 0 && key.data < value.count) {
            Value part = graph_part(value, (uint32_t)key.data);
#if defined(FUMA_COPY_TRACE) && defined(FUMA_RASTER_ARENA) && defined(FUMA_COPY_OBSERVE)
            copy_read(value, part, (uint32_t)key.data);
#endif
            return part;
        }
    } else if (value.kind == OBJECT && key.kind == TEXT) {
        for (uint32_t i = 0; i < value.count; ++i) {
            uint32_t index = (uint32_t)value.data + 2 * i;
            if (same_text(cells[index], key)) {
                Value part = graph_part(value, 2 * i + 1);
#if defined(FUMA_COPY_TRACE) && defined(FUMA_RASTER_ARENA) && defined(FUMA_COPY_OBSERVE)
                // Номер пары внутри снимка не раскрывает текст ключа.
                copy_read(value, part, i);
#endif
                return part;
            }
        }
        if (!optional)
            return graph_error(GRAPH_MISSING_KEY_ERROR);
    } else {
        return invalid();
    }
    if (!optional) return graph_error(GRAPH_PATH_ERROR);
    *missing = 1;
    return graph_value(0, 0, NIL);
}

// Буфер имён связей живёт до следующего запроса. Байты самих имён устойчивы.
// В HTTP-графах компилятор видит постоянные индексы и коды операций
// при обработке каждого состояния каждого символа.
#ifdef FUMA_HTTP_INPUT
#define FUMA_HTTP_INLINE inline __attribute__((always_inline))
#else
#define FUMA_HTTP_INLINE
#endif
static FUMA_HTTP_INLINE Value path_step(Value value, Value key, int optional, int *missing) {
    Value result = borrowed_path_step(value, key, optional, missing);
    if (value.kind != LOOKUP || result.kind == INVALID || *missing) return result;
    const ValueLookup *lookup = (const ValueLookup *)(intptr_t)value.data;
    if (lookup->lifetime == LOOKUP_STABLE) return result;
    if (lookup->lifetime != LOOKUP_BORROWED_TEXT_ARRAY || result.kind != ARRAY) return invalid();
    Value snapshot = reserve(ARRAY, result.count);
    if (snapshot.kind == INVALID) return snapshot;
    for (uint32_t i = 0; i < result.count; ++i) {
        Value name = graph_part(result, i);
        if (name.kind != TEXT) return invalid();
        cells[snapshot.data + i] = name;
    }
    return snapshot;
}

static inline Value path(Value value, Value key, int optional) {
    int missing;
    return path_step(value, key, optional, &missing);
}

static inline Value without_item(Value items, Value index) {
    if (items.kind != ARRAY || index.kind != INT) return graph_error(GRAPH_SCHEMA_ERROR);
    if (index.data < 0 || index.data >= items.count) return graph_error(GRAPH_PATH_ERROR);
#ifdef FUMA_RASTER_ARENA
    // У неизменяемого массива обе крайние позиции оставляют сплошной диапазон.
    if (index.data == 0 || index.data == items.count - 1)
        return graph_value(items.data + (index.data == 0), items.count - 1, ARRAY);
#endif
    Value result = reserve(ARRAY, items.count - 1);
    if (result.kind == INVALID) return result;
#ifdef FUMA_SITE_SOURCES
    result.origin = FUMA_PARTS;
#endif
    for (uint32_t i = 0; i < result.count; ++i)
        cells[result.data + i] = graph_part(items, i + (i >= index.data));
    return result;
}

static inline Value optional_path(Value value, const Value *keys, uint32_t count, int match_shape) {
    for (uint32_t i = 0; i < count; ++i) {
        if (match_shape && value.kind != INVALID && keys[i].kind != INVALID &&
            !(value.kind == ARRAY && keys[i].kind == INT) &&
            !((value.kind == OBJECT || value.kind == LOOKUP) && keys[i].kind == TEXT))
            return graph_value(0, 0, NIL);
        int missing;
        value = path_step(value, keys[i], 1, &missing);
        if (missing || value.kind == INVALID) break;
    }
    return value;
}

#include "сравнение-ячеек.h"

static inline int dependency_before(Value a, Value b) {
    const uint8_t *x = (const uint8_t *)(intptr_t)a.data;
    const uint8_t *y = (const uint8_t *)(intptr_t)b.data;
    for (uint32_t i = 0; i < a.count && i < b.count; ++i)
        if (x[i] != y[i]) return x[i] < y[i];
    return a.count < b.count;
}

// FLK1. При открытии проверяем всю страницу, при запросе заполняем одну запись.
static inline int link_word(Value *page, uint32_t *word) {
    if (page->count < 2) return 0;
    const uint8_t *p = (const uint8_t *)(intptr_t)page->data;
    *word = p[0] | ((uint32_t)p[1] << 8);
    page->data += 2;
    page->count -= 2;
    return 1;
}

static inline int link_name(Value *page, uint32_t size, Value *name) {
    if (!size || size > 256 || size > page->count) return 0;
    *name = text((const void *)(intptr_t)page->data, size);
    page->data += size;
    page->count -= size;
    return graph_length(*name).kind == INT;
}

static inline Value dependency_page(Value page, Value key, Value buffer, uint32_t *width) {
    Value missing = graph_value(0, 0, NIL), previous = missing;
    if (page.count != 4096 || !same_text(text((const void *)(intptr_t)page.data, 4), text("FLK1", 4)))
        return invalid();
    page.data += 4;
    page.count -= 4;
    for (;;) {
        uint32_t size, count;
        Value name;
        if (!link_word(&page, &size)) return invalid();
        if (!size) {
            const uint8_t *tail = (const uint8_t *)(intptr_t)page.data;
            for (uint32_t i = 0; i < page.count; ++i) if (tail[i]) return invalid();
            return missing;
        }
        if (!link_name(&page, size, &name) || (previous.kind == TEXT && !dependency_before(previous, name))
            || !link_word(&page, &count) || count > page.count / 3) return invalid();
        previous = name;
        if (width && count > *width) *width = count;
        int found = !width && same_text(name, key);
        if (found && count > buffer.count) return invalid();
        for (uint32_t i = 0; i < count; ++i) {
            Value parent;
            if (!link_word(&page, &size) || !link_name(&page, size, &parent)) return invalid();
            if (found) cells[buffer.data + i] = parent;
        }
        if (found) return graph_value(buffer.data, count, ARRAY);
    }
}

// Снизу растёт список пар (адрес, состояние), сверху — стек обхода.
// До окончания обхода другие ячейки из этой области не выделяем.
static inline Value dependency_closure(Value roots, Value table) {
    if (roots.kind != ARRAY || (table.kind != OBJECT && table.kind != LOOKUP))
        return graph_error(GRAPH_TYPE_ERROR);
    enum { OPEN, CLOSED, ABSENT };
    uint32_t base = cursor, end = base, top = CELL_LIMIT, reached = 0;
    Value next = roots;
    for (;;) {
        if (next.kind != ARRAY) return graph_error(GRAPH_TYPE_ERROR);
        if (next.count > top - end) return invalid();
        for (uint32_t i = next.count; i; --i) {
            Value address = cells[next.data + i - 1];
            if (address.kind != TEXT || !address.count || address.count > 256)
                return graph_error(GRAPH_TYPE_ERROR);
            cells[--top] = address;
        }
        if (top == CELL_LIMIT) break;
        Value step = cells[top++];
        next = graph_value(0, 0, ARRAY);
        if (step.kind == INT) {
            cells[step.data].data = CLOSED;
            continue;
        }
        uint32_t pos = base;
        while (pos < end && !same_text(cells[pos], step)) pos += 2;
        if (pos < end) {
            if (cells[pos + 1].data == OPEN) return graph_error(GRAPH_DEPENDENCY_CYCLE);
            continue;
        }
        int missing;
        Value parents = borrowed_path_step(table, step, 1, &missing);
        // Поставщик использует заранее выделенную строку и устойчивые байты имён.
        if (failed || cursor != base) return invalid();
        if (top - end < (missing ? 2u : 3u)) return invalid();
        cells[end++] = step;
        cells[end++] = graph_value(missing ? ABSENT : OPEN, 0, INT);
        if (!missing) {
            ++reached;
            cells[--top] = graph_value(end - 1, 0, INT);
            next = parents;
        }
    }

    // Сначала разделяем пары, затем уплотняем их без дополнительной памяти.
    uint32_t absent = (end - base) / 2 - reached;
    uint32_t out = base;
    for (uint32_t i = base; i < end; i += 2) {
        if (cells[i + 1].data == ABSENT) continue;
        Value address = cells[i];
        cells[i] = cells[out];
        cells[out] = address;
        out += 2;
    }
    out = base;
    for (uint32_t i = base; i < end; i += 2) cells[out++] = cells[i];
    cursor = out;
    for (uint32_t i = base; i < out; ++i) {
        uint32_t start = i < base + reached ? base : base + reached;
        Value address = cells[i];
        uint32_t j = i;
        while (j > start && dependency_before(address, cells[j - 1])) {
            cells[j] = cells[j - 1];
            --j;
        }
        cells[j] = address;
    }
    Value result = reserve(OBJECT, 2);
    if (result.kind == INVALID) return result;
    cells[result.data] = text("достигнуты", sizeof("достигнуты") - 1);
    cells[result.data + 1] = graph_value(base, reached, ARRAY);
    cells[result.data + 2] = text("недоступны", sizeof("недоступны") - 1);
    cells[result.data + 3] = graph_value(base + reached, absent, ARRAY);
    return result;
}

static inline Value first_equal_indices(Value items) {
    if (items.kind != ARRAY) return graph_error(GRAPH_SCHEMA_ERROR);
    Value result = reserve(ARRAY, items.count);
    if (result.kind == INVALID) return result;
    for (uint32_t i = 0; i < items.count; ++i) {
        uint32_t first = 0;
        while (first < i && !equal(cells[items.data + first], cells[items.data + i]))
            ++first;
        cells[result.data + i] = graph_value(first, 0, INT);
    }
    return result;
}

static inline Value divide_exact(Value numerator, Value denominator) {
    if (denominator.kind != INT) return graph_error(GRAPH_SCHEMA_ERROR);
    if (!denominator.data) return graph_error(GRAPH_DIVISION_ERROR);
    if (numerator.kind == NIL) return numerator;
    if (numerator.kind != INT) return graph_error(GRAPH_SCHEMA_ERROR);
    if ((numerator.data == INT64_MIN && denominator.data == -1) ||
        numerator.data % denominator.data != 0)
        return graph_error(GRAPH_DIVISION_ERROR);
    return graph_value(numerator.data / denominator.data, 0, INT);
}

static inline Value divide_nonnegative(Value numerator, Value denominator) {
    if (numerator.kind != INT || denominator.kind != INT)
        return invalid();
    if (numerator.data < 0 || denominator.data <= 0)
        return graph_error(GRAPH_DIVISION_ERROR);
    return graph_value(numerator.data / denominator.data, 0, INT);
}

static inline Value decimal_text(Value value) {
    if (value.kind != INT)
        return invalid();
    enum { DECIMAL_BYTES = 20 };
    Value storage = reserve(TEXT, (DECIMAL_BYTES + sizeof(Value) - 1) / sizeof(Value));
    if (storage.kind == INVALID)
        return storage;
    char *end = (char *)&cells[storage.data] + DECIMAL_BYTES;
    char *digit = end;
    uint64_t magnitude = integer_magnitude(value.data);
    do {
        *--digit = '0' + magnitude % 10;
        magnitude /= 10;
    } while (magnitude);
    if (value.data < 0)
        *--digit = '-';
    return text(digit, (uint32_t)(end - digit));
}

static FUMA_HTTP_INLINE Value binary(Value left, Value right, char operation) {
    if (operation == '=')
        return graph_value(equal(left, right), 0, BOOL);
    if (operation != '<' && ((left.kind != INT && left.kind != NIL) ||
                             (right.kind != INT && right.kind != NIL)))
        return graph_error(GRAPH_TYPE_ERROR);
    if (operation != '<' && (left.kind == NIL || right.kind == NIL))
        return graph_value(0, 0, NIL);
    if (left.kind != INT || right.kind != INT)
        return graph_error(GRAPH_SCHEMA_ERROR);
    int64_t result;
    switch (operation) {
    case '<': return graph_value(left.data < right.data, 0, BOOL);
    case '&': return graph_value(left.data & right.data, 0, INT);
    case '|': return graph_value(left.data | right.data, 0, INT);
    case '^': return graph_value(left.data ^ right.data, 0, INT);
    case '+':
        if (!__builtin_add_overflow(left.data, right.data, &result))
            return graph_value(result, 0, INT);
        break;
    case '-':
        if (!__builtin_sub_overflow(left.data, right.data, &result))
            return graph_value(result, 0, INT);
        break;
    case '*':
        if (!__builtin_mul_overflow(left.data, right.data, &result))
            return graph_value(result, 0, INT);
        break;
    }
    return invalid();
}


#undef FUMA_HTTP_INLINE

// Первая непоместившаяся графема остаётся для следующей строки.
// Пробел между словами не сдвигает сгиб. Строка из пробелов имеет свою ширину.
typedef struct { uint32_t end; int64_t ink; } LineSpan;

static inline LineSpan first_line(Value advances, Value spaces, uint32_t start, int64_t width, int fold) {
    LineSpan last = {start, 0}, span = last;
    int onlySpaces = fold;
    int64_t used = 0;
    for (uint32_t i = start; i < advances.count; ++i) {
        Value step = cells[advances.data + i];
        Value space = spaces.kind == NIL ? graph_value(0, 0, BOOL) : cells[spaces.data + i];
        if (space.kind != BOOL || (step.kind != NIL && (step.kind != INT || step.data < 0))) {
            graph_error(GRAPH_LINE_ERROR);
            break;
        }
        if (step.kind == NIL) break;
        if (i > start && step.data > width - used) {
            if (!space.data) return last.end > start ? last : span;
            // Одиночный разделитель перед следующим словом остаётся на прежней строке.
            if (fold && (last.end==i || i+1==advances.count ||
                cells[advances.data+i+1].kind==NIL || cells[spaces.data+i+1].data))
                return (LineSpan){span.end, used};
        }
        if (step.data > INT64_MAX - used) {
            graph_error(GRAPH_LINE_ERROR);
            break;
        }
        used += step.data;
        span.end = i + 1;
        if (!space.data) onlySpaces = 0;
        if (!space.data || onlySpaces) span.ink = used;
        if (space.data) last = span;
    }
    return span;
}

typedef Value (*LineTurn)(Value);
#define LINE_KEY(s) text(s, sizeof(s)-1)
static inline Value layout_rows(Value advances, Value width, Value spaces, Value scale, LineTurn turn) {
    if (advances.kind != ARRAY || width.kind != INT || width.data <= 0 ||
        scale.kind != INT || scale.data < 1 || scale.data > 65535 ||
        (turn && width.data > 16384) ||
        (spaces.kind != NIL && (spaces.kind != ARRAY || spaces.count != advances.count)))
        return graph_error(GRAPH_LINE_ERROR);
    Value lines = reserve(ARRAY, advances.count + 1);
    if (failed) return invalid();
    lines.count = 0;
    uint32_t start = 0;
    Value x = graph_value(0, 0, INT), rtl = graph_value(0, 0, BOOL), hard = graph_value(1, 0, BOOL), empty = hard;
    for (;;) {
        Value row = reserve(ARRAY, turn ? 5 : 2);
        if (failed) return invalid();
        cells[lines.data + lines.count++] = row;
        uint32_t mark = cursor;
        int64_t room = width.data;
        Value request = graph_value(0, 0, NIL);
        if (turn) {
            Value fields[] = {
                LINE_KEY("левоеПоле"), graph_value(0, 0, INT), LINE_KEY("правоеПоле"), width,
                LINE_KEY("конецСлова"), x, LINE_KEY("предыдущаяСправаНалево"), rtl,
                LINE_KEY("новыйАбзац"), hard, LINE_KEY("пустаяСтрока"), empty,
                LINE_KEY("ширинаСтроки"), graph_value(0, 0, NIL)
            };
            request = reserve(OBJECT, sizeof(fields)/sizeof(Value)/2);
            if (failed) return invalid();
            for (uint32_t i=0; i<request.count*2; ++i) cells[request.data+i] = fields[i];
            Value pos = turn(request);
            Value available = path(pos, LINE_KEY("доступнаяШирина"), 0);
            if (failed || available.kind != INT || available.data < 0 || available.data > width.data)
                return invalid();
            room = available.data * scale.data;
        }
        LineSpan span = first_line(advances, spaces, start, room, turn!=0);
        if (failed) return invalid();
        cells[row.data] = graph_value(start, 0, INT);
        cells[row.data+1] = graph_value(span.end, 0, INT);
        if (turn) {
            cells[request.data+2*request.count-1] = graph_value(span.ink / scale.data, 0, INT);
            Value pos = turn(request);
            Value origin = path(pos, LINE_KEY("начало"), 0);
            Value direction = path(pos, LINE_KEY("направление"), 0);
            x = path(pos, LINE_KEY("конецСлова"), 0);
            if (failed || origin.kind != INT || direction.kind != INT || x.kind != INT) return invalid();
            cells[row.data+2] = origin;
            cells[row.data+3] = x;
            cells[row.data+4] = direction;
            rtl.data = direction.data < 0;
            empty.data = span.end == start;
            cursor = mark;
        }
        if (span.end == advances.count) return lines;
        hard.data = cells[advances.data+span.end].kind == NIL;
        start = span.end + hard.data;
    }
}
#undef LINE_KEY

static inline Value layout_lines(Value advances, Value width, Value spaces) {
    return layout_rows(advances, width, spaces, graph_value(1, 0, INT), 0);
}

static inline Value scan_sum(Value input, int prefixes) {
    if (input.kind != ARRAY)
        return invalid();
    Value output = prefixes ? reserve(ARRAY, input.count + 1) : graph_value(0, 0, NIL);
    if (output.kind == INVALID)
        return output;
    Value sum = graph_value(0, 0, INT);
    int unknown = 0;
    if (prefixes)
        cells[output.data] = sum;
    for (uint32_t i = 0; i < input.count; ++i) {
        Value item = cells[input.data + i];
        if (item.kind == NIL)
            unknown = 1;
        else
            sum = binary(sum, item, '+');
        if (prefixes)
            cells[output.data + i + 1] = unknown ? graph_value(0, 0, NIL) : sum;
    }
    return prefixes ? output : unknown ? graph_value(0, 0, NIL) : sum;
}

static inline Value concat(const Value *arrays, uint32_t count) {
    uint32_t length = 0;
    for (uint32_t i = 0; i < count; ++i) {
        if (arrays[i].kind != ARRAY) return graph_error(GRAPH_SCHEMA_ERROR);
        if (arrays[i].count > CELL_LIMIT - length)
            return invalid();
        length += arrays[i].count;
    }
    Value result = reserve(ARRAY, length);
    if (result.kind == INVALID)
        return result;
    uint32_t offset = (uint32_t)result.data;
#ifdef FUMA_SITE_SOURCES
    result.origin = FUMA_PARTS;
#endif
    for (uint32_t i = 0; i < count; ++i)
        for (uint32_t j = 0; j < arrays[i].count; ++j)
            cells[offset++] = graph_part(arrays[i], j);
    return result;
}

// Только диагностический выпуск хоста. До переноса состояния диапазоны
// всех внешних шагов ещё живы, включая вызовы через другие определения.
#if defined(FUMA_COPY_TRACE) && defined(FUMA_RASTER_ARENA)
#include <stdio.h>
#ifdef FUMA_COPY_OBSERVE
#include <stdlib.h>
typedef struct CopyRead {
    struct CopyRead *next;
    Value result;
    size_t length;
    uint32_t field[];
} CopyRead;
#endif
typedef struct CopyFrame {
    struct CopyFrame *parent;
    Value state;
    unsigned long long id;
    unsigned site, iteration;
#ifdef FUMA_COPY_OBSERVE
    CopyRead *reads;
#endif
} CopyFrame;
static CopyFrame *copy_frame;
static unsigned long long copy_step, copy_call;
#define FUMA_COPY_ENTER(s,i) CopyFrame frame_ = {.parent=copy_frame, .state=(s), .id=++copy_step, .site=__LINE__, .iteration=(i)}; copy_frame = &frame_
#ifdef FUMA_COPY_OBSERVE
// Начало диапазона накопителя может встретиться внутри пути по упаковке.
static inline void copy_read(Value root, Value read, uint32_t index) {
    if (failed || (read.kind != ARRAY && read.kind != OBJECT) || !read.count) return;
    for (CopyFrame *f = copy_frame; f; f = f->parent) {
        if (f->state.kind != ARRAY) continue;
        // Для промежуточного чтения нужен свидетель из того же живого шага.
        // При нескольких путях к диапазону достаточно одного для измерения.
        const CopyRead *prefix = NULL;
        if (root.kind != f->state.kind || root.data != f->state.data || root.count != f->state.count) {
            prefix = f->reads;
            while (prefix && (prefix->result.kind != root.kind ||
                   prefix->result.data != root.data || prefix->result.count != root.count))
                prefix = prefix->next;
            if (!prefix) continue;
        }
        const size_t start = prefix ? prefix->length : 1;
        if (start >= (SIZE_MAX - sizeof(CopyRead)) / sizeof(uint32_t)) exit(EXIT_FAILURE);
        CopyRead *p = f->reads;
        for (; p; p = p->next) {
            if (p->length != start + 1 || p->field[start] != index) continue;
            size_t j = 1;
            while (j < start && p->field[j] == prefix->field[j]) ++j;
            if (j == start) break;
        }
        if (p) continue;
        p = malloc(sizeof *p + (start + 1) * sizeof(uint32_t));
        if (!p) { perror("FUMA_COPY_OBSERVE"); exit(EXIT_FAILURE); }
        p->next = f->reads;
        p->result = read;
        p->length = start + 1;
        p->field[0] = 0;
        for (size_t j = 1; j < start; ++j) p->field[j] = prefix->field[j];
        p->field[start] = index;
        f->reads = p;
    }
}
static inline void copy_leave(void) {
    while (copy_frame->reads) {
        CopyRead *p = copy_frame->reads;
        copy_frame->reads = p->next;
        free(p);
    }
    copy_frame = copy_frame->parent;
}
#define FUMA_COPY_LEAVE() copy_leave()
#else
#define FUMA_COPY_LEAVE() copy_frame = copy_frame->parent
#endif
#if defined(FUMA_COPY_PATHS) && defined(FUMA_COPY_PATH)
#error "Choose automatic or explicit copy paths"
#endif
#ifndef FUMA_COPY_PATHS
#ifndef FUMA_COPY_PATH
#define FUMA_COPY_PATH
#endif
#define FUMA_COPY_PATHS(X) X(FUMA_COPY_PATH)
#endif
static inline void trace_copy_path(const Value *arrays, uint32_t count, unsigned site,
        Value out, unsigned long long call, const uint32_t *field, size_t length, CopyFrame *owner) {
    for (CopyFrame *f = owner ? owner : copy_frame; f; f = owner ? NULL : f->parent) {
        Value source = f->state;
        int present = source.kind == ARRAY;
        for (size_t j = 1; present && j < length; ++j) {
            if (field[j] >= source.count) { present = 0; break; }
            // Только наблюдённый путь может включать номер пары объекта.
            const uint32_t offset = source.kind == OBJECT ? 2 * field[j] + 1 : field[j];
            source = graph_part(source, offset);
            present = source.kind == ARRAY || (owner && source.kind == OBJECT && j + 1 < length);
        }
        uint32_t dest = (uint32_t)out.data;
        for (uint32_t i = 0; i < count; ++i) {
            printf("[%llu,%u,%u,%llu,%u,%u,%s,%u,%u,%u,%u,%u,[",
                f->id, f->site, f->iteration, call, site, i, present ? "true" : "false",
                present ? (unsigned)source.data : 0u, present ? (unsigned)source.count : 0u,
                (unsigned)arrays[i].data, (unsigned)arrays[i].count, dest);
            for (size_t j = 1; j < length; ++j)
                printf("%s%u", j == 1 ? "" : ",", field[j]);
            puts("]]");
            dest += arrays[i].count;
        }
    }
}
static inline Value traced_concat(const Value *arrays, uint32_t count, unsigned site) {
    Value out = concat(arrays, count);
    if (failed || out.kind != ARRAY) return out;
    const unsigned long long call = ++copy_call;
    // Нулевой элемент позволяет представить путь к самому накопителю.
#define FUMA_RECORD_PATH(...) do { \
    static const uint32_t field[] = {0, __VA_ARGS__}; \
    trace_copy_path(arrays, count, site, out, call, field, sizeof field / sizeof field[0], NULL); \
} while (0);
    FUMA_COPY_PATHS(FUMA_RECORD_PATH)
#ifdef FUMA_COPY_OBSERVE
    for (CopyFrame *f = copy_frame; f; f = f->parent)
        for (CopyRead *p = f->reads; p; p = p->next)
            if (p->result.kind == ARRAY)
                trace_copy_path(arrays, count, site, out, call, p->field, p->length, f);
#endif
#undef FUMA_RECORD_PATH
    return out;
}
#define concat(...) traced_concat(__VA_ARGS__, __LINE__)
#else
#define FUMA_COPY_ENTER(s,i) ((void)0)
#define FUMA_COPY_LEAVE() ((void)0)
#endif

// Строки живут в той же арене, что и узлы текущего вычисления.
static inline Value join_text(Value separator, Value items) {
    if (separator.kind != TEXT || items.kind != ARRAY)
        return graph_error(GRAPH_SCHEMA_ERROR);
    uint64_t length = items.count ? (uint64_t)(items.count - 1) * separator.count : 0;
    for (uint32_t i = 0; i < items.count; ++i) {
        Value item = cells[items.data + i];
        if (item.kind != TEXT)
            return graph_error(GRAPH_SCHEMA_ERROR);
        length += item.count;
    }
    if (length > (uint64_t)(CELL_LIMIT - cursor) * sizeof(Value))
        return invalid();
    const uint32_t slots = (uint32_t)((length + sizeof(Value) - 1) / sizeof(Value));
    unsigned char *start = (unsigned char *)&cells[cursor];
    cursor += slots;
    unsigned char *out = start;
    for (uint32_t i = 0; i < items.count; ++i) {
        const unsigned char *glue = (const unsigned char *)(intptr_t)separator.data;
        if (i)
            for (uint32_t j = 0; j < separator.count; ++j)
                *out++ = glue[j];
        Value item = cells[items.data + i];
        const unsigned char *bytes = (const unsigned char *)(intptr_t)item.data;
        for (uint32_t j = 0; j < item.count; ++j)
            *out++ = bytes[j];
    }
    return text(start, (uint32_t)length);
}

#ifdef FUMA_RASTER_ARENA
// join_text всегда выделяет собственные байты после аргументов. Перенос
// допустим только после завершения чтения всего массива и разделителя.
static inline Value raster_join_text(uint32_t floor, Value separator, Value items) {
    Value result = join_text(separator, items);
    if (failed || result.kind != TEXT) return result;
    const unsigned char *source = (const unsigned char *)(intptr_t)result.data;
    unsigned char *target = (unsigned char *)&cells[floor];
    if (source != target)
        for (uint32_t i = 0; i < result.count; ++i) target[i] = source[i];
    cursor = floor + (result.count + sizeof(Value) - 1) / sizeof(Value);
    return text(target, result.count);
}
#endif

// Печатный ASCII, с одиночным LF в профиле поиска по строкам.
static inline int ascii_graphemes(Value value, int allow_lf) {
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    for (uint32_t i = 0; i < value.count; ++i)
        if ((bytes[i] < 0x20 || bytes[i] > 0x7e) && !(allow_lf && bytes[i] == '\n'))
            return 0;
    return 1;
}

static inline Value find_ascii_graphemes(Value value, Value needle, Value start, Value direction) {
    if (value.kind != TEXT || needle.kind != TEXT || start.kind != INT || direction.kind != INT)
        return invalid();
    if (!ascii_graphemes(value, 1) || !ascii_graphemes(needle, 1))
        return graph_error(GRAPH_ASCII_PROFILE_ERROR);
    if (start.data < 0 || start.data > value.count || (direction.data != 1 && direction.data != -1))
        return graph_error(GRAPH_RANGE_ERROR);
    if (needle.count != 0 && needle.count <= value.count) {
        const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
        int64_t limit = value.count - needle.count;
        for (int64_t i = start.data + direction.data; i >= 0 && i < value.count; i += direction.data)
            if (i <= limit && same_text(text(bytes + i, needle.count), needle))
                return graph_value(i, 0, INT);
    }
    return graph_value(0, 0, NIL);
}

static inline Value ascii_grapheme_count(Value value) {
    if (value.kind != TEXT)
        return invalid();
    if (!ascii_graphemes(value, 0))
        return graph_error(GRAPH_ASCII_PROFILE_ERROR);
    return graph_value(value.count, 0, INT);
}

static inline Value splice_text(Value value, uint32_t begin_byte, uint32_t end_byte, Value insert) {
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    Value joined;
    if (insert.count == 0 && begin_byte == 0) {
        joined = text(bytes + end_byte, value.count - end_byte);
    } else if (insert.count == 0 && end_byte == value.count) {
        joined = text(bytes, begin_byte);
    } else {
        Value parts = reserve(ARRAY, 3);
        if (parts.kind == INVALID)
            return parts;
        cells[parts.data] = text(bytes, begin_byte);
        cells[parts.data + 1] = insert;
        cells[parts.data + 2] = text(bytes + end_byte, value.count - end_byte);
        joined = join_text(text("", 0), parts);
    }
    return joined;
}

typedef Value (*BlockStep)(Value);
typedef Value (*ReadDocument)(Value, Value, Value *, BlockStep);

static inline Value empty_document(Value state) {
    Value result = reserve(ARRAY, 2);
    if (failed) return invalid();
    cells[result.data] = state;
    cells[result.data + 1] = graph_value(0, 0, ARRAY);
    return result;
}

static inline Value advance_block(Value state, Value block, BlockStep step) {
    Value argument = reserve(ARRAY, 2);
    if (failed) return invalid();
    cells[argument.data] = state;
    cells[argument.data + 1] = block;
    Value result = step(argument);
    if (failed || result.kind != ARRAY || result.count != 2) return invalid();
    Value answer = cells[result.data + 1];
    if (cells[result.data].kind != INT || answer.kind != ARRAY || answer.count > 1 ||
        (answer.count && cells[answer.data].kind != TEXT)) return invalid();
    return result;
}

static inline Value run_document(Value state, Value stop, Value blocks, BlockStep step) {
    uint32_t floor = cursor;
    Value result = empty_document(state);
    if (failed) return invalid();
    for (uint32_t i = 0; i < blocks.count; ++i) {
        Value block = cells[blocks.data + i];
        if (block.kind != ARRAY || block.count > 65) return invalid();
        for (uint32_t j = 0; j < block.count; ++j) {
            Value pair = cells[block.data + j];
            if (pair.kind != ARRAY || pair.count != 2 || cells[pair.data].kind != TEXT ||
                cells[pair.data + 1].kind != TEXT) return invalid();
        }
        if (state.data == stop.data) continue;
        // Между шагами нужен только целый режим. Последний результат живёт до сверки.
        cursor = floor;
        result = advance_block(state, block, step);
        if (failed) return invalid();
        state = cells[result.data];
    }
    return result;
}

static inline Value next_document(Value start, Value stop, Value *records, BlockStep step) {
    uint32_t n = 0;
    while (n < records->count && cells[records->data + n].kind != NIL) ++n;
    if (n == records->count) return invalid();
    Value blocks = graph_value(records->data, n, ARRAY);
    records->data += n + 1;
    records->count -= n + 1;
    return run_document(start, stop, blocks, step);
}

static inline Value run_batch(Value start, Value stop, Value records, BlockStep step,
                              Value count, ReadDocument read_document) {
    if (count.kind != INT || count.data < 1 || count.data > 1024) return invalid();
    uint32_t checkpoint = cursor;
    Value results = reserve(ARRAY, (uint32_t)count.data);
    if (failed) return invalid();
    for (uint32_t i = 0; i < results.count; ++i) {
        Value pair = reserve(ARRAY, 2);
        Value answer = reserve(ARRAY, 1);
        if (failed) goto reject;
        uint32_t floor = cursor;
        Value result = read_document(start, stop, &records, step);
        if (failed) goto reject;
        cells[results.data + i] = pair;
        cells[pair.data] = cells[result.data];
        Value strings = cells[result.data + 1];
        answer.count = strings.count;
        cells[pair.data + 1] = answer;
        cursor = floor;
        if (strings.count) {
            // Источник лежит во входе, константах или не ниже floor. Копируем вперёд.
            Value value = cells[strings.data];
            uint32_t size = value.count;
            if (size > (CELL_LIMIT - cursor) * sizeof(Value)) goto reject;
            unsigned char *dest = (unsigned char *)&cells[cursor];
            const unsigned char *source = (const unsigned char *)(intptr_t)value.data;
            for (uint32_t j = 0; j < size; ++j) dest[j] = source[j];
            cursor += (size + sizeof(Value) - 1) / sizeof(Value);
            cells[answer.data] = text(dest, size);
        }
    }
    if (!records.count) return results;
reject:
    cursor = checkpoint;
    return invalid();
}

static inline Value run_series(Value start, Value stop, Value records, BlockStep step) {
    if (!records.count) return invalid();
    Value count = cells[records.data++];
    --records.count;
    return run_batch(start, stop, records, step, count, next_document);
}

// Входные порции содержат целые записи. true завершает серию, null — документ.
static inline Value run_session(Value start, Value stop, Value chunks, Value (*step)(Value)) {
    uint32_t documents = 0, pending = 0, capacity = 0;
    for (uint32_t i = 0; i < chunks.count; ++i) {
        Value chunk = cells[chunks.data + i];
        if (chunk.kind != ARRAY) return invalid();
        for (uint32_t j = 0; j < chunk.count; ++j) {
            Value record = cells[chunk.data + j];
            if (record.kind == BOOL && record.data) pending = 0;
            else {
                if (pending == CELL_LIMIT) return invalid();
                if (++pending > capacity) capacity = pending;
                if (record.kind == NIL) ++documents;
            }
        }
    }
    Value result = reserve(ARRAY, 2);
    Value output = reserve(ARRAY, documents);
    Value records = reserve(ARRAY, capacity);
    if (failed) return invalid();
    output.count = records.count = 0;
    int complete = 0;
    for (uint32_t i = 0; i < chunks.count; ++i) {
        Value chunk = cells[chunks.data + i];
        for (uint32_t j = 0; j < chunk.count; ++j) {
            Value record = cells[chunk.data + j];
            if (record.kind != BOOL || !record.data) {
                cells[records.data + records.count++] = record;
                continue;
            }
            Value batch = run_series(start, stop, records, step);
            if (failed) {
                if (failed != GRAPH_VALUE_ERROR) return invalid();
                failed = 0;
                goto finish;
            }
            if (batch.count > documents - output.count) return invalid();
            for (uint32_t k = 0; k < batch.count; ++k)
                cells[output.data + output.count++] = cells[batch.data + k];
            records.count = 0;
        }
    }
    complete = records.count == 0;
finish:
    cells[result.data] = graph_value(complete, 0, BOOL);
    cells[result.data + 1] = output;
    return result;
}

static inline Value run_blocks(Value input, Value (*step)(Value),
                               Value (*run)(Value, Value, Value, Value (*)(Value))) {
    if (failed || input.kind != ARRAY || input.count != 3) return invalid();
    Value start = cells[input.data], stop = cells[input.data + 1], records = cells[input.data + 2];
    if (start.kind != INT || stop.kind != INT || records.kind != ARRAY) return invalid();
    return run(start, stop, records, step);
}

static inline Value split_markers(Value source, Value before, Value after) {
    if (source.kind != TEXT || before.kind != INT || after.kind != INT) return invalid();
    if ((uint64_t)before.data > 127 || (uint64_t)after.data > 127)
        return graph_error(GRAPH_RANGE_ERROR);
    const unsigned char *bytes = (const unsigned char *)(intptr_t)source.data;
    uint32_t first = cursor, start = 0;
    for (uint32_t i = 0; i < source.count; ++i) {
        if (bytes[i] == before.data && start < i) {
            if (cursor == CELL_LIMIT) goto full;
            cells[cursor++] = text(bytes + start, i - start);
            start = i;
        }
        if (bytes[i] == after.data) {
            if (cursor == CELL_LIMIT) goto full;
            cells[cursor++] = text(bytes + start, i + 1 - start);
            start = i + 1;
        }
    }
    if (start < source.count) {
        if (cursor == CELL_LIMIT) goto full;
        cells[cursor++] = text(bytes + start, source.count - start);
    }
    return graph_value(first, cursor - first, ARRAY);
full:
    cursor = first;
    return invalid();
}

static inline unsigned hex_digit(unsigned c) {
    return c >= '0' && c <= '9' ? c - '0' :
        c >= 'A' && c <= 'F' ? c - 'A' + 10 : c >= 'a' && c <= 'f' ? c - 'a' + 10 : 16;
}

static inline unsigned write_scalar(unsigned char *out, uint32_t code) {
    unsigned n = code < 128 ? 1 : code < 2048 ? 2 : code < 65536 ? 3 : 4;
    for (unsigned j = n - 1; j; --j) {
        out[j] = 128 | (code & 63);
        code >>= 6;
    }
    out[0] = (n == 1 ? 0 : n == 2 ? 192 : n == 3 ? 224 : 240) | code;
    return n;
}

static inline Value read_prefixed_scalar(Value source, Value prefixes, Value end, Value map, Value fallback) {
    if (source.kind != TEXT || prefixes.kind != ARRAY || end.kind != INT || fallback.kind != TEXT)
        return invalid();
    if ((uint64_t)end.data > 127 || map.kind != OBJECT) return graph_error(GRAPH_RANGE_ERROR);
    const unsigned char *bytes = (const unsigned char *)(intptr_t)source.data;
    uint32_t at = 0, base = 0;
    for (uint32_t i = 0; i < prefixes.count; ++i) {
        Value pair = cells[prefixes.data + i];
        if (pair.kind != ARRAY || pair.count != 2) return invalid();
        Value prefix = cells[pair.data], radix = cells[pair.data + 1];
        if (prefix.kind != TEXT || radix.kind != INT) return invalid();
        if (!prefix.count || radix.data < 2 || radix.data > 16) return graph_error(GRAPH_RANGE_ERROR);
        if (prefix.count <= source.count && same_text(prefix, text(bytes, prefix.count))) {
            at = prefix.count;
            base = (uint32_t)radix.data;
            break;
        }
    }
    if (!base) return source;
    uint32_t first = at, code = 0;
    while (at < source.count) {
        unsigned c = bytes[at];
        unsigned digit = hex_digit(c);
        if (digit >= base) break;
        code = code * base + digit;
        if (code > 0x110000) code = 0x110000;
        ++at;
    }
    if (at == first) return source;
    if (at < source.count && bytes[at] == end.data) ++at;
    Value symbol = fallback;
    if (code < 0x110000 && (code < 0xd800 || code > 0xdfff)) {
        int missing;
        symbol = path_step(map, decimal_text(graph_value(code, 0, INT)), 1, &missing);
        if (missing) {
            if (cursor == CELL_LIMIT) return invalid();
            unsigned char *out = (unsigned char *)&cells[cursor++];
            symbol = text(out, write_scalar(out, code));
        }
        if (symbol.kind != TEXT) return invalid();
    }
    return splice_text(source, 0, at, symbol);
}

static inline Value replace_text_range(Value value, uint32_t begin_byte, uint32_t end_byte,
                                       Value insert, int64_t position) {
    Value joined = splice_text(value, begin_byte, end_byte, insert);
    if (joined.kind == INVALID)
        return joined;
    Value result = reserve(OBJECT, 2);
    if (result.kind == INVALID)
        return result;
    cells[result.data] = text("текст", sizeof("текст") - 1);
    cells[result.data + 1] = joined;
    cells[result.data + 2] = text("позиция", sizeof("позиция") - 1);
    cells[result.data + 3] = graph_value(position, 0, INT);
    return result;
}

static inline Value replace_ascii_graphemes(Value value, Value start, Value end, Value insert) {
    if (value.kind != TEXT || start.kind != INT || end.kind != INT || insert.kind != TEXT)
        return invalid();
    if (!ascii_graphemes(value, 0) || !ascii_graphemes(insert, 0))
        return graph_error(GRAPH_ASCII_PROFILE_ERROR);
    if (start.data < 0 || end.data < start.data || end.data > value.count)
        return graph_error(GRAPH_RANGE_ERROR);

    return replace_text_range(value, (uint32_t)start.data, (uint32_t)end.data, insert, start.data + insert.count);
}

#ifdef FUM_SHEET_SYMBOLS
static inline int sheet_symbol(unsigned point) {
    for (unsigned i=0;i<FUM_SHEET_SYMBOLS;i++) if (sheet_symbols[i]==point) return 191+i;
    return -1;
}
#endif
// Алфавит числовой подписи и XML-тегов CLDR, включая транспорт U+E000…U+E0FF.
static inline uint32_t ldml_grapheme_width(const unsigned char *bytes, uint32_t remaining) {
    unsigned char first = bytes[0];
    if (first == '\r')
        return remaining >= 2 && bytes[1] == '\n' ? 2 : 1;
    if ((first >= 0x20 && first <= 0x7e) || first == '\n' || first == '\t')
        return 1;
#ifdef FUM_SHEET_SYMBOLS
    if (remaining>=2 && (bytes[1]&192)==128) {
        if (first>=194 && first<224 && sheet_symbol(((first&31)<<6)|(bytes[1]&63))>=0) return 2;
        if (remaining>=3 && first>=224 && first<240 && (bytes[2]&192)==128) {
            unsigned point=((first&15)<<12)|((bytes[1]&63)<<6)|(bytes[2]&63);
            if (point>=2048 && sheet_symbol(point)>=0) return 3;
        }
        if (remaining>=4 && first>=240 && first<=244 && (bytes[2]&192)==128 && (bytes[3]&192)==128) {
            unsigned point=((first&7)<<18)|((bytes[1]&63)<<12)|((bytes[2]&63)<<6)|(bytes[3]&63);
            if (point>=65536 && point<=0x10ffff && sheet_symbol(point)>=0) return 4;
        }
    }
#endif
    if (remaining >= 2 &&
        ((first == 0xc2 && (bytes[1] == 0xa0 || bytes[1] == 0xa3 || bytes[1] == 0xa5)) ||
         (first == 0xd0 && (bytes[1] == 0x81 || (bytes[1] >= 0x90 && bytes[1] <= 0xbf))) ||
         (first == 0xd1 && ((bytes[1] >= 0x80 && bytes[1] <= 0x8f) || bytes[1] == 0x91))))
        return 2;
    if (remaining >= 3 && bytes[2] >= 0x80 && bytes[2] <= 0xbf &&
        ((first == 0xee && bytes[1] >= 0x80 && bytes[1] <= 0x83) ||
         (first == 0xe2 && ((bytes[1] == 0x80 &&
            (bytes[2] == 0x99 || bytes[2] == 0xa6 || bytes[2] == 0xb0)) ||
            (bytes[1] == 0x86 && bytes[2] == 0x91) ||
            (bytes[1] == 0x82 && (bytes[2] == 0xa9 || bytes[2] == 0xb9)))) ||
         (first == 0xef && bytes[1] == 0xbc && (bytes[2] == 0x88 || bytes[2] == 0x89))))
        return 3;
    return 0;
}

static inline Value ldml_grapheme_count(Value value) {
    if (value.kind != TEXT)
        return invalid();
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    uint32_t count = 0;
    for (uint32_t at = 0; at < value.count; ++count) {
        uint32_t width = ldml_grapheme_width(bytes + at, value.count - at);
        if (!width)
            return graph_error(GRAPH_LDML_TEXT_ERROR);
        at += width;
    }
    return graph_value(count, 0, INT);
}

static inline Value find_ldml_graphemes(Value value, Value needle, Value start, Value direction) {
    if (start.kind != INT || direction.kind != INT)
        return invalid();
    Value length = ldml_grapheme_count(value);
    Value needle_length = ldml_grapheme_count(needle);
    if (length.kind == INVALID || needle_length.kind == INVALID)
        return graph_value(0, 0, INVALID);
    if (start.data < 0 || start.data > length.data || (direction.data != 1 && direction.data != -1))
        return graph_error(GRAPH_RANGE_ERROR);
    Value match = graph_value(0, 0, NIL);
    if (needle.count == 0 || needle.count > value.count)
        return match;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    uint32_t at = 0;
    for (int64_t index = 0; index < length.data; ++index) {
        if (direction.data < 0 && index >= start.data)
            break;
        uint32_t end = at + needle.count;
        if ((direction.data < 0 || index > start.data) && needle.count <= value.count - at &&
            (end == value.count || bytes[end] != '\n' || bytes[end - 1] != '\r') &&
            same_text(text(bytes + at, needle.count), needle)) {
            match = graph_value(index, 0, INT);
            if (direction.data > 0)
                break;
        }
        at += ldml_grapheme_width(bytes + at, value.count - at);
    }
    return match;
}

static inline Value editor_replacement(Value joined, uint32_t position, uint32_t selection_position,
    int has_selection, int with_edit, uint32_t begin_byte, uint32_t end_byte, Value insert) {
    Value result = reserve(OBJECT, 2 + has_selection + with_edit);
    if (result.kind == INVALID) return result;
    uint32_t field = (uint32_t)result.data;
    cells[field++] = text("текст", sizeof("текст") - 1);
    cells[field++] = joined;
    cells[field++] = text("позиция", sizeof("позиция") - 1);
    cells[field++] = graph_value(position, 0, INT);
    if (has_selection) {
        cells[field++] = text("конецВыделения", sizeof("конецВыделения") - 1);
        cells[field++] = graph_value(selection_position, 0, INT);
    }
    if (with_edit) {
        Value edit = reserve(OBJECT, 3);
        if (edit.kind == INVALID) return edit;
        cells[field++] = text("правка", sizeof("правка") - 1);
        cells[field] = edit;
        cells[edit.data] = text("началоБайт", sizeof("началоБайт") - 1);
        cells[edit.data + 1] = graph_value(begin_byte, 0, INT);
        cells[edit.data + 2] = text("конецБайт", sizeof("конецБайт") - 1);
        cells[edit.data + 3] = graph_value(end_byte, 0, INT);
        cells[edit.data + 4] = text("байтовВставки", sizeof("байтовВставки") - 1);
        cells[edit.data + 5] = graph_value(insert.count, 0, INT);
    }
    return result;
}

static inline Value split_after_replace(Value from, Value to, Value start, Value end, Value length) {
    if (from.kind != INT || to.kind != INT || start.kind != INT || end.kind != INT || length.kind != INT)
        return graph_error(GRAPH_SCHEMA_ERROR);
    if (from.data < 0 || to.data < from.data || start.data < 0 || end.data < start.data ||
        length.data < 0 || length.data > INT64_MAX - start.data)
        return graph_error(GRAPH_REQUIRED_RANGE_ERROR);

    int64_t inserted_end = start.data + length.data;
    int64_t lo[] = {from.data, from.data > start.data ? from.data : start.data,
                    from.data > inserted_end ? from.data : inserted_end};
    int64_t hi[] = {to.data < start.data ? to.data : start.data,
                    to.data < inserted_end ? to.data : inserted_end, to.data};
    if (lo[2] < to.data && to.data - inserted_end > INT64_MAX - end.data)
        return graph_error(GRAPH_REQUIRED_RANGE_ERROR);

    Value parts = reserve(ARRAY, (lo[0] < hi[0]) + (lo[1] < hi[1]) + (lo[2] < hi[2]));
    if (parts.kind == INVALID) return parts;
    uint32_t next = (uint32_t)parts.data;
    for (int i = 0; i < 3; ++i) {
        if (lo[i] >= hi[i]) continue;
        Value part = reserve(OBJECT, 3);
        if (part.kind == INVALID) return part;
        cells[next++] = part;
        cells[part.data] = text("начало", sizeof("начало") - 1);
        cells[part.data + 1] = graph_value(lo[i], 0, INT);
        cells[part.data + 2] = text("конец", sizeof("конец") - 1);
        cells[part.data + 3] = graph_value(hi[i], 0, INT);
        cells[part.data + 4] = text("началоДоЗамены", sizeof("началоДоЗамены") - 1);
        cells[part.data + 5] = i == 1 ? graph_value(0, 0, NIL)
            : graph_value(i == 0 ? lo[i] : end.data + (lo[i] - inserted_end), 0, INT);
    }
    return parts;
}

static inline Value ldml_replace(Value value, Value start, Value end, Value insert, Value selection, int edit) {
    if (start.kind != INT || end.kind != INT)
        return invalid();
    Value length = ldml_grapheme_count(value);
    Value inserted = ldml_grapheme_count(insert);
    if (length.kind == INVALID || inserted.kind == INVALID)
        return graph_value(0, 0, INVALID);
    if (start.data < 0 || end.data < start.data || end.data > length.data)
        return graph_error(GRAPH_RANGE_ERROR);
    const unsigned char *bytes = (const unsigned char *)(intptr_t)value.data;
    uint32_t begin_byte = 0;
    for (int64_t i = 0; i < start.data; ++i)
        begin_byte += ldml_grapheme_width(bytes + begin_byte, value.count - begin_byte);
    uint32_t end_byte = begin_byte;
    for (int64_t i = start.data; i < end.data; ++i)
        end_byte += ldml_grapheme_width(bytes + end_byte, value.count - end_byte);
    int64_t position = start.data + inserted.data;
    const unsigned char *insertion = (const unsigned char *)(intptr_t)insert.data;
    if (begin_byte && insert.count && bytes[begin_byte - 1] == '\r' && insertion[0] == '\n')
        --position;
    if (!edit) return replace_text_range(value,begin_byte,end_byte,insert,position);
    if (selection.kind!=INT || selection.data<end.data || selection.data>length.data) return invalid();
    Value joined=splice_text(value,begin_byte,end_byte,insert);
    if (joined.kind==INVALID) return joined;
    return editor_replacement(joined,position,position+selection.data-end.data,1,1,begin_byte,end_byte,insert);
}
static inline Value replace_ldml_graphemes(Value value, Value start, Value end, Value insert) {
    return ldml_replace(value,start,end,insert,end,0);
}
