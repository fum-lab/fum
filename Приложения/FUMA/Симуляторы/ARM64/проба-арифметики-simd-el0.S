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
.macro verify op, width, left_lo, left_hi, right_lo, right_hi, result_lo, result_hi, qc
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
    b.ne halt
    umov x8, v0.d[1]
    ldr x9, =\result_hi
    cmp x8, x9
    b.ne halt
    mrs x8, FPSR
    ubfx x8, x8, #27, #1
#ifdef FUMA_BAD_SIMD_QC
    cmp x8, #(1-\qc)
    b.eq halt
#else
    cmp x8, #\qc
    b.ne halt
#endif
    .if \qc
        movi v4.16b, #0
        uqadd v3.16b, v4.16b, v4.16b
        mrs x8, FPSR
        tbz x8, #27, halt
    .endif
.endm

first_access:
    verify add, 8b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x55c4800001007f80, 0x0, 0
    verify add, 16b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x55c4800001007f80, 0x55c4800001007f80, 0
    verify add, 4h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0x100007fff8000, 0x0, 0
    verify add, 8h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0x100007fff8000, 0x55c00480000000, 0
    verify add, 2s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x7fffffff80000000, 0x0, 0
    verify add, 4s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x7fffffff80000000, 0x100000000, 0
    verify add, 2d, 0x7fffffffffffffff, 0x8000000000000000, 0x1, 0xffffffffffffffff, 0x8000000000000000, 0x7fffffffffffffff, 0
    verify sub, 8b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0xff440002fffe817e, 0x0, 0
    verify sub, 16b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0xff440002fffe817e, 0xff440002fffe817e, 0
    verify sub, 4h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0xfffffffe80017ffe, 0x0, 0
    verify sub, 8h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0xfffffffe80017ffe, 0xffff400400000002, 0
    verify sub, 2s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x800000017ffffffe, 0x0, 0
    verify sub, 4s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x800000017ffffffe, 0xfffffffffffffffe, 0
    verify sub, 2d, 0x7fffffffffffffff, 0x8000000000000000, 0x1, 0xffffffffffffffff, 0x7ffffffffffffffe, 0x8000000000000001, 0
    verify sqadd, 8b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x55c47f000100807f, 0x0, 1
    verify sqadd, 16b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x55c47f000100807f, 0x55c47f000100807f, 1
    verify sqadd, 4h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0x1000080007fff, 0x0, 1
    verify sqadd, 8h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0x1000080007fff, 0x55c0047fff0000, 1
    verify sqadd, 2s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x800000007fffffff, 0x0, 1
    verify sqadd, 4s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x800000007fffffff, 0x100000000, 1
    verify sqadd, 2d, 0x7fffffffffffffff, 0x8000000000000000, 0x1, 0xffffffffffffffff, 0x7fffffffffffffff, 0x8000000000000000, 1
    verify sqsub, 8b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0xff800002fffe817e, 0x0, 1
    verify sqsub, 16b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0xff800002fffe817e, 0xff800002fffe817e, 1
    verify sqsub, 4h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0xfffffffe80017ffe, 0x0, 0
    verify sqsub, 8h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0xfffffffe80017ffe, 0xffff800000000002, 1
    verify sqsub, 2s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x800000017ffffffe, 0x0, 0
    verify sqsub, 4s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x800000017ffffffe, 0xfffffffffffffffe, 0
    verify sqsub, 2d, 0x7fffffffffffffff, 0x8000000000000000, 0x1, 0xffffffffffffffff, 0x7ffffffffffffffe, 0x8000000000000001, 0
    verify uqadd, 8b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x55c480ff01ffff80, 0x0, 1
    verify uqadd, 16b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x55c480ff01ffff80, 0x55c480ff01ffff80, 1
    verify uqadd, 4h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0x1ffffffff8000, 0x0, 1
    verify uqadd, 8h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0x1ffffffff8000, 0x55c0048000ffff, 1
    verify uqadd, 2s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0xffffffff80000000, 0x0, 1
    verify uqadd, 4s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0xffffffff80000000, 0x1ffffffff, 1
    verify uqadd, 2d, 0x7fffffffffffffff, 0x8000000000000000, 0x1, 0xffffffffffffffff, 0x8000000000000000, 0xffffffffffffffff, 1
    verify uqsub, 8b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x44000000fe007e, 0x0, 1
    verify uqsub, 16b, 0x2a84400100ff807f, 0x2a84400100ff807f, 0x2b4040ff0101ff01, 0x2b4040ff0101ff01, 0x44000000fe007e, 0x44000000fe007e, 1
    verify uqsub, 4h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0xfffe00007ffe, 0x0, 1
    verify uqsub, 8h, 0xffff80007fff, 0x2a800440000001, 0x10001ffff0001, 0x2b40004000ffff, 0xfffe00007ffe, 0x400400000000, 1
    verify uqsub, 2s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x7ffffffe, 0x0, 1
    verify uqsub, 4s, 0x800000007fffffff, 0xffffffff, 0xffffffff00000001, 0x100000001, 0x7ffffffe, 0xfffffffe, 1
    verify uqsub, 2d, 0x7fffffffffffffff, 0x8000000000000000, 0x1, 0xffffffffffffffff, 0x7ffffffffffffffe, 0x0, 1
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
