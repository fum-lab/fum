enum { HTTP_OUTPUT = 17 * 4096, HTTP_BYTES = HTTP_OUTPUT * 2 };

// Преобразование UTF-8 в Value. Разделитель, поля и размеры проверяет границы.fuma.
static Value http_chunks(const unsigned char *p, uint32_t length) {
    uint32_t first = cursor;
    for (uint32_t at = 0; at < length;) {
        uint32_t begin = at;
        for (unsigned n = 0; n < 4096 && at < length; ++n) {
            unsigned width = utf8_scalar_width(p + at, length - at);
            if (!width) return invalid();
            at += width;
        }
        if (cursor == CELL_LIMIT) return invalid();
        cells[cursor++] = text(p + begin, at - begin);
    }
    return (Value){first, cursor - first, ARRAY};
}

static Value http_lines(const unsigned char *p, uint32_t length) {
    uint32_t count = 0;
    for (uint32_t i = 0; i < length; ++i) count += p[i] == 10;
    Value input = reserve(ARRAY, 2), lines = reserve(ARRAY, count);
    if (failed) return invalid();
    cells[input.data] = lines;
    uint32_t start = 0, index = 0;
    for (uint32_t i = 0; i < length; ++i) {
        if (p[i] != 10) continue;
        unsigned cr = i > start && p[i - 1] == 13;
        Value pair = reserve(ARRAY, 2);
        if (failed) return invalid();
        cells[lines.data + index++] = pair;
        cells[pair.data] = http_chunks(p + start, i - start - cr);
        if (failed) return invalid();
        cells[pair.data + 1] = text(p + i - cr, cr);
        start = i + 1;
    }
    cells[input.data + 1] = http_chunks(p + start, length - start);
    return input;
}

// Возвращаем срезы исходного ответа только после побайтной сверки с выдачей графа.
static int http_ranges(Value result, const unsigned char *p, uint32_t length, uint32_t *out) {
    if (result.kind != ARRAY || result.count != 2) return 1;
    Value status = cells[result.data], body = cells[result.data + 1];
    if (status.kind != TEXT || status.count > length || body.kind != ARRAY ||
        !same_text(status, text(p, status.count))) return 1;
    uint32_t offset = length;
    for (uint32_t i = body.count; i; --i) {
        Value line = cells[body.data + i - 1];
        if (line.kind != TEXT || line.count > offset) return 1;
        offset -= line.count;
        if (!same_text(line, text(p + offset, line.count))) return 1;
        if (i > 1 && (!offset || p[--offset] != 10)) return 1;
    }
    if (offset < status.count) return 1;
    out[2] = status.count;
    out[3] = offset;
    out[4] = length - offset;
    return 0;
}

// Контекст содержит две пары адресов, внимание и запрошенный номер строки.
static int http_observe(Value result, const uint32_t *context, uint32_t *out) {
    Value status = http_status(cells[result.data]);
    if (failed || status.kind != INT) return 1;
    Value input = reserve(ARRAY, 6);
    if (failed) return 1;
    for (unsigned i = 0; i < 2; ++i) {
        Value pair = reserve(ARRAY, 2);
        if (failed) return 1;
        cells[input.data + i] = pair;
        for (unsigned j = 0; j < 2; ++j)
            cells[pair.data + j] = (Value){context[2*i+j], 0, INT};
    }
    Value body = cells[result.data + 1];
    cells[input.data + 2] = status;
    cells[input.data + 3] = (Value){context[4], 0, INT};
    cells[input.data + 4] = (Value){context[5], 0, INT};
    cells[input.data + 5] = body;
    Value answer = http_answer(input);
    if (failed || answer.kind != ARRAY || answer.count != 2) return 1;
    Value action = cells[answer.data], row = cells[answer.data + 1];
    if (action.kind != INT || row.kind != ARRAY || (row.count && row.count != 5)) return 1;
    out[5] = status.data;
    out[6] = action.data;
    out[7] = row.count;
    if (!row.count) return 0;
    for (unsigned i = 0; i < 4; ++i) {
        Value field = cells[row.data + i];
        if (field.kind != INT || (uint64_t)field.data > UINT32_MAX) return 1;
        out[8+i] = field.data;
    }
    uint32_t index = out[11], start = out[3];
    Value line = cells[row.data + 4];
    if (index >= body.count || line.kind != TEXT || !same_text(line, cells[body.data + index])) return 1;
    for (uint32_t i = 0; i < index; ++i) start += cells[body.data + i].count + 1;
    out[12] = start;
    out[13] = line.count;
    return 0;
}

