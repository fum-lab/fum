// EL1 сверяет чтение TVAL с отсчётами работающего таймера.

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
.macro verify_tval timer, counter, bad=0
    mrs x3, \timer\()_CTL_EL0
    mrs x4, \timer\()_CVAL_EL0
    and x3, x3, #3
    mov x5, #2
    msr \timer\()_CTL_EL0, x5
    isb
    mrs x6, \timer\()_CTL_EL0
    tbnz x6, #0, halt
    mrs x7, \timer\()_TVAL_EL0
    isb
    mrs x8, \counter
    mov x9, #0x40000000
    add x9, x8, x9
    msr \timer\()_CVAL_EL0, x9
    mov x5, #3
    msr \timer\()_CTL_EL0, x5
    isb
    mrs x6, \timer\()_CTL_EL0
    tbz x6, #0, halt
    isb
    mrs x8, \counter
    isb
    mrs x7, \timer\()_TVAL_EL0
    isb
    mrs x10, \counter
    mrs x11, \timer\()_CVAL_EL0
    msr \timer\()_CVAL_EL0, x4
    msr \timer\()_CTL_EL0, x3
    isb
    cmp x11, x9
    b.ne halt
    mrs x11, \timer\()_CVAL_EL0
    cmp x11, x4
    b.ne halt
    mrs x11, \timer\()_CTL_EL0
    and x11, x11, #3
    cmp x11, x3
    b.ne halt
    sub x8, x9, x8
    sub x10, x9, x10
    .if \bad
    add x10, x8, #1
    .endif
    cmp x7, x10
    b.lo halt
    cmp x7, x8
    b.hi halt
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
#ifdef FUMA_BAD_TVAL_BOUND
    verify_tval CNTP, CNTPCT_EL0, 1
#else
    verify_tval CNTP, CNTPCT_EL0
#endif
    verify_tval CNTV, CNTVCT_EL0
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
    .space 4096
.Lend:
