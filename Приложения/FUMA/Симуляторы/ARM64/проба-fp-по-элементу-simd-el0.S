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



.macro verify word, width, low, high
    adr x0, data_\width
    ldp q29, q12, [x0]
    ldr q30, [x0,#32]
    msr FPSR, xzr
    .inst \word
    umov x2, v30.d[0]
    ldr x3, =\low
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =\high
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    msr FPCR, xzr
#ifdef FUMA_BAD_SIMD_FP_ELEMENT
    verify 0x5f2c13be, h, 0x4980, 0x0
#else
    verify 0x5f3c13be, h, 0x4980, 0x0
#endif
    verify 0x5f3c53be, h, 0xbc00, 0x0
    verify 0x5f3c93be, h, 0x4600, 0x0
    verify 0x5fac1bbe, s, 0x41300000, 0x0
    verify 0x5fcc1bbe, d, 0x4026000000000000, 0x0
    verify 0x5fac5bbe, s, 0xbf800000, 0x0
    verify 0x5fcc5bbe, d, 0xbff0000000000000, 0x0
    verify 0x5fac9bbe, s, 0x40c00000, 0x0
    verify 0x5fcc9bbe, d, 0x4018000000000000, 0x0
    verify 0x7f3c93be, h, 0x4600, 0x0
    verify 0x7fac9bbe, s, 0x40c00000, 0x0
    verify 0x7fcc9bbe, d, 0x4018000000000000, 0x0
    verify 0x4f3c13be, h, 0x4980498049804980, 0x4980498049804980
    verify 0x4f3c53be, h, 0xbc00bc00bc00bc00, 0xbc00bc00bc00bc00
    verify 0x4f3c93be, h, 0x4600460046004600, 0x4600460046004600
    verify 0x4fac1bbe, s, 0x4130000041300000, 0x4130000041300000
    verify 0x4fcc1bbe, d, 0x4026000000000000, 0x4026000000000000
    verify 0x4fac5bbe, s, 0xbf800000bf800000, 0xbf800000bf800000
    verify 0x4fcc5bbe, d, 0xbff0000000000000, 0xbff0000000000000
    verify 0x4fac9bbe, s, 0x40c0000040c00000, 0x40c0000040c00000
    verify 0x4fcc9bbe, d, 0x4018000000000000, 0x4018000000000000
    verify 0x6f3c93be, h, 0x4600460046004600, 0x4600460046004600
    verify 0x6fac9bbe, s, 0x40c0000040c00000, 0x40c0000040c00000
    verify 0x6fcc9bbe, d, 0x4018000000000000, 0x4018000000000000
    b report
    .ltorg
    .balign 16
data_h:
    .hword 0x4000,0x4000,0x4000,0x4000,0x4000,0x4000,0x4000,0x4000
    .hword 0x4000,0x4000,0x4000,0x4200,0x4000,0x4000,0x4000,0x4000
    .hword 0x4500,0x4500,0x4500,0x4500,0x4500,0x4500,0x4500,0x4500
data_s:
    .word 0x40000000,0x40000000,0x40000000,0x40000000
    .word 0x40000000,0x40000000,0x40000000,0x40400000
    .word 0x40a00000,0x40a00000,0x40a00000,0x40a00000
data_d:
    .quad 0x4000000000000000,0x4000000000000000
    .quad 0x4000000000000000,0x4008000000000000
    .quad 0x4014000000000000,0x4014000000000000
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
