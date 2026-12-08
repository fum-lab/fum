// Точные полуцелые и перенос битов между целочисленными и FP-регистрами на EL0.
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
.macro check_round op, dst, src, tmp, input, expected, control=0
    ldr \tmp\()2, =\input
    fmov \src\()0, \tmp\()2
    \op \dst\()1, \src\()0
    ldr x3, =\expected
#ifdef FUMA_BAD_ROUNDING
    .if \control
        add x3, x3, #1
    .endif
#endif
    cmp x1, x3
    b.ne halt
.endm
first_access:
    msr FPCR, xzr
    isb
    check_round fcvtas, w, h, w, 0x4100, 0x3, 1
    check_round fcvtas, w, h, w, 0x4300, 0x4
    check_round fcvtas, w, h, w, 0xc100, 0xfffffffd
    check_round fcvtas, w, h, w, 0xc300, 0xfffffffc
    check_round fcvtau, w, h, w, 0x4100, 0x3
    check_round fcvtau, w, h, w, 0x4300, 0x4
    check_round fcvtms, w, h, w, 0x4100, 0x2
    check_round fcvtms, w, h, w, 0x4300, 0x3
    check_round fcvtms, w, h, w, 0xc100, 0xfffffffd
    check_round fcvtms, w, h, w, 0xc300, 0xfffffffc
    check_round fcvtmu, w, h, w, 0x4100, 0x2
    check_round fcvtmu, w, h, w, 0x4300, 0x3
    check_round fcvtns, w, h, w, 0x4100, 0x2
    check_round fcvtns, w, h, w, 0x4300, 0x4
    check_round fcvtns, w, h, w, 0xc100, 0xfffffffe
    check_round fcvtns, w, h, w, 0xc300, 0xfffffffc
    check_round fcvtnu, w, h, w, 0x4100, 0x2
    check_round fcvtnu, w, h, w, 0x4300, 0x4
    check_round fcvtps, w, h, w, 0x4100, 0x3
    check_round fcvtps, w, h, w, 0x4300, 0x4
    check_round fcvtps, w, h, w, 0xc100, 0xfffffffe
    check_round fcvtps, w, h, w, 0xc300, 0xfffffffd
    check_round fcvtpu, w, h, w, 0x4100, 0x3
    check_round fcvtpu, w, h, w, 0x4300, 0x4
    check_round fcvtzs, w, h, w, 0x4100, 0x2
    check_round fcvtzs, w, h, w, 0x4300, 0x3
    check_round fcvtzs, w, h, w, 0xc100, 0xfffffffe
    check_round fcvtzs, w, h, w, 0xc300, 0xfffffffd
    check_round fcvtzu, w, h, w, 0x4100, 0x2
    check_round fcvtzu, w, h, w, 0x4300, 0x3
    check_round fcvtas, x, h, w, 0x4100, 0x3
    check_round fcvtas, x, h, w, 0x4300, 0x4
    check_round fcvtas, x, h, w, 0xc100, 0xfffffffffffffffd
    check_round fcvtas, x, h, w, 0xc300, 0xfffffffffffffffc
    check_round fcvtau, x, h, w, 0x4100, 0x3
    check_round fcvtau, x, h, w, 0x4300, 0x4
    check_round fcvtms, x, h, w, 0x4100, 0x2
    check_round fcvtms, x, h, w, 0x4300, 0x3
    check_round fcvtms, x, h, w, 0xc100, 0xfffffffffffffffd
    check_round fcvtms, x, h, w, 0xc300, 0xfffffffffffffffc
    check_round fcvtmu, x, h, w, 0x4100, 0x2
    check_round fcvtmu, x, h, w, 0x4300, 0x3
    check_round fcvtns, x, h, w, 0x4100, 0x2
    check_round fcvtns, x, h, w, 0x4300, 0x4
    check_round fcvtns, x, h, w, 0xc100, 0xfffffffffffffffe
    check_round fcvtns, x, h, w, 0xc300, 0xfffffffffffffffc
    check_round fcvtnu, x, h, w, 0x4100, 0x2
    check_round fcvtnu, x, h, w, 0x4300, 0x4
    check_round fcvtps, x, h, w, 0x4100, 0x3
    check_round fcvtps, x, h, w, 0x4300, 0x4
    check_round fcvtps, x, h, w, 0xc100, 0xfffffffffffffffe
    check_round fcvtps, x, h, w, 0xc300, 0xfffffffffffffffd
    check_round fcvtpu, x, h, w, 0x4100, 0x3
    check_round fcvtpu, x, h, w, 0x4300, 0x4
    check_round fcvtzs, x, h, w, 0x4100, 0x2
    check_round fcvtzs, x, h, w, 0x4300, 0x3
    check_round fcvtzs, x, h, w, 0xc100, 0xfffffffffffffffe
    check_round fcvtzs, x, h, w, 0xc300, 0xfffffffffffffffd
    check_round fcvtzu, x, h, w, 0x4100, 0x2
    check_round fcvtzu, x, h, w, 0x4300, 0x3
    check_round fcvtas, w, s, w, 0x40200000, 0x3
    check_round fcvtas, w, s, w, 0x40600000, 0x4
    check_round fcvtas, w, s, w, 0xc0200000, 0xfffffffd
    check_round fcvtas, w, s, w, 0xc0600000, 0xfffffffc
    check_round fcvtau, w, s, w, 0x40200000, 0x3
    check_round fcvtau, w, s, w, 0x40600000, 0x4
    check_round fcvtms, w, s, w, 0x40200000, 0x2
    check_round fcvtms, w, s, w, 0x40600000, 0x3
    check_round fcvtms, w, s, w, 0xc0200000, 0xfffffffd
    check_round fcvtms, w, s, w, 0xc0600000, 0xfffffffc
    check_round fcvtmu, w, s, w, 0x40200000, 0x2
    check_round fcvtmu, w, s, w, 0x40600000, 0x3
    check_round fcvtns, w, s, w, 0x40200000, 0x2
    check_round fcvtns, w, s, w, 0x40600000, 0x4
    check_round fcvtns, w, s, w, 0xc0200000, 0xfffffffe
    check_round fcvtns, w, s, w, 0xc0600000, 0xfffffffc
    check_round fcvtnu, w, s, w, 0x40200000, 0x2
    check_round fcvtnu, w, s, w, 0x40600000, 0x4
    check_round fcvtps, w, s, w, 0x40200000, 0x3
    check_round fcvtps, w, s, w, 0x40600000, 0x4
    check_round fcvtps, w, s, w, 0xc0200000, 0xfffffffe
    check_round fcvtps, w, s, w, 0xc0600000, 0xfffffffd
    check_round fcvtpu, w, s, w, 0x40200000, 0x3
    check_round fcvtpu, w, s, w, 0x40600000, 0x4
    check_round fcvtzs, w, s, w, 0x40200000, 0x2
    check_round fcvtzs, w, s, w, 0x40600000, 0x3
    check_round fcvtzs, w, s, w, 0xc0200000, 0xfffffffe
    check_round fcvtzs, w, s, w, 0xc0600000, 0xfffffffd
    check_round fcvtzu, w, s, w, 0x40200000, 0x2
    check_round fcvtzu, w, s, w, 0x40600000, 0x3
    check_round fcvtas, x, s, w, 0x40200000, 0x3
    check_round fcvtas, x, s, w, 0x40600000, 0x4
    check_round fcvtas, x, s, w, 0xc0200000, 0xfffffffffffffffd
    check_round fcvtas, x, s, w, 0xc0600000, 0xfffffffffffffffc
    check_round fcvtau, x, s, w, 0x40200000, 0x3
    check_round fcvtau, x, s, w, 0x40600000, 0x4
    check_round fcvtms, x, s, w, 0x40200000, 0x2
    check_round fcvtms, x, s, w, 0x40600000, 0x3
    check_round fcvtms, x, s, w, 0xc0200000, 0xfffffffffffffffd
    check_round fcvtms, x, s, w, 0xc0600000, 0xfffffffffffffffc
    check_round fcvtmu, x, s, w, 0x40200000, 0x2
    check_round fcvtmu, x, s, w, 0x40600000, 0x3
    check_round fcvtns, x, s, w, 0x40200000, 0x2
    check_round fcvtns, x, s, w, 0x40600000, 0x4
    check_round fcvtns, x, s, w, 0xc0200000, 0xfffffffffffffffe
    check_round fcvtns, x, s, w, 0xc0600000, 0xfffffffffffffffc
    check_round fcvtnu, x, s, w, 0x40200000, 0x2
    check_round fcvtnu, x, s, w, 0x40600000, 0x4
    check_round fcvtps, x, s, w, 0x40200000, 0x3
    check_round fcvtps, x, s, w, 0x40600000, 0x4
    check_round fcvtps, x, s, w, 0xc0200000, 0xfffffffffffffffe
    check_round fcvtps, x, s, w, 0xc0600000, 0xfffffffffffffffd
    check_round fcvtpu, x, s, w, 0x40200000, 0x3
    check_round fcvtpu, x, s, w, 0x40600000, 0x4
    check_round fcvtzs, x, s, w, 0x40200000, 0x2
    check_round fcvtzs, x, s, w, 0x40600000, 0x3
    check_round fcvtzs, x, s, w, 0xc0200000, 0xfffffffffffffffe
    check_round fcvtzs, x, s, w, 0xc0600000, 0xfffffffffffffffd
    check_round fcvtzu, x, s, w, 0x40200000, 0x2
    check_round fcvtzu, x, s, w, 0x40600000, 0x3
    check_round fcvtas, w, d, x, 0x4004000000000000, 0x3
    check_round fcvtas, w, d, x, 0x400c000000000000, 0x4
    check_round fcvtas, w, d, x, 0xc004000000000000, 0xfffffffd
    check_round fcvtas, w, d, x, 0xc00c000000000000, 0xfffffffc
    check_round fcvtau, w, d, x, 0x4004000000000000, 0x3
    check_round fcvtau, w, d, x, 0x400c000000000000, 0x4
    check_round fcvtms, w, d, x, 0x4004000000000000, 0x2
    check_round fcvtms, w, d, x, 0x400c000000000000, 0x3
    check_round fcvtms, w, d, x, 0xc004000000000000, 0xfffffffd
    check_round fcvtms, w, d, x, 0xc00c000000000000, 0xfffffffc
    check_round fcvtmu, w, d, x, 0x4004000000000000, 0x2
    check_round fcvtmu, w, d, x, 0x400c000000000000, 0x3
    check_round fcvtns, w, d, x, 0x4004000000000000, 0x2
    check_round fcvtns, w, d, x, 0x400c000000000000, 0x4
    check_round fcvtns, w, d, x, 0xc004000000000000, 0xfffffffe
    check_round fcvtns, w, d, x, 0xc00c000000000000, 0xfffffffc
    check_round fcvtnu, w, d, x, 0x4004000000000000, 0x2
    check_round fcvtnu, w, d, x, 0x400c000000000000, 0x4
    check_round fcvtps, w, d, x, 0x4004000000000000, 0x3
    check_round fcvtps, w, d, x, 0x400c000000000000, 0x4
    check_round fcvtps, w, d, x, 0xc004000000000000, 0xfffffffe
    check_round fcvtps, w, d, x, 0xc00c000000000000, 0xfffffffd
    check_round fcvtpu, w, d, x, 0x4004000000000000, 0x3
    check_round fcvtpu, w, d, x, 0x400c000000000000, 0x4
    check_round fcvtzs, w, d, x, 0x4004000000000000, 0x2
    check_round fcvtzs, w, d, x, 0x400c000000000000, 0x3
    check_round fcvtzs, w, d, x, 0xc004000000000000, 0xfffffffe
    check_round fcvtzs, w, d, x, 0xc00c000000000000, 0xfffffffd
    check_round fcvtzu, w, d, x, 0x4004000000000000, 0x2
    check_round fcvtzu, w, d, x, 0x400c000000000000, 0x3
    check_round fcvtas, x, d, x, 0x4004000000000000, 0x3
    check_round fcvtas, x, d, x, 0x400c000000000000, 0x4
    check_round fcvtas, x, d, x, 0xc004000000000000, 0xfffffffffffffffd
    check_round fcvtas, x, d, x, 0xc00c000000000000, 0xfffffffffffffffc
    check_round fcvtau, x, d, x, 0x4004000000000000, 0x3
    check_round fcvtau, x, d, x, 0x400c000000000000, 0x4
    check_round fcvtms, x, d, x, 0x4004000000000000, 0x2
    check_round fcvtms, x, d, x, 0x400c000000000000, 0x3
    check_round fcvtms, x, d, x, 0xc004000000000000, 0xfffffffffffffffd
    check_round fcvtms, x, d, x, 0xc00c000000000000, 0xfffffffffffffffc
    check_round fcvtmu, x, d, x, 0x4004000000000000, 0x2
    check_round fcvtmu, x, d, x, 0x400c000000000000, 0x3
    check_round fcvtns, x, d, x, 0x4004000000000000, 0x2
    check_round fcvtns, x, d, x, 0x400c000000000000, 0x4
    check_round fcvtns, x, d, x, 0xc004000000000000, 0xfffffffffffffffe
    check_round fcvtns, x, d, x, 0xc00c000000000000, 0xfffffffffffffffc
    check_round fcvtnu, x, d, x, 0x4004000000000000, 0x2
    check_round fcvtnu, x, d, x, 0x400c000000000000, 0x4
    check_round fcvtps, x, d, x, 0x4004000000000000, 0x3
    check_round fcvtps, x, d, x, 0x400c000000000000, 0x4
    check_round fcvtps, x, d, x, 0xc004000000000000, 0xfffffffffffffffe
    check_round fcvtps, x, d, x, 0xc00c000000000000, 0xfffffffffffffffd
    check_round fcvtpu, x, d, x, 0x4004000000000000, 0x3
    check_round fcvtpu, x, d, x, 0x400c000000000000, 0x4
    check_round fcvtzs, x, d, x, 0x4004000000000000, 0x2
    check_round fcvtzs, x, d, x, 0x400c000000000000, 0x3
    check_round fcvtzs, x, d, x, 0xc004000000000000, 0xfffffffffffffffe
    check_round fcvtzs, x, d, x, 0xc00c000000000000, 0xfffffffffffffffd
    check_round fcvtzu, x, d, x, 0x4004000000000000, 0x2
    check_round fcvtzu, x, d, x, 0x400c000000000000, 0x3
    mov w2, #-13
    scvtf h0, w2
    fmov w1, h0
    ldr x3, =0xca80
    cmp x1, x3
    b.ne halt
    mov w2, #13
    ucvtf h0, w2
    fmov w1, h0
    ldr x3, =0x4a80
    cmp x1, x3
    b.ne halt
    ldr w2, =0x3210
    fmov h1, w2
    fmov w1, h1
    cmp x1, x2
    b.ne halt
    mov x2, #-13
    scvtf h0, x2
    fmov w1, h0
    ldr x3, =0xca80
    cmp x1, x3
    b.ne halt
    mov x2, #13
    ucvtf h0, x2
    fmov w1, h0
    ldr x3, =0x4a80
    cmp x1, x3
    b.ne halt
    ldr x2, =0x3210
    fmov h1, x2
    fmov x1, h1
    cmp x1, x2
    b.ne halt
    mov w2, #-13
    scvtf s0, w2
    fmov w1, s0
    ldr x3, =0xc1500000
    cmp x1, x3
    b.ne halt
    mov w2, #13
    ucvtf s0, w2
    fmov w1, s0
    ldr x3, =0x41500000
    cmp x1, x3
    b.ne halt
    ldr w2, =0x76543210
    fmov s1, w2
    fmov w1, s1
    cmp x1, x2
    b.ne halt
    mov x2, #-13
    scvtf s0, x2
    fmov w1, s0
    ldr x3, =0xc1500000
    cmp x1, x3
    b.ne halt
    mov x2, #13
    ucvtf s0, x2
    fmov w1, s0
    ldr x3, =0x41500000
    cmp x1, x3
    b.ne halt
    mov w2, #-13
    scvtf d0, w2
    fmov x1, d0
    ldr x3, =0xc02a000000000000
    cmp x1, x3
    b.ne halt
    mov w2, #13
    ucvtf d0, w2
    fmov x1, d0
    ldr x3, =0x402a000000000000
    cmp x1, x3
    b.ne halt
    mov x2, #-13
    scvtf d0, x2
    fmov x1, d0
    ldr x3, =0xc02a000000000000
    cmp x1, x3
    b.ne halt
    mov x2, #13
    ucvtf d0, x2
    fmov x1, d0
    ldr x3, =0x402a000000000000
    cmp x1, x3
    b.ne halt
    ldr x2, =0xfedcba9876543210
    fmov d1, x2
    fmov x1, d1
    cmp x1, x2
    b.ne halt
    ldr x2, =0xfedcba9876543210
    fmov v1.d[1], x2
    fmov x1, v1.d[1]
    cmp x1, x2
    b.ne halt
    ldr x2, =0xc004000000000000
    fmov d0, x2
    fjcvtzs w1, d0
    ldr x3, =0xfffffffe
    cmp x1, x3
    b.ne halt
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
