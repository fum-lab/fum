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



.macro verify op, width, left, right, addend, expected
    ldr x8, =0xa5a5a5a5a5a5a5a5
    dup v0.2d, x8
    ldr x8, =\left
    ins v1.d[0], x8
    ldr x8, =\right
    ins v2.d[0], x8
    ldr x8, =\addend
    ins v3.d[0], x8
    msr FPSR, xzr
    \op \width\()0, \width\()1, \width\()2, \width\()3
    umov x8, v0.d[0]
    ldr x9, =\expected
    cmp x8, x9
    b.ne halt
    umov x8, v0.d[1]
    cbnz x8, halt
    mrs x8, FPSR
    cbnz x8, halt
.endm
first_access:
    msr FPCR, xzr
    isb
    verify fmadd, h, 0x4000, 0x4200, 0x4400, 0x4900
    verify fmsub, h, 0x4000, 0x4200, 0x4400, 0xc000
    verify fnmadd, h, 0x4000, 0x4200, 0x4400, 0xc900
    verify fnmsub, h, 0x4000, 0x4200, 0x4400, 0x4000
    verify fmadd, s, 0x40000000, 0x40400000, 0x40800000, 0x41200000
    verify fmsub, s, 0x40000000, 0x40400000, 0x40800000, 0xc0000000
    verify fnmadd, s, 0x40000000, 0x40400000, 0x40800000, 0xc1200000
    verify fnmsub, s, 0x40000000, 0x40400000, 0x40800000, 0x40000000
    verify fmadd, d, 0x4000000000000000, 0x4008000000000000, 0x4010000000000000, 0x4024000000000000
    verify fmsub, d, 0x4000000000000000, 0x4008000000000000, 0x4010000000000000, 0xc000000000000000
    verify fnmadd, d, 0x4000000000000000, 0x4008000000000000, 0x4010000000000000, 0xc024000000000000
    verify fnmsub, d, 0x4000000000000000, 0x4008000000000000, 0x4010000000000000, 0x4000000000000000
#ifdef FUMA_BAD_FUSED_FP
    verify fmadd, h, 0x3c01, 0x3bfe, 0xbc00, 0
#else
    verify fmadd, h, 0x3c01, 0x3bfe, 0xbc00, 0x8010
#endif
    verify fmsub, h, 0x3c01, 0x3bfe, 0x3c00, 0x10
    verify fnmadd, h, 0x3c01, 0x3bfe, 0xbc00, 0x10
    verify fnmsub, h, 0x3c01, 0x3bfe, 0x3c00, 0x8010
    verify fmadd, s, 0x3f800001, 0x3f7ffffe, 0xbf800000, 0xa8800000
    verify fmsub, s, 0x3f800001, 0x3f7ffffe, 0x3f800000, 0x28800000
    verify fnmadd, s, 0x3f800001, 0x3f7ffffe, 0xbf800000, 0x28800000
    verify fnmsub, s, 0x3f800001, 0x3f7ffffe, 0x3f800000, 0xa8800000
    verify fmadd, d, 0x3ff0000000000001, 0x3feffffffffffffe, 0xbff0000000000000, 0xb970000000000000
    verify fmsub, d, 0x3ff0000000000001, 0x3feffffffffffffe, 0x3ff0000000000000, 0x3970000000000000
    verify fnmadd, d, 0x3ff0000000000001, 0x3feffffffffffffe, 0xbff0000000000000, 0x3970000000000000
    verify fnmsub, d, 0x3ff0000000000001, 0x3feffffffffffffe, 0x3ff0000000000000, 0xb970000000000000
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
