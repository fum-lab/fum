// Сравниваем весь X11 и флаги, в том числе после записи в W11.
.macro check_unary instruction, dst, src, expected
    mov x11, #-1
    msr NZCV, x12
    \instruction \dst, \src
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    ldr x13, =\expected
    cmp x11, x13
    b.ne halt
.endm

    ldr x9, =0x0123456789abcdef
    mov x12, #0xf0000000
    check_unary rbit, w11, w9, 0xf7b3d591
    check_unary rev16, w11, w9, 0xab89efcd
    check_unary rev, w11, w9, 0xefcdab89
    check_unary clz, w11, w9, 0
    check_unary cls, w11, w9, 0
    check_unary rbit, x11, x9, 0xf7b3d591e6a2c480
    check_unary rev16, x11, x9, 0x23016745ab89efcd
    check_unary rev32, x11, x9, 0x67452301efcdab89
    check_unary rev, x11, x9, 0xefcdab8967452301
    check_unary clz, x11, x9, 7
#if FUMA_REGISTER_EXPECTED_EC == 21
    check_unary cls, x11, x9, 6
#else
    check_unary cls, x11, x9, 7
#endif
    b report
    .ltorg
