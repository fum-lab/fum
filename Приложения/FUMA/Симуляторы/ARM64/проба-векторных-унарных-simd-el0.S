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



.macro verify op, expected, input=0xc02000003fc00000, zero=0
    ldr x2, =\input
    fmov d29, x2
    movi v30.16b, #0xff
.if \zero
    \op v30.2s, v29.2s, #0.0
.else
    \op v30.2s, v29.2s
.endif
    fmov x2, d30
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify frintn, 0xc000000040000000
    #ifdef FUMA_BAD_VECTOR_ROUNDING
    verify frintm, 0xc040000040000000
#else
    verify frintm, 0xc04000003f800000
#endif
    verify frintp, 0xc000000040000000
    verify frintz, 0xc00000003f800000
    verify frinta, 0xc040000040000000
verify fcvtns, 0xfffffffe00000002
verify fcvtms, 0xfffffffd00000001
verify fcvtas, 0xfffffffd00000002
verify fcvtps, 0xfffffffe00000002
verify fcvtzs, 0xfffffffe00000001
verify fcvtnu, 0x0000000200000002, 0x402000003fc00000
verify fcvtmu, 0x0000000200000001, 0x402000003fc00000
verify fcvtau, 0x0000000300000002, 0x402000003fc00000
verify fcvtpu, 0x0000000300000002, 0x402000003fc00000
verify fcvtzu, 0x0000000200000001, 0x402000003fc00000
verify scvtf, 0xc000000040400000, 0xfffffffe00000003
verify ucvtf, 0x4000000040400000, 0x0000000200000003
verify fcmgt, 0x00000000ffffffff, 0xc02000003fc00000, 1
verify fcmeq, 0xffffffff00000000, 0x800000003fc00000, 1
verify fcmlt, 0xffffffff00000000, 0xc02000003fc00000, 1
verify fcmge, 0xffffffff00000000, 0x80000000bfc00000, 1
verify fcmle, 0xffffffff00000000, 0xc02000003fc00000, 1
verify fabs, 0x402000003fc00000
verify fneg, 0x40200000bfc00000
verify fsqrt, 0x4000000040400000, 0x4080000041100000
    verify frintx, 0xc000000040000000
    verify frinti, 0xc000000040000000
    verify frint32x, 0xc000000040000000
    verify frint32z, 0xc00000003f800000
    verify frint64x, 0xc000000040000000
    verify frint64z, 0xc00000003f800000
    verify frecpe, 0xff8000007f800000, 0x8000000000000000
    verify frsqrte, 0x000000007f800000, 0x7f80000000000000
    verify urecpe, -1, 0x7fffffff00000000
    verify ursqrte, -1, 0x3fffffff00000000

    ldr x2, =0xaabb0102ccdd03ff
    dup v29.2d, x2
    mvn v30.8b, v29.8b
    fmov x2, d30
    ldr x3, =0x5544fefd3322fc00
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt

    ldr x2, =0x3ff0000010000000
    ldr x3, =0x4000000000000000
    fmov d29, x2
    ins v29.d[1], x3
    fcvtn v30.2s, v29.2d
    fmov x2, d30
    ldr x3, =0x400000003f800000
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    fcvtxn v30.2s, v29.2d
    fmov x2, d30
    ldr x3, =0x400000003f800001
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    fcvtl v29.2d, v30.2s
    fmov x2, d29
    ldr x3, =0x3ff0000020000000
    cmp x2, x3
    b.ne halt
    umov x2, v29.d[1]
    ldr x3, =0x4000000000000000
    cmp x2, x3
    b.ne halt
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
