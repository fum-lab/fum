// Гость на EL1 проверяет завершение DC и чтение контрольного буфера.
.arch armv8.5-a
.text
.Limage:
    b start
    .long 0
    .quad 0
    .quad .Lend-.Limage
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
.macro check_dc operation, operand, expected, reject=0
    dc \operation, \operand
    dsb sy
    ldr x0, [x19]
cmp x0, #\expected
.if \reject
b.eq halt
.else
b.ne halt
.endif
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    bl .LmapNormalRAM
    adr x19, buffer
    mov x20, xzr
    mov x0, #11
    str x0, [x19]
#ifdef FUMA_BAD_DC_EL1
    check_dc cvac, x19, 7, 1
#else
    check_dc cvac, x19, 11
#endif
    check_dc civac, x19, 11
    check_dc ivac, x19, 11
    check_dc cvap, x19, 11
    check_dc cvadp, x19, 11
    check_dc csw, x20, 11
    check_dc cisw, x20, 11
    check_dc isw, x20, 11
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
.balign 4096
buffer:
    .quad 7
    .space 4088
#include "ram-mmu.S.inc"
.Lend:
