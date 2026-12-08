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
.macro verify op, dst, src, left_lo, left_hi, result_lo, result_hi, qc
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[0], x8
    ins v0.d[1], x8
    ldr x8, =\left_lo
    ins v1.d[0], x8
    ldr x8, =\left_hi
    ins v1.d[1], x8
    msr FPSR, xzr
    \op v0.\dst, v1.\src
    umov x8, v0.d[0]
    ldr x9, =\result_lo
    cmp x8, x9
    b.ne halt
    umov x8, v0.d[1]
    ldr x9, =\result_hi
    cmp x8, x9
    b.ne halt
    mrs x8, FPSR
    ubfx x8, x8, #27, #1
    cmp x8, #\qc
    b.ne halt
    .if \qc
        movi v4.16b, #0
        sqabs v3.16b, v4.16b
        mrs x8, FPSR
        tbz x8, #27, halt
    .endif
.endm

first_access:
#ifdef FUMA_BAD_SIMD_ACCUMULATE
    verify saddlp, 4h, 8b, 0x281fe0001807fff, 0x0, 0xff83fffeff81007f, 0x0, 0
#else
    verify saddlp, 4h, 8b, 0x281fe0001807fff, 0x0, 0xff83fffeff81007e, 0x0, 0
#endif
    verify saddlp, 4h, 8b, 0x100020100020100, 0x0, 0x1000300020001, 0x0, 0
    verify saddlp, 8h, 16b, 0x281fe0001807fff, 0xff0281fe0001807f, 0xff83fffeff81007e, 0x1ff7f0001ffff, 0
    verify saddlp, 8h, 16b, 0x100020100020100, 0x1000201000201, 0x1000300020001, 0x1000200010003, 0
    verify saddlp, 2s, 4h, 0x180007fffffff, 0x0, 0xffff800100007ffe, 0x0, 0
    verify saddlp, 2s, 4h, 0x200010000, 0x0, 0x200000001, 0x0, 0
    verify saddlp, 4s, 8h, 0x180007fffffff, 0xffff00028001fffe, 0xffff800100007ffe, 0x1ffff7fff, 0
    verify saddlp, 4s, 8h, 0x200010000, 0x100000002, 0x200000001, 0x100000002, 0
    verify saddlp, 1d, 2s, 0x7fffffffffffffff, 0x0, 0x7ffffffe, 0x0, 0
    verify saddlp, 1d, 2s, 0x100000000, 0x0, 0x1, 0x0, 0
    verify saddlp, 2d, 4s, 0x7fffffffffffffff, 0x1, 0x7ffffffe, 0x1, 0
    verify saddlp, 2d, 4s, 0x100000000, 0x100000000, 0x1, 0x1, 0
    verify uaddlp, 4h, 8b, 0x281fe0001807fff, 0x0, 0x8300fe0081017e, 0x0, 0
    verify uaddlp, 4h, 8b, 0x100020100020100, 0x0, 0x1000300020001, 0x0, 0
    verify uaddlp, 8h, 16b, 0x281fe0001807fff, 0xff0281fe0001807f, 0x8300fe0081017e, 0x101017f000100ff, 0
    verify uaddlp, 8h, 16b, 0x100020100020100, 0x1000201000201, 0x1000300020001, 0x1000200010003, 0
    verify uaddlp, 2s, 4h, 0x180007fffffff, 0x0, 0x800100017ffe, 0x0, 0
    verify uaddlp, 2s, 4h, 0x200010000, 0x0, 0x200000001, 0x0, 0
    verify uaddlp, 4s, 8h, 0x180007fffffff, 0xffff00028001fffe, 0x800100017ffe, 0x1000100017fff, 0
    verify uaddlp, 4s, 8h, 0x200010000, 0x100000002, 0x200000001, 0x100000002, 0
    b 1f
    .ltorg
1:
    verify uaddlp, 1d, 2s, 0x7fffffffffffffff, 0x0, 0x17ffffffe, 0x0, 0
    verify uaddlp, 1d, 2s, 0x100000000, 0x0, 0x1, 0x0, 0
    verify uaddlp, 2d, 4s, 0x7fffffffffffffff, 0x1, 0x17ffffffe, 0x1, 0
    verify uaddlp, 2d, 4s, 0x100000000, 0x100000000, 0x1, 0x1, 0
    verify sadalp, 4h, 8b, 0x281fe0001807fff, 0x0, 0xa528a5a3a526a623, 0x0, 0
    verify sadalp, 4h, 8b, 0x100020100020100, 0x0, 0xa5a6a5a8a5a7a5a6, 0x0, 0
    verify sadalp, 8h, 16b, 0x281fe0001807fff, 0xff0281fe0001807f, 0xa528a5a3a526a623, 0xa5a6a524a5a6a5a4, 0
    verify sadalp, 8h, 16b, 0x100020100020100, 0x1000201000201, 0xa5a6a5a8a5a7a5a6, 0xa5a6a5a7a5a6a5a8, 0
    verify sadalp, 2s, 4h, 0x180007fffffff, 0x0, 0xa5a525a6a5a625a3, 0x0, 0
    verify sadalp, 2s, 4h, 0x200010000, 0x0, 0xa5a5a5a7a5a5a5a6, 0x0, 0
    verify sadalp, 4s, 8h, 0x180007fffffff, 0xffff00028001fffe, 0xa5a525a6a5a625a3, 0xa5a5a5a6a5a525a4, 0
    verify sadalp, 4s, 8h, 0x200010000, 0x100000002, 0xa5a5a5a7a5a5a5a6, 0xa5a5a5a6a5a5a5a7, 0
    verify sadalp, 1d, 2s, 0x7fffffffffffffff, 0x0, 0xa5a5a5a625a5a5a3, 0x0, 0
    verify sadalp, 1d, 2s, 0x100000000, 0x0, 0xa5a5a5a5a5a5a5a6, 0x0, 0
    verify sadalp, 2d, 4s, 0x7fffffffffffffff, 0x1, 0xa5a5a5a625a5a5a3, 0xa5a5a5a5a5a5a5a6, 0
    verify sadalp, 2d, 4s, 0x100000000, 0x100000000, 0xa5a5a5a5a5a5a5a6, 0xa5a5a5a5a5a5a5a6, 0
    verify uadalp, 4h, 8b, 0x281fe0001807fff, 0x0, 0xa628a6a3a626a723, 0x0, 0
    verify uadalp, 4h, 8b, 0x100020100020100, 0x0, 0xa5a6a5a8a5a7a5a6, 0x0, 0
    verify uadalp, 8h, 16b, 0x281fe0001807fff, 0xff0281fe0001807f, 0xa628a6a3a626a723, 0xa6a6a724a5a6a6a4, 0
    verify uadalp, 8h, 16b, 0x100020100020100, 0x1000201000201, 0xa5a6a5a8a5a7a5a6, 0xa5a6a5a7a5a6a5a8, 0
    b 1f
    .ltorg
1:
    verify uadalp, 2s, 4h, 0x180007fffffff, 0x0, 0xa5a625a6a5a725a3, 0x0, 0
    verify uadalp, 2s, 4h, 0x200010000, 0x0, 0xa5a5a5a7a5a5a5a6, 0x0, 0
    verify uadalp, 4s, 8h, 0x180007fffffff, 0xffff00028001fffe, 0xa5a625a6a5a725a3, 0xa5a6a5a6a5a725a4, 0
    verify uadalp, 4s, 8h, 0x200010000, 0x100000002, 0xa5a5a5a7a5a5a5a6, 0xa5a5a5a6a5a5a5a7, 0
    verify uadalp, 1d, 2s, 0x7fffffffffffffff, 0x0, 0xa5a5a5a725a5a5a3, 0x0, 0
    verify uadalp, 1d, 2s, 0x100000000, 0x0, 0xa5a5a5a5a5a5a5a6, 0x0, 0
    verify uadalp, 2d, 4s, 0x7fffffffffffffff, 0x1, 0xa5a5a5a725a5a5a3, 0xa5a5a5a5a5a5a5a6, 0
    verify uadalp, 2d, 4s, 0x100000000, 0x100000000, 0xa5a5a5a5a5a5a5a6, 0xa5a5a5a5a5a5a5a6, 0
    verify suqadd, 8b, 8b, 0x281fe0001807fff, 0x0, 0xa7267fa5a625247f, 0x0, 1
    verify suqadd, 8b, 8b, 0x100020100020100, 0x0, 0xa6a5a7a6a5a7a6a5, 0x0, 0
    verify suqadd, 16b, 16b, 0x281fe0001807fff, 0xff0281fe0001807f, 0xa7267fa5a625247f, 0x7fa7267fa5a62524, 1
    verify suqadd, 16b, 16b, 0x100020100020100, 0x1000201000201, 0xa6a5a7a6a5a7a6a5, 0xa5a6a5a7a6a5a7a6, 0
    verify suqadd, 4h, 4h, 0x180007fffffff, 0x0, 0xa5a625a525a47fff, 0x0, 1
    verify suqadd, 4h, 4h, 0x200010000, 0x0, 0xa5a5a5a7a5a6a5a5, 0x0, 0
    verify suqadd, 8h, 8h, 0x180007fffffff, 0xffff00028001fffe, 0xa5a625a525a47fff, 0x7fffa5a725a67fff, 1
    verify suqadd, 8h, 8h, 0x200010000, 0x100000002, 0xa5a5a5a7a5a6a5a5, 0xa5a5a5a6a5a5a5a7, 0
    verify suqadd, 2s, 2s, 0x7fffffffffffffff, 0x0, 0x25a5a5a47fffffff, 0x0, 1
    verify suqadd, 2s, 2s, 0x100000000, 0x0, 0xa5a5a5a6a5a5a5a5, 0x0, 0
    verify suqadd, 4s, 4s, 0x7fffffffffffffff, 0x1, 0x25a5a5a47fffffff, 0xa5a5a5a5a5a5a5a6, 1
    verify suqadd, 4s, 4s, 0x100000000, 0x100000000, 0xa5a5a5a6a5a5a5a5, 0xa5a5a5a6a5a5a5a5, 0
    b 1f
    .ltorg
1:
    verify suqadd, 2d, 2d, 0xffffffffffffffff, 0x8000000000000000, 0x7fffffffffffffff, 0x25a5a5a5a5a5a5a5, 1
    verify suqadd, 2d, 2d, 0x0, 0x2, 0xa5a5a5a5a5a5a5a5, 0xa5a5a5a5a5a5a5a7, 0
    verify usqadd, 8b, 8b, 0x281fe0001807fff, 0x0, 0xa726a3a5a625ffa4, 0x0, 1
    verify usqadd, 8b, 8b, 0x100020100020100, 0x0, 0xa6a5a7a6a5a7a6a5, 0x0, 0
    verify usqadd, 16b, 16b, 0x281fe0001807fff, 0xff0281fe0001807f, 0xa726a3a5a625ffa4, 0xa4a726a3a5a625ff, 1
    verify usqadd, 16b, 16b, 0x100020100020100, 0x1000201000201, 0xa6a5a7a6a5a7a6a5, 0xa5a6a5a7a6a5a7a6, 0
    verify usqadd, 4h, 4h, 0x180007fffffff, 0x0, 0xa5a625a5ffffa5a4, 0x0, 1
    verify usqadd, 4h, 4h, 0x200010000, 0x0, 0xa5a5a5a7a5a6a5a5, 0x0, 0
    verify usqadd, 8h, 8h, 0x180007fffffff, 0xffff00028001fffe, 0xa5a625a5ffffa5a4, 0xa5a4a5a725a6a5a3, 1
    verify usqadd, 8h, 8h, 0x200010000, 0x100000002, 0xa5a5a5a7a5a6a5a5, 0xa5a5a5a6a5a5a5a7, 0
    verify usqadd, 2s, 2s, 0x7fffffffffffffff, 0x0, 0xffffffffa5a5a5a4, 0x0, 1
    verify usqadd, 2s, 2s, 0x100000000, 0x0, 0xa5a5a5a6a5a5a5a5, 0x0, 0
    verify usqadd, 4s, 4s, 0x7fffffffffffffff, 0x1, 0xffffffffa5a5a5a4, 0xa5a5a5a5a5a5a5a6, 1
    verify usqadd, 4s, 4s, 0x100000000, 0x100000000, 0xa5a5a5a6a5a5a5a5, 0xa5a5a5a6a5a5a5a5, 0
    verify usqadd, 2d, 2d, 0xffffffffffffffff, 0x8000000000000000, 0xa5a5a5a5a5a5a5a4, 0x25a5a5a5a5a5a5a5, 0
    verify usqadd, 2d, 2d, 0x0, 0x2, 0xa5a5a5a5a5a5a5a5, 0xa5a5a5a5a5a5a5a7, 0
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
