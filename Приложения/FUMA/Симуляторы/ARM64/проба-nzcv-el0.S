// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
.arch armv8.5-a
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



.macro verify op, input, expectation
    mov x1, #(\input << 28)
    msr NZCV, x1
    \op
    mrs x2, NZCV
    mov x3, #(\expectation << 28)
    cmp x2, x3
    b.ne halt
.endm
first_access:
    verify cfinv, 0, 2
    verify axflag, 0, 0
    verify xaflag, 0, 8
    verify cfinv, 1, 3
    verify axflag, 1, 4
    verify xaflag, 1, 8
    verify cfinv, 2, 0
    verify axflag, 2, 2
    verify xaflag, 2, 2
    verify cfinv, 3, 1
    verify axflag, 3, 4
    verify xaflag, 3, 2
    verify cfinv, 4, 6
    verify axflag, 4, 4
#ifdef FUMA_BAD_XAFLAG
    verify xaflag, 4, 2
#else
    verify xaflag, 4, 3
#endif
    verify cfinv, 5, 7
    verify axflag, 5, 4
    verify xaflag, 5, 3
    verify cfinv, 6, 4
    verify axflag, 6, 6
    verify xaflag, 6, 6
    verify cfinv, 7, 5
    verify axflag, 7, 4
    verify xaflag, 7, 6
    verify cfinv, 8, 10
    verify axflag, 8, 0
    verify xaflag, 8, 8
    verify cfinv, 9, 11
    verify axflag, 9, 4
    verify xaflag, 9, 8
    verify cfinv, 10, 8
    verify axflag, 10, 2
    verify xaflag, 10, 2
    verify cfinv, 11, 9
    verify axflag, 11, 4
    verify xaflag, 11, 2
    verify cfinv, 12, 14
    verify axflag, 12, 4
    verify xaflag, 12, 3
    verify cfinv, 13, 15
    verify axflag, 13, 4
    verify xaflag, 13, 3
    verify cfinv, 14, 12
    verify axflag, 14, 6
    verify xaflag, 14, 6
    verify cfinv, 15, 13
    verify axflag, 15, 4
    verify xaflag, 15, 6
    b report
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
