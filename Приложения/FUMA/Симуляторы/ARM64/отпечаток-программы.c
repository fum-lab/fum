#include "sha.h"

int fuma_program_digest(const uint8_t *bytes, unsigned count, uint8_t *digest) {
    SHA256Context context;
    return SHA256Reset(&context) || SHA256Input(&context, bytes, count) ||
           SHA256Result(&context, digest);
}

extern void fuma_seal_code(uint8_t *code);

// Оба слова выровнены и находятся в одной строке кэша.
uint32_t fuma_run_sum(uint8_t *code, uint32_t input) {
    __asm__ volatile("dc cvau, %0\n dsb ish\n ic ivau, %0\n dsb ish\n isb"
                     : : "r"(code) : "memory");
    fuma_seal_code(code);
    uint64_t par;
    __asm__ volatile("at s1e1w, %1\n isb\n mrs %0, par_el1"
                     : "=r"(par) : "r"(code) : "memory");
    if (!(par & 1)) return 0;
    return ((uint32_t (*)(uint32_t))code)(input);
}
