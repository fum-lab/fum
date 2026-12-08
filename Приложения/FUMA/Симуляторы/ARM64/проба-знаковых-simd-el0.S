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
.macro verify op, width, left_lo, left_hi, result_lo, result_hi, qc, zero
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[0], x8
    ins v0.d[1], x8
    ldr x8, =\left_lo
    ins v1.d[0], x8
    ldr x8, =\left_hi
    ins v1.d[1], x8
    msr FPSR, xzr
    .if \zero
        \op v0.\width, v1.\width, #0
    .else
        \op v0.\width, v1.\width
    .endif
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
#ifdef FUMA_BAD_SIMD_SIGNED
    verify abs, 8b, 0x81027f0100ff80, 0x0, 0x7f027f01000181, 0x0, 0, 0
#else
    verify abs, 8b, 0x81027f0100ff80, 0x0, 0x7f027f01000180, 0x0, 0, 0
#endif
    verify abs, 8b, 0x2820100ff7f00, 0x0, 0x27e0100017f00, 0x0, 0, 0
    verify abs, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0x7f027f01000180, 0x7f027f01000180, 0, 0
    verify abs, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0x27e0100017f00, 0x27e0100017f00, 0, 0
    verify abs, 4h, 0x10000ffff8000, 0x0, 0x1000000018000, 0x0, 0, 0
    verify abs, 4h, 0xffff7fff0000, 0x0, 0x17fff0000, 0x0, 0, 0
    verify abs, 8h, 0x10000ffff8000, 0x800100027fff, 0x1000000018000, 0x7fff00027fff, 0, 0
    verify abs, 8h, 0xffff7fff0000, 0x280020001, 0x17fff0000, 0x27ffe0001, 0, 0
    verify abs, 2s, 0xffffffff80000000, 0x0, 0x180000000, 0x0, 0, 0
    verify abs, 2s, 0x7fffffff00000000, 0x0, 0x7fffffff00000000, 0x0, 0, 0
    verify abs, 4s, 0xffffffff80000000, 0x100000000, 0x180000000, 0x100000000, 0, 0
    verify abs, 4s, 0x7fffffff00000000, 0xffffffff, 0x7fffffff00000000, 0x1, 0, 0
    verify abs, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x8000000000000000, 0x1, 0, 0
    verify abs, 2d, 0x0, 0x7fffffffffffffff, 0x0, 0x7fffffffffffffff, 0, 0
    verify neg, 8b, 0x81027f0100ff80, 0x0, 0x7ffe81ff000180, 0x0, 0, 0
    verify neg, 8b, 0x2820100ff7f00, 0x0, 0xfe7eff00018100, 0x0, 0, 0
    verify neg, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0x7ffe81ff000180, 0x7ffe81ff000180, 0, 0
    verify neg, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xfe7eff00018100, 0xfe7eff00018100, 0, 0
    verify neg, 4h, 0x10000ffff8000, 0x0, 0xffff000000018000, 0x0, 0, 0
    verify neg, 4h, 0xffff7fff0000, 0x0, 0x180010000, 0x0, 0, 0
    b 1f
    .ltorg
