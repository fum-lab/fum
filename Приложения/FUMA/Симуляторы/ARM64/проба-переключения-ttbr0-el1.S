// Проверяет смену корневой таблицы и возврат к исходному состоянию TTBR0_EL1 или TTBR1_EL1.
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
.macro check_page target, value
    ldr x0, [x21]
    cmp x0, #\value
    b.ne halt
    at s1e1r, x21
    isb
    mrs x0, PAR_EL1
    tbnz x0, #0, halt
    ubfx x0, x0, #12, #36
    adr x22, \target
    cmp x0, x22, lsr #12
    b.ne halt
.endm
#ifdef FUMA_TTBR1
#define ROOT_REGISTER TTBR1_EL1
#else
#define ROOT_REGISTER TTBR0_EL1
#endif
.macro switch_root reg
    dsb ishst
    msr ROOT_REGISTER, \reg
    isb
    tlbi vmalle1is
    dsb ish
    isb
    mrs x0, ROOT_REGISTER
    cmp x0, \reg
    b.ne halt
.endm
.macro install parent, child, shift
    adr x0, \parent
    adr x1, \child
    orr x1, x1, #3
    ubfx x2, x21, #\shift, #9
    str x1, [x0, x2, lsl #3]
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    adr x19, page_first
    bl .LmapNormalRAM
#ifdef FUMA_TTBR1
    ldr x21, =(page_address | 0xffff000000000000)
    at s1e1r, x21
    isb
    mrs x0, PAR_EL1
    tbz x0, #0, halt
    mrs x26, TCR_EL1
    mrs x27, TTBR1_EL1
    adr x24, .LpageL0
    msr TTBR1_EL1, x24
    // T1SZ=16, TG1=4 КиБ, SH1=Inner Shareable, ORGN1/IRGN1=Write-Back.
    mov w0, #0xb5100000
    bfi x0, x26, #0, #16
    mov x28, x26
    bfi x28, x0, #0, #32
    msr TCR_EL1, x28
    isb
    tlbi vmalle1is
    dsb ish
    isb
    ldr x21, =(page_address | 0xffff000000000000)
#else
    ldr x21, =page_address
#endif
    check_page page_first, 7
#ifndef FUMA_TTBR1
    mrs x26, SCTLR_EL1
    tbz x26, #0, halt
    bic x27, x26, #1
    dsb sy
    msr SCTLR_EL1, x27
    isb
    mrs x0, SCTLR_EL1
    tbnz x0, #0, halt
    at s1e1r, x21
    isb
    mrs x0, PAR_EL1
#ifdef FUMA_BAD_SCTLR
    tbnz x0, #0, halt
#else
    tbz x0, #0, halt
#endif
    msr SCTLR_EL1, x26
    isb
    mrs x0, SCTLR_EL1
    cmp x0, x26
    b.ne halt
    check_page page_first, 7
#endif
    mrs x24, ROOT_REGISTER
    adr x25, alternate_l0
#ifndef FUMA_TTBR1
    ldr x0, [x24]
    str x0, [x25]
#endif
    install alternate_l0, alternate_l1, 39
    install alternate_l1, alternate_l2, 30
    install alternate_l2, alternate_l3, 21
    adr x0, alternate_l3
    adr x1, .LpageCommon
    orr x1, x1, #0x700
    orr x1, x1, #3
    str x1, [x0, #(page_index * 8)]
    switch_root x25
#ifdef FUMA_BAD_TTBR
    check_page .LpageCommon, 7
#else
    check_page .LpageCommon, 11
#endif
    switch_root x24
    check_page page_first, 7
#ifdef FUMA_TTBR1
    msr TCR_EL1, x26
    isb
    switch_root x27
    mrs x0, TCR_EL1
    cmp x0, x26
    b.ne halt
    at s1e1r, x21
    isb
    mrs x0, PAR_EL1
#ifdef FUMA_BAD_TCR_RESTORE
    tbnz x0, #0, halt
#else
    tbz x0, #0, halt
#endif
#endif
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
.balign 4096
alternate_l0: .space 4096
alternate_l1: .space 4096
alternate_l2: .space 4096
alternate_l3: .space 4096
.Lend:
