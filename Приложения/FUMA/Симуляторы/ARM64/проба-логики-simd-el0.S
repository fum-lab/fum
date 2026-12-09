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
.macro check_logical op, width, lo, hi, control=0
    ldr x8, =0x3c7ef21809ab456d
    ins v0.d[0], x8
    ldr x8, =0xa27d6be7189652fc
    ins v1.d[0], x8
    ldr x8, =0x77b10a4298345de1
    ins v2.d[0], x8
    ldr x8, =0xc172bb922578ab36
    ins v0.d[1], x8
    ldr x8, =0x06cb5a22f1c062e7
    ins v1.d[1], x8
    ldr x8, =0x99a93124ba5c06bf
    ins v2.d[1], x8
    ldr x10, =\lo
    ldr x11, =\hi
    \op v0.\width, v1.\width, v2.\width
#ifdef FUMA_BAD_SIMD
    .if \control
        eor x10, x10, #1
    .endif
#endif
    umov x8, v0.d[0]
    cmp x8, x10
#ifdef FUMA_BAD_SIMD
    .if \control
        b.eq halt
    .else
        b.ne halt
    .endif
#else
    b.ne halt
#endif
    umov x8, v0.d[1]
    cmp x8, x11
    b.ne halt
.endm
first_access:
    check_logical and, 8b, 0x22310a42181450e0, 0x0000000000000000, 1
    check_logical bic, 8b, 0x804c61a50082021c, 0x0000000000000000
    check_logical orr, 8b, 0xf7fd6be798b65ffd, 0x0000000000000000
    check_logical orn, 8b, 0xaa7fffff7fdff2fe, 0x0000000000000000
    check_logical eor, 8b, 0xd5cc61a580a20f1d, 0x0000000000000000
    check_logical bsl, 8b, 0x63fd6a42989658ec, 0x0000000000000000
    check_logical bit, 8b, 0x2a7ffa5a199f50ec, 0x0000000000000000
    check_logical bif, 8b, 0xb47c63a508a2477d, 0x0000000000000000
    check_logical and, 16b, 0x22310a42181450e0, 0x00891020b04002a7
    check_logical bic, 16b, 0x804c61a50082021c, 0x06424a0241806040
    check_logical orr, 16b, 0xf7fd6be798b65ffd, 0x9feb7b26fbdc66ff
    check_logical orn, 16b, 0xaa7fffff7fdff2fe, 0x66dfdefbf5e3fbe7
    check_logical eor, 16b, 0xd5cc61a580a20f1d, 0x9f626b064b9c6458
    check_logical bsl, 16b, 0x63fd6a42989658ec, 0x18cb1a26bb4426af
    check_logical bit, 16b, 0x2a7ffa5a199f50ec, 0x40db9ab2b560aba7
    check_logical bif, 16b, 0xb47c63a508a2477d, 0x87627b0261d86276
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