static int http_outgoing(unsigned char *disk, uint32_t host, uint32_t path, uint32_t *out) {
    const uint32_t capacity = HTTP_OUTPUT - 12;
    if (host > capacity || path > capacity - host) return 1;
    for (uint32_t i = 12 + host + path; i < HTTP_BYTES; ++i) if (disk[i]) return 1;
    Value input = reserve(ARRAY, 2);
    if (failed) return 1;
    cells[input.data] = text(disk + 12, host);
    cells[input.data + 1] = text(disk + 12 + host, path);
    Value result = http_request(input);
    if (failed || result.kind != TEXT || result.count > 4088) return 1;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)result.data;
    for (uint32_t i = 0; i < result.count; ++i) disk[HTTP_OUTPUT + 8 + i] = bytes[i];
    out[1] = result.count;
    out[0] = 0x31534846;
    return 0;
}

// Для каждого суффикса запоминаем конец совпадения и границы захвата.
// Номера переходов и нормализацию символов задаёт граф метки.fuma.
typedef struct { uint32_t end, first, last; } Match;
static Match matches[65536];
static unsigned char normalized[65536];

static int http_scan(const unsigned char *src, uint32_t n) {
    Match rows[2][16];
    // Вне арены сохраняем только проверенный скалярный ответ http_suffix.
    // Размер таблицы постоянен. Метка арены сохраняет условия отказа reserve.
    struct Selection {
        int64_t code;
        uint32_t mark, state;
        unsigned char read;
    } saved[16];
    uint32_t populated = 0;
    unsigned row = 0;
    uint32_t next = 0;
    for (uint32_t end = n; end;) {
        uint32_t at = end - 1;
        while (at && (src[at] & 192) == 128) --at;
        uint32_t width = utf8_scalar_width(src + at, end - at);
        if (width != end - at) return 1;
        cursor = 0;
        Value scalar = text_scalars(text(src + at, width));
        Value pair = reserve(ARRAY, 2);
        if (failed || scalar.count != 1) return 1;
        cells[pair.data] = cells[scalar.data];
        cells[pair.data + 1] = (Value){next, 0, INT};
        next = cells[scalar.data].data;
        Value table = http_marks(pair);
        if (failed || table.kind != ARRAY || table.count != 12) return 1;
        Value mapped = cells[table.data];
        if (mapped.kind != INT || (width == 1 && (uint64_t)mapped.data > 127)) return 1;
        for (unsigned j = 0; j < width; ++j) normalized[at+j] = width == 1 ? mapped.data : src[at+j];
        // Нулевая позиция содержит символ. Сравниваем только переходы одной строки.
        Value codes = {table.data + 1, table.count - 1, ARRAY};
        Value first = http_representatives(codes);
        if (failed || first.kind != ARRAY || first.count != codes.count) return 1;
        for (unsigned i = 1; i < table.count; ++i) {
            Value op = cells[table.data + i];
            if (op.kind != INT) return 1;
            Value index = cells[first.data + i - 1];
            if (index.kind != INT || (uint64_t)index.data >= i) return 1;
            unsigned source = (unsigned)index.data + 1;
            if (source < i) {
                if (cells[table.data + source].data != op.data) return 1;
                rows[1-row][i] = rows[1-row][source];
                continue;
            }
            // Таблица переходов живёт до конца строки состояний. Ответ копируем до возврата арены.
            uint32_t mark = cursor;
            struct Selection *slot = &saved[i];
            if (!(populated & (1u << i)) || slot->code != op.data || slot->mark != mark) {
                Value query = reserve(ARRAY, 2);
                if (failed) return 1;
                cells[query.data] = op;
                cells[query.data + 1] = (Value){table.count, 0, INT};
                Value selection = http_suffix(query);
                if (failed || selection.kind != ARRAY || selection.count != 3) return 1;
                const Value *choice = cells + selection.data;
                if (choice[0].kind != BOOL || !choice[0].data ||
                    choice[1].kind != BOOL || choice[2].kind != INT) return 1;
                uint64_t state = choice[2].data;
                if (choice[1].data && (!state || state >= table.count)) return 1;
                *slot = (struct Selection){op.data, mark, (uint32_t)state, choice[1].data != 0};
                populated |= 1u << i;
                cursor = mark;
            }
            Match suffix = {0};
            if (slot->read && end < n) suffix = rows[row][slot->state];
            Value input = reserve(ARRAY, 6);
            if (failed) return 1;
            Value *args = cells + input.data;
            args[0] = op;
            args[1] = (Value){at, 0, INT};
            args[2] = (Value){end, 0, INT};
            args[3] = (Value){suffix.end, 0, INT};
            args[4] = (Value){suffix.first, 0, INT};
            args[5] = (Value){suffix.last, 0, INT};
            Value bounds = http_match(input);
            if (failed || bounds.kind != ARRAY || bounds.count != 3) return 1;
            const Value *out = cells + bounds.data;
            for (unsigned j = 0; j < 3; ++j)
                if (out[j].kind != INT || (uint64_t)out[j].data > n) return 1;
            rows[1-row][i] = (Match){out[0].data, out[1].data, out[2].data};
            cursor = mark;
        }
        row = 1-row;
        matches[at] = rows[row][1];
        for (uint32_t j = at + 1; j < end; ++j) matches[j].end = 0;
        end = at;
    }
    return 0;
}

