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
.macro verify op, low, high
    ldr x2, =0x3c003c003c003c00
    dup v30.2d, x2
    msr FPSR, xzr
    \op v30.8h, v29.8h, v28.8h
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
    ldr x2, =0xc0004000c0004000
    dup v29.2d, x2
    ldr x2, =0xbc003c00bc003c00
    dup v28.2d, x2
    verify fmaxnm, 0xbc004000bc004000
    verify fmla, 0x4200420042004200
#ifdef FUMA_BAD_FP16_BINARY
    verify fsub, 0xc2004200c2004200
#else
    verify fadd, 0xc2004200c2004200
#endif
    verify fmulx, 0x4000400040004000
    verify fcmeq, 0
    verify fmax, 0xbc004000bc004000
    verify frecps, 0
    verify fminnm, 0xc0003c00c0003c00
    verify fmls, 0xbc00bc00bc00bc00
    verify fsub, 0xbc003c00bc003c00
    verify fmin, 0xc0003c00c0003c00
    verify frsqrts, 0x3800380038003800
    verify fmaxnmp, 0x4000400040004000, 0x3c003c003c003c00
    verify faddp, 0
    verify fmul, 0x4000400040004000
    verify fcmge, 0x0000ffff0000ffff
    verify facge, 0xffffffffffffffff
    verify fmaxp, 0x4000400040004000, 0x3c003c003c003c00
    verify fdiv, 0x4000400040004000
    verify fminnmp, 0xc000c000c000c000, 0xbc00bc00bc00bc00
    verify fabd, 0x3c003c003c003c00
    verify fcmgt, 0x0000ffff0000ffff
    verify facgt, 0xffffffffffffffff
    verify fminp, 0xc000c000c000c000, 0xbc00bc00bc00bc00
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
