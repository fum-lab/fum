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
.macro verify op, dst, src, left_lo, left_hi, result_lo, result_hi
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
    cbnz x8, halt
.endm

first_access:
#ifdef FUMA_BAD_SIMD_REDUCE
    verify addv, b, 8b, 0x807f080706050403, 0x0, 0x21, 0x0
#else
    verify addv, b, 8b, 0x807f080706050403, 0x0, 0x20, 0x0
#endif
    verify addv, b, 8b, 0x80ff80ff80ff80ff, 0x0, 0xfc, 0x0
    verify addv, b, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x84, 0x0
    verify addv, b, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0xf8, 0x0
    verify addv, h, 4h, 0x80007fff00040003, 0x0, 0x6, 0x0
    verify addv, h, 4h, 0x8000ffff8000ffff, 0x0, 0xfffe, 0x0
    verify addv, h, 8h, 0x6000500040003, 0x80007fff00080007, 0x20, 0x0
    verify addv, h, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0xfffc, 0x0
    verify addv, s, 4s, 0x400000003, 0x800000007fffffff, 0x6, 0x0
    verify addv, s, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0xfffffffe, 0x0
    verify saddlv, h, 8b, 0x807f080706050403, 0x0, 0x20, 0x0
    verify saddlv, h, 8b, 0x80ff80ff80ff80ff, 0x0, 0xfdfc, 0x0
    verify saddlv, h, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x84, 0x0
    verify saddlv, h, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0xfbf8, 0x0
    verify saddlv, s, 4h, 0x80007fff00040003, 0x0, 0x6, 0x0
    verify saddlv, s, 4h, 0x8000ffff8000ffff, 0x0, 0xfffefffe, 0x0
    verify saddlv, s, 8h, 0x6000500040003, 0x80007fff00080007, 0x20, 0x0
    verify saddlv, s, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0xfffdfffc, 0x0
    verify saddlv, d, 4s, 0x400000003, 0x800000007fffffff, 0x6, 0x0
    verify saddlv, d, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0xfffffffefffffffe, 0x0
    b 1f
    .ltorg
1:
    verify uaddlv, h, 8b, 0x807f080706050403, 0x0, 0x120, 0x0
    verify uaddlv, h, 8b, 0x80ff80ff80ff80ff, 0x0, 0x5fc, 0x0
    verify uaddlv, h, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x184, 0x0
    verify uaddlv, h, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0xbf8, 0x0
    verify uaddlv, s, 4h, 0x80007fff00040003, 0x0, 0x10006, 0x0
    verify uaddlv, s, 4h, 0x8000ffff8000ffff, 0x0, 0x2fffe, 0x0
    verify uaddlv, s, 8h, 0x6000500040003, 0x80007fff00080007, 0x10020, 0x0
    verify uaddlv, s, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0x5fffc, 0x0
    verify uaddlv, d, 4s, 0x400000003, 0x800000007fffffff, 0x100000006, 0x0
    verify uaddlv, d, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0x2fffffffe, 0x0
    verify smaxv, b, 8b, 0x807f080706050403, 0x0, 0x7f, 0x0
    verify smaxv, b, 8b, 0x80ff80ff80ff80ff, 0x0, 0xff, 0x0
    verify smaxv, b, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x7f, 0x0
    verify smaxv, b, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0xff, 0x0
    verify smaxv, h, 4h, 0x80007fff00040003, 0x0, 0x7fff, 0x0
    verify smaxv, h, 4h, 0x8000ffff8000ffff, 0x0, 0xffff, 0x0
    verify smaxv, h, 8h, 0x6000500040003, 0x80007fff00080007, 0x7fff, 0x0
    verify smaxv, h, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0xffff, 0x0
    verify smaxv, s, 4s, 0x400000003, 0x800000007fffffff, 0x7fffffff, 0x0
    verify smaxv, s, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0xffffffff, 0x0
    b 1f
    .ltorg
1:
    verify sminv, b, 8b, 0x807f080706050403, 0x0, 0x80, 0x0
    verify sminv, b, 8b, 0x80ff80ff80ff80ff, 0x0, 0x80, 0x0
    verify sminv, b, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x80, 0x0
    verify sminv, b, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0x80, 0x0
    verify sminv, h, 4h, 0x80007fff00040003, 0x0, 0x8000, 0x0
    verify sminv, h, 4h, 0x8000ffff8000ffff, 0x0, 0x8000, 0x0
    verify sminv, h, 8h, 0x6000500040003, 0x80007fff00080007, 0x8000, 0x0
    verify sminv, h, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0x8000, 0x0
    verify sminv, s, 4s, 0x400000003, 0x800000007fffffff, 0x80000000, 0x0
    verify sminv, s, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0x80000000, 0x0
    verify umaxv, b, 8b, 0x807f080706050403, 0x0, 0x80, 0x0
    verify umaxv, b, 8b, 0x80ff80ff80ff80ff, 0x0, 0xff, 0x0
    verify umaxv, b, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x80, 0x0
    verify umaxv, b, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0xff, 0x0
    verify umaxv, h, 4h, 0x80007fff00040003, 0x0, 0x8000, 0x0
    verify umaxv, h, 4h, 0x8000ffff8000ffff, 0x0, 0xffff, 0x0
    verify umaxv, h, 8h, 0x6000500040003, 0x80007fff00080007, 0x8000, 0x0
    verify umaxv, h, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0xffff, 0x0
    verify umaxv, s, 4s, 0x400000003, 0x800000007fffffff, 0x80000000, 0x0
    verify umaxv, s, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0xffffffff, 0x0
    b 1f
    .ltorg
1:
    verify uminv, b, 8b, 0x807f080706050403, 0x0, 0x3, 0x0
    verify uminv, b, 8b, 0x80ff80ff80ff80ff, 0x0, 0x80, 0x0
    verify uminv, b, 16b, 0xa09080706050403, 0x807f100f0e0d0c0b, 0x3, 0x0
    verify uminv, b, 16b, 0x80ff80ff80ff80ff, 0x80ff80ff80ff80ff, 0x80, 0x0
    verify uminv, h, 4h, 0x80007fff00040003, 0x0, 0x3, 0x0
    verify uminv, h, 4h, 0x8000ffff8000ffff, 0x0, 0x8000, 0x0
    verify uminv, h, 8h, 0x6000500040003, 0x80007fff00080007, 0x3, 0x0
    verify uminv, h, 8h, 0x8000ffff8000ffff, 0x8000ffff8000ffff, 0x8000, 0x0
    verify uminv, s, 4s, 0x400000003, 0x800000007fffffff, 0x3, 0x0
    verify uminv, s, 4s, 0x80000000ffffffff, 0x80000000ffffffff, 0x80000000, 0x0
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
