// EL1 читает ACTLR_EL1, EL0 получает Undefined на том же слове.

// В режиме записи EL1 повторно записывает только прочитанное значение.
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
    mrs x0, ID_AA64PFR0_EL1
    ubfx x0, x0, #8, #8
    cbnz x0, halt
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mrs x3, ACTLR_EL1
#ifdef FUMA_WRITE_ACTLR
    msr ACTLR_EL1, x3
    isb
#endif
    mrs x4, ACTLR_EL1
    cmp x3, x4
    b.ne halt
    adr x0, read_el0
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret
read_el0:
#ifdef FUMA_WRITE_ACTLR
    msr ACTLR_EL1, x3
#else
    mrs x3, ACTLR_EL1
#endif
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cbnz x0, halt
#ifdef FUMA_BAD_ACTLR
#ifndef FUMA_CONTROL_EXCEPTION_CLASS
#define FUMA_CONTROL_EXCEPTION_CLASS 24
#endif
    cmp x0, #FUMA_CONTROL_EXCEPTION_CLASS
    b.eq halt
#endif
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, read_el0
    cmp x0, x1
    b.ne halt
    mrs x0, ACTLR_EL1
    cmp x0, x4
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
