// EL1 сверяет чтение и PAR после двух переназначений страницы.

// EL1 проверяет адресные отказы чтения ACTLR_EL2 и ICC_NMIAR1_EL1.

// Проверяет фактические отказы записи CNTFRQ_EL0 в Apple VM.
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
#define FUMA_VZ_PAGE_PROBE 1
.equ page_address, 0x123456789000
.equ page_index, (page_address >> 12) & 511
.macro remap target, invalidate, expected, reject=0
    str xzr, [x20]
    dsb ishst
    tlbi \invalidate
    dsb ish
    adr x22, \target
    orr x23, x22, #0x700
    orr x23, x23, #3
    str x23, [x20]
    dsb ishst
    isb
    ldr x0, [x21]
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
#ifdef FUMA_BAD_TLBI_REMAP
    remap .LpageCommon, vmalle1, 7, 1
#else
    remap .LpageCommon, vmalle1, 11
#endif
    remap page_first, vmalle1is, 7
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
