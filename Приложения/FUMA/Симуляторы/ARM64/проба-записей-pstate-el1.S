// Проверяет запись двух значений и восстановление исходного PSTATE.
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
#ifdef FUMA_BAD_PSTATE
    toggle DIT, 24, 1
#else
    toggle DIT, 24
#endif
    toggle PAN, 22
    toggle UAO, 23
    toggle SPSel, 0
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
    .space 4096
.Lend:
