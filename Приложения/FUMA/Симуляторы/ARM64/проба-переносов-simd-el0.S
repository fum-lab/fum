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



first_access:
    adr x0, values
    ldr q29, [x0]
    ldr x3, =0x0123456789abcdef
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x4e1f07be
    umov x2, v30.d[0]
    ldr x4, =0xfefefefefefefefe
    cmp x2, x4
    b.ne halt
    umov x2, v30.d[1]
    ldr x4, =0xfefefefefefefefe
    cmp x2, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x4e080c7e
    umov x2, v30.d[0]
    ldr x4, =0x0123456789abcdef
    cmp x2, x4
    b.ne halt
    umov x2, v30.d[1]
    ldr x4, =0x0123456789abcdef
    cmp x2, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x0e1f2fbe
    ldr x4, =0x00000000fffffffe
    cmp x30, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x0e1c3fbe
    ldr x4, =0x00000000fecba987
    cmp x30, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x4e181c7e
    umov x2, v30.d[0]
    ldr x4, =0x5555555555555555
    cmp x2, x4
    b.ne halt
    umov x2, v30.d[1]
    ldr x4, =0x0123456789abcdef
    cmp x2, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x4e1c2fbe
    ldr x4, =0xfffffffffecba987
    cmp x30, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
    .inst 0x4e183fbe
    ldr x4, =0xfecba98788665544
    cmp x30, x4
    b.ne halt
    movi v30.16b, #0x55
    mov x30, #-1
#ifdef FUMA_BAD_SIMD_INSERT
    .inst 0x6e1e27be
#else
    .inst 0x6e1e37be
#endif
    umov x2, v30.d[0]
    ldr x4, =0x5555555555555555
    cmp x2, x4
    b.ne halt
    umov x2, v30.d[1]
    ldr x4, =0xa7a6555555555555
    cmp x2, x4
    b.ne halt
    b report
    .ltorg
    .balign 16
values: .quad 0xa7a6050403020100, 0xfecba98788665544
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
