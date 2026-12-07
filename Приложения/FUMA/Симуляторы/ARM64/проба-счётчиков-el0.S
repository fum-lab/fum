// Гость сверяет класс и адрес исключений трёх чтений таймерных регистров с EL0.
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
    mrs x0, CNTKCTL_EL1
    tst x0, #3
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, counter_frequency
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    mov w20, #0
    isb
    eret
counter_frequency:
    mrs x3, CNTFRQ_EL0
physical_count:
    mrs x3, CNTPCT_EL0
virtual_count:
    mrs x3, CNTVCT_EL0
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_COUNTER_EXPECTED_EC
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, counter_frequency
    add x1, x1, x20, lsl #2
    cmp x0, x1
    b.ne halt
    add w20, w20, #1
    cmp w20, #3
    b.eq passed
    add x0, x0, #4
    msr ELR_EL1, x0
    eret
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
