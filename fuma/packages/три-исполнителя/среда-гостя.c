#include <stddef.h>
#include <stdint.h>

// ABI Embedded Swift до запуска FUMA. Рабочая область принадлежит одному запросу.
static uintptr_t cursor;
static uintptr_t limit;
static uintptr_t arena_start;
// Размер хранится перед данными. Связь занимает сами данные только после free.
typedef struct FreeBlock {
    struct FreeBlock *next;
} FreeBlock;
static FreeBlock *available;
#if defined(__aarch64__) || (defined(__riscv) && __riscv_xlen == 64)
// Только однопоточный стенд с отдельной рабочей областью запроса.
// Обработчик принадлежит загрузчику и не возвращается в прерванный запрос.
void (*fuma_guest_exhausted)(void);
#endif
#ifdef FUMA_MEASURE_ARENA
volatile uintptr_t fuma_arena_report[3];
#ifdef FUMA_ARENA_TRACE_COUNT
// Только запросы к непрерывному остатку до первого отказа включительно.
// Число записей ограничивает окно наблюдения, а не число выделений.
_Static_assert(FUMA_ARENA_TRACE_COUNT > 0, "Empty arena trace");
volatile struct {
    uintptr_t count;
    struct { uintptr_t used, size, padding; } requests[FUMA_ARENA_TRACE_COUNT];
} fuma_arena_trace;
#endif
#endif
uintptr_t __stack_chk_guard = UINT64_C(0x46554d415f525636);

void fuma_guest_workspace(void *start, size_t size) {
    cursor = (uintptr_t)start;
    arena_start = cursor;
    available = NULL;
#ifdef FUMA_MEASURE_ARENA
    for (int i = 0; i < 3; ++i) fuma_arena_report[i] = 0;
#ifdef FUMA_ARENA_TRACE_COUNT
    fuma_arena_trace.count = 0;
#endif
#endif
    limit = size <= UINTPTR_MAX - cursor ? cursor + size : cursor;
}

// Непрерывный остаток в байтах до учёта заголовка и выравнивания.
// Снимок действителен до следующего выделения или смены рабочей области.
// Блоки в списке available не увеличивают эту гарантию.
size_t fuma_guest_contiguous_bytes(void) {
    return cursor <= limit ? limit - cursor : 0;
}

#include "допуск-скаляров.h"

int posix_memalign(void **result, size_t align, size_t size) {
    if (align < sizeof(void *) || (align & (align - 1)) != 0)
        return 22;
    if (size < sizeof(FreeBlock)) size = sizeof(FreeBlock);
    for (FreeBlock **link = &available; *link; link = &(*link)->next) {
        FreeBlock *block = *link;
        if (((uintptr_t)block & (align - 1)) == 0 && ((size_t *)block)[-1] == size) {
            *link = block->next;
            *result = block;
            return 0;
        }
    }
    size_t padding = sizeof(size_t) + (-(cursor + sizeof(size_t)) & (align - 1));
#if defined(FUMA_MEASURE_ARENA) && defined(FUMA_ARENA_TRACE_COUNT)
    if (!fuma_arena_report[1]) {
        size_t index = fuma_arena_trace.count % FUMA_ARENA_TRACE_COUNT;
        fuma_arena_trace.requests[index].used = cursor - arena_start;
        fuma_arena_trace.requests[index].size = size;
        fuma_arena_trace.requests[index].padding = padding;
        ++fuma_arena_trace.count;
    }
#endif
    size_t remaining = fuma_guest_contiguous_bytes();
    if (padding > remaining || size > remaining - padding) {
#ifdef FUMA_MEASURE_ARENA
        if (!fuma_arena_report[1]) {
            fuma_arena_report[1] = size;
            fuma_arena_report[2] = padding;
        }
#endif
#if defined(__aarch64__) || (defined(__riscv) && __riscv_xlen == 64)
        if (fuma_guest_exhausted) fuma_guest_exhausted();
#endif
        return 12;
    }
    cursor += padding;
    ((size_t *)cursor)[-1] = size;
    *result = (void *)cursor;
    cursor += size;
#ifdef FUMA_MEASURE_ARENA
    if (!fuma_arena_report[1]) fuma_arena_report[0] = cursor - arena_start;
#endif
    return 0;
}

void free(void *pointer) {
    uintptr_t address = (uintptr_t)pointer;
    if (!pointer || address < arena_start || address - arena_start < sizeof(size_t)
        || address > cursor || cursor - address < sizeof(FreeBlock)) return;
    FreeBlock *block = pointer;
    block->next = available;
    available = block;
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