static Value http_html(const unsigned char *src, uint32_t n) {
    if (http_scan(src, n)) return invalid();
    uint32_t at = 0;
    Value state = {0, 0, INT};
    while (at < n) {
        cursor = 0;
        Value block = reserve(ARRAY, 65);
        if (failed) return invalid();
        block.count = 0;
        while (at < n) {
            Match m = matches[at];
            if (!m.end) { ++at; continue; }
            uint32_t until = m.end;
            while (until < n && !matches[until].end) ++until;
            Value pair = reserve(ARRAY, 2);
            if (failed || !m.last || m.first > m.last) return invalid();
            cells[pair.data] = text(normalized + m.first, m.last - m.first);
            cells[pair.data + 1] = text(src + m.end, until - m.end);
            cells[block.data + block.count++] = pair;
            if (block.count == 65) break;
            at = until;
        }
        Value result = advance_block(state, block, http_title);
        if (failed) return invalid();
        state = cells[result.data];
        if (state.data == 4 || at == n) return result;
    }
    return empty_document(state);
}

static int http_unpack(unsigned char *disk, uint32_t count, Value *result) {
    const uint32_t limit = HTTP_OUTPUT;
    uint32_t at = 8;
    Value blocks = reserve(ARRAY, count);
    if (failed) return 1;
    for (uint32_t i = 0; i < count; ++i) {
        if (at >= limit || disk[at] > 65) return 1;
        Value block = reserve(ARRAY, disk[at++]);
        if (failed) return 1;
        cells[blocks.data + i] = block;
        for (uint32_t j = 0; j < block.count; ++j) {
            Value pair = reserve(ARRAY, 2);
            if (failed) return 1;
            cells[block.data + j] = pair;
            for (unsigned k = 0; k < 2; ++k) {
                if (at + 2 > limit) return 1;
                uint32_t n = disk[at] | (disk[at + 1] << 8);
                at += 2;
                if (n > limit - at) return 1;
                cells[pair.data + k] = text(disk + at, n);
                at += n;
            }
        }
    }
    for (; at < HTTP_BYTES; ++at) if (disk[at]) return 1;
    *result = run_document((Value){0,0,INT}, (Value){4,0,INT}, blocks, http_title);
    return failed;
}

