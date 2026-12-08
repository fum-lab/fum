// Попарная арифметика SIMD на EL0. Исходные элементы 1 и −2, целочисленная сумма переполняется.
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



.macro verify word, low, high, expected
    ldr x2, =\low
    ldr x3, =\high
    fmov d29, x2
    ins v29.d[1], x3
    movi v30.16b, #0xff
    msr FPSR, xzr
    .inst \word
    umov x2, v30.d[0]
    ldr x3, =\expected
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
    verify 0x5ef1bbbe, 0xffffffffffffffff, 3, 2
    verify 0x5e30cbbe, 0xa5a5a5a5c0003c00, 0xa5a5a5a5a5a5a5a5, 0x3c00
#ifdef FUMA_BAD_SIMD_SCALAR_PAIR
    verify 0x5e30fbbe, 0xa5a5a5a5c0003c00, 0xa5a5a5a5a5a5a5a5, 0xbc00
#else
    verify 0x5e30dbbe, 0xa5a5a5a5c0003c00, 0xa5a5a5a5a5a5a5a5, 0xbc00
#endif
    verify 0x5e30fbbe, 0xa5a5a5a5c0003c00, 0xa5a5a5a5a5a5a5a5, 0x3c00
    verify 0x5eb0cbbe, 0xa5a5a5a5c0003c00, 0xa5a5a5a5a5a5a5a5, 0xc000
    verify 0x5eb0fbbe, 0xa5a5a5a5c0003c00, 0xa5a5a5a5a5a5a5a5, 0xc000
    verify 0x7e30cbbe, 0xc00000003f800000, 0xa5a5a5a5a5a5a5a5, 0x3f800000
    verify 0x7e70cbbe, 0x3ff0000000000000, 0xc000000000000000, 0x3ff0000000000000
    verify 0x7e30dbbe, 0xc00000003f800000, 0xa5a5a5a5a5a5a5a5, 0xbf800000
    verify 0x7e70dbbe, 0x3ff0000000000000, 0xc000000000000000, 0xbff0000000000000
    verify 0x7e30fbbe, 0xc00000003f800000, 0xa5a5a5a5a5a5a5a5, 0x3f800000
    verify 0x7e70fbbe, 0x3ff0000000000000, 0xc000000000000000, 0x3ff0000000000000
    verify 0x7eb0cbbe, 0xc00000003f800000, 0xa5a5a5a5a5a5a5a5, 0xc0000000
    verify 0x7ef0cbbe, 0x3ff0000000000000, 0xc000000000000000, 0xc000000000000000
    verify 0x7eb0fbbe, 0xc00000003f800000, 0xa5a5a5a5a5a5a5a5, 0xc0000000
    verify 0x7ef0fbbe, 0x3ff0000000000000, 0xc000000000000000, 0xc000000000000000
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
