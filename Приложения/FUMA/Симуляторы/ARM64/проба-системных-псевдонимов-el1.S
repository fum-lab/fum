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
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    bl .LmapNormalRAM
    mrs x0, SCTLR_EL1
    tbz x0, #0, halt
    adr x3, cell
    mrs x0, DCZID_EL0
    tbnz x0, #4, halt
    and x0, x0, #15
    cmp x0, #1
    b.lo halt
    cmp x0, #9
    b.hi halt
    mov x1, #4
    lsl x1, x1, x0
    mov x2, #-1
    str x2, [x3, #-8]
    str x2, [x3, x1]
    mov x4, #0
1:
    str x2, [x3, x4]
    add x4, x4, #8
    cmp x4, x1
    b.lo 1b
    dc zva, x3
    dsb ish
    mov x4, #0
2:
    ldr x5, [x3, x4]
    cbnz x5, halt
    add x4, x4, #8
    cmp x4, x1
    b.lo 2b
    ldr x5, [x3, #-8]
    cmp x5, x2
    b.ne halt
    ldr x5, [x3, x1]
    cmp x5, x2
    b.ne halt
    ic ivau, x3
    dsb ish
    isb
    dsb ishst
    tlbi vmalle1
    dsb ish
    isb
    at s1e1r, x3
    isb
    mrs x5, PAR_EL1
    tbnz x5, #0, halt
    ubfx x5, x5, #12, #36
    lsr x4, x3, #12
#ifdef FUMA_BAD_SYS_ALIAS
    eor x4, x4, #1
#endif
    cmp x5, x4
    b.ne halt
    mrs x0, ID_AA64ISAR1_EL1
    ubfx x0, x0, #40, #4
    cbz x0, halt
    mov x3, #0
    cfp rctx, x3
    dvp rctx, x3
    cpp rctx, x3
    isb
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
.balign 4096
    .space 4096
cell:
    .space 4096
#include "ram-mmu.S.inc"
.Lend:
