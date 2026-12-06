// Данные вычислителя возвращаются через VirtIO; этот символ нужен среде Swift.
int putchar(int byte) {
    return (unsigned char)byte;
}

_Noreturn void exit(int status) {
    if (status == 0) {
        register unsigned long function_id __asm__("x0") = 0x84000008;
        __asm__ volatile ("hvc #0" : "+r"(function_id) :: "memory");
    }
    for (;;) __asm__ volatile ("wfe");
}
