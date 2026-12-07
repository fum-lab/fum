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

.macro denied word, write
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
.endm

    denied 0x385f092b, 0 // LDTRB_32_ldst_unpriv
    denied 0x38df092b, 0 // LDTRSB_32_ldst_unpriv
    denied 0x389f092b, 0 // LDTRSB_64_ldst_unpriv
    denied 0x785f092b, 0 // LDTRH_32_ldst_unpriv
    denied 0x78df092b, 0 // LDTRSH_32_ldst_unpriv
    denied 0x789f092b, 0 // LDTRSH_64_ldst_unpriv
    denied 0xb85f092b, 0 // LDTR_32_ldst_unpriv
    denied 0xb89f092b, 0 // LDTRSW_64_ldst_unpriv
    denied 0xf85f092b, 0 // LDTR_64_ldst_unpriv
    denied 0x381f0930, 1 // STTRB_32_ldst_unpriv
    denied 0x781f0930, 1 // STTRH_32_ldst_unpriv
    denied 0xb81f0930, 1 // STTR_32_ldst_unpriv
    denied 0xf81f0930, 1 // STTR_64_ldst_unpriv
    cmp x24, #13
    b.ne .Lfailure
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lfailure:
    wfe
    b .Lfailure

trap:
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

.balign 2048
vectors:
    .space 0x200
    b trap
    .space 0x5fc
.balign 16
cell:
    .quad 0
#include "ram-mmu.S.inc"
.Lend:
