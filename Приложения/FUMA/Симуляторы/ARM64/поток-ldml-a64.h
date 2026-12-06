#include <stdint.h>

enum { LDML_BATCH_SIZE = 48 };

typedef struct {
    const unsigned char *next, *end;
    uint32_t line;
} LdmlStream;

typedef struct {
    const unsigned char *bytes;
    uint32_t length, line;
} LdmlLine;

static unsigned ldml_batch(LdmlStream *stream, LdmlLine *rows) {
    unsigned used = 0;
    while (stream->next < stream->end && used < LDML_BATCH_SIZE) {
        const unsigned char *first = stream->next;
        const unsigned char *last = first;
        while (last < stream->end && *last != '\n')
            ++last;
        stream->next = last == stream->end ? last : last + 1;
        ++stream->line;
        if (last < stream->end && last > first && last[-1] == '\r')
            --last;
        while (first < last && (*first == ' ' || *first == '\t'))
            ++first;
        while (last > first && (last[-1] == ' ' || last[-1] == '\t'))
            --last;
        if (first < last)
            rows[used++] = (LdmlLine){first, (uint32_t)(last - first), stream->line};
    }
    return used;
}
