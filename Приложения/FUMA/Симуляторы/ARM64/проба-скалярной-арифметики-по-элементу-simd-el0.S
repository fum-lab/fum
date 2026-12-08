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
    adr x0, selected
    ldr q12, [x0]
    adr x0, source
    ldr q29, [x0]
    movi v30.4s, #7
    msr FPSR, xzr
#ifdef FUMA_BAD_SIMD_SCALAR_ELEMENT
    .inst 0x5f6c33be
#else
    .inst 0x5f7c33be
#endif
    umov x2, v30.d[0]
    ldr x3, =0xdfff8007
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v30.4s, #7
    msr FPSR, xzr
    .inst 0x5f7c73be
    umov x2, v30.d[0]
    ldr x3, =0x20008007
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v30.4s, #7
    msr FPSR, xzr
    .inst 0x5f7cb3be
    umov x2, v30.d[0]
    ldr x3, =0xdfff8000
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v30.8h, #7
    msr FPSR, xzr
    .inst 0x5f7cc3be
    umov x2, v30.d[0]
    ldr x3, =0xdfff
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v30.8h, #7
    msr FPSR, xzr
    .inst 0x5f7cd3be
    umov x2, v30.d[0]
    ldr x3, =0xe000
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v30.8h, #7
    msr FPSR, xzr
    .inst 0x7f7cd3be
    umov x2, v30.d[0]
    ldr x3, =0xe007
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v30.8h, #7
    msr FPSR, xzr
    .inst 0x7f7cf3be
    umov x2, v30.d[0]
    ldr x3, =0x2008
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, saturating
    ldr q29, [x0]
    ldr q12, [x0]
    msr FPSR, xzr
    .inst 0x5f7cb3be
    umov x2, v30.d[0]
    ldr x3, =0x7fffffff
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    mov x3, #0x08000000
    cmp x2, x3
    b.ne halt
    b report
    .ltorg
    .balign 16
selected: .hword 1,3,7,16384,-1,-3,-7,-16384
source: .hword -16385,1,1,1,1,1,1,1
saturating: .hword -32768,1,1,-32768,1,1,1,1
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
