#include <stddef.h>
#include <stdint.h>

// Привязка однопоточного стенда. Все выделения живут до завершения одного запроса.
static uintptr_t cursor;
static uintptr_t limit;
#ifdef FUMA_MEASURE_ARENA
volatile uintptr_t fuma_arena_report[3];
static uintptr_t arena_start;
#endif
uintptr_t __stack_chk_guard = UINT64_C(0x46554d415f525636);

void fuma_guest_workspace(void *start, size_t size) {
    cursor = (uintptr_t)start;
#ifdef FUMA_MEASURE_ARENA
    arena_start = cursor;
    for (int i = 0; i < 3; ++i) fuma_arena_report[i] = 0;
#endif
    limit = size <= UINTPTR_MAX - cursor ? cursor + size : cursor;
}

int posix_memalign(void **result, size_t align, size_t size) {
    if (align < sizeof(void *) || (align & (align - 1)) != 0)
        return 22;
    size_t padding = (-cursor) & (align - 1);
    if (cursor > limit || padding > limit - cursor || size > limit - cursor - padding) {
#ifdef FUMA_MEASURE_ARENA
        if (!fuma_arena_report[1]) {
            fuma_arena_report[1] = size;
            fuma_arena_report[2] = padding;
        }
#endif
        return 12;
    }
    cursor += padding;
    *result = (void *)cursor;
    cursor += size;
#ifdef FUMA_MEASURE_ARENA
    if (!fuma_arena_report[1]) fuma_arena_report[0] = cursor - arena_start;
#endif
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

// ABI гостя без libc. При сдвиге вправо читаем хвост до его перезаписи.
void *memmove(void *destination, const void *source, size_t size) {
    unsigned char *out = destination;
    const unsigned char *in = source;
    if ((uintptr_t)out > (uintptr_t)in) {
        while (size != 0) {
            --size;
            out[size] = in[size];
        }
    } else {
        for (size_t i = 0; i < size; ++i)
            out[i] = in[i];
    }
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

extern int putchar(int byte);
extern _Noreturn void exit(int status);

_Noreturn void __stack_chk_fail(void) {
    exit(1);
}

_Noreturn void fuma_guest_report(int status) {
    const char *message = status == 0 ? "FUMA:OK\n" : "FUMA:NO\n";
    for (; *message; ++message)
        putchar(*message);
    exit(status);
}