1:
    verify neg, 8h, 0x10000ffff8000, 0x800100027fff, 0xffff000000018000, 0x7ffffffe8001, 0, 0
    verify neg, 8h, 0xffff7fff0000, 0x280020001, 0x180010000, 0xfffe7ffeffff, 0, 0
    verify neg, 2s, 0xffffffff80000000, 0x0, 0x180000000, 0x0, 0, 0
    verify neg, 2s, 0x7fffffff00000000, 0x0, 0x8000000100000000, 0x0, 0, 0
    verify neg, 4s, 0xffffffff80000000, 0x100000000, 0x180000000, 0xffffffff00000000, 0, 0
    verify neg, 4s, 0x7fffffff00000000, 0xffffffff, 0x8000000100000000, 0x1, 0, 0
    verify neg, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x8000000000000000, 0x1, 0, 0
    verify neg, 2d, 0x0, 0x7fffffffffffffff, 0x0, 0x8000000000000001, 0, 0
    verify sqabs, 8b, 0x81027f0100ff80, 0x0, 0x7f027f0100017f, 0x0, 1, 0
    verify sqabs, 8b, 0x2820100ff7f00, 0x0, 0x27e0100017f00, 0x0, 0, 0
    verify sqabs, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0x7f027f0100017f, 0x7f027f0100017f, 1, 0
    verify sqabs, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0x27e0100017f00, 0x27e0100017f00, 0, 0
    verify sqabs, 4h, 0x10000ffff8000, 0x0, 0x1000000017fff, 0x0, 1, 0
    verify sqabs, 4h, 0xffff7fff0000, 0x0, 0x17fff0000, 0x0, 0, 0
    verify sqabs, 8h, 0x10000ffff8000, 0x800100027fff, 0x1000000017fff, 0x7fff00027fff, 1, 0
    verify sqabs, 8h, 0xffff7fff0000, 0x280020001, 0x17fff0000, 0x27ffe0001, 0, 0
    verify sqabs, 2s, 0xffffffff80000000, 0x0, 0x17fffffff, 0x0, 1, 0
    verify sqabs, 2s, 0x7fffffff00000000, 0x0, 0x7fffffff00000000, 0x0, 0, 0
    verify sqabs, 4s, 0xffffffff80000000, 0x100000000, 0x17fffffff, 0x100000000, 1, 0
    verify sqabs, 4s, 0x7fffffff00000000, 0xffffffff, 0x7fffffff00000000, 0x1, 0, 0
    b 1f
    .ltorg
1:
    verify sqabs, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x7fffffffffffffff, 0x1, 1, 0
    verify sqabs, 2d, 0x0, 0x7fffffffffffffff, 0x0, 0x7fffffffffffffff, 0, 0
    verify sqneg, 8b, 0x81027f0100ff80, 0x0, 0x7ffe81ff00017f, 0x0, 1, 0
    verify sqneg, 8b, 0x2820100ff7f00, 0x0, 0xfe7eff00018100, 0x0, 0, 0
    verify sqneg, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0x7ffe81ff00017f, 0x7ffe81ff00017f, 1, 0
    verify sqneg, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xfe7eff00018100, 0xfe7eff00018100, 0, 0
    verify sqneg, 4h, 0x10000ffff8000, 0x0, 0xffff000000017fff, 0x0, 1, 0
    verify sqneg, 4h, 0xffff7fff0000, 0x0, 0x180010000, 0x0, 0, 0
    verify sqneg, 8h, 0x10000ffff8000, 0x800100027fff, 0xffff000000017fff, 0x7ffffffe8001, 1, 0
    verify sqneg, 8h, 0xffff7fff0000, 0x280020001, 0x180010000, 0xfffe7ffeffff, 0, 0
    verify sqneg, 2s, 0xffffffff80000000, 0x0, 0x17fffffff, 0x0, 1, 0
    verify sqneg, 2s, 0x7fffffff00000000, 0x0, 0x8000000100000000, 0x0, 0, 0
    verify sqneg, 4s, 0xffffffff80000000, 0x100000000, 0x17fffffff, 0xffffffff00000000, 1, 0
    verify sqneg, 4s, 0x7fffffff00000000, 0xffffffff, 0x8000000100000000, 0x1, 0, 0
    verify sqneg, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x7fffffffffffffff, 0x1, 1, 0
    verify sqneg, 2d, 0x0, 0x7fffffffffffffff, 0x0, 0x8000000000000001, 0, 0
    verify cmgt, 8b, 0x81027f0100ff80, 0x0, 0xffffff000000, 0x0, 0, 1
    verify cmgt, 8b, 0x2820100ff7f00, 0x0, 0xff00ff0000ff00, 0x0, 0, 1
    verify cmgt, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0xffffff000000, 0xffffff000000, 0, 1
    verify cmgt, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xff00ff0000ff00, 0xff00ff0000ff00, 0, 1
    b 1f
    .ltorg
