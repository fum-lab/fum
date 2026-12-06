#include "поток-ldml-a64.h"

typedef struct { uint32_t length, lines, batches, raw_digest, line_digest; } ExpectedLdml;
#include "эталоны-потока-ldml.inc"

static uint32_t feed(uint32_t hash, unsigned char byte) {
    return (hash ^ byte) * UINT32_C(16777619);
}

static int check_stream(const unsigned char *bytes, uint64_t length, ExpectedLdml expected) {
    if (length != expected.length)
        return 0;
    LdmlStream stream = {bytes, bytes + length, 0};
    LdmlLine rows[LDML_BATCH_SIZE];
    uint32_t lines = 0, batches = 0, hash = UINT32_C(2166136261);
    for (uint32_t i = 0; i < length; ++i)
        hash = feed(hash, bytes[i]);
    if (hash != expected.raw_digest)
        return 0;
    hash = UINT32_C(2166136261);
    unsigned count;
    while ((count = ldml_batch(&stream, rows)) != 0) {
        ++batches;
        lines += count;
        for (unsigned i = 0; i < count; ++i) {
            for (unsigned shift = 0; shift < 32; shift += 8)
                hash = feed(hash, (unsigned char)(rows[i].line >> shift));
            for (uint32_t j = 0; j < rows[i].length; ++j)
                hash = feed(hash, rows[i].bytes[j]);
            hash = feed(hash, '\n');
        }
    }
    return lines == expected.lines && batches == expected.batches && hash == expected.line_digest;
}

int fuma_check_cldr(const unsigned char *root, uint64_t root_size,
                    const unsigned char *ru, uint64_t ru_size,
                    const unsigned char *plurals, uint64_t plurals_size) {
    if (!check_stream(root, root_size, ldml_expected[0])) return 5;
    if (!check_stream(ru, ru_size, ldml_expected[1])) {
        if (ru_size == ldml_expected[1].length && ru[0] == '?')
            return FUMA_A64_CLDR_REJECTION;
        return 6;
    }
    if (!check_stream(plurals, plurals_size, ldml_expected[2])) return 7;
    return 0;
}
