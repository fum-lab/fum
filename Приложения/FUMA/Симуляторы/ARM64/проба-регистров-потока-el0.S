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
    isb
    eret
first_access:
    mrs x4, TPIDR_EL0
    mrs x5, NZCV
    mrs x3, TPIDRRO_EL0
    cmp x3, x2
    b.ne halt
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
report:
    svc #0
    b halt
trap:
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
