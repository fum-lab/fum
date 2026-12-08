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
    cmp x8, #\qc
    b.ne halt
    .if \qc
        movi v4.16b, #0
        uqadd v3.16b, v4.16b, v4.16b
        mrs x8, FPSR
        tbz x8, #27, halt
    .endif
.endm

first_access:
#ifdef FUMA_BAD_SIMD_PRODUCT
    verify mul, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0x1400008180fe8001, 0x0, 0
#else
    verify mul, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0x1400008180fe8000, 0x0, 0
#endif
    verify mul, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0x31000100ffff40c0, 0x0, 0
    verify mul, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0x1400008180fe8000, 0x5a0081fd800080, 0
    verify mul, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0x31000100ffff40c0, 0xc00081fe80017fc0, 0
    verify mul, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x8000fffe80000000, 0x0, 0
    verify mul, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xffffffff4000c000, 0x0, 0
    verify mul, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x8000fffe80000000, 0x5a00008001, 0
    verify mul, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xffffffff4000c000, 0xc00000008001fffe, 0
    verify mul, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x8000000000000000, 0x0, 0
    verify mul, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0x40000000c0000000, 0x0, 0
    verify mul, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x8000000000000000, 0xfffffffd80000000, 0
    verify mul, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0x40000000c0000000, 0x8000000000000001, 0
    verify mla, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0xb9a5a52625a325a5, 0x0, 0
    verify mla, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0xd6a5a6a5a4a4e565, 0x0, 0
    verify mla, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0xb9a5a52625a325a5, 0xa5ffa526a225a525, 0
    verify mla, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0xd6a5a6a5a4a4e565, 0x65a526a325a62465, 0
    verify mla, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x25a5a5a325a5a5a5, 0x0, 0
    verify mla, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xa5a4a5a4e5a565a5, 0x0, 0
    verify mla, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x25a5a5a325a5a5a5, 0xa5a5a5ffa5a525a6, 0
    verify mla, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xa5a4a5a4e5a565a5, 0x65a5a5a525a6a5a3, 0
    b 1f
    .ltorg
1:
    verify mla, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x25a5a5a5a5a5a5a5, 0x0, 0
    verify mla, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0xe5a5a5a565a5a5a5, 0x0, 0
    verify mla, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x25a5a5a5a5a5a5a5, 0xa5a5a5a225a5a5a5, 0
    verify mla, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0xe5a5a5a565a5a5a5, 0x25a5a5a5a5a5a5a6, 0
    verify mls, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0x91a5a52425a725a5, 0x0, 0
    verify mls, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0x74a5a4a5a6a665e5, 0x0, 0
    verify mls, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0x91a5a52425a725a5, 0xa54ba524a825a525, 0
    verify mls, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0x74a5a4a5a6a665e5, 0xe5a524a725a426e5, 0
    verify mls, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x25a5a5a725a5a5a5, 0x0, 0
    verify mls, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xa5a6a5a665a5e5a5, 0x0, 0
    verify mls, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x25a5a5a725a5a5a5, 0xa5a5a54ba5a525a4, 0
    verify mls, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xa5a6a5a665a5e5a5, 0xe5a5a5a525a4a5a7, 0
    verify mls, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x25a5a5a5a5a5a5a5, 0x0, 0
    verify mls, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0x65a5a5a5e5a5a5a5, 0x0, 0
    verify mls, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x25a5a5a5a5a5a5a5, 0xa5a5a5a825a5a5a5, 0
    verify mls, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0x65a5a5a5e5a5a5a5, 0x25a5a5a5a5a5a5a4, 0
    verify pmul, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0x140000d580fe8000, 0x0, 0
    verify pmul, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0x15005500ffff40c0, 0x0, 0
    verify pmul, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0x140000d580fe8000, 0x5a00d501800080, 0
    verify pmul, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0x15005500ffff40c0, 0xc000d5fe80017fc0, 0
    b 1f
    .ltorg
1:
    verify sqdmulh, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0xfffdfffffffd7fff, 0x0, 1
    verify sqdmulh, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xffffffffc0000001, 0x0, 0
    verify sqdmulh, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0xfffdfffffffd7fff, 0xfffe00000000ffff, 1
    verify sqdmulh, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xffffffffc0000001, 0x30000ffff0001, 0
    verify sqdmulh, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0xfffffffd7fffffff, 0x0, 1
    verify sqdmulh, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0xc000000000000001, 0x0, 0
    verify sqdmulh, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0xfffffffd7fffffff, 0xffffffff00000001, 1
    verify sqdmulh, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0xc000000000000001, 0x100000000, 0
    verify sqrdmulh, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0xfffd0000fffd7fff, 0x0, 1
    verify sqrdmulh, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xc0010002, 0x0, 0
    verify sqrdmulh, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0xfffd0000fffd7fff, 0xfffe00000000ffff, 1
    verify sqrdmulh, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xc0010002, 0x40000ffff0002, 0
    verify sqrdmulh, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0xfffffffd7fffffff, 0x0, 1
    verify sqrdmulh, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0xc000000100000002, 0x0, 0
    verify sqrdmulh, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0xfffffffd7fffffff, 0x1, 1
    verify sqrdmulh, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0xc000000100000002, 0x100000000, 0
    verify sabd, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0x809018083038300, 0x0, 0
    verify sabd, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0x100820202bf3d, 0x0, 0
    verify sabd, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0x809018083038300, 0x82010080047f8283, 0
    verify sabd, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0x100820202bf3d, 0x3907807d7f007e3d, 0
    b 1f
    .ltorg
