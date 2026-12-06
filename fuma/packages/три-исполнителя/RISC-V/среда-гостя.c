#include <stddef.h>
#include <stdint.h>

// Привязка однопоточного стенда. Все выделения живут до завершения одного запроса.
static uintptr_t cursor;
static uintptr_t limit;
uintptr_t __stack_chk_guard = UINT64_C(0x46554d415f525636);

void fuma_guest_workspace(void *start, size_t size) {
    cursor = (uintptr_t)start;
    limit = size <= UINTPTR_MAX - cursor ? cursor + size : cursor;
}

int posix_memalign(void **result, size_t align, size_t size) {
    if (align < sizeof(void *) || (align & (align - 1)) != 0)
        return 22;
    size_t padding = (-cursor) & (align - 1);
    if (cursor > limit || padding > limit - cursor || size > limit - cursor - padding)
        return 12;
    cursor += padding;
    *result = (void *)cursor;
    cursor += size;
    return 0;
}

void free(void *pointer) {
    (void)pointer;
}

void *memcpy(void *destination, const void *source, size_t size) {
    unsigned char *out = destination;
    const unsigned char *in = source;
    for (size_t i = 0; i < size; ++i)
        out[i] = in[i];
    return destination;
}

int memcmp(const void *left, const void *right, size_t size) {
    const unsigned char *a = left;
    const unsigned char *b = right;
    for (size_t i = 0; i < size; ++i)
        if (a[i] != b[i])
            return (int)a[i] - (int)b[i];
    return 0;
}

void *memset(void *destination, int byte, size_t size) {
    unsigned char *out = destination;
    for (size_t i = 0; i < size; ++i)
        out[i] = (unsigned char)byte;
    return destination;
}

// Фиксированный источник для хеш-таблиц в изолированном стенде сверки.
void arc4random_buf(void *destination, size_t size) {
    static uint64_t state = UINT64_C(0x46554d415f525636);
    unsigned char *out = destination;
    for (size_t i = 0; i < size; ++i) {
        state ^= state << 13;
        state ^= state >> 7;
        state ^= state << 17;
        out[i] = (unsigned char)state;
    }
}

int putchar(int byte) {
    volatile unsigned char *uart = (void *)0x10000000;
    while ((uart[5] & 0x20) == 0) {}
    uart[0] = (unsigned char)byte;
    return (unsigned char)byte;
}

_Noreturn void exit(int status) {
    *(volatile uint32_t *)0x100000 = status == 0 ? 0x5555 : 0x13333;
    for (;;)
        __asm__ volatile ("wfi");
}

_Noreturn void __stack_chk_fail(void) {
    exit(1);
}

_Noreturn void fuma_guest_report(int status) {
    const char *message = status == 0 ? "FUMA:OK\n" : "FUMA:NO\n";
    for (; *message; ++message)
        putchar(*message);
    exit(status);
}
