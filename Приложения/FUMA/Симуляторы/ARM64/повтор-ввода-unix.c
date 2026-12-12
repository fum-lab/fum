#include <stdint.h>
#include <stdio.h>
#include <string.h>

enum { sector_size = 512, sector_count = 8, max_reports = 30, sheet_stride = 61 };

extern int fum_replay_input(const unsigned char *journal, unsigned char *snapshot);

static uint64_t word(const unsigned char *bytes) {
    uint64_t value = 0;
    for (unsigned i = 0; i < 8; ++i) {
        value |= (uint64_t)bytes[i] << (8 * i);
    }
    return value;
}

static int zeroes(const unsigned char *bytes, size_t count) {
    for (size_t i = 0; i < count; ++i) {
        if (bytes[i] != 0) return 0;
    }
    return 1;
}

int main(void) {
    _Alignas(16) unsigned char disk[sector_size * sector_count];
    if (fread(disk, 1, sizeof disk, stdin) != sizeof disk || fgetc(stdin) != EOF || ferror(stdin)) return 2;
    const unsigned char *seed = disk + sector_size;
    const uint64_t reports = word(disk + 8);
    const uint64_t sheet = word(seed);
    const uint64_t sheets = word(seed + 8);
    if (memcmp(disk, "FUMAINP2", 8) != 0 || reports == 0 || reports > max_reports ||
        sheets == 0 || sheets > 7 || sheet >= sheets || word(seed + 16) > 1 ||
        !zeroes(disk + 2 * sector_size, sizeof disk - 2 * sector_size)) return 2;
    for (size_t i = 0; i < sheets; ++i) {
        if (seed[24 + i * sheet_stride] >= sheet_stride) return 2;
    }
    unsigned char *snapshot = disk + 2 * sector_size;
    memcpy(snapshot, seed, sector_size);
    if (fum_replay_input(disk, snapshot) != 0) return 1;
    return fwrite(disk, 1, sizeof disk, stdout) == sizeof disk && fflush(stdout) == 0 ? 0 : 2;
}