1:
    verify cmgt, 4h, 0x10000ffff8000, 0x0, 0xffff000000000000, 0x0, 0, 1
    verify cmgt, 4h, 0xffff7fff0000, 0x0, 0xffff0000, 0x0, 0, 1
    verify cmgt, 8h, 0x10000ffff8000, 0x800100027fff, 0xffff000000000000, 0xffffffff, 0, 1
    verify cmgt, 8h, 0xffff7fff0000, 0x280020001, 0xffff0000, 0xffff0000ffff, 0, 1
    verify cmgt, 2s, 0x80000000, 0x0, 0x0, 0x0, 0, 1
    verify cmgt, 2s, 0xffffffff00000001, 0x0, 0xffffffff, 0x0, 0, 1
    verify cmgt, 4s, 0xffffffff80000000, 0x100000000, 0x0, 0xffffffff00000000, 0, 1
    verify cmgt, 4s, 0x7fffffff00000000, 0xffffffff, 0xffffffff00000000, 0x0, 0, 1
    verify cmgt, 2d, 0x8000000000000000, 0x0, 0x0, 0x0, 0, 1
    verify cmgt, 2d, 0x1, 0xffffffffffffffff, 0xffffffffffffffff, 0x0, 0, 1
    verify cmge, 8b, 0x81027f0100ff80, 0x0, 0xff00ffffffff0000, 0x0, 0, 1
    verify cmge, 8b, 0x2820100ff7f00, 0x0, 0xffff00ffff00ffff, 0x0, 0, 1
    verify cmge, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0xff00ffffffff0000, 0xff00ffffffff0000, 0, 1
    verify cmge, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xffff00ffff00ffff, 0xffff00ffff00ffff, 0, 1
    verify cmge, 4h, 0x10000ffff8000, 0x0, 0xffffffff00000000, 0x0, 0, 1
    verify cmge, 4h, 0xffff7fff0000, 0x0, 0xffff0000ffffffff, 0x0, 0, 1
    verify cmge, 8h, 0x10000ffff8000, 0x800100027fff, 0xffffffff00000000, 0xffff0000ffffffff, 0, 1
    verify cmge, 8h, 0xffff7fff0000, 0x280020001, 0xffff0000ffffffff, 0xffffffff0000ffff, 0, 1
    verify cmge, 2s, 0x80000000, 0x0, 0xffffffff00000000, 0x0, 0, 1
    verify cmge, 2s, 0xffffffff00000001, 0x0, 0xffffffff, 0x0, 0, 1
    b 1f
    .ltorg
1:
    verify cmge, 4s, 0xffffffff80000000, 0x100000000, 0x0, 0xffffffffffffffff, 0, 1
    verify cmge, 4s, 0x7fffffff00000000, 0xffffffff, 0xffffffffffffffff, 0xffffffff00000000, 0, 1
    verify cmge, 2d, 0x8000000000000000, 0x0, 0x0, 0xffffffffffffffff, 0, 1
    verify cmge, 2d, 0x1, 0xffffffffffffffff, 0xffffffffffffffff, 0x0, 0, 1
    verify cmeq, 8b, 0x81027f0100ff80, 0x0, 0xff00000000ff0000, 0x0, 0, 1
    verify cmeq, 8b, 0x2820100ff7f00, 0x0, 0xff000000ff0000ff, 0x0, 0, 1
    verify cmeq, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0xff00000000ff0000, 0xff00000000ff0000, 0, 1
    verify cmeq, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xff000000ff0000ff, 0xff000000ff0000ff, 0, 1
    verify cmeq, 4h, 0x10000ffff8000, 0x0, 0xffff00000000, 0x0, 0, 1
    verify cmeq, 4h, 0xffff7fff0000, 0x0, 0xffff00000000ffff, 0x0, 0, 1
    verify cmeq, 8h, 0x10000ffff8000, 0x800100027fff, 0xffff00000000, 0xffff000000000000, 0, 1
    verify cmeq, 8h, 0xffff7fff0000, 0x280020001, 0xffff00000000ffff, 0xffff000000000000, 0, 1
    verify cmeq, 2s, 0x80000000, 0x0, 0xffffffff00000000, 0x0, 0, 1
    verify cmeq, 2s, 0xffffffff00000001, 0x0, 0x0, 0x0, 0, 1
    verify cmeq, 4s, 0xffffffff80000000, 0x100000000, 0x0, 0xffffffff, 0, 1
    verify cmeq, 4s, 0x7fffffff00000000, 0xffffffff, 0xffffffff, 0xffffffff00000000, 0, 1
    verify cmeq, 2d, 0x8000000000000000, 0x0, 0x0, 0xffffffffffffffff, 0, 1
    verify cmeq, 2d, 0x1, 0xffffffffffffffff, 0x0, 0x0, 0, 1
    verify cmle, 8b, 0x81027f0100ff80, 0x0, 0xffff000000ffffff, 0x0, 0, 1
    verify cmle, 8b, 0x2820100ff7f00, 0x0, 0xff00ff00ffff00ff, 0x0, 0, 1
    b 1f
    .ltorg
1:
    verify cmle, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0xffff000000ffffff, 0xffff000000ffffff, 0, 1
    verify cmle, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xff00ff00ffff00ff, 0xff00ff00ffff00ff, 0, 1
    verify cmle, 4h, 0x10000ffff8000, 0x0, 0xffffffffffff, 0x0, 0, 1
    verify cmle, 4h, 0xffff7fff0000, 0x0, 0xffffffff0000ffff, 0x0, 0, 1
    verify cmle, 8h, 0x10000ffff8000, 0x800100027fff, 0xffffffffffff, 0xffffffff00000000, 0, 1
    verify cmle, 8h, 0xffff7fff0000, 0x280020001, 0xffffffff0000ffff, 0xffff0000ffff0000, 0, 1
    verify cmle, 2s, 0x80000000, 0x0, 0xffffffffffffffff, 0x0, 0, 1
    verify cmle, 2s, 0xffffffff00000001, 0x0, 0xffffffff00000000, 0x0, 0, 1
    verify cmle, 4s, 0xffffffff80000000, 0x100000000, 0xffffffffffffffff, 0xffffffff, 0, 1
    verify cmle, 4s, 0x7fffffff00000000, 0xffffffff, 0xffffffff, 0xffffffffffffffff, 0, 1
    verify cmle, 2d, 0x8000000000000000, 0x0, 0xffffffffffffffff, 0xffffffffffffffff, 0, 1
    verify cmle, 2d, 0x1, 0xffffffffffffffff, 0x0, 0xffffffffffffffff, 0, 1
    verify cmlt, 8b, 0x81027f0100ff80, 0x0, 0xff00000000ffff, 0x0, 0, 1
    verify cmlt, 8b, 0x2820100ff7f00, 0x0, 0xff0000ff0000, 0x0, 0, 1
    verify cmlt, 16b, 0x81027f0100ff80, 0x81027f0100ff80, 0xff00000000ffff, 0xff00000000ffff, 0, 1
    verify cmlt, 16b, 0x2820100ff7f00, 0x2820100ff7f00, 0xff0000ff0000, 0xff0000ff0000, 0, 1
    verify cmlt, 4h, 0x10000ffff8000, 0x0, 0xffffffff, 0x0, 0, 1
    verify cmlt, 4h, 0xffff7fff0000, 0x0, 0xffff00000000, 0x0, 0, 1
    verify cmlt, 8h, 0x10000ffff8000, 0x800100027fff, 0xffffffff, 0xffff00000000, 0, 1
    verify cmlt, 8h, 0xffff7fff0000, 0x280020001, 0xffff00000000, 0xffff0000, 0, 1
    b 1f
    .ltorg
1:
    verify cmlt, 2s, 0x80000000, 0x0, 0xffffffff, 0x0, 0, 1
    verify cmlt, 2s, 0xffffffff00000001, 0x0, 0xffffffff00000000, 0x0, 0, 1
    verify cmlt, 4s, 0xffffffff80000000, 0x100000000, 0xffffffffffffffff, 0x0, 0, 1
    verify cmlt, 4s, 0x7fffffff00000000, 0xffffffff, 0x0, 0xffffffff, 0, 1
    verify cmlt, 2d, 0x8000000000000000, 0x0, 0xffffffffffffffff, 0x0, 0, 1
    verify cmlt, 2d, 0x1, 0xffffffffffffffff, 0x0, 0xffffffffffffffff, 0, 1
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