static int http_write_title(Value result, uint32_t *out, uint32_t capacity) {
    if (failed) return 1;
    Value mode = cells[result.data], answer = cells[result.data + 1];
    if ((uint64_t)mode.data > 4) return 1;
    if (answer.count) {
        Value title = cells[answer.data];
        if (mode.data != 4 || title.count > capacity - 12) return 1;
        const unsigned char *bytes = (const unsigned char *)(intptr_t)title.data;
        for (uint32_t i = 0; i < title.count; ++i) ((unsigned char *)out)[12 + i] = bytes[i];
        out[2] = title.count + 1;
    }
    out[1] = mode.data;
    out[0] = 0x31524846;
    return 0;
}

static int http_document(unsigned char *disk, uint32_t count, uint32_t *out, int raw) {
    Value result;
    if (raw) {
        if (count > 65536) return 1;
        for (uint32_t i = 8 + count; i < HTTP_BYTES; ++i) if (disk[i]) return 1;
        result = http_html(disk + 8, count);
    } else if (http_unpack(disk, count, &result)) return 1;
    return http_write_title(result, out, HTTP_BYTES - HTTP_OUTPUT);
}

// Срез тела проверен до повторного использования памяти графа.
static int http_with_title(Value result, const unsigned char *src, uint32_t length, uint32_t *out) {
    uint32_t ranges[5];
    out[0] = 0x334f4846;
    if (!failed && http_ranges(result, src, length, ranges)) return 1;
    Value status = failed ? invalid() : http_status(cells[result.data]);
    if (!failed && (status.kind != INT || status.data < 100 || status.data > 599)) return 1;
    if (!failed && status.data == 200) {
        cursor = 0;
        Value title = http_html(src + ranges[3], ranges[4]);
        if (!failed && http_write_title(title, out + 3, HTTP_BYTES - HTTP_OUTPUT - 12)) return 1;
    }
    out[1] = failed;
    if (!failed) out[2] = status.data;
    return 0;
}

int fuma_check_graph_write(unsigned char *disk, uint32_t size) {
    if (size != HTTP_BYTES) return 1;
    uint32_t *header = (uint32_t *)disk, *out = (uint32_t *)(disk + HTTP_OUTPUT);
    uint32_t length = header[1];
    cursor = failed = 0;
    if (header[0] == 0x31544846 || header[0] == 0x31444846)
        return http_document(disk, length, out, header[0] == 0x31444846);
    if (header[0] == 0x31514846) return http_outgoing(disk, length, header[2], out);
    int observe = header[0] == 0x32494846;
    int title = header[0] == 0x33494846;
    if ((!observe && !title && header[0] != 0x31494846) || length > 65537) return 1;
    for (uint32_t i = 8 + length; i < HTTP_OUTPUT - (observe ? 24u : 0u); ++i) if (disk[i]) return 1;
    for (uint32_t i = HTTP_OUTPUT; i < size; ++i) if (disk[i]) return 1;
    Value input = http_lines(disk + 8, length);
    Value result = failed ? invalid() : graph_main(input);
    if (title) return http_with_title(result, disk + 8, length, out);
    if (!failed && http_ranges(result, disk + 8, length, out)) return 1;
    if (!failed && observe && http_observe(result, out - 6, out)) {
        if (!failed) return 1;
        for (unsigned i = 2; i < 14; ++i) out[i] = 0;
    }
    out[1] = failed;
    out[0] = observe ? 0x324f4846 : 0x314f4846;
    return 0;
}
