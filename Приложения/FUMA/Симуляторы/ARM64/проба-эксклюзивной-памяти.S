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

// Проверяем результат загрузки, оба исхода записи и полное 16-байтовое окно.
.macro check_exclusive load, store, old, updated
    stp x17, x18, [x0]
    mov x1, #-1
    mov w2, #-1
    msr NZCV, x12
    .inst \load
    mov x16, x1
    mov x1, x11
#ifndef FUMA_SKIP_CLREX
    clrex
#endif
    .inst \store
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp w2, #1
    b.ne halt
    ldr x13, =\old
    cmp x16, x13
    b.ne halt
    ldp x14, x15, [x0]
    cmp x14, x17
    b.ne halt
    cmp x15, x18
    b.ne halt
    mov x1, #-1
    mov w2, #-1
    msr NZCV, x12
    .inst \load
    mov x16, x1
    mov x1, x11
    .inst \store
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cbnz w2, halt
    ldr x13, =\old
    cmp x16, x13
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
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
    ldr x11, =0x0123456789abcdef
    check_exclusive 0x085f7c01, 0x08027c01, 0x88, 0x11223344556677ef
    check_exclusive 0x085ffc01, 0x0802fc01, 0x88, 0x11223344556677ef
    check_exclusive 0x485f7c01, 0x48027c01, 0x7788, 0x112233445566cdef
    check_exclusive 0x485ffc01, 0x4802fc01, 0x7788, 0x112233445566cdef
    check_exclusive 0x885f7c01, 0x88027c01, 0x55667788, 0x1122334489abcdef
    check_exclusive 0x885ffc01, 0x8802fc01, 0x55667788, 0x1122334489abcdef
    check_exclusive 0xc85f7c01, 0xc8027c01, 0x1122334455667788, 0x0123456789abcdef
    check_exclusive 0xc85ffc01, 0xc802fc01, 0x1122334455667788, 0x0123456789abcdef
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
