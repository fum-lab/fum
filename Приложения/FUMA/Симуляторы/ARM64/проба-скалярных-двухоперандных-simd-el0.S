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



.macro verify_integer op, expected
    movi v30.16b, #0xff
    msr FPSR, xzr
    \op d30, d29, d28
    ldr x3, =\expected
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
.macro verify_variable op, input, amount, expected, qc=0
    ldr x2, =\input
    fmov d29, x2
    ldr x2, =\amount
    fmov d28, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    \op d30, d29, d28
    ldr x3, =\expected
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    mov x3, #\qc
    cmp x2, x3
    b.ne halt
.endm
.macro verify_saturating op, width, lhs, rhs, expected, qc=0
    ldr x2, =\lhs
    fmov d29, x2
    ldr x2, =\rhs
    fmov d28, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    \op \width\()30, \width\()29, \width\()28
    ldr x3, =\expected
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    mov x3, #\qc
    cmp x2, x3
    b.ne halt
.endm
.macro verify_fp op, width, lhs, rhs, expected
    ldr x2, =\lhs
    fmov d29, x2
    ldr x2, =\rhs
    fmov d28, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    \op \width\()30, \width\()29, \width\()28
    umov x2, v30.d[0]
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    mov x2, #-1
    fmov d29, x2
    mov x2, #2
    fmov d28, x2
#ifdef FUMA_BAD_COMPARE_SIGN
    verify_integer cmhi, 0
#else
    verify_integer cmgt, 0
#endif
    verify_integer cmge, 0
    verify_integer cmhi, 0xffffffffffffffff
    verify_integer cmhs, 0xffffffffffffffff
    verify_integer cmeq, 0
    verify_integer cmtst, 0xffffffffffffffff
    verify_integer add, 1
    verify_integer sub, 0xfffffffffffffffd
    verify_variable sshl, -5, 0x123400fe, -2
    verify_variable sqshl, -5, 0x123400fe, -2
    verify_variable srshl, -5, 0x123400fe, -1
    verify_variable sqrshl, -5, 0x123400fe, -1
    verify_variable ushl, 7, 0x123400fe, 1
    verify_variable uqshl, 7, 0x123400fe, 1
    verify_variable urshl, 7, 0x123400fe, 2
    verify_variable uqrshl, 7, 0x123400fe, 2
#ifdef FUMA_BAD_SHIFT_SATURATION
    verify_variable sshl, 0x7fffffffffffffff, 1, 0x7fffffffffffffff, 0x08000000
#else
    verify_variable sqshl, 0x7fffffffffffffff, 1, 0x7fffffffffffffff, 0x08000000
#endif
    verify_variable sqrshl, 0x8000000000000000, 1, 0x8000000000000000, 0x08000000
    verify_variable uqshl, 0xffffffffffffffff, 1, 0xffffffffffffffff, 0x08000000
    verify_variable uqrshl, 0x8000000000000000, 1, 0xffffffffffffffff, 0x08000000
    verify_saturating sqadd, d, 0x7fffffffffffffff, 1, 0x7fffffffffffffff, 0x08000000
    verify_saturating sqsub, d, 0x8000000000000000, 1, 0x8000000000000000, 0x08000000
    verify_saturating uqadd, d, 0xffffffffffffffff, 1, 0xffffffffffffffff, 0x08000000
    verify_saturating uqsub, d, 0, 1, 0, 0x08000000
    verify_saturating sqdmulh, h, 0x4000, 3, 1
#ifdef FUMA_BAD_MUL_ROUND
    verify_saturating sqdmulh, h, 0x4000, 3, 2
#else
    verify_saturating sqrdmulh, h, 0x4000, 3, 2
#endif
    verify_saturating sqdmulh, h, 0x8000, 0x8000, 0x7fff, 0x08000000
    verify_saturating sqrdmulh, h, 0x8000, 0x8000, 0x7fff, 0x08000000
    msr FPCR, xzr
    isb
    verify_fp fmulx, s, 0x40000000, 0x3f800000, 0x40000000
    verify_fp fcmeq, s, 0x40000000, 0x3f800000, 0
    verify_fp frecps, s, 0x40000000, 0x3f800000, 0
    verify_fp frsqrts, s, 0x40000000, 0x3f800000, 0x3f000000
    verify_fp fcmge, s, 0x40000000, 0x3f800000, 0xffffffff
    verify_fp facge, s, 0xc0000000, 0x3f800000, 0xffffffff
    verify_fp fabd, s, 0x40000000, 0x3f800000, 0x3f800000
    verify_fp fcmgt, s, 0x40000000, 0x3f800000, 0xffffffff
    verify_fp facgt, s, 0xc0000000, 0x3f800000, 0xffffffff
    verify_fp fmulx, d, 0x4000000000000000, 0x3ff0000000000000, 0x4000000000000000
#ifdef FUMA_BAD_FP_COMPARE
    verify_fp fcmgt, d, 0x4000000000000000, 0x3ff0000000000000, 0
#else
    verify_fp fcmeq, d, 0x4000000000000000, 0x3ff0000000000000, 0
#endif
    verify_fp frecps, d, 0x4000000000000000, 0x3ff0000000000000, 0
    verify_fp frsqrts, d, 0x4000000000000000, 0x3ff0000000000000, 0x3fe0000000000000
    verify_fp fcmge, d, 0x4000000000000000, 0x3ff0000000000000, 0xffffffffffffffff
    verify_fp facge, d, 0xc000000000000000, 0x3ff0000000000000, 0xffffffffffffffff
    verify_fp fabd, d, 0x4000000000000000, 0x3ff0000000000000, 0x3ff0000000000000
    verify_fp fcmgt, d, 0x4000000000000000, 0x3ff0000000000000, 0xffffffffffffffff
    verify_fp facgt, d, 0xc000000000000000, 0x3ff0000000000000, 0xffffffffffffffff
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
