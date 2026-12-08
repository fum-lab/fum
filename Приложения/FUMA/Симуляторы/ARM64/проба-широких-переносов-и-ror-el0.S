// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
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
    mrs x0, CPACR_EL1
    ubfx x0, x0, #20, #2
    cmp x0, #3
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret



.macro check expected
    ldr x3, =\expected
    cmp x30, x3
    b.ne halt
.endm
first_access:
    mov x29, #1
    ror w30, w29, #7
    check 0x02000000
    ror x30, x29, #7
    check 0x0200000000000000
    movn w30, #0x1234
    check 0xffffedcb
    movz w30, #0x1234, lsl #16
    check 0x12340000
    movn x30, #0x1234
    check 0xffffffffffffedcb
    movz x30, #0x1234, lsl #48
    check 0x1234000000000000
#ifdef FUMA_BAD_MOVE_KEEP
    movz x30, #0xabcd, lsl #16
#else
    movk x30, #0xabcd, lsl #16
#endif
    check 0x12340000abcd0000
    b report
    .ltorg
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
.balign 16
data:
    .space 48
end:
