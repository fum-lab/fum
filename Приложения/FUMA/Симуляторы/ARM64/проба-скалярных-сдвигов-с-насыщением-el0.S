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



.macro verify op, dst, src, input, shift, expected, flags=0
    ldr x2, =\input
    fmov d29, x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    \op \dst, \src, #\shift
    fmov x2, d30
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    mov x3, #\flags
    cmp x2, x3
    b.ne halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify sqshl, d30, d29, 0x4000000000000000, 1, 0x7fffffffffffffff, 0x08000000
    verify sqshrn, s30, d29, 5, 1, 2
#ifdef FUMA_BAD_ROUND_SHIFT
    verify sqrshrn, s30, d29, 5, 1, 2
#else
    verify sqrshrn, s30, d29, 5, 1, 3
#endif
    verify scvtf, s30, s29, 0xfffffff4, 2, 0xc0400000
    verify fcvtzs, s30, s29, 0xc0500000, 2, 0xfffffff3
    verify sqshlu, d30, d29, -2, 1, 0, 0x08000000
    verify uqshl, d30, d29, 0x8000000000000000, 1, -1, 0x08000000
    verify sqshrun, s30, d29, -5, 1, 0, 0x08000000
    verify sqrshrun, s30, d29, 5, 1, 3
    verify uqshrn, s30, d29, 0x200000000, 1, 0xffffffff, 0x08000000
    verify uqrshrn, s30, d29, 5, 1, 3
    verify ucvtf, s30, s29, 12, 2, 0x40400000
    verify fcvtzu, s30, s29, 0x40500000, 2, 13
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
