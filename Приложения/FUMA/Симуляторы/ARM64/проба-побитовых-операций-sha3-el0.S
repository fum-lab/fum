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



.arch armv8.4-a+sha3
.macro fill dest, value
    mov x2, #\value
    dup \dest\().2d, x2
.endm
.macro check expected
    ldr x3, =\expected
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    msr FPSR, xzr
    fill v29, 1
    fill v28, 2
    fill v27, 4
    eor3 v30.16b, v29.16b, v28.16b, v27.16b
    check 7
    bcax v30.16b, v29.16b, v28.16b, v27.16b
    check 3
    rax1 v30.2d, v29.2d, v28.2d
    check 5
#ifdef FUMA_BAD_XAR_ROTATION
    xar v30.2d, v29.2d, v28.2d, #4
#else
    xar v30.2d, v29.2d, v28.2d, #3
#endif
    check 0x6000000000000000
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
