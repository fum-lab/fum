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
    mrs x10, DCZID_EL0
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
    mrs x11, DCZID_EL0
#ifndef FUMA_BAD_DCZID
    orr x10, x10, #16
#endif
    cmp x11, x10
    b.ne halt
    mrs x12, DIT
    eor x13, x12, #(1 << 24)
    msr DIT, x13
    isb
    mrs x14, DIT
    msr DIT, x12
    isb
    mrs x15, DIT
    cmp x15, x12
    b.ne halt
#ifdef FUMA_BAD_DIT
    cmp x14, x12
#else
    cmp x14, x13
#endif
    b.ne halt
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
