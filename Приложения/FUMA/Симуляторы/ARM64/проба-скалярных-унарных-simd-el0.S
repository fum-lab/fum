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



.macro verify_integer op, dest, input, initial, expected, qc=0, compare=0
    ldr x2, =\input
    fmov d29, x2
    ldr x2, =\initial
    dup v30.2d, x2
    msr FPSR, xzr
    .if \compare
        \op \dest, d29, #0
    .else
        \op \dest, d29
    .endif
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
.macro verify_fp op, input, expected, flags=0, compare=0
    ldr x2, =\input
    fmov d29, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    .if \compare
        \op s30, s29, #0.0
    .else
        \op s30, s29
    .endif
    umov x2, v30.d[0]
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cmp x2, #\flags
    b.ne halt
.endm
first_access:
    verify_integer suqadd, d30, 1, 0x7fffffffffffffff, 0x7fffffffffffffff, 0x08000000
#ifdef FUMA_BAD_ABS_SATURATION
    verify_integer abs, d30, 0x8000000000000000, -1, 0x7fffffffffffffff, 0x08000000
#else
    verify_integer sqabs, d30, 0x8000000000000000, -1, 0x7fffffffffffffff, 0x08000000
#endif
    verify_integer cmgt, d30, -3, -1, 0, 0, 1
    verify_integer cmeq, d30, -3, -1, 0, 0, 1
    verify_integer cmlt, d30, -3, -1, -1, 0, 1
    verify_integer abs, d30, -3, -1, 3
    verify_integer sqxtn, s30, 0x80000000, -1, 0x7fffffff, 0x08000000
    verify_integer usqadd, d30, -1, 0, 0, 0x08000000
    verify_integer sqneg, d30, 0x8000000000000000, -1, 0x7fffffffffffffff, 0x08000000
    verify_integer cmge, d30, -3, -1, 0, 0, 1
    verify_integer cmle, d30, -3, -1, -1, 0, 1
    verify_integer neg, d30, -3, -1, 3
    verify_integer sqxtun, s30, -1, -1, 0, 0x08000000
    verify_integer uqxtn, s30, 0x100000000, -1, 0xffffffff, 0x08000000
    msr FPCR, xzr
    isb
    verify_fp fcvtns, 0xc0200000, 0xfffffffe, 0x10
    verify_fp fcvtms, 0xc0200000, 0xfffffffd, 0x10
    verify_fp fcvtas, 0xc0200000, 0xfffffffd, 0x10
    verify_fp scvtf, 0xfffffffe, 0xc0000000
    verify_fp fcmgt, 0x3f800000, 0xffffffff, 0, 1
    verify_fp fcmeq, 0x80000000, 0xffffffff, 0, 1
    verify_fp fcmlt, 0xbf800000, 0xffffffff, 0, 1
    verify_fp fcvtps, 0xc0200000, 0xfffffffe, 0x10
    verify_fp fcvtzs, 0xc0200000, 0xfffffffe, 0x10
    verify_fp frecpe, 0, 0x7f800000, 2
    verify_fp frecpx, 0xc0000000, 0xbf800000
    verify_fp fcvtnu, 0x40200000, 2, 0x10
    verify_fp fcvtmu, 0x40200000, 2, 0x10
    verify_fp fcvtau, 0x40200000, 3, 0x10
    verify_fp ucvtf, 3, 0x40400000
    verify_fp fcmge, 0xbf800000, 0, 0, 1
    verify_fp fcmle, 0x3f800000, 0, 0, 1
    verify_fp fcvtpu, 0x40200000, 3, 0x10
    verify_fp fcvtzu, 0x40200000, 2, 0x10
    verify_fp frsqrte, 0x7f800000, 0
    ldr x2, =0x3ff0000010000000
    fmov d29, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    fcvtxn s30, d29
    umov x2, v30.d[0]
#ifdef FUMA_BAD_ROUND_TO_ODD
    ldr x3, =0x3f800000
#else
    ldr x3, =0x3f800001
#endif
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cmp x2, #0x10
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
