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
.macro verify op, expected, lhs=0x4000, rhs=0x3c00
    mov x2, #\lhs
    fmov d29, x2
    mov x2, #\rhs
    fmov d28, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    \op h30, h29, h28
    umov x2, v30.d[0]
    mov x3, #\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify fmulx, 0x4000
#ifdef FUMA_BAD_FP16_COMPARE
    verify fcmgt, 0
#else
    verify fcmeq, 0
#endif
    verify frecps, 0
    verify frsqrts, 0x3800
    verify fcmge, 0xffff
    verify facge, 0xffff, 0xc000
    verify fabd, 0x3c00
    verify fcmgt, 0xffff
    verify facgt, 0xffff, 0xc000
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
