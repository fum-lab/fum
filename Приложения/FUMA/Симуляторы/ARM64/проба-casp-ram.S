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
    b.ne .Lfailure
    bl .LmapNormalRAM
    adr x10, .Lcasp_memory
    mov sp, x10
    ldr x16, =0x1122334455667788
    ldr x17, =0x8877665544332211
    ldr x18, =0xfedcba9876543210
    ldr x12, =0x0123456789abcdef
    ldr x13, =0xaabbccddeeff1020
    mov x24, #0xa0000000

.macro check_casp word, old_first, old_second, new_first, new_second
    stp x16, x17, [x10]
    str x18, [x10, #16]
    ldr x20, =\old_first
    ldr x21, =\old_second
    eor x8, x20, #1
    mov x9, x21
    mov x23, #0
1:
    msr NZCV, x24
    .inst \word
    mrs x25, NZCV
    cmp x25, x24
    b.ne .Lfailure
    cmp x8, x20
    b.ne .Lfailure
    cmp x9, x21
    b.ne .Lfailure
    ldp x14, x15, [x10]
    ldr x25, [x10, #16]
    cmp x25, x18
    b.ne .Lfailure
    cmp x23, #2
    b.eq 2f
    cmp x14, x16
    b.ne .Lfailure
    cmp x15, x17
    b.ne .Lfailure
    cbnz x23, 3f
    eor x9, x9, #1
3:
    add x23, x23, #1
    b 1b
2:
    ldr x25, =\new_first
    cmp x14, x25
    b.ne .Lfailure
    ldr x25, =\new_second
    cmp x15, x25
    b.ne .Lfailure
.endm
#if defined(FUMA_CAS_BAD_EXPECTATION)
    check_casp 0x08287d4c, 0x55667788, 0x11223345, 0xeeff102089abcdef, 0x8877665544332211
#else
    check_casp 0x08287d4c, 0x55667788, 0x11223344, 0xeeff102089abcdef, 0x8877665544332211
#endif
    check_casp 0x0828fd4c, 0x55667788, 0x11223344, 0xeeff102089abcdef, 0x8877665544332211
    check_casp 0x08687d4c, 0x55667788, 0x11223344, 0xeeff102089abcdef, 0x8877665544332211
    check_casp 0x0868fd4c, 0x55667788, 0x11223344, 0xeeff102089abcdef, 0x8877665544332211
    check_casp 0x48287fec, 0x1122334455667788, 0x8877665544332211, 0x0123456789abcdef, 0xaabbccddeeff1020
    check_casp 0x4828ffec, 0x1122334455667788, 0x8877665544332211, 0x0123456789abcdef, 0xaabbccddeeff1020
    check_casp 0x48687fec, 0x1122334455667788, 0x8877665544332211, 0x0123456789abcdef, 0xaabbccddeeff1020
    check_casp 0x4868ffec, 0x1122334455667788, 0x8877665544332211, 0x0123456789abcdef, 0xaabbccddeeff1020
    adr x14, .Lcasp_memory
    cmp x10, x14
    b.ne .Lfailure
    cmp sp, x14
    b.ne .Lfailure
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lfailure:
    wfe
    b .Lfailure
    .ltorg

#include "ram-mmu.S.inc"
    .balign 16
.Lcasp_memory:
    .quad 0, 0, 0
.Lend:
