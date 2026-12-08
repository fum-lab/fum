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

.macro check_load word, expected
    mov x1, #-1
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    ldr x13, =\expected
    cmp x1, x13
    b.ne halt
    ldp x14, x15, [x0, #-8]
    cmp x14, x17
    b.ne halt
    cmp x15, x18
    b.ne halt
.endm

.macro check_store word, expected
    stp x17, x18, [x0, #-8]
    mov x1, x11
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x1, x11
    b.ne halt
    ldp x14, x15, [x0, #-8]
    ldr x13, =\expected
    cmp x14, x13
    b.ne halt
    cmp x15, x18
    b.ne halt
    str x17, [x0, #-8]
.endm

start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    bl .LmapNormalRAM
    adr x0, memory + 8
    mov x12, #0xa0000000
    ldr x11, =0x0123456789abcdef
    ldr x17, =0x99887766ffeedd88
    ldr x18, =0xaabbccddeeff1234
    stp x17, x18, [x0, #-8]
    check_store 0x191f8001, 0x99887766ffeeddef
    check_load 0x195f8001, 0x88
#ifdef FUMA_BAD_SIGN_EXTENSION
    check_load 0x199f8001, 0x88
#else
    check_load 0x199f8001, 0xffffffffffffff88
#endif
    check_load 0x19df8001, 0x00000000ffffff88
    check_store 0x591f8001, 0x99887766ffeecdef
    check_load 0x595f8001, 0xdd88
    check_load 0x599f8001, 0xffffffffffffdd88
    check_load 0x59df8001, 0x00000000ffffdd88
    check_store 0x991f8001, 0x9988776689abcdef
    check_load 0x995f8001, 0xffeedd88
    check_load 0x999f8001, 0xffffffffffeedd88
    check_store 0xd91f8001, 0x0123456789abcdef
    check_load 0xd95f8001, 0x99887766ffeedd88
    adr x13, memory + 8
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
