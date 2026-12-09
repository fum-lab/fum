// Гость сверяет положительные доступы к TPIDR_EL0, TPIDRRO_EL0 и NZCV.
.text
image:
    b start
    .long 0
    .quad 0
    .quad end-image
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    mov w2, #0x1357
    msr TPIDRRO_EL0, x2
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
#ifdef FUMA_TPIDRRO_REJECTION
    mov w20, #0
#endif
    isb
    eret
first_access:
#ifdef FUMA_TPIDRRO_REJECTION
    msr TPIDRRO_EL0, xzr
#else
    mrs x4, TPIDR_EL0
    mrs x5, NZCV
#endif
    mrs x3, TPIDRRO_EL0
    cmp x3, x2
    b.ne halt
#ifndef FUMA_TPIDRRO_REJECTION
    movz x2, #0x3456
    movk x2, #0x1234, lsl #48
    msr TPIDR_EL0, x2
    mrs x3, TPIDR_EL0
    cmp x3, x2
    b.ne halt
    mov w2, #0xa0000000
    msr NZCV, x2
    mrs x3, NZCV
    cmp x3, x2
    b.ne halt
    msr TPIDR_EL0, x4
    msr NZCV, x5
#endif
report:
    svc #0
    b halt
trap:
#ifdef FUMA_TPIDRRO_REJECTION
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    mrs x1, ELR_EL1
    cbnz w20, check_svc
    cmp x0, #FUMA_COUNTER_EXPECTED_EC
    b.ne halt
    adr x4, first_access
    cmp x1, x4
    b.ne halt
    add x1, x1, #4
    msr ELR_EL1, x1
    mov w20, #1
    eret
check_svc:
    cmp x0, #21
    b.ne halt
    adr x4, report
    add x4, x4, #4
    cmp x1, x4
    b.ne halt
#else
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_REGISTER_EXPECTED_EC
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, report
    add x1, x1, #4
    cmp x0, x1
    b.ne halt
#endif
#include "контроль-svc-el0.S.inc"
passed:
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
end:
