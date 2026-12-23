// Вход JSONL браузера. Каждая строка блока содержит массив пар строк.
typedef struct { unsigned char *p, *end; } BlockLine;

static inline void skip_space(BlockLine *line) {
    while (line->p < line->end && (*line->p == ' ' || *line->p == '\t' || *line->p == '\r'))
        ++line->p;
}

static inline int take_byte(BlockLine *line, unsigned byte) {
    skip_space(line);
    if (line->p == line->end || *line->p != byte) return 0;
    ++line->p;
    return 1;
}

static inline int read_hex_unit(BlockLine *line, uint32_t *unit) {
    if (line->end - line->p < 4) return 0;
    *unit = 0;
    for (unsigned i = 0; i < 4; ++i) {
        unsigned c = *line->p++;
        unsigned digit = hex_digit(c);
        if (digit == 16) return 0;
        *unit = *unit * 16 + digit;
    }
    return 1;
}

static inline int block_string(BlockLine *line, Value *value) {
    if (!take_byte(line, '"')) return 0;
    unsigned char *start = line->p, *out = start;
    while (line->p < line->end) {
        unsigned c = *line->p;
        if (c < 32) return 0;
        if (c == '"') {
            ++line->p;
            *value = text(start, (uint32_t)(out - start));
            return 1;
        }
        if (c != '\\') {
            unsigned width = utf8_scalar_width(line->p, (uint32_t)(line->end - line->p));
            if (!width) return 0;
            while (width--) *out++ = *line->p++;
            continue;
        }
        if (++line->p == line->end) return 0;
        c = *line->p++;
        if (c == 'u') {
            uint32_t code, low;
            if (!read_hex_unit(line, &code)) return 0;
            if (code >= 0xd800 && code <= 0xdbff) {
                if (line->end - line->p < 2 || line->p[0] != '\\' || line->p[1] != 'u') return 0;
                line->p += 2;
                if (!read_hex_unit(line, &low) || low < 0xdc00 || low > 0xdfff) return 0;
                code = 0x10000 + ((code - 0xd800) << 10) + low - 0xdc00;
            } else if (code >= 0xdc00 && code <= 0xdfff) return 0;
            out += write_scalar(out, code);
        } else if (c == '"' || c == '/' || c == '\\') *out++ = c;
        else if (c == 'n') *out++ = '\n';
        else if (c == 'r') *out++ = '\r';
        else if (c == 't') *out++ = '\t';
        else if (c == 'b') *out++ = '\b';
        else if (c == 'f') *out++ = '\f';
        else return 0;
    }
    return 0;
}

static inline Value decode_block(BlockLine line) {
    if (line.end - line.p > 262144 || !take_byte(&line, '[')) return invalid();
    Value pairs[65];
    uint32_t n = 0;
    if (!take_byte(&line, ']')) {
        do {
            if (n == 65 || !take_byte(&line, '[')) return invalid();
            Value pair = reserve(ARRAY, 2);
            if (failed || !block_string(&line, &cells[pair.data]) || !take_byte(&line, ',') ||
                !block_string(&line, &cells[pair.data + 1]) || !take_byte(&line, ']')) return invalid();
            pairs[n++] = pair;
        } while (take_byte(&line, ','));
        if (!take_byte(&line, ']')) return invalid();
    }
    skip_space(&line);
    if (line.p != line.end) return invalid();
    Value result = reserve(ARRAY, n);
    if (!failed) for (uint32_t i = 0; i < n; ++i) cells[result.data + i] = pairs[i];
    return result;
}

static inline Value decode_series(unsigned char *bytes, uint32_t length) {
    uint32_t lines = 0;
    for (uint32_t i = 0; i < length; ++i) lines += bytes[i] == '\n';
    Value records = reserve(ARRAY, lines);
    if (failed || !lines) return invalid();
    uint32_t at = 0;
    for (uint32_t i = 0; i < lines; ++i) {
        uint32_t first = at;
        while (at < length && bytes[at] != '\n') ++at;
        unsigned char *p = bytes + first;
        Value item;
        if (!i) {
            uint32_t count = 0;
            if (p < bytes + at && *p == '+') ++p;
            while (p < bytes + at) {
                if (*p < '0' || *p > '9') return invalid();
                count = count * 10 + *p++ - '0';
                if (count > 1024) return invalid();
            }
            if (!count) return invalid();
            item = (Value){count, 0, INT};
        } else if (at - first == 4 && p[0]=='n' && p[1]=='u' && p[2]=='l' && p[3]=='l') {
            item = (Value){0, 0, NIL};
        } else {
            item = decode_block((BlockLine){p, bytes + at});
            if (failed) return invalid();
        }
        cells[records.data + i] = item;
        ++at;
    }
    return at == length ? records : invalid();
}

typedef struct {
    unsigned char buffer[1048576 + 5];
    uint32_t used;
} SessionBytes;

typedef int (*SendBatch)(void *, Value);

// Получатель забирает результат до освобождения рабочих ячеек серии.
static inline int feed_session(SessionBytes *stream, Value start, Value stop, Value chunk,
                               Value (*step)(Value), SendBatch send, void *context) {
    if (chunk.kind != TEXT) return 0;
    const unsigned char *bytes = (const unsigned char *)(intptr_t)chunk.data;
    for (uint32_t i = 0; i < chunk.count; ++i) {
        if (stream->used == sizeof(stream->buffer)) return 0;
        stream->buffer[stream->used++] = bytes[i];
        if (bytes[i] != '\n' || stream->used < 6) continue;
        unsigned char *tail = stream->buffer + stream->used - 6;
        if (tail[0]!='\n' || tail[1]!='t' || tail[2]!='r' || tail[3]!='u' || tail[4]!='e') continue;
        uint32_t checkpoint = cursor;
        Value records = decode_series(stream->buffer, stream->used - 5);
        Value batch = failed ? invalid() : run_series(start, stop, records, step);
        if (failed) {
            cursor = checkpoint;
            return 0;
        }
        if (!send(context, batch)) return 0;
        cursor = checkpoint;
        stream->used = 0;
    }
    return 1;
}

typedef struct { Value expected; uint32_t seen; int mismatch; } BatchCheck;

static int check_batch(void *context, Value batch) {
    BatchCheck *check = context;
    for (uint32_t i = 0; i < batch.count; ++i) {
        if (check->seen >= check->expected.count ||
            !equal(cells[batch.data + i], cells[check->expected.data + check->seen])) {
            check->mismatch = 1;
            return 0;
        }
        ++check->seen;
    }
    return 1;
}

static int check_byte_session(Value input, Value expected, Value (*step)(Value)) {
    static SessionBytes stream;
    stream.used = 0;
    if (failed || input.kind != ARRAY || input.count != 3 || expected.kind != ARRAY || expected.count != 2)
        return 0;
    Value start = cells[input.data], stop = cells[input.data+1], chunks = cells[input.data+2];
    Value complete = cells[expected.data], answers = cells[expected.data+1];
    if (start.kind != INT || stop.kind != INT || chunks.kind != ARRAY ||
        complete.kind != BOOL || answers.kind != ARRAY) return 0;
    BatchCheck check = {answers, 0, 0};
    uint32_t checkpoint = cursor;
    int ok = 1;
    for (uint32_t i = 0; ok && i < chunks.count; ++i)
        ok = feed_session(&stream, start, stop, cells[chunks.data+i], step, check_batch, &check);
    return !check.mismatch && check.seen == answers.count && cursor == checkpoint &&
           (ok && !stream.used) == complete.data;
}
