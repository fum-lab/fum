// Гость сверяет класс и точный адрес исключения для каждой инструкции DAIF на EL0.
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
    mrs x0, SCTLR_EL1
    tbnz x0, #9, halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, daif_set
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    mov w20, #0
    isb
    eret
daif_set:
    msr DAIFSet, #2
daif_clear:
    msr DAIFClr, #2
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_DAIF_EXPECTED_EC
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    cbnz w20, second
    adr x1, daif_set
    cmp x0, x1
    b.ne halt
    adr x0, daif_clear
    msr ELR_EL1, x0
    mov w20, #1
    eret
second:
    adr x1, daif_clear
    cmp x0, x1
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
end:
