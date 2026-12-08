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

.macro check_pair load, store, old1, old2, new1, new2
    stp x17, x18, [x0]
    mov x1, #-1
    mov x2, #-1
    mov w3, #-1
    msr NZCV, x12
    .inst \load
    mov x4, x1
    mov x5, x2
    mov x1, x10
    mov x2, x11
#ifndef FUMA_SKIP_CLREX
    clrex
#endif
    .inst \store
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp w3, #1
    b.ne halt
    ldr x13, =\old1
    cmp x4, x13
    b.ne halt
    ldr x13, =\old2
    cmp x5, x13
    b.ne halt
    ldp x14, x15, [x0]
    cmp x14, x17
    b.ne halt
    cmp x15, x18
    b.ne halt

    mov x1, #-1
    mov x2, #-1
    mov w3, #-1
    msr NZCV, x12
    .inst \load
    mov x4, x1
    mov x5, x2
    mov x1, x10
    mov x2, x11
    .inst \store
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cbnz w3, halt
    ldr x13, =\old1
    cmp x4, x13
    b.ne halt
    ldr x13, =\old2
    cmp x5, x13
    b.ne halt
    ldp x14, x15, [x0]
    ldr x13, =\new1
    cmp x14, x13
    b.ne halt
    ldr x13, =\new2
    cmp x15, x13
    b.ne halt
    ldr x13, [x0, #16]
    cmp x13, x19
    b.ne halt
.endm

start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    bl .LmapNormalRAM
    adr x0, memory
    mov x12, #0xa0000000
    ldr x10, =0x0123456789abcdef
    ldr x11, =0xfedcba9876543210
    ldr x17, =0x1122334455667788
    ldr x18, =0x9988776655443322
    ldr x19, =0x1234fedc5678ba98
    str x19, [x0, #16]
    check_pair 0x887f0801, 0x88230801, 0x55667788, 0x11223344, 0x7654321089abcdef, 0x9988776655443322
    check_pair 0x887f8801, 0x88238801, 0x55667788, 0x11223344, 0x7654321089abcdef, 0x9988776655443322
    check_pair 0xc87f0801, 0xc8230801, 0x1122334455667788, 0x9988776655443322, 0x0123456789abcdef, 0xfedcba9876543210
    check_pair 0xc87f8801, 0xc8238801, 0x1122334455667788, 0x9988776655443322, 0x0123456789abcdef, 0xfedcba9876543210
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
    .quad 0,0,0
#include "ram-mmu.S.inc"
.Lend:
