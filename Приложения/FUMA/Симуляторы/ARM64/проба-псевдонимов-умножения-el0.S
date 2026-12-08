// EL0 проверяет разрядность и знаковость псевдонимов умножения.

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



.macro check op, out, left, right, expected
    \op \out, \left, \right
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
.endm
first_access:
    ldr x0, =0xffffffff
    mov x1, #3
#ifdef FUMA_BAD_MUL_ALIAS
    check mul, w2, w0, w1, 0xfffffffc
#else
    check mul, w2, w0, w1, 0xfffffffd
#endif
    check mneg, w2, w0, w1, 3
    check mul, x2, x0, x1, 0x2fffffffd
    check mneg, x2, x0, x1, -12884901885
    check smull, x2, w0, w1, -3
    check smnegl, x2, w0, w1, 3
    check umull, x2, w0, w1, 0x2fffffffd
    check umnegl, x2, w0, w1, -12884901885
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
