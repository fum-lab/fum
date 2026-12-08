// EL0 сверяет результаты и NZCV для арифметических псевдонимов.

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



.macro value expected
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
.endm
.macro flags expected
    mrs x3, nzcv
    lsr x3, x3, #28
    cmp x3, #\expected
    b.ne halt
.endm
.macro shifted reg, negative, sign
    cmn \reg\()0, \reg\()1, lsl #1
    flags 0
    cmp \reg\()0, \reg\()1, lsl #1
    flags 2
    neg \reg\()2, \reg\()1, lsl #1
    value \negative
    negs \reg\()2, \reg\()1, lsl #1
    flags \sign
    value \negative
.endm
.macro carry reg, neg_with_borrow, neg_without_borrow
    cmp xzr, x0
    ngc \reg\()2, \reg\()1
    value \neg_with_borrow
    cmp xzr, xzr
    ngcs \reg\()2, \reg\()1
    flags 8
    value \neg_without_borrow
.endm
first_access:
    mov x0, #9
    mov x1, #3
#ifdef FUMA_BAD_SHIFT_NEG
    shifted w, 0xfffffff9, 8
#else
    shifted w, 0xfffffffa, 8
#endif
    shifted x, -6, 8
    carry w, 0xfffffffc, 0xfffffffd
    carry x, -4, -3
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
