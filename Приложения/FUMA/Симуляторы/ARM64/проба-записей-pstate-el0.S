// EL0 проверяет запись DIT и точные отказы PAN, UAO и SPSel.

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
.arch armv8.5-a
.macro toggle reg, shift, bad=0
    mrs x3, \reg
    msr \reg, #0
    isb
    mrs x4, \reg
    .if \bad
    tbz x4, #\shift, halt
    .else
    tbnz x4, #\shift, halt
    .endif
    msr \reg, #1
    isb
    mrs x4, \reg
    tbz x4, #\shift, halt
    tbnz x3, #\shift, 1f
    msr \reg, #0
1:
    isb
    mrs x4, \reg
    eor x4, x4, x3
    tbnz x4, #\shift, halt
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    mov x20, #0
    isb
    eret
first_access:
    toggle DIT, 24
restricted:
    msr PAN, #1
    msr UAO, #1
    msr SPSel, #1
report:
    svc #0
    b halt
trap:
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    mrs x1, ELR_EL1
    cmp x0, #21
    b.eq finish
#ifdef FUMA_BAD_PSTATE_EL0
    cmp x0, #24
    b.ne halt
#else
    cbnz x0, halt
#endif
    adr x2, restricted
    add x2, x2, x20, lsl #2
    cmp x1, x2
    b.ne halt
    cmp x20, #3
    b.hs halt
    add x20, x20, #1
    add x1, x1, #4
    msr ELR_EL1, x1
    eret
finish:
    cmp x20, #3
    b.ne halt
    adr x2, report
    add x2, x2, #4
    cmp x1, x2
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
.Lend:
