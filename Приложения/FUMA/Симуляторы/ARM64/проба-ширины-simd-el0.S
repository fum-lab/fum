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
.macro verify op, dst, src, left_lo, left_hi, result_lo, result_hi, qc, shift
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[0], x8
    ins v0.d[1], x8
    ldr x8, =\left_lo
    ins v1.d[0], x8
    ldr x8, =\left_hi
    ins v1.d[1], x8
    msr FPSR, xzr
    .ifc \op,shll
        shll v0.\dst, v1.\src, #\shift
    .else
        .ifc \op,shll2
            shll2 v0.\dst, v1.\src, #\shift
        .else
            \op v0.\dst, v1.\src
        .endif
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
        uqxtn v3.8b, v4.8h
        mrs x8, FPSR
        tbz x8, #27, halt
    .endif
.endm

first_access:
#ifdef FUMA_BAD_SIMD_WIDTH
    verify xtn, 8b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0xffff018000ff01, 0x0, 0, 8
#else
    verify xtn, 8b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0xffff018000ff00, 0x0, 0, 8
#endif
    verify xtn, 8b, 8h, 0x3000000020001, 0x7000600050004, 0x706050403000201, 0x0, 0, 8
    verify xtn, 4h, 4s, 0xffffffff00000000, 0x800080000000, 0x80000000ffff0000, 0x0, 0, 16
    verify xtn, 4h, 4s, 0x200000001, 0x300000000, 0x3000000020001, 0x0, 0, 16
    verify xtn, 2s, 2d, 0x0, 0xffffffffffffffff, 0xffffffff00000000, 0x0, 0, 32
    verify xtn, 2s, 2d, 0x1, 0x2, 0x200000001, 0x0, 0, 32
    verify xtn2, 16b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0xa5a5a5a5a5a5a5a5, 0xffff018000ff00, 0, 8
    verify xtn2, 16b, 8h, 0x3000000020001, 0x7000600050004, 0xa5a5a5a5a5a5a5a5, 0x706050403000201, 0, 8
    verify xtn2, 8h, 4s, 0xffffffff00000000, 0x800080000000, 0xa5a5a5a5a5a5a5a5, 0x80000000ffff0000, 0, 16
    verify xtn2, 8h, 4s, 0x200000001, 0x300000000, 0xa5a5a5a5a5a5a5a5, 0x3000000020001, 0, 16
    verify xtn2, 4s, 2d, 0x0, 0xffffffffffffffff, 0xa5a5a5a5a5a5a5a5, 0xffffffff00000000, 0, 32
    verify xtn2, 4s, 2d, 0x1, 0x2, 0xa5a5a5a5a5a5a5a5, 0x200000001, 0, 32
    verify sqxtn, 8b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0x7f7f7f017f80ff00, 0x0, 1, 8
    verify sqxtn, 8b, 8h, 0x3000000020001, 0x7000600050004, 0x706050403000201, 0x0, 0, 8
    verify sqxtn, 4h, 4s, 0xffffffff00000000, 0x800080000000, 0x7fff8000ffff0000, 0x0, 1, 16
    verify sqxtn, 4h, 4s, 0x200000001, 0x300000000, 0x3000000020001, 0x0, 0, 16
    verify sqxtn, 2s, 2d, 0x0, 0xffffffffffffffff, 0xffffffff00000000, 0x0, 0, 32
    verify sqxtn, 2s, 2d, 0x1, 0x2, 0x200000001, 0x0, 0, 32
    verify sqxtn2, 16b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0xa5a5a5a5a5a5a5a5, 0x7f7f7f017f80ff00, 1, 8
    verify sqxtn2, 16b, 8h, 0x3000000020001, 0x7000600050004, 0xa5a5a5a5a5a5a5a5, 0x706050403000201, 0, 8
    b 1f
    .ltorg
1:
    verify sqxtn2, 8h, 4s, 0xffffffff00000000, 0x800080000000, 0xa5a5a5a5a5a5a5a5, 0x7fff8000ffff0000, 1, 16
    verify sqxtn2, 8h, 4s, 0x200000001, 0x300000000, 0xa5a5a5a5a5a5a5a5, 0x3000000020001, 0, 16
    verify sqxtn2, 4s, 2d, 0x0, 0xffffffffffffffff, 0xa5a5a5a5a5a5a5a5, 0xffffffff00000000, 0, 32
    verify sqxtn2, 4s, 2d, 0x1, 0x2, 0xa5a5a5a5a5a5a5a5, 0x200000001, 0, 32
    verify sqxtun, 8b, 8h, 0x808000ffffffff, 0x1007fff00ff0001, 0xffffff0180000000, 0x0, 1, 8
    verify sqxtun, 8b, 8h, 0x3000000020001, 0x7000600050004, 0x706050403000201, 0x0, 0, 8
    verify sqxtun, 4h, 4s, 0xffffffffffffffff, 0x800080000000, 0x8000000000000000, 0x0, 1, 16
    verify sqxtun, 4h, 4s, 0x200000001, 0x300000000, 0x3000000020001, 0x0, 0, 16
    verify sqxtun, 2s, 2d, 0xffffffffffffffff, 0xffffffffffffffff, 0x0, 0x0, 1, 32
    verify sqxtun, 2s, 2d, 0x1, 0x2, 0x200000001, 0x0, 0, 32
    verify sqxtun2, 16b, 8h, 0x808000ffffffff, 0x1007fff00ff0001, 0xa5a5a5a5a5a5a5a5, 0xffffff0180000000, 1, 8
    verify sqxtun2, 16b, 8h, 0x3000000020001, 0x7000600050004, 0xa5a5a5a5a5a5a5a5, 0x706050403000201, 0, 8
    verify sqxtun2, 8h, 4s, 0xffffffffffffffff, 0x800080000000, 0xa5a5a5a5a5a5a5a5, 0x8000000000000000, 1, 16
    verify sqxtun2, 8h, 4s, 0x200000001, 0x300000000, 0xa5a5a5a5a5a5a5a5, 0x3000000020001, 0, 16
    verify sqxtun2, 4s, 2d, 0xffffffffffffffff, 0xffffffffffffffff, 0xa5a5a5a5a5a5a5a5, 0x0, 1, 32
    verify sqxtun2, 4s, 2d, 0x1, 0x2, 0xa5a5a5a5a5a5a5a5, 0x200000001, 0, 32
    verify uqxtn, 8b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0xffffff0180ffff00, 0x0, 1, 8
    verify uqxtn, 8b, 8h, 0x3000000020001, 0x7000600050004, 0x706050403000201, 0x0, 0, 8
    verify uqxtn, 4h, 4s, 0xffffffff00000000, 0x800080000000, 0x8000ffffffff0000, 0x0, 1, 16
    verify uqxtn, 4h, 4s, 0x200000001, 0x300000000, 0x3000000020001, 0x0, 0, 16
    b 1f
    .ltorg
1:
    verify uqxtn, 2s, 2d, 0x0, 0xffffffffffffffff, 0xffffffff00000000, 0x0, 1, 32
    verify uqxtn, 2s, 2d, 0x1, 0x2, 0x200000001, 0x0, 0, 32
    verify uqxtn2, 16b, 8h, 0x808000ffff0000, 0x1007fff00ff0001, 0xa5a5a5a5a5a5a5a5, 0xffffff0180ffff00, 1, 8
    verify uqxtn2, 16b, 8h, 0x3000000020001, 0x7000600050004, 0xa5a5a5a5a5a5a5a5, 0x706050403000201, 0, 8
    verify uqxtn2, 8h, 4s, 0xffffffff00000000, 0x800080000000, 0xa5a5a5a5a5a5a5a5, 0x8000ffffffff0000, 1, 16
    verify uqxtn2, 8h, 4s, 0x200000001, 0x300000000, 0xa5a5a5a5a5a5a5a5, 0x3000000020001, 0, 16
    verify uqxtn2, 4s, 2d, 0x0, 0xffffffffffffffff, 0xa5a5a5a5a5a5a5a5, 0xffffffff00000000, 1, 32
    verify uqxtn2, 4s, 2d, 0x1, 0x2, 0xa5a5a5a5a5a5a5a5, 0x200000001, 0, 32
    verify shll, 8h, 8b, 0xff7fff017f80ff00, 0xff00ff7fff017f80, 0x7f008000ff000000, 0xff007f00ff000100, 0, 8
    verify shll, 8h, 8b, 0x706050403000201, 0x201070605040300, 0x300000002000100, 0x700060005000400, 0, 8
    verify shll, 4s, 4h, 0x7fff8000ffff0000, 0xffff0000ffff7fff, 0xffff000000000000, 0x7fff000080000000, 0, 16
    verify shll, 4s, 4h, 0x3000000020001, 0x2000100070006, 0x2000000010000, 0x3000000000000, 0, 16
    verify shll, 2d, 2s, 0xffffffff00000000, 0xffffffff00000001, 0x0, 0xffffffff00000000, 0, 32
    verify shll, 2d, 2s, 0x200000001, 0x500000004, 0x100000000, 0x200000000, 0, 32
    verify shll2, 8h, 16b, 0xff7fff017f80ff00, 0xff00ff7fff017f80, 0xff0001007f008000, 0xff000000ff007f00, 0, 8
    verify shll2, 8h, 16b, 0x706050403000201, 0x201070605040300, 0x500040003000000, 0x200010007000600, 0, 8
    verify shll2, 4s, 8h, 0x7fff8000ffff0000, 0xffff0000ffff7fff, 0xffff00007fff0000, 0xffff000000000000, 0, 16
    verify shll2, 4s, 8h, 0x3000000020001, 0x2000100070006, 0x7000000060000, 0x2000000010000, 0, 16
    verify shll2, 2d, 4s, 0xffffffff00000000, 0xffffffff00000001, 0x100000000, 0xffffffff00000000, 0, 32
    verify shll2, 2d, 4s, 0x200000001, 0x500000004, 0x400000000, 0x500000000, 0, 32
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
