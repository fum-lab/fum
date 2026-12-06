#include <stdint.h>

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
