#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "разметка-холста.h"

enum { sector_size = 512, disk_size = 8 * sector_size, max_reports = 30, sheet_stride = 61 };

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

static int replay(unsigned char disk[disk_size]) {
    const unsigned char *seed = disk + sector_size;
    const uint64_t reports = word(disk + 8);
    const uint64_t sheet = word(seed);
    const uint64_t sheets = word(seed + 8);
    if (memcmp(disk, "FUMAINP2", 8) != 0 || reports == 0 || reports > max_reports ||
        sheets == 0 || sheets > 7 || sheet >= sheets || word(seed + 16) > 1 ||
        !zeroes(disk + 2 * sector_size, disk_size - 2 * sector_size)) return 2;
    const unsigned extended = seed[SHEET_EXTENDED_OFFSET];
    if (extended > 1 || (extended && sheets != 1)) return 2;
    for (size_t i = 0; i < sheets; ++i) {
        const unsigned limit = extended ? SHEET_EXTENDED_LIMIT : sheet_stride - 1;
        if (seed[24 + i * sheet_stride] > limit) return 2;
    }
    unsigned char *snapshot = disk + 2 * sector_size;
    memcpy(snapshot, seed, sector_size);
    return fum_replay_input(disk, snapshot);
}

static int write_disk(const unsigned char disk[disk_size]) {
    return fwrite(disk, 1, disk_size, stdout) == disk_size && fflush(stdout) == 0 ? 0 : 2;
}

int main(int argc, char **argv) {
    _Alignas(16) unsigned char disk[disk_size];
    if (argc == 1) {
        if (fread(disk, 1, sizeof disk, stdin) != sizeof disk || fgetc(stdin) != EOF || ferror(stdin)) return 2;
        const int result = replay(disk);
        return result == 0 ? write_disk(disk) : result;
    }
    if (argc != 2 || strcmp(argv[1], "--stream") != 0) return 2;
    for (;;) {
        const size_t count = fread(disk, 1, sizeof disk, stdin);
        if (count != sizeof disk) return count == 0 && !ferror(stdin) ? 0 : 2;
        const int result = replay(disk);
        if (fputc(result, stdout) == EOF) return 2;
        if (result == 0) {
            if (write_disk(disk) != 0) return 2;
        } else if (fflush(stdout) != 0) {
            return 2;
        }
    }
}
