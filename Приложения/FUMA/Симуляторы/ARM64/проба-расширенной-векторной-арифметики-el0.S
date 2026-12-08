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



.arch armv8.4-a
.macro fill dest, value
    ldr x2, =\value
    dup \dest\().2d, x2
.endm
.macro check value
    ldr x3, =\value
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
    msr FPCR, xzr
    msr FPSR, xzr
    isb
    fill v29, 0xffffffffffffffff
    fill v28, 0x0202020202020202
    fill v30, 0x0000006400000064
#ifdef FUMA_BAD_DOT_SIGN
    udot v30.4s, v29.16b, v28.16b
#else
    sdot v30.4s, v29.16b, v28.16b
#endif
    check 0x0000005c0000005c
    fill v30, 0x0000006400000064
    udot v30.4s, v29.16b, v28.16b
    check 0x0000085c0000085c
    fill v29, 0x4000400040004000
    fill v28, 0x4000400040004000
    fill v30, 0x0064006400640064
    sqrdmlah v30.8h, v29.8h, v28.8h
    check 0x2064206420642064
    fill v30, 0x0064006400640064
    sqrdmlsh v30.8h, v29.8h, v28.8h
    check 0xe064e064e064e064
    fill v29, 0x400000003f800000
    fill v28, 0x4080000040400000
    fill v30, 0x3f8000003f800000
    fcmla v30.4s, v29.4s, v28.4s, #0
    check 0x40a0000040800000
    fcadd v30.4s, v29.4s, v28.4s, #90
    check 0x40a00000c0400000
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
