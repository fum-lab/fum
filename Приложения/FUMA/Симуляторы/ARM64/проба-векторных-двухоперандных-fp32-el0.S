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



.arch armv8.4-a+fp16fml
.macro load dest, low, high
    ldr x2, =\low
    fmov d\dest, x2
    ldr x2, =\high
    ins v\dest\().d[1], x2
.endm
.macro check low, high
    umov x2, v30.d[0]
    ldr x3, =\low
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =\high
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
.macro verify op, low, high
    ldr x2, =0x3f8000003f800000
    dup v30.2d, x2
    msr FPSR, xzr
    \op v30.4s, v29.4s, v28.4s
    ldr x3, =\low
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    .ifnb \high
    ldr x3, =\high
    .endif
    umov x2, v30.d[1]
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    msr FPCR, xzr
    isb
    ldr x2, =0xc000000040000000
    dup v29.2d, x2
    ldr x2, =0xbf8000003f800000
    dup v28.2d, x2
    verify fmaxnm, 0xbf80000040000000
    verify fmla, 0x4040000040400000
#ifdef FUMA_BAD_FP32_BINARY
    verify fsub, 0xc040000040400000
#else
    verify fadd, 0xc040000040400000
#endif
    verify fmulx, 0x4000000040000000
    verify fcmeq, 0
    verify fmax, 0xbf80000040000000
    verify frecps, 0
    verify fminnm, 0xc00000003f800000
    verify fmls, 0xbf800000bf800000
    verify fsub, 0xbf8000003f800000
    verify fmin, 0xc00000003f800000
    verify frsqrts, 0x3f0000003f000000
    verify fmaxnmp, 0x4000000040000000, 0x3f8000003f800000
    verify faddp, 0
    verify fmul, 0x4000000040000000
    verify fcmge, 0x00000000ffffffff
    verify facge, 0xffffffffffffffff
    verify fmaxp, 0x4000000040000000, 0x3f8000003f800000
    verify fdiv, 0x4000000040000000
    verify fminnmp, 0xc0000000c0000000, 0xbf800000bf800000
    verify fabd, 0x3f8000003f800000
    verify fcmgt, 0x00000000ffffffff
    verify facgt, 0xffffffffffffffff
    verify fminp, 0xc0000000c0000000, 0xbf800000bf800000
    msr FPCR, xzr
    msr FPSR, xzr
    isb
    load 29, 0x4000400040004000, 0x4200420042004200
    load 28, 0x3c003c003c003c00, 0x4000400040004000
    load 30, 0x3f8000003f800000, 0x3f8000003f800000
    fmlal v30.4s, v29.4h, v28.4h
    check 0x4040000040400000, 0x4040000040400000
    load 30, 0x3f8000003f800000, 0x3f8000003f800000
    fmlsl v30.4s, v29.4h, v28.4h
    check 0xbf800000bf800000, 0xbf800000bf800000
    load 30, 0x3f8000003f800000, 0x3f8000003f800000
#ifdef FUMA_BAD_FML_HALF
    fmlal v30.4s, v29.4h, v28.4h
#else
    fmlal2 v30.4s, v29.4h, v28.4h
#endif
    check 0x40e0000040e00000, 0x40e0000040e00000
    load 30, 0x3f8000003f800000, 0x3f8000003f800000
    fmlsl2 v30.4s, v29.4h, v28.4h
    check 0xc0a00000c0a00000, 0xc0a00000c0a00000
    mov v30.16b, v29.16b
    check 0x4000400040004000, 0x4200420042004200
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
