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
.macro verify op, input, expected, flags=0, compare=0
    mov x2, #\input
    fmov d29, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    .if \compare
        \op h30, h29, #0.0
    .else
        \op h30, h29
    .endif
    umov x2, v30.d[0]
    mov x3, #\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cmp x2, #\flags
    b.ne halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify fcvtns, 0xc100, 0xfffe, 0x10
    verify fcvtms, 0xc100, 0xfffd, 0x10
    verify fcvtas, 0xc100, 0xfffd, 0x10
    verify scvtf, 0xfffe, 0xc000
    verify fcmgt, 0x3c00, 0xffff, 0, 1
    verify fcmeq, 0x8000, 0xffff, 0, 1
    verify fcmlt, 0xbc00, 0xffff, 0, 1
    verify fcvtps, 0xc100, 0xfffe, 0x10
    verify fcvtzs, 0xc100, 0xfffe, 0x10
    verify frecpe, 0, 0x7c00, 2
#ifdef FUMA_BAD_RECIPROCAL_EXPONENT
    verify frecpx, 0xc000, 0x3c00
#else
    verify frecpx, 0xc000, 0xbc00
#endif
    verify fcvtnu, 0x4100, 2, 0x10
    verify fcvtmu, 0x4100, 2, 0x10
    verify fcvtau, 0x4100, 3, 0x10
    verify ucvtf, 3, 0x4200
    verify fcmge, 0xbc00, 0, 0, 1
    verify fcmle, 0x3c00, 0, 0, 1
    verify fcvtpu, 0x4100, 3, 0x10
    verify fcvtzu, 0x4100, 2, 0x10
    verify frsqrte, 0x7c00, 0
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
