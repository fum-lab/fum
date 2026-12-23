// Вход JSONL браузера. Каждая строка блока содержит массив пар строк.
#include "строка-json.h"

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

static inline int take_line(Value *records, BlockLine *line) {
    unsigned char *p = (unsigned char *)(intptr_t)records->data;
    uint32_t n = 0;
    while (n < records->count && p[n] != '\n') ++n;
    if (n == records->count) return 0;
    *line = (BlockLine){p, p + n};
    records->data += n + 1;
    records->count -= n + 1;
    return 1;
}

static inline Value next_json_document(Value state, Value stop, Value *records, BlockStep step) {
    uint32_t floor = cursor;
    Value result = empty_document(state);
    BlockLine line;
    while (!failed && take_line(records, &line)) {
        unsigned char *p = line.p;
        if (line.end - p == 4 && p[0]=='n' && p[1]=='u' && p[2]=='l' && p[3]=='l') return result;
        int active = state.data != stop.data;
        if (active) {
            // На хосте в предел входа графа входит также обёртка [режим,блок].
            unsigned overhead = 4 + (state.data < 0);
            for (uint64_t n = integer_magnitude(state.data); n >= 10; n /= 10) ++overhead;
            if (line.end - p > 262144 - overhead) return invalid();
            cursor = floor;
        }
        uint32_t mark = cursor;
        Value block = decode_block(line);
        if (failed) return invalid();
        if (!active) {
            cursor = mark;
            continue;
        }
        result = advance_block(state, block, step);
        if (failed) return invalid();
        state = cells[result.data];
    }
    return invalid();
}

static inline Value decode_series(Value start, Value stop, Value records, BlockStep step) {
    BlockLine line;
    if (!take_line(&records, &line)) return invalid();
    uint32_t count = 0;
    if (line.p < line.end && *line.p == '+') ++line.p;
    while (line.p < line.end) {
        if (*line.p < '0' || *line.p > '9') return invalid();
        count = count * 10 + *line.p++ - '0';
        if (count > 1024) return invalid();
    }
    return run_batch(start, stop, records, step, (Value){count, 0, INT}, next_json_document);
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
        Value batch = decode_series(start, stop, text(stream->buffer, stream->used - 5), step);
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
