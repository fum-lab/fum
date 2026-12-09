// Переназначает две страницы одним диапазонным TLBI и проверяет каждую трансляцию.
.text
.arch_extension tlb-rmi
.Limage:
    b start
    .long 0
    .quad 0
    .quad .Lend-.Limage
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
#define FUMA_VZ_PAGE_PROBE 1
.equ page_address, 0x123456789000
.equ page_index, (page_address >> 12) & 511
.macro remap target, invalidate, expected, reject=0
    stp xzr, xzr, [x20]
    dsb ishst
    tlbi \invalidate, x24
    dsb ish
    adr x22, \target
    orr x23, x22, #0x700
    orr x23, x23, #3
    stp x23, x23, [x20]
    dsb ishst
    isb
    ldr x0, [x21]
    cmp x0, #\expected
    .if \reject
        b.eq halt
    .else
        b.ne halt
    .endif
    ldr x0, [x25]
    cmp x0, #\expected
    .if \reject
        b.eq halt
    .else
        b.ne halt
    .endif
    at s1e1r, x21
    isb
    mrs x0, PAR_EL1
    tbnz x0, #0, halt
    ubfx x0, x0, #12, #36
    cmp x0, x22, lsr #12
    b.ne halt
    at s1e1r, x25
    isb
    mrs x0, PAR_EL1
    tbnz x0, #0, halt
    ubfx x0, x0, #12, #36
    cmp x0, x22, lsr #12
    b.ne halt
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    adr x19, page_first
    bl .LmapNormalRAM
    adr x20, .LpageL3
    add x20, x20, #(page_index * 8)
    ldr x21, =page_address
    ldr x0, [x21]
    cmp x0, #7
    b.ne halt
    add x25, x21, #4096
    ldr x22, [x20]
    str x22, [x20, #8]
    dsb ishst
    isb
    ldr x0, [x25]
    cmp x0, #7
    b.ne halt
    lsr x24, x21, #12
    orr x24, x24, #(1 << 46)
#ifdef FUMA_BAD_TLBI_REMAP
    remap .LpageCommon, rvae1, 7, 1
#else
    remap .LpageCommon, rvae1, 11
#endif
    remap page_first, rvae1is, 7
    remap .LpageCommon, rvae1os, 11
    remap page_first, rvale1, 7
    remap .LpageCommon, rvale1is, 11
    remap page_first, rvale1os, 7
    remap .LpageCommon, rvaae1, 11
    remap page_first, rvaae1is, 7
    remap .LpageCommon, rvaae1os, 11
    remap page_first, rvaale1, 7
    remap .LpageCommon, rvaale1is, 11
    remap page_first, rvaale1os, 7
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
.ltorg
.balign 4096
page_first:
    .quad 7
    .space 4088
.LpageCommon:
    .quad 11
    .space 4088
#include "ram-mmu.S.inc"
.Lend:
