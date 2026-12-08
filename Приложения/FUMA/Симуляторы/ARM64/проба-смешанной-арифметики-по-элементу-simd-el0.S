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



.macro verify word, data, low, high
    adr x0, \data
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
    verify 0x4facebbe, dot, 0x0000001a0000001a, 0x0000001a0000001a
    verify 0x4fbc03be, fml, 0x4130000041300000, 0x4130000041300000
    verify 0x4fbc43be, fml, 0xbf800000bf800000, 0xbf800000bf800000
    verify 0x6facebbe, dot, 0x0000011a0000011a, 0x0000011a0000011a
#ifdef FUMA_BAD_SIMD_MIXED_ELEMENT
    verify 0x6f8c1bbe, complex, 0x41b80000c0e00000, 0x41b80000c0e00000
#else
    verify 0x6f8c3bbe, complex, 0x41b80000c0e00000, 0x41b80000c0e00000
#endif
    verify 0x6fbc83be, fml, 0x4188000041880000, 0x4188000041880000
    verify 0x6fbcc3be, fml, 0xc0e00000c0e00000, 0xc0e00000c0e00000
    b report
    .ltorg
    .balign 16
dot:
    .byte -1,2,3,4,-1,2,3,4,-1,2,3,4,-1,2,3,4
    .byte 0,0,0,0,0,0,0,0,0,0,0,0,1,2,3,4
    .word -2,-2,-2,-2
fml:
    .hword 0x4000,0x4000,0x4000,0x4000,0x4400,0x4400,0x4400,0x4400
    .hword 0x4000,0x4000,0x4000,0x4200,0x4000,0x4000,0x4000,0x4000
    .word 0x40a00000,0x40a00000,0x40a00000,0x40a00000
complex:
    .word 0x40000000,0x40400000,0x40000000,0x40400000
    .word 0x40000000,0x40000000,0x40c00000,0x40800000
    .word 0x40a00000,0x40a00000,0x40a00000,0x40a00000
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
