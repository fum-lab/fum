#pragma once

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
