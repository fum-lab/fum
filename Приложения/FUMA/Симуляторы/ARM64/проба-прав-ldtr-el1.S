// Тождественное отображение RAM AP=00 разрешает доступ EL1.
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
    msr SPSel, #1
    msr DAIFSet, #15
    adr x0, vectors
    msr VBAR_EL1, x0
    bl .LmapNormalRAM
    mrs x0, SCTLR_EL1
    tbz x0, #0, .Lfailure

    adr x19, cell
    add x9, x19, #16
    mov x17, #41
    str x17, [x19]
    ldr x18, [x19]
    cmp x18, x17
    b.ne .Lfailure
    mov x16, #99
    mov x24, #0

#ifdef FUMA_UNPRIV_ALIAS
    // Отдельный виртуальный блок отображает те же физические страницы.
    adr x0, .LramTable
    lsr x1, x19, #30
    cmp x1, #511
    b.hs .Lfailure
    ldr x2, [x0, x1, lsl #3]
#ifndef FUMA_UNPRIV_ALIAS_DENIED
    orr x2, x2, #0x40 // AP=01
#endif
    orr x2, x2, #0x60000000000000 // PXN и UXN
    add x1, x1, #1
    str x2, [x0, x1, lsl #3]
    dsb ishst
    tlbi vmalle1
    dsb ish
    isb
    mov x25, #0x40000000
    add x9, x9, x25
    adr x0, .Lalias
    msr ELR_EL1, x0
    mov x0, #0x3c5 // EL1h, UAO=0
    msr SPSR_EL1, x0
    eret
.Lalias:
    ldr x17, =0x88776655f3e2d181
    ldr x16, =0x0123456789abcdef
    ldr x26, =0xfedcba9876543210
    stp x17, x26, [x19]
#endif

.macro access_case word, write, expected
#ifdef FUMA_UNPRIV_ALIAS
    ldr x13, =\expected
    mov x11, #-1
    .if \write
    stp x17, x26, [x19]
    .endif
    .inst \word
    .if \write
    ldp x18, x23, [x19]
    cmp x18, x13
    b.ne .Lfailure
    cmp x23, x26
    b.ne .Lfailure
    .else
    cmp x11, x13
    b.ne .Lfailure
    .endif
    adr x18, cell
    add x18, x18, x25
    add x18, x18, #16
    cmp x9, x18
    b.ne .Lfailure
#else
    adr x20, 2f
    adr x22, 1f
    mov x21, #(FUMA_UNPRIV_DFSC | (\write << 6))
    mov x11, #-1
1:
    .inst \word
    b .Lfailure
2:
    cmn x11, #1
    b.ne .Lfailure
    ldr x18, [x19]
    cmp x18, x17
    b.ne .Lfailure
#endif
.endm

    access_case 0x385f092b, 0, 0x81 // LDTRB_32_ldst_unpriv
    access_case 0x38df092b, 0, 0x00000000ffffff81 // LDTRSB_32_ldst_unpriv
    access_case 0x389f092b, 0, -127 // LDTRSB_64_ldst_unpriv
    access_case 0x785f092b, 0, 0xd181 // LDTRH_32_ldst_unpriv
    access_case 0x78df092b, 0, 0x00000000ffffd181 // LDTRSH_32_ldst_unpriv
    access_case 0x789f092b, 0, -11903 // LDTRSH_64_ldst_unpriv
    access_case 0xb85f092b, 0, 0xf3e2d181 // LDTR_32_ldst_unpriv
    access_case 0xb89f092b, 0, 0xfffffffff3e2d181 // LDTRSW_64_ldst_unpriv
    access_case 0xf85f092b, 0, 0x88776655f3e2d181 // LDTR_64_ldst_unpriv
    access_case 0x381f0930, 1, 0x88776655f3e2d1ef // STTRB_32_ldst_unpriv
    access_case 0x781f0930, 1, 0x88776655f3e2cdef // STTRH_32_ldst_unpriv
    access_case 0xb81f0930, 1, 0x8877665589abcdef // STTR_32_ldst_unpriv
    access_case 0xf81f0930, 1, 0x0123456789abcdef // STTR_64_ldst_unpriv
#ifdef FUMA_UNPRIV_ALIAS
    cbnz x24, .Lfailure
#else
    cmp x24, #13
    b.ne .Lfailure
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lfailure:
    wfe
    b .Lfailure

trap:
#ifdef FUMA_UNPRIV_ALIAS
    b .Lfailure
#else
    mrs x0, ESR_EL1
    lsr x1, x0, #26
    cmp x1, #0x25
    b.ne .Lfailure
    and x0, x0, #0x7f
    cmp x0, x21
    b.ne .Lfailure
    mrs x0, SPSR_EL1
    tbnz x0, #23, .Lfailure // UAO=0
    and x0, x0, #0x1f
    cmp x0, #5
    b.ne .Lfailure
    mrs x0, ELR_EL1
    cmp x0, x22
    b.ne .Lfailure
    mrs x0, FAR_EL1
    cmp x0, x19
    b.ne .Lfailure
    add x24, x24, #1
    msr ELR_EL1, x20
    eret
#endif

.balign 2048
vectors:
    .space 0x200
    b trap
    .space 0x5fc
.balign 16
cell:
    .quad 0
#ifdef FUMA_UNPRIV_ALIAS
    .quad 0
    .ltorg
#endif
#include "ram-mmu.S.inc"
.Lend:
