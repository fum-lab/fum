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



.macro verify op, dest, lhs, rhs, expected
    \op \dest, \lhs, \rhs
    ldr x3, =\expected
    cmp x30, x3
    b.ne halt
.endm
first_access:
    ldr x29, =0x80000001
    mov x28, #35
    verify lsl, w30, w29, w28, 8
    verify lsr, w30, w29, w28, 0x10000000
    verify asr, w30, w29, w28, 0xf0000000
    verify ror, w30, w29, w28, 0x30000000
    ldr x29, =0x8000000000000001
    mov x28, #67
    verify lsl, x30, x29, x28, 8
    verify lsr, x30, x29, x28, 0x1000000000000000
#ifdef FUMA_BAD_SHIFT_SIGN
    verify lsr, x30, x29, x28, 0xf000000000000000
#else
    verify asr, x30, x29, x28, 0xf000000000000000
#endif
    verify ror, x30, x29, x28, 0x3000000000000000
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
