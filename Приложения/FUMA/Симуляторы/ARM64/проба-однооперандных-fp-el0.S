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


.macro verify op, dst, src, input, expected, fpsr=0
    ldr x8, =0xa5a5a5a5a5a5a5a5
    dup v0.2d, x8
    ldr x8, =\input
    ins v1.d[0], x8
    msr FPSR, xzr
    \op \dst\()0, \src\()1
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
    verify fmov, h, h, 0xc100, 0xc100, 0
    verify fabs, h, h, 0xc100, 0x4100, 0
    verify fneg, h, h, 0xc100, 0x4100, 0
    verify fsqrt, h, h, 0x4400, 0x4000, 0
    verify frintn, h, h, 0x4100, 0x4000, 0
    verify frintp, h, h, 0x4100, 0x4200, 0
    verify frintm, h, h, 0xc100, 0xc200, 0
    verify frintz, h, h, 0xc100, 0xc000, 0
    verify frinta, h, h, 0x4100, 0x4200, 0
#ifdef FUMA_BAD_UNARY_FP
    verify frintx, h, h, 0x4100, 0x4000, 0
#else
    verify frintx, h, h, 0x4100, 0x4000, 16
#endif
    verify frinti, h, h, 0x4100, 0x4000, 0
    verify fcvt, s, h, 0x4100, 0x40200000, 0
    verify fcvt, d, h, 0x4100, 0x4004000000000000, 0
    verify fmov, s, s, 0xc0200000, 0xc0200000, 0
    verify fabs, s, s, 0xc0200000, 0x40200000, 0
    verify fneg, s, s, 0xc0200000, 0x40200000, 0
    verify fsqrt, s, s, 0x40800000, 0x40000000, 0
    verify frintn, s, s, 0x40200000, 0x40000000, 0
    verify frintp, s, s, 0x40200000, 0x40400000, 0
    verify frintm, s, s, 0xc0200000, 0xc0400000, 0
    verify frintz, s, s, 0xc0200000, 0xc0000000, 0
    verify frinta, s, s, 0x40200000, 0x40400000, 0
    verify frintx, s, s, 0x40200000, 0x40000000, 16
    verify frinti, s, s, 0x40200000, 0x40000000, 0
    verify fcvt, h, s, 0x40200000, 0x4100, 0
    verify fcvt, d, s, 0x40200000, 0x4004000000000000, 0
    verify frint32z, s, s, 0x40200000, 0x40000000, 16
    verify frint32x, s, s, 0x40200000, 0x40000000, 16
    verify frint64z, s, s, 0x40200000, 0x40000000, 16
    verify frint64x, s, s, 0x40200000, 0x40000000, 16
    verify fmov, d, d, 0xc004000000000000, 0xc004000000000000, 0
    verify fabs, d, d, 0xc004000000000000, 0x4004000000000000, 0
    verify fneg, d, d, 0xc004000000000000, 0x4004000000000000, 0
    verify fsqrt, d, d, 0x4010000000000000, 0x4000000000000000, 0
    verify frintn, d, d, 0x4004000000000000, 0x4000000000000000, 0
    verify frintp, d, d, 0x4004000000000000, 0x4008000000000000, 0
    verify frintm, d, d, 0xc004000000000000, 0xc008000000000000, 0
    verify frintz, d, d, 0xc004000000000000, 0xc000000000000000, 0
    verify frinta, d, d, 0x4004000000000000, 0x4008000000000000, 0
    verify frintx, d, d, 0x4004000000000000, 0x4000000000000000, 16
    verify frinti, d, d, 0x4004000000000000, 0x4000000000000000, 0
    verify fcvt, h, d, 0x4004000000000000, 0x4100, 0
    verify fcvt, s, d, 0x4004000000000000, 0x40200000, 0
    verify frint32z, d, d, 0x4004000000000000, 0x4000000000000000, 16
    verify frint32x, d, d, 0x4004000000000000, 0x4000000000000000, 16
    verify frint64z, d, d, 0x4004000000000000, 0x4000000000000000, 16
    verify frint64x, d, d, 0x4004000000000000, 0x4000000000000000, 16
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
