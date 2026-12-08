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
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    bl .LmapNormalRAM
.macro check_cas word, old, updated
    stp x17, x18, [x10]
    mov x9, #-1
    mov x24, #0
    ldr x25, =\old
1:
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x9, x25
    b.ne halt
    ldp x14, x15, [x10]
    cmp x15, x18
    b.ne halt
    cbnz x24, 2f
    cmp x14, x17
    b.ne halt
    mov x24, #1
    b 1b
2:
    ldr x13, =\updated
    cmp x14, x13
    b.ne halt
.endm

    adr x10, .Lcas_memory
    mov sp, x10
    mov x12, #0xa0000000
    ldr x11, =0x0123456789abcdef
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
#if defined(FUMA_CAS_BAD_EXPECTATION)
    check_cas 0x08a97d4b, 0x89, 0x11223344556677ef
#else
    check_cas 0x08a97d4b, 0x88, 0x11223344556677ef
#endif
    check_cas 0x08a9fd4b, 0x88, 0x11223344556677ef
    check_cas 0x08e97d4b, 0x88, 0x11223344556677ef
    check_cas 0x08e9fd4b, 0x88, 0x11223344556677ef
    check_cas 0x48a97d4b, 0x7788, 0x112233445566cdef
    check_cas 0x48a9fd4b, 0x7788, 0x112233445566cdef
    check_cas 0x48e97d4b, 0x7788, 0x112233445566cdef
    check_cas 0x48e9fd4b, 0x7788, 0x112233445566cdef
    check_cas 0x88a97d4b, 0x55667788, 0x1122334489abcdef
    check_cas 0x88a9fd4b, 0x55667788, 0x1122334489abcdef
    check_cas 0x88e97d4b, 0x55667788, 0x1122334489abcdef
    check_cas 0x88e9fd4b, 0x55667788, 0x1122334489abcdef
    check_cas 0xc8a97feb, 0x1122334455667788, 0x0123456789abcdef
    check_cas 0xc8a9ffeb, 0x1122334455667788, 0x0123456789abcdef
    check_cas 0xc8e97feb, 0x1122334455667788, 0x0123456789abcdef
    check_cas 0xc8e9ffeb, 0x1122334455667788, 0x0123456789abcdef
    adr x14, .Lcas_memory
    cmp x10, x14
    b.ne halt
    cmp sp, x14
    b.ne halt
    b report
    .ltorg
    .balign 16
.Lcas_memory:
    .quad 0, 0
report:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
#include "ram-mmu.S.inc"
.Lend:
