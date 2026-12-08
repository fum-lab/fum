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



.macro tofp op, fp, gpr, scale, input, expected
    ldr x8, =0xa5a5a5a5a5a5a5a5
    dup v0.2d, x8
    ldr x9, =\input
    msr FPSR, xzr
    \op \fp\()0, \gpr\()9, #\scale
    umov x8, v0.d[0]
    ldr x10, =\expected
    cmp x8, x10
    b.ne halt
    umov x8, v0.d[1]
    cbnz x8, halt
    mrs x8, FPSR
    cbnz x8, halt
.endm
.macro toint op, fp, gpr, scale, input, expected
    ldr x8, =\input
    ins v1.d[0], x8
    mov x10, #-1
    msr FPSR, xzr
    \op \gpr\()10, \fp\()1, #\scale
    ldr x8, =\expected
    cmp x8, x10
    b.ne halt
    mrs x8, FPSR
    cbnz x8, halt
.endm
first_access:
    msr FPCR, xzr
    isb
    tofp scvtf, h, w, 2, 0xfffffff4, 0xc200
    tofp ucvtf, h, w, 2, 12, 0x4200
#ifdef FUMA_BAD_SCALED_FP
    toint fcvtzs, h, w, 2, 0xc200, 0xfffffff5
#else
    toint fcvtzs, h, w, 2, 0xc200, 0xfffffff4
#endif
    toint fcvtzu, h, w, 2, 0x4200, 12
    tofp scvtf, h, w, 32, 0x80000000, 0xb800
    tofp ucvtf, h, w, 32, 0x80000000, 0x3800
    toint fcvtzs, h, w, 32, 0xb800, 0x80000000
    toint fcvtzu, h, w, 32, 0x3800, 0x80000000
    tofp scvtf, h, x, 2, 0xfffffffffffffff4, 0xc200
    tofp ucvtf, h, x, 2, 12, 0x4200
    toint fcvtzs, h, x, 2, 0xc200, 0xfffffffffffffff4
    toint fcvtzu, h, x, 2, 0x4200, 12
    tofp scvtf, h, x, 64, 0x8000000000000000, 0xb800
    tofp ucvtf, h, x, 64, 0x8000000000000000, 0x3800
    toint fcvtzs, h, x, 64, 0xb800, 0x8000000000000000
    toint fcvtzu, h, x, 64, 0x3800, 0x8000000000000000
    b 1f
    .ltorg
1:
    tofp scvtf, s, w, 2, 0xfffffff4, 0xc0400000
    tofp ucvtf, s, w, 2, 12, 0x40400000
    toint fcvtzs, s, w, 2, 0xc0400000, 0xfffffff4
    toint fcvtzu, s, w, 2, 0x40400000, 12
    tofp scvtf, s, w, 32, 0x80000000, 0xbf000000
    tofp ucvtf, s, w, 32, 0x80000000, 0x3f000000
    toint fcvtzs, s, w, 32, 0xbf000000, 0x80000000
    toint fcvtzu, s, w, 32, 0x3f000000, 0x80000000
    tofp scvtf, s, x, 2, 0xfffffffffffffff4, 0xc0400000
    tofp ucvtf, s, x, 2, 12, 0x40400000
    toint fcvtzs, s, x, 2, 0xc0400000, 0xfffffffffffffff4
    toint fcvtzu, s, x, 2, 0x40400000, 12
    tofp scvtf, s, x, 64, 0x8000000000000000, 0xbf000000
    tofp ucvtf, s, x, 64, 0x8000000000000000, 0x3f000000
    toint fcvtzs, s, x, 64, 0xbf000000, 0x8000000000000000
    toint fcvtzu, s, x, 64, 0x3f000000, 0x8000000000000000
    b 1f
    .ltorg
1:
    tofp scvtf, d, w, 2, 0xfffffff4, 0xc008000000000000
    tofp ucvtf, d, w, 2, 12, 0x4008000000000000
    toint fcvtzs, d, w, 2, 0xc008000000000000, 0xfffffff4
    toint fcvtzu, d, w, 2, 0x4008000000000000, 12
    tofp scvtf, d, w, 32, 0x80000000, 0xbfe0000000000000
    tofp ucvtf, d, w, 32, 0x80000000, 0x3fe0000000000000
    toint fcvtzs, d, w, 32, 0xbfe0000000000000, 0x80000000
    toint fcvtzu, d, w, 32, 0x3fe0000000000000, 0x80000000
    tofp scvtf, d, x, 2, 0xfffffffffffffff4, 0xc008000000000000
    tofp ucvtf, d, x, 2, 12, 0x4008000000000000
    toint fcvtzs, d, x, 2, 0xc008000000000000, 0xfffffffffffffff4
    toint fcvtzu, d, x, 2, 0x4008000000000000, 12
    tofp scvtf, d, x, 64, 0x8000000000000000, 0xbfe0000000000000
    tofp ucvtf, d, x, 64, 0x8000000000000000, 0x3fe0000000000000
    toint fcvtzs, d, x, 64, 0xbfe0000000000000, 0x8000000000000000
    toint fcvtzu, d, x, 64, 0x3fe0000000000000, 0x8000000000000000
    b 1f
    .ltorg
1:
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
