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

.macro verify op, width, left, right, expected, fpsr=0
    ldr x8, =0xa5a5a5a5a5a5a5a5
    dup v0.2d, x8
    ldr x8, =\left
    ins v1.d[0], x8
    ldr x8, =\right
    ins v2.d[0], x8
    msr FPSR, xzr
    \op \width\()0, \width\()1, \width\()2
    umov x8, v0.d[0]
    ldr x9, =\expected
    cmp x8, x9
    b.ne halt
    umov x8, v0.d[1]
    cbnz x8, halt
    mrs x8, FPSR
    cmp x8, #\fpsr
    b.ne halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify fmul, h, 0x4400, 0x4000, 0x4800
    verify fdiv, h, 0x4400, 0x4000, 0x4000
    verify fadd, h, 0x4400, 0x4000, 0x4600
    verify fsub, h, 0x4400, 0x4000, 0x4000
    verify fmax, h, 0x4400, 0x4000, 0x4400
    verify fmin, h, 0x4400, 0x4000, 0x4000
    verify fmaxnm, h, 0x4400, 0x4000, 0x4400
    verify fminnm, h, 0x4400, 0x4000, 0x4000
    verify fnmul, h, 0x4400, 0x4000, 0xc800
    verify fmul, s, 0x40800000, 0x40000000, 0x41000000
    verify fdiv, s, 0x40800000, 0x40000000, 0x40000000
    verify fadd, s, 0x40800000, 0x40000000, 0x40c00000
    verify fsub, s, 0x40800000, 0x40000000, 0x40000000
    verify fmax, s, 0x40800000, 0x40000000, 0x40800000
    verify fmin, s, 0x40800000, 0x40000000, 0x40000000
    verify fmaxnm, s, 0x40800000, 0x40000000, 0x40800000
    verify fminnm, s, 0x40800000, 0x40000000, 0x40000000
    verify fnmul, s, 0x40800000, 0x40000000, 0xc1000000
    verify fmul, d, 0x4010000000000000, 0x4000000000000000, 0x4020000000000000
    verify fdiv, d, 0x4010000000000000, 0x4000000000000000, 0x4000000000000000
    verify fadd, d, 0x4010000000000000, 0x4000000000000000, 0x4018000000000000
    verify fsub, d, 0x4010000000000000, 0x4000000000000000, 0x4000000000000000
    verify fmax, d, 0x4010000000000000, 0x4000000000000000, 0x4010000000000000
    verify fmin, d, 0x4010000000000000, 0x4000000000000000, 0x4000000000000000
    verify fmaxnm, d, 0x4010000000000000, 0x4000000000000000, 0x4010000000000000
    verify fminnm, d, 0x4010000000000000, 0x4000000000000000, 0x4000000000000000
    verify fnmul, d, 0x4010000000000000, 0x4000000000000000, 0xc020000000000000
    b exceptions
    .ltorg
exceptions:
    mov x8, #0x2000000
    msr FPCR, x8
    isb
#ifdef FUMA_BAD_SCALAR_FP
    verify fdiv, h, 0x4400, 0, 0x7c00, 0
#else
    verify fdiv, h, 0x4400, 0, 0x7c00, 2
#endif
    verify fdiv, h, 0, 0, 0x7e00, 1
    verify fmax, h, 0x7e01, 0x4400, 0x7e00
    verify fmin, h, 0x7e01, 0x4400, 0x7e00
    verify fmaxnm, h, 0x7e01, 0x4400, 0x4400
    verify fminnm, h, 0x7e01, 0x4400, 0x4400
    verify fdiv, s, 0x40800000, 0, 0x7f800000, 2
    verify fdiv, s, 0, 0, 0x7fc00000, 1
    verify fmax, s, 0x7fc00001, 0x40800000, 0x7fc00000
    verify fmin, s, 0x7fc00001, 0x40800000, 0x7fc00000
    verify fmaxnm, s, 0x7fc00001, 0x40800000, 0x40800000
    verify fminnm, s, 0x7fc00001, 0x40800000, 0x40800000
    verify fdiv, d, 0x4010000000000000, 0, 0x7ff0000000000000, 2
    verify fdiv, d, 0, 0, 0x7ff8000000000000, 1
    verify fmax, d, 0x7ff8000000000001, 0x4010000000000000, 0x7ff8000000000000
    verify fmin, d, 0x7ff8000000000001, 0x4010000000000000, 0x7ff8000000000000
    verify fmaxnm, d, 0x7ff8000000000001, 0x4010000000000000, 0x4010000000000000
    verify fminnm, d, 0x7ff8000000000001, 0x4010000000000000, 0x4010000000000000
    b rounding
    .ltorg
rounding:
    verify fmul, h, 0x7bff, 0x4000, 0x7c00, 20
    verify fdiv, h, 1, 0x4000, 0, 24
    verify fdiv, h, 0x3c00, 0x4200, 0x3555, 16
    verify fmul, s, 0x7f7fffff, 0x40000000, 0x7f800000, 20
    verify fdiv, s, 1, 0x40000000, 0, 24
    verify fdiv, s, 0x3f800000, 0x40400000, 0x3eaaaaab, 16
    verify fmul, d, 0x7fefffffffffffff, 0x4000000000000000, 0x7ff0000000000000, 20
    verify fdiv, d, 1, 0x4000000000000000, 0, 24
    verify fdiv, d, 0x3ff0000000000000, 0x4008000000000000, 0x3fd5555555555555, 16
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
end:
