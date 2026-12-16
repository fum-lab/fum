#include "sha.h"

int fuma_program_digest(const uint8_t *bytes, unsigned count, uint8_t *digest) {
    SHA256Context context;
    return SHA256Reset(&context) || SHA256Input(&context, bytes, count) ||
           SHA256Result(&context, digest);
}

// Оба слова выровнены и находятся в одной строке кэша.
uint32_t fuma_run_sum(uint8_t *code, uint32_t input) {
    __asm__ volatile("dc cvau, %0\n dsb ish\n ic ivau, %0\n dsb ish\n isb"
                     : : "r"(code) : "memory");
    return ((uint32_t (*)(uint32_t))code)(input);
}