1:
    verify sabd, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x8003000380030000, 0x0, 0
    verify sabd, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0x20002bfff3ffd, 0x0, 0
    verify sabd, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x8003000380030000, 0x8002000100008000, 0
    verify sabd, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0x20002bfff3ffd, 0x3ff9000780007ffd, 0
    verify sabd, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x8000000300000000, 0x0, 0
    verify sabd, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0xbfffffff3ffffffd, 0x0, 0
    verify sabd, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x8000000300000000, 0x47fffffff, 0
    verify sabd, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0xbfffffff3ffffffd, 0x7fffffff00000000, 0
    verify uabd, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0x809ff807dfd7d00, 0x0, 0
    verify uabd, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0xff007efefe413d, 0x0, 0
    verify uabd, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0x809ff807dfd7d00, 0x7e010080fc7f7e7d, 0
    verify uabd, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0xff007efefe413d, 0x3907807d7f007e3d, 0
    verify uabd, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x7ffdfffd7ffd0000, 0x0, 0
    verify uabd, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xfffefffe40013ffd, 0x0, 0
    verify uabd, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x7ffdfffd7ffd0000, 0x7ffe000100008000, 0
    verify uabd, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xfffefffe40013ffd, 0x3ff9000780007ffd, 0
    verify uabd, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x7ffffffd00000000, 0x0, 0
    verify uabd, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0x400000013ffffffd, 0x0, 0
    verify uabd, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x7ffffffd00000000, 0xfffffffc7fffffff, 0
    verify uabd, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0x400000013ffffffd, 0x7fffffff00000000, 0
    b 1f
    .ltorg
1:
    verify saba, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0xadaea62528a828a5, 0x0, 0
    verify saba, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0xa5a6a527a7a764e2, 0x0, 0
    verify saba, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0xadaea62528a828a5, 0x27a6a525a9242728, 0
    verify saba, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0xa5a6a527a7a764e2, 0xdeac252224a523e2, 0
    verify saba, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x25a8a5a825a8a5a5, 0x0, 0
    verify saba, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xa5a7a5a765a4e5a2, 0x0, 0
    verify saba, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x25a8a5a825a8a5a5, 0x25a7a5a6a5a525a5, 0
    verify saba, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xa5a7a5a765a4e5a2, 0xe59ea5ac25a525a2, 0
    verify saba, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x25a5a5a8a5a5a5a5, 0x0, 0
    verify saba, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0x65a5a5a4e5a5a5a2, 0x0, 0
    verify saba, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x25a5a5a8a5a5a5a5, 0xa5a5a5a925a5a5a4, 0
    verify saba, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0x65a5a5a4e5a5a5a2, 0x25a5a5a4a5a5a5a5, 0
    verify uaba, 8b, 0x209007f03ff8080, 0x0, 0xa00ffff80020380, 0x0, 0xadaea42522a222a5, 0x0, 0
    verify uaba, 8b, 0x7007f02ff018103, 0x0, 0x7ff7f8001ff4040, 0x0, 0xa5a4a523a3a3e6e2, 0x0, 0
    verify uaba, 16b, 0x209007f03ff8080, 0x209007f03ff8080, 0xa00ffff80020380, 0x800a00ffff800203, 0xadaea42522a222a5, 0x23a6a525a1242322, 0
    verify uaba, 16b, 0x7007f02ff018103, 0x7007f02ff018103, 0x7ff7f8001ff4040, 0x4007ff7f8001ff40, 0xa5a4a523a3a3e6e2, 0xdeac252224a523e2, 0
    verify uaba, 4h, 0x3ffff80008000, 0x0, 0x8000000200038000, 0x0, 0x25a2a5a225a2a5a5, 0x0, 0
    verify uaba, 4h, 0xffff000180010003, 0x0, 0x1ffff40004000, 0x0, 0xa5a3a5a3e5a6e5a2, 0x0, 0
    verify uaba, 8h, 0x3ffff80008000, 0x2000900007fff, 0x8000000200038000, 0x8000000a0000ffff, 0x25a2a5a225a2a5a5, 0x25a3a5a6a5a525a5, 0
    verify uaba, 8h, 0xffff000180010003, 0x700007fff0002, 0x1ffff40004000, 0x40000007ffff7fff, 0xa5a3a5a3e5a6e5a2, 0xe59ea5ac25a525a2, 0
    b 1f
    .ltorg
1:
    verify uaba, 2s, 0x8000000080000000, 0x0, 0x380000000, 0x0, 0x25a5a5a2a5a5a5a5, 0x0, 0
    verify uaba, 2s, 0x8000000100000003, 0x0, 0x4000000040000000, 0x0, 0xe5a5a5a6e5a5a5a2, 0x0, 0
    verify uaba, 4s, 0x8000000080000000, 0x3ffffffff, 0x380000000, 0xffffffff80000000, 0x25a5a5a2a5a5a5a5, 0xa5a5a5a125a5a5a4, 0
    verify uaba, 4s, 0x8000000100000003, 0xffffffff00000001, 0x4000000040000000, 0x8000000000000001, 0xe5a5a5a6e5a5a5a2, 0x25a5a5a4a5a5a5a5, 0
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
