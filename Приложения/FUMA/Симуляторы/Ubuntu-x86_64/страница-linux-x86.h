#include "байты-журнала.h"

enum { PAGE_BYTES = 4096, SECTOR_BYTES = 512, DISK_BYTES = 8704 };
static unsigned char disk[DISK_BYTES];
static unsigned char result[PAGE_BYTES];
static unsigned char reply[PAGE_BYTES * 2 + 5];

static long system_call(long number, long a, long b, long c) {
    __asm__ volatile ("syscall" : "+a"(number) : "D"(a), "S"(b), "d"(c) : "rcx", "r11", "memory");
    return number;
}

static int read_disk(void) {
    const long fd = system_call(2, (long)"/page.raw", 0, 0);
    if (fd < 0) return 1;
    unsigned index = 0;
    while (index < DISK_BYTES) {
        const long read = system_call(0, fd, (long)(disk + index), DISK_BYTES - index);
        if (read <= 0) return 1;
        index += (unsigned)read;
    }
    return system_call(3, fd, 0, 0) != 0;
}

static const unsigned char *resolve_recipe(void) {
    if (read_le64(disk) != 0x31304e524a4d5546ull) return 0;
    const uint64_t count = read_le64(disk + 8);
    if (count > (PAGE_BYTES - 16) / 32) return 0;
    const unsigned char *recipe = 0;
    for (uint64_t index = 0; index < count; ++index) {
        const unsigned char *record = disk + 16 + 32 * index;
        if (read_le64(record) != RECIPE_ADDRESS || read_le64(record + 8) != 0x10000) continue;
        const uint64_t offset = read_le64(record + 16);
        if (recipe || read_le64(record + 24) != 24 || offset < 16 + 32 * count ||
            offset > PAGE_BYTES - 24 || (offset & 7) != 0) return 0;
        recipe = disk + offset;
    }
    return recipe && resource_crc(recipe, 24) == RECIPE_CRC ? recipe : 0;
}

static int rebuild(void) {
    const unsigned char *recipe = resolve_recipe();
    if (!recipe) return 1;
    const int64_t first = (int64_t)read_le64(recipe);
    const int64_t second = (int64_t)read_le64(recipe + 8);
    const uint64_t start = read_le64(recipe + 16);
    for (unsigned sector = 0; sector < PAGE_BYTES / SECTOR_BYTES; ++sector) {
        cursor = failed = 0;
        Value input = reserve(ARRAY, 3);
        cells[input.data] = (Value){first, 0, INT};
        cells[input.data + 1] = (Value){second, 0, INT};
        cells[input.data + 2] = (Value){(int64_t)(start + sector), 0, INT};
        const Value value = graph_main(input);
        if (failed || value.kind != INT) return 1;
        uint64_t word = (uint64_t)value.data;
        unsigned char *destination = result + sector * SECTOR_BYTES;
        for (unsigned index = 0; index < 8; ++index) {
            destination[index] = (unsigned char)word;
            word >>= 8;
        }
        for (unsigned index = 8; index < SECTOR_BYTES; ++index)
            destination[index] = 32 + sector;
    }
    return 0;
}

static void report(const void *message, unsigned length) {
    const unsigned char *position = message;
    while (length) {
        const long written = system_call(1, 1, (long)position, length);
        if (written <= 0) break;
        position += written;
        length -= (unsigned)written;
    }
}

void fuma_page_main(void) {
    static const char hex[] = "0123456789abcdef";
    if (read_disk()) {
        static const char io[] = "FUMA:LINUX:X86:PAGE:IO\n";
        report(io, sizeof(io) - 1);
        return;
    }
    const unsigned char *cached = disk + PAGE_BYTES + SECTOR_BYTES;
    const int hit = read_le64(disk + PAGE_BYTES) == 0x31304356524d5546ull &&
        read_le64(disk + PAGE_BYTES + 8) == RECIPE_ADDRESS && resource_crc(cached, PAGE_BYTES) == PAGE_CRC;
    if (!hit && rebuild()) {
        static const char refusal[] = "FUMA:LINUX:X86:PAGE:NO\n";
        report(refusal, sizeof(refusal) - 1);
        return;
    }
    const unsigned char *page = hit ? cached : result;
    for (unsigned index = 0; index < PAGE_BYTES; ++index) {
        reply[index * 2] = hex[page[index] >> 4];
        reply[index * 2 + 1] = hex[page[index] & 15];
    }
    const char *suffix = hit ? "4830\n" : "5238\n";
    for (unsigned index = 0; index < 5; ++index)
        reply[PAGE_BYTES * 2 + index] = suffix[index];
    report(reply, sizeof(reply));
}

__asm__(".global _start\n"
        "_start:\n"
        "andq $-16, %rsp\n"
        "call fuma_page_main\n"
        "mov $169, %eax\n"
        "mov $0xfee1dead, %edi\n"
        "mov $672274793, %esi\n"
        "mov $0x4321fedc, %edx\n"
        "xor %r10d, %r10d\n"
        "syscall\n"
        "ud2\n");
