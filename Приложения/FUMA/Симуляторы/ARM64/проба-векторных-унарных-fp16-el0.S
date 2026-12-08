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



.arch_extension fp16
.arch_extension fp16
.macro verify op, expected, flags=0, compare=0
    movi v30.16b, #0xff
    msr FPSR, xzr
    .if \compare
        \op v30.8h, v29.8h, #0.0
    .else
        \op v30.8h, v29.8h
    .endif
    ldr x3, =\expected
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cmp x2, #\flags
    b.ne halt
.endm
first_access:
    msr FPCR, xzr
    isb
    ldr x2, =0xc1004100c1004100
    dup v29.2d, x2
    verify frintn, 0xc0004000c0004000
    verify frintm, 0xc2004000c2004000
    verify frintp, 0xc0004200c0004200
    verify frintz, 0xc0004000c0004000
    verify frinta, 0xc2004200c2004200
#ifdef FUMA_BAD_ROUND_INEXACT
    verify frintx, 0xc0004000c0004000
#else
    verify frintx, 0xc0004000c0004000, 0x10
#endif
    verify frinti, 0xc0004000c0004000
    msr FPCR, xzr
    isb
    ldr x2, =0xc1004100c1004100
    dup v29.2d, x2
    verify fcvtns, 0xfffe0002fffe0002, 0x10
    verify fcvtms, 0xfffd0002fffd0002, 0x10
    verify fcvtas, 0xfffd0003fffd0003, 0x10
    verify fcvtps, 0xfffe0003fffe0003, 0x10
    verify fcvtzs, 0xfffe0002fffe0002, 0x10
    ldr x2, =0x4100410041004100
    dup v29.2d, x2
    verify fcvtnu, 0x0002000200020002, 0x10
    verify fcvtmu, 0x0002000200020002, 0x10
#ifdef FUMA_BAD_CONVERSION_ROUND
    verify fcvtzu, 0x0003000300030003, 0x10
#else
    verify fcvtau, 0x0003000300030003, 0x10
#endif
    verify fcvtpu, 0x0003000300030003, 0x10
    verify fcvtzu, 0x0002000200020002, 0x10
    ldr x2, =0xfffe0003fffe0003
    dup v29.2d, x2
    verify scvtf, 0xc0004200c0004200
    ldr x2, =0x0002000300020003
    dup v29.2d, x2
    verify ucvtf, 0x4000420040004200
    msr FPCR, xzr
    isb
    ldr x2, =0x80000000bc003c00
    dup v29.2d, x2
    verify fcmgt, 0x000000000000ffff, 0, 1
    verify fcmeq, 0xffffffff00000000, 0, 1
    verify fcmlt, 0x00000000ffff0000, 0, 1
    verify fcmge, 0xffffffff0000ffff, 0, 1
    verify fcmle, 0xffffffffffff0000, 0, 1
    verify fabs, 0x000000003c003c00
    verify fneg, 0x000080003c00bc00
    ldr x2, =0x7c0000007c000000
    dup v29.2d, x2
#ifdef FUMA_BAD_RECIPROCAL_FLAGS
    verify frecpe, 0x00007c0000007c00
#else
    verify frecpe, 0x00007c0000007c00, 2
#endif
    verify frsqrte, 0x00007c0000007c00, 2
    ldr x2, =0x4400440044004400
    dup v29.2d, x2
    verify fsqrt, 0x4000400040004000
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
