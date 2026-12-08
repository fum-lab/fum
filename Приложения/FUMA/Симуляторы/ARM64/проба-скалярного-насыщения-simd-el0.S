// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
.arch_extension rdm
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



.macro verify op, dest, lhs, rhs, inputA, inputB, expected, accumulator=100, qc=0
    ldr x2, =\inputA
    fmov d29, x2
    ldr x2, =\inputB
    fmov d28, x2
    movi v30.16b, #0xff
    ldr w2, =\accumulator
    ins v30.s[0], w2
    msr FPSR, xzr
    \op \dest, \lhs, \rhs
    umov x2, v30.d[0]
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    ldr x3, =\qc
    cmp x2, x3
    b.ne halt
.endm
first_access:
    verify sqdmlal, s30, h29, h28, 3, 0xfffe, 88
    verify sqdmlsl, s30, h29, h28, 3, 0xfffe, 112
    verify sqdmull, s30, h29, h28, 3, 0xfffe, 0xfffffff4
    verify sqrdmlah, h30, h29, h28, 0x4000, 0x4000, 0x2064
    verify sqrdmlsh, h30, h29, h28, 0x4000, 0x4000, 0xe064
    verify sqdmlal, s30, h29, h28, 1, 1, 0x7fffffff, 0x7fffffff, 0x08000000
    verify sqdmlsl, s30, h29, h28, 1, 1, 0x80000000, 0x80000000, 0x08000000
#ifdef FUMA_BAD_SATURATION
    verify sqdmull, s30, h29, h28, 0x8000, 0x8000, 0x7fffffff
#else
    verify sqdmull, s30, h29, h28, 0x8000, 0x8000, 0x7fffffff, 100, 0x08000000
#endif
    verify sqrdmlah, h30, h29, h28, 0x4000, 0x4000, 0x7fff, 0x7fff, 0x08000000
    verify sqrdmlsh, h30, h29, h28, 0x4000, 0x4000, 0x8000, 0x8000, 0x08000000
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
