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
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mrs x3, CNTFRQ_EL0
    eor x4, x3, #1
write_el1:
    msr CNTFRQ_EL0, x4
    msr CNTFRQ_EL0, x3
    b halt
trap_el1:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
#ifdef FUMA_BAD_CNTFRQ_TRAP
    cmp x0, #24
    b.ne halt
#else
    cbnz x0, halt
#endif
    mrs x0, ELR_EL1
    adr x1, write_el1
    cmp x0, x1
    b.ne halt
    mrs x0, SPSR_EL1
    and x0, x0, #0x1e
    cmp x0, #4
    b.ne halt
    mrs x0, CNTFRQ_EL0
    cmp x0, x3
    b.ne halt
    adr x0, write_el0
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret
write_el0:
    msr CNTFRQ_EL0, x4
    b halt
trap_el0:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cbnz x0, halt
    mrs x0, ELR_EL1
    adr x1, write_el0
    cmp x0, x1
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, CNTFRQ_EL0
    cmp x0, x3
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
    b trap_el1
    .space 0x1fc
    b trap_el1
    .space 0x1fc
    b trap_el0
    .space 0x3fc
.Lend:
