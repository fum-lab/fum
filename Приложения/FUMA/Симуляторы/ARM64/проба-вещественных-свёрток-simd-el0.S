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
.macro verify op, dst, src, left_lo, left_hi, result_lo, result_hi, fpsr=0
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[0], x8
    ins v0.d[1], x8
    ldr x8, =\left_lo
    ins v1.d[0], x8
    ldr x8, =\left_hi
    ins v1.d[1], x8
    msr FPSR, xzr
    \op \dst\()0, v1.\src
    umov x8, v0.d[0]
    ldr x9, =\result_lo
    cmp x8, x9
    b.ne halt
    umov x8, v0.d[1]
    ldr x9, =\result_hi
    cmp x8, x9
    b.ne halt
    mrs x8, FPSR
    cmp x8, #\fpsr
    b.ne halt
.endm

first_access:
    mov x8, #0x2000000
    msr FPCR, x8
    isb
    verify fmaxv, h, 4h, 0x4200bc00c0003c00, 0x0, 0x4200, 0x0
    verify fmaxv, h, 4h, 0x40003c00c0007e01, 0x0, 0x7e00, 0x0
    verify fmaxv, h, 4h, 0x7e017e017e017e01, 0x0, 0x7e00, 0x0
    verify fmaxv, h, 4h, 0x8000000080000000, 0x0, 0x0, 0x0
    verify fmaxv, h, 4h, 0xbc007c004000fc00, 0x0, 0x7c00, 0x0
    verify fmaxv, h, 8h, 0x4200bc00c0003c00, 0x4200bc00c0003c00, 0x4200, 0x0
    verify fmaxv, h, 8h, 0x40003c00c0007e01, 0x40003c00c0007e01, 0x7e00, 0x0
    verify fmaxv, h, 8h, 0x7e017e017e017e01, 0x7e017e017e017e01, 0x7e00, 0x0
    verify fmaxv, h, 8h, 0x8000000080000000, 0x8000000080000000, 0x0, 0x0
    verify fmaxv, h, 8h, 0xbc007c004000fc00, 0xbc007c004000fc00, 0x7c00, 0x0
    verify fmaxv, s, 4s, 0xc00000003f800000, 0x40400000bf800000, 0x40400000, 0x0
    verify fmaxv, s, 4s, 0xc00000007fc00001, 0x400000003f800000, 0x7fc00000, 0x0
    verify fmaxv, s, 4s, 0x7fc000017fc00001, 0x7fc000017fc00001, 0x7fc00000, 0x0
    verify fmaxv, s, 4s, 0x8000000000000000, 0x8000000000000000, 0x0, 0x0
    verify fmaxv, s, 4s, 0x40000000ff800000, 0xbf8000007f800000, 0x7f800000, 0x0
    verify fminv, h, 4h, 0x4200bc00c0003c00, 0x0, 0xc000, 0x0
    verify fminv, h, 4h, 0x40003c00c0007e01, 0x0, 0x7e00, 0x0
    verify fminv, h, 4h, 0x7e017e017e017e01, 0x0, 0x7e00, 0x0
    verify fminv, h, 4h, 0x8000000080000000, 0x0, 0x8000, 0x0
    verify fminv, h, 4h, 0xbc007c004000fc00, 0x0, 0xfc00, 0x0
    b 1f
    .ltorg
1:
    verify fminv, h, 8h, 0x4200bc00c0003c00, 0x4200bc00c0003c00, 0xc000, 0x0
    verify fminv, h, 8h, 0x40003c00c0007e01, 0x40003c00c0007e01, 0x7e00, 0x0
    verify fminv, h, 8h, 0x7e017e017e017e01, 0x7e017e017e017e01, 0x7e00, 0x0
    verify fminv, h, 8h, 0x8000000080000000, 0x8000000080000000, 0x8000, 0x0
    verify fminv, h, 8h, 0xbc007c004000fc00, 0xbc007c004000fc00, 0xfc00, 0x0
    verify fminv, s, 4s, 0xc00000003f800000, 0x40400000bf800000, 0xc0000000, 0x0
    verify fminv, s, 4s, 0xc00000007fc00001, 0x400000003f800000, 0x7fc00000, 0x0
    verify fminv, s, 4s, 0x7fc000017fc00001, 0x7fc000017fc00001, 0x7fc00000, 0x0
    verify fminv, s, 4s, 0x8000000000000000, 0x8000000000000000, 0x80000000, 0x0
    verify fminv, s, 4s, 0x40000000ff800000, 0xbf8000007f800000, 0xff800000, 0x0
    verify fmaxnmv, h, 4h, 0x4200bc00c0003c00, 0x0, 0x4200, 0x0
    verify fmaxnmv, h, 4h, 0x40003c00c0007e01, 0x0, 0x4000, 0x0
    verify fmaxnmv, h, 4h, 0x7e017e017e017e01, 0x0, 0x7e00, 0x0
    verify fmaxnmv, h, 4h, 0x8000000080000000, 0x0, 0x0, 0x0
    verify fmaxnmv, h, 4h, 0xbc007c004000fc00, 0x0, 0x7c00, 0x0
    verify fmaxnmv, h, 8h, 0x4200bc00c0003c00, 0x4200bc00c0003c00, 0x4200, 0x0
    verify fmaxnmv, h, 8h, 0x40003c00c0007e01, 0x40003c00c0007e01, 0x4000, 0x0
    verify fmaxnmv, h, 8h, 0x7e017e017e017e01, 0x7e017e017e017e01, 0x7e00, 0x0
    verify fmaxnmv, h, 8h, 0x8000000080000000, 0x8000000080000000, 0x0, 0x0
    verify fmaxnmv, h, 8h, 0xbc007c004000fc00, 0xbc007c004000fc00, 0x7c00, 0x0
    b 1f
    .ltorg
