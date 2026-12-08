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



.macro verify op, dst, src, a, b, step, lo, hi, flags=0
    ldr x2, =\a
    fmov d29, x2
    ldr x2, =\b
    ins v29.d[1], x2
    movi v30.16b, #0x80
    msr FPSR, xzr
    \op \dst, \src, #\step
    fmov x2, d30
    ldr x3, =\lo
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =\hi
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    mov x3, #\flags
    cmp x2, x3
    b.ne halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify sshr, v30.2d, v29.2d, -5, 5, 1, -3, 2
    verify ssra, v30.2d, v29.2d, -5, 5, 1, 0x808080808080807d, 0x8080808080808082
    verify srshr, v30.2d, v29.2d, -5, 5, 1, -2, 3
    verify srsra, v30.2d, v29.2d, -5, 5, 1, 0x808080808080807e, 0x8080808080808083
    verify shl, v30.2d, v29.2d, 0x8000000000000001, -5, 1, 2, -10
    verify sqshl, v30.2d, v29.2d, 0x4000000000000000, -5, 1, 0x7fffffffffffffff, -10, 0x08000000
    verify shrn, v30.2s, v29.2d, 5, 7, 1, 0x0000000300000002, 0
#ifdef FUMA_BAD_VECTOR_SHIFT_ROUND
    verify rshrn, v30.2s, v29.2d, 5, 7, 1, 0x0000000400000002, 0
#else
    verify rshrn, v30.2s, v29.2d, 5, 7, 1, 0x0000000400000003, 0
#endif
    verify sqshrn, v30.2s, v29.2d, 5, 0x100000000, 1, 0x7fffffff00000002, 0, 0x08000000
    verify sqrshrn, v30.2s, v29.2d, 5, -5, 1, 0xfffffffe00000003, 0
    verify sshll, v30.2d, v29.2s, 0x00000005fffffffb, 0, 1, -10, 10
    verify scvtf, v30.2s, v29.2s, 0x0000000cfffffff4, 0, 2, 0x40400000c0400000, 0
    verify fcvtzs, v30.2s, v29.2s, 0x40500000c0500000, 0, 2, 0x0000000dfffffff3, 0
    verify ushr, v30.2d, v29.2d, 5, -1, 1, 2, 0x7fffffffffffffff
    verify usra, v30.2d, v29.2d, 5, -1, 1, 0x8080808080808082, 0x008080808080807f
    verify urshr, v30.2d, v29.2d, 5, -1, 1, 3, 0x8000000000000000
    verify ursra, v30.2d, v29.2d, 5, -1, 1, 0x8080808080808083, 0x0080808080808080
    verify sri, v30.2d, v29.2d, 5, -1, 1, 0x8000000000000002, -1
    verify sli, v30.2d, v29.2d, 5, -1, 1, 10, -2
    verify sqshlu, v30.2d, v29.2d, -2, 5, 1, 0, 10, 0x08000000
    verify uqshl, v30.2d, v29.2d, 0x8000000000000000, 5, 1, -1, 10, 0x08000000
    verify sqshrun, v30.2s, v29.2d, -5, 7, 1, 0x0000000300000000, 0, 0x08000000
    verify sqrshrun, v30.2s, v29.2d, 5, 7, 1, 0x0000000400000003, 0
    verify uqshrn, v30.2s, v29.2d, 0x200000000, 7, 1, 0x00000003ffffffff, 0, 0x08000000
    verify uqrshrn, v30.2s, v29.2d, 5, 7, 1, 0x0000000400000003, 0
    verify ushll, v30.2d, v29.2s, 0x00000005fffffffb, 0, 1, 0x1fffffff6, 10
    verify ucvtf, v30.2s, v29.2s, 0x000000100000000c, 0, 2, 0x4080000040400000, 0
    verify fcvtzu, v30.2s, v29.2s, 0x4090000040500000, 0, 2, 0x000000120000000d, 0
    verify sshll, v30.2d, v29.2s, 0x00000005fffffffb, 0, 0, -5, 5
    verify ushll, v30.2d, v29.2s, 0x00000005fffffffb, 0, 0, 0xfffffffb, 5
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
