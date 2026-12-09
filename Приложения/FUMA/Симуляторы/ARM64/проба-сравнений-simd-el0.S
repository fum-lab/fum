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
.macro verify op, width, left_lo, left_hi, right_lo, right_hi, result_lo, result_hi, qc, reject=0
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[0], x8
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[1], x8
    ldr x8, =\left_lo
    ins v1.d[0], x8
    ldr x8, =\left_hi
    ins v1.d[1], x8
    ldr x8, =\right_lo
    ins v2.d[0], x8
    ldr x8, =\right_hi
    ins v2.d[1], x8
    msr FPSR, xzr
    \op v0.\width, v1.\width, v2.\width
    umov x8, v0.d[0]
    ldr x9, =\result_lo
    cmp x8, x9
    .if \reject
        b.eq halt
    .else
        b.ne halt
    .endif
    umov x8, v0.d[1]
    ldr x9, =\result_hi
    cmp x8, x9
    b.ne halt
    mrs x8, FPSR
    ubfx x8, x8, #27, #1
    cmp x8, #\qc
    b.ne halt
.endm

first_access:
#ifdef FUMA_BAD_SIMD_COMPARE
    verify smax, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xc7f020200ff0300, 0x0, 0, 1
#else
    verify smax, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xc7f020200ff0301, 0x0, 0
#endif
    verify smax, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xc7f020200ff0301, 0xc7f020200ff0301, 0
    verify smax, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffff00030001, 0x0, 0
    verify smax, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffff00030001, 0xc7fff00020002, 0
    verify smax, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0x300000001, 0x0, 0
    verify smax, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0x300000001, 0xffffffff, 0
    verify smin, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0x980010100800380, 0x0, 0
    verify smin, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0x980010100800380, 0x980010100800380, 0
    verify smin, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0x800000038000, 0x0, 0
    verify smin, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0x800000038000, 0x9800000010001, 0
    verify smin, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0x380000000, 0x0, 0
    verify smin, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0x380000000, 0x80000000, 0
    verify umax, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xc80020200ff0380, 0x0, 0
    verify umax, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xc80020200ff0380, 0xc80020200ff0380, 0
    verify umax, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffff00038000, 0x0, 0
    verify umax, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffff00038000, 0xc800000020002, 0
    verify umax, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0x380000000, 0x0, 0
    verify umax, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0x380000000, 0xffffffff, 0
    verify umin, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0x97f010100800301, 0x0, 0
    verify umin, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0x97f010100800301, 0x97f010100800301, 0
    verify umin, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0x800000030001, 0x0, 0
    verify umin, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0x800000030001, 0x97fff00010001, 0
    verify umin, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0x300000001, 0x0, 0
    verify umin, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0x300000001, 0x80000000, 0
    verify cmgt, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xff00ff00ff0000, 0x0, 0
    verify cmgt, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xff00ff00ff0000, 0xff00ff00ff0000, 0
    verify cmgt, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffff00000000, 0x0, 0
    verify cmgt, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffff00000000, 0xffff0000ffff, 0
    verify cmgt, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0x0, 0x0, 0
    verify cmgt, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0x0, 0xffffffff, 0
    verify cmgt, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x1, 0x8000000000000000, 0x0, 0xffffffffffffffff, 0
    verify cmge, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xff00ffffffff00, 0x0, 0
    verify cmge, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xff00ffffffff00, 0xff00ffffffff00, 0
    verify cmge, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffffffffffff0000, 0x0, 0
    verify cmge, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffffffffffff0000, 0xffff0000ffff, 0
    verify cmge, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0xffffffff00000000, 0x0, 0
    verify cmge, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0xffffffff00000000, 0xffffffffffffffff, 0
    verify cmge, 2d, 0x8000000000000000, 0x8000000000000000, 0x1, 0x8000000000000000, 0x0, 0xffffffffffffffff, 0
    verify cmhi, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xff00ff00ff, 0x0, 0
    verify cmhi, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xff00ff00ff, 0xff00ff00ff, 0
    verify cmhi, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffff0000ffff, 0x0, 0
    verify cmhi, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffff0000ffff, 0xffff, 0
    verify cmhi, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0xffffffff, 0x0, 0
    verify cmhi, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0xffffffff, 0xffffffff, 0
    verify cmhi, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x1, 0x8000000000000000, 0xffffffffffffffff, 0xffffffffffffffff, 0
    verify cmhs, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xffffffffff, 0x0, 0
    verify cmhs, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xffffffffff, 0xffffffffff, 0
    verify cmhs, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffffffffffffffff, 0x0, 0
    verify cmhs, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffffffffffffffff, 0xffff, 0
    verify cmhs, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0xffffffffffffffff, 0x0, 0
    verify cmhs, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0xffffffffffffffff, 0xffffffffffffffff, 0
    verify cmhs, 2d, 0x8000000000000000, 0x8000000000000000, 0x1, 0x8000000000000000, 0xffffffffffffffff, 0xffffffffffffffff, 0
    verify cmeq, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xff00ff00, 0x0, 0
    verify cmeq, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xff00ff00, 0xff00ff00, 0
    verify cmeq, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffff0000ffff0000, 0x0, 0
    verify cmeq, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffff0000ffff0000, 0x0, 0
    verify cmeq, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0xffffffff00000000, 0x0, 0
    verify cmeq, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0xffffffff00000000, 0xffffffff00000000, 0
    verify cmeq, 2d, 0x8000000000000000, 0x8000000000000000, 0x1, 0x8000000000000000, 0x0, 0xffffffffffffffff, 0
    verify cmtst, 8b, 0x97f010200ff0380, 0x0, 0xc80020100800301, 0x0, 0xff00000000ffff00, 0x0, 0
    verify cmtst, 16b, 0x97f010200ff0380, 0x97f010200ff0380, 0xc80020100800301, 0xc80020100800301, 0xff00000000ffff00, 0xff00000000ffff00, 0
    verify cmtst, 4h, 0xffff00038000, 0x0, 0x800000030001, 0x0, 0xffffffff0000, 0x0, 0
    verify cmtst, 8h, 0xffff00038000, 0x97fff00010002, 0x800000030001, 0xc800000020001, 0xffffffff0000, 0xffff000000000000, 0
    verify cmtst, 2s, 0x380000000, 0x0, 0x300000001, 0x0, 0xffffffff00000000, 0x0, 0
    verify cmtst, 4s, 0x380000000, 0xffffffff, 0x300000001, 0x80000000, 0xffffffff00000000, 0xffffffff, 0
    verify cmtst, 2d, 0x8000000000000000, 0xffffffffffffffff, 0x1, 0x8000000000000000, 0x0, 0xffffffffffffffff, 0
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
