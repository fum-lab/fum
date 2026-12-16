#include "sha.h"

int fuma_program_digest(const uint8_t *bytes, unsigned count, uint8_t *digest) {
    SHA256Context context;
    return SHA256Reset(&context) || SHA256Input(&context, bytes, count) ||
           SHA256Result(&context, digest);
}
