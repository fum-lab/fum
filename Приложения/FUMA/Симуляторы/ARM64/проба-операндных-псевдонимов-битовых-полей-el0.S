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



.macro verify op, dst, src, expected, shift=
    mov x30, #0xa0
    \op \dst, \src \shift
    ldr x2, =\expected
    cmp x30, x2
    b.ne halt
.endm
first_access:
    ldr x29, =0xffffffff80018084
#ifdef FUMA_BAD_BITFIELD_EXTENSION
    verify sxtb, w30, w29, 0xffffff85
#else
    verify sxtb, w30, w29, 0xffffff84
#endif
    verify sxth, w30, w29, 0xffff8084
    verify asr, w30, w29, 0xf8001808, ", #4"
    verify bfi, w30, w29, 0x40, ", #4, #4"
    verify uxtb, w30, w29, 0x84
    verify uxth, w30, w29, 0x8084
    verify lsr, w30, w29, 0x08001808, ", #4"
    verify lsl, w30, w29, 0x00180840, ", #4"
    verify sxtb, x30, w29, 0xffffffffffffff84
    verify sxth, x30, w29, 0xffffffffffff8084
    verify sxtw, x30, w29, 0xffffffff80018084
    verify asr, x30, x29, 0xfffffffff8001808, ", #4"
    verify bfi, x30, x29, 0x40, ", #4, #4"
    verify lsr, x30, x29, 0x0ffffffff8001808, ", #4"
    verify lsl, x30, x29, 0xfffffff800180840, ", #4"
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