1:
    verify fmaxnmv, s, 4s, 0xc00000003f800000, 0x40400000bf800000, 0x40400000, 0x0
    verify fmaxnmv, s, 4s, 0xc00000007fc00001, 0x400000003f800000, 0x40000000, 0x0
    verify fmaxnmv, s, 4s, 0x7fc000017fc00001, 0x7fc000017fc00001, 0x7fc00000, 0x0
    verify fmaxnmv, s, 4s, 0x8000000000000000, 0x8000000000000000, 0x0, 0x0
    verify fmaxnmv, s, 4s, 0x40000000ff800000, 0xbf8000007f800000, 0x7f800000, 0x0
    verify fminnmv, h, 4h, 0x4200bc00c0003c00, 0x0, 0xc000, 0x0
    verify fminnmv, h, 4h, 0x40003c00c0007e01, 0x0, 0xc000, 0x0
    verify fminnmv, h, 4h, 0x7e017e017e017e01, 0x0, 0x7e00, 0x0
    verify fminnmv, h, 4h, 0x8000000080000000, 0x0, 0x8000, 0x0
    verify fminnmv, h, 4h, 0xbc007c004000fc00, 0x0, 0xfc00, 0x0
    verify fminnmv, h, 8h, 0x4200bc00c0003c00, 0x4200bc00c0003c00, 0xc000, 0x0
    verify fminnmv, h, 8h, 0x40003c00c0007e01, 0x40003c00c0007e01, 0xc000, 0x0
    verify fminnmv, h, 8h, 0x7e017e017e017e01, 0x7e017e017e017e01, 0x7e00, 0x0
    verify fminnmv, h, 8h, 0x8000000080000000, 0x8000000080000000, 0x8000, 0x0
    verify fminnmv, h, 8h, 0xbc007c004000fc00, 0xbc007c004000fc00, 0xfc00, 0x0
    verify fminnmv, s, 4s, 0xc00000003f800000, 0x40400000bf800000, 0xc0000000, 0x0
    verify fminnmv, s, 4s, 0xc00000007fc00001, 0x400000003f800000, 0xc0000000, 0x0
    verify fminnmv, s, 4s, 0x7fc000017fc00001, 0x7fc000017fc00001, 0x7fc00000, 0x0
    verify fminnmv, s, 4s, 0x8000000000000000, 0x8000000000000000, 0x80000000, 0x0
    verify fminnmv, s, 4s, 0x40000000ff800000, 0xbf8000007f800000, 0xff800000, 0x0
    b 1f
    .ltorg
1:
    verify fmaxv, h, 4h, 0x7c017c017c017c01, 0x0, 0x7e00, 0x0, 1
    verify fmaxv, h, 8h, 0x7c017c017c017c01, 0x7c017c017c017c01, 0x7e00, 0x0, 1
    verify fmaxv, s, 4s, 0x7f8000017f800001, 0x7f8000017f800001, 0x7fc00000, 0x0, 1
    verify fminv, h, 4h, 0x7c017c017c017c01, 0x0, 0x7e00, 0x0, 1
    verify fminv, h, 8h, 0x7c017c017c017c01, 0x7c017c017c017c01, 0x7e00, 0x0, 1
    verify fminv, s, 4s, 0x7f8000017f800001, 0x7f8000017f800001, 0x7fc00000, 0x0, 1
    verify fmaxnmv, h, 4h, 0x7c017c017c017c01, 0x0, 0x7e00, 0x0, 1
    verify fmaxnmv, h, 8h, 0x7c017c017c017c01, 0x7c017c017c017c01, 0x7e00, 0x0, 1
    verify fmaxnmv, s, 4s, 0x7f8000017f800001, 0x7f8000017f800001, 0x7fc00000, 0x0, 1
    verify fminnmv, h, 4h, 0x7c017c017c017c01, 0x0, 0x7e00, 0x0, 1
    verify fminnmv, h, 8h, 0x7c017c017c017c01, 0x7c017c017c017c01, 0x7e00, 0x0, 1
    verify fminnmv, s, 4s, 0x7f8000017f800001, 0x7f8000017f800001, 0x7fc00000, 0x0, 1
    mov x8, #0x3000000
    msr FPCR, x8
    isb
#ifdef FUMA_BAD_SIMD_FP_REDUCE
    verify fmaxv, s, 4s, 1, 0, 0, 0, 0
#else
    verify fmaxv, s, 4s, 1, 0, 0, 0, 128
#endif
    verify fminv, s, 4s, 1, 0, 0, 0, 128
    verify fmaxnmv, s, 4s, 1, 0, 0, 0, 128
    verify fminnmv, s, 4s, 1, 0, 0, 0, 128
    mov x8, #0x2080000
    msr FPCR, x8
    isb
    verify fmaxv, h, 4h, 1, 0, 0, 0
    verify fminv, h, 4h, 1, 0, 0, 0
    verify fmaxnmv, h, 8h, 1, 0, 0, 0
    verify fminnmv, h, 8h, 1, 0, 0, 0
    verify fmaxv, h, 8h, 1, 0, 0, 0
    verify fminv, h, 8h, 1, 0, 0, 0
    verify fmaxnmv, h, 4h, 1, 0, 0, 0
    verify fminnmv, h, 4h, 1, 0, 0, 0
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
