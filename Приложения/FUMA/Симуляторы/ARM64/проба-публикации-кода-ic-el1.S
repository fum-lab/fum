// EL1 проверяет предъявление обновлённого кода после обслуживания кэшей.

.arch armv8.5-a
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
.macro publish slot, kind, expected
    adr x19, \slot
    blr x19
    cmp w0, #7
    b.ne halt
    movz w2, #0x0160
    movk w2, #0x5280, lsl #16
    str w2, [x19]
    dc cvau, x19
    dsb ish
    .ifc \kind, ivau
    ic ivau, x19
    .else
    ic \kind
    .endif
    dsb ish
    isb
    blr x19
    cmp w0, #\expected
    b.ne halt
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    bl .LmapNormalRAM
    mrs x0, SCTLR_EL1
    tbz x0, #0, halt
#ifdef FUMA_BAD_IC_PUBLISH
    publish slot_va, ivau, 12
#else
    publish slot_va, ivau, 11
#endif
    publish slot_all, iallu, 11
    publish slot_shareable, ialluis, 11
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
.balign 2048
slot_va:
    mov w0, #7
    ret
.balign 2048
slot_all:
    mov w0, #7
    ret
.balign 2048
slot_shareable:
    mov w0, #7
    ret
#include "ram-mmu.S.inc"
.Lend:
