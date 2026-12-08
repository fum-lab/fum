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

.macro check_swap word, old, updated
    stp x17, x18, [x0]
    mov x1, #-1
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    ldr x13, =\old
    cmp x1, x13
    b.ne halt
    cmp x2, x11
    b.ne halt
    ldp x14, x15, [x0]
    ldr x13, =\updated
    cmp x14, x13
    b.ne halt
    cmp x15, x18
    b.ne halt
.endm

start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    bl .LmapNormalRAM
    adr x0, memory
    mov x12, #0xa0000000
    ldr x11, =0x0123456789abcdef
    mov x2, x11
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
#ifdef FUMA_BAD_SWAP
    check_swap 0x38228001, 0x89, 0x11223344556677ef
#else
    check_swap 0x38228001, 0x88, 0x11223344556677ef
#endif
    check_swap 0x38628001, 0x88, 0x11223344556677ef
    check_swap 0x38a28001, 0x88, 0x11223344556677ef
    check_swap 0x38e28001, 0x88, 0x11223344556677ef
    check_swap 0x78228001, 0x7788, 0x112233445566cdef
    check_swap 0x78628001, 0x7788, 0x112233445566cdef
    check_swap 0x78a28001, 0x7788, 0x112233445566cdef
    check_swap 0x78e28001, 0x7788, 0x112233445566cdef
    check_swap 0xb8228001, 0x55667788, 0x1122334489abcdef
    check_swap 0xb8628001, 0x55667788, 0x1122334489abcdef
    check_swap 0xb8a28001, 0x55667788, 0x1122334489abcdef
    check_swap 0xb8e28001, 0x55667788, 0x1122334489abcdef
    check_swap 0xf8228001, 0x1122334455667788, 0x0123456789abcdef
    check_swap 0xf8628001, 0x1122334455667788, 0x0123456789abcdef
    check_swap 0xf8a28001, 0x1122334455667788, 0x0123456789abcdef
    check_swap 0xf8e28001, 0x1122334455667788, 0x0123456789abcdef
    adr x13, memory
    cmp x0, x13
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
.ltorg
.balign 16
memory:
    .quad 0,0
#include "ram-mmu.S.inc"
.Lend:
