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



.macro compare op, width, left, right, expected_nzcv, expected_fpsr=0, zero=0, conditional=0, flags=0
    ldr x8, =\left
    ins v1.d[0], x8
    ldr x8, =\right
    ins v2.d[0], x8
    mov x8, #(\flags << 28)
    msr NZCV, x8
    msr FPSR, xzr
    .if \conditional
        \op \width\()1, \width\()2, #10, eq
    .elseif \zero
        \op \width\()1, #0.0
    .else
        \op \width\()1, \width\()2
    .endif
    mrs x8, NZCV
    lsr x8, x8, #28
    cmp x8, #\expected_nzcv
    b.ne halt
    mrs x8, FPSR
    cmp x8, #\expected_fpsr
    b.ne halt
.endm
.macro select_fp width, left, right, flags, expected, condition=eq
    ldr x8, =0xa5a5a5a5a5a5a5a5
    dup v0.2d, x8
    ldr x8, =\left
    ins v1.d[0], x8
    ldr x8, =\right
    ins v2.d[0], x8
    mov x8, #(\flags << 28)
    msr NZCV, x8
    msr FPSR, xzr
    fcsel \width\()0, \width\()1, \width\()2, \condition
    mrs x8, NZCV
    lsr x8, x8, #28
    cmp x8, #\flags
    b.ne halt
    umov x8, v0.d[0]
    ldr x9, =\expected
    cmp x8, x9
    b.ne halt
    umov x8, v0.d[1]
    cbnz x8, halt
    mrs x8, FPSR
    cbnz x8, halt
.endm
first_access:
    msr FPCR, xzr
    isb
    compare fcmp, h, 0x4000, 0x3c00, 2
    compare fcmp, h, 0xbc00, 0, 8, 0, 1
    compare fcmp, h, 0x7e01, 0x3c00, 3, 0
    compare fcmp, h, 0x7e01, 0, 3, 0, 1
    compare fcmpe, h, 0x4000, 0x3c00, 2
    compare fcmpe, h, 0xbc00, 0, 8, 0, 1
    compare fcmpe, h, 0x7e01, 0x3c00, 3, 1
    compare fcmpe, h, 0x7e01, 0, 3, 1, 1
    compare fccmp, h, 0x3c00, 0x3c00, 6, 0, 0, 1, 4
    compare fccmp, h, 0x7e01, 0x3c00, 3, 0, 0, 1, 4
    compare fccmp, h, 0x7e01, 0x3c00, 10, 0, 0, 1, 0
    compare fccmpe, h, 0x3c00, 0x3c00, 6, 0, 0, 1, 4
    compare fccmpe, h, 0x7e01, 0x3c00, 3, 1, 0, 1, 4
#ifdef FUMA_BAD_CONDITIONAL_FP
    compare fccmpe, h, 0x7e01, 0x3c00, 9, 0, 0, 1, 0
#else
    compare fccmpe, h, 0x7e01, 0x3c00, 10, 0, 0, 1, 0
#endif
    select_fp h, 0x4000, 0x3c00, 4, 0x4000
    select_fp h, 0x4000, 0x3c00, 0, 0x3c00
    compare fcmp, s, 0x40000000, 0x3f800000, 2
    compare fcmp, s, 0xbf800000, 0, 8, 0, 1
    compare fcmp, s, 0x7fc00001, 0x3f800000, 3, 0
    compare fcmp, s, 0x7fc00001, 0, 3, 0, 1
    compare fcmpe, s, 0x40000000, 0x3f800000, 2
    compare fcmpe, s, 0xbf800000, 0, 8, 0, 1
    compare fcmpe, s, 0x7fc00001, 0x3f800000, 3, 1
    compare fcmpe, s, 0x7fc00001, 0, 3, 1, 1
    compare fccmp, s, 0x3f800000, 0x3f800000, 6, 0, 0, 1, 4
    compare fccmp, s, 0x7fc00001, 0x3f800000, 3, 0, 0, 1, 4
    compare fccmp, s, 0x7fc00001, 0x3f800000, 10, 0, 0, 1, 0
    compare fccmpe, s, 0x3f800000, 0x3f800000, 6, 0, 0, 1, 4
    compare fccmpe, s, 0x7fc00001, 0x3f800000, 3, 1, 0, 1, 4
    compare fccmpe, s, 0x7fc00001, 0x3f800000, 10, 0, 0, 1, 0
    select_fp s, 0x40000000, 0x3f800000, 4, 0x40000000
    select_fp s, 0x40000000, 0x3f800000, 0, 0x3f800000
    compare fcmp, d, 0x4000000000000000, 0x3ff0000000000000, 2
    compare fcmp, d, 0xbff0000000000000, 0, 8, 0, 1
    compare fcmp, d, 0x7ff8000000000001, 0x3ff0000000000000, 3, 0
    compare fcmp, d, 0x7ff8000000000001, 0, 3, 0, 1
    compare fcmpe, d, 0x4000000000000000, 0x3ff0000000000000, 2
    compare fcmpe, d, 0xbff0000000000000, 0, 8, 0, 1
    compare fcmpe, d, 0x7ff8000000000001, 0x3ff0000000000000, 3, 1
    compare fcmpe, d, 0x7ff8000000000001, 0, 3, 1, 1
    compare fccmp, d, 0x3ff0000000000000, 0x3ff0000000000000, 6, 0, 0, 1, 4
    compare fccmp, d, 0x7ff8000000000001, 0x3ff0000000000000, 3, 0, 0, 1, 4
    compare fccmp, d, 0x7ff8000000000001, 0x3ff0000000000000, 10, 0, 0, 1, 0
    compare fccmpe, d, 0x3ff0000000000000, 0x3ff0000000000000, 6, 0, 0, 1, 4
    compare fccmpe, d, 0x7ff8000000000001, 0x3ff0000000000000, 3, 1, 0, 1, 4
    compare fccmpe, d, 0x7ff8000000000001, 0x3ff0000000000000, 10, 0, 0, 1, 0
    select_fp d, 0x4000000000000000, 0x3ff0000000000000, 4, 0x4000000000000000
    select_fp d, 0x4000000000000000, 0x3ff0000000000000, 0, 0x3ff0000000000000
    select_fp s, 0x40000000, 0x3f800000, 0, 0x40000000, al
    select_fp s, 0x40000000, 0x3f800000, 0, 0x40000000, nv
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
