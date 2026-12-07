// x19 указывает на целевую пару, x20 хранит ожидаемую базу.
.macro pair_case word, base, start, finish, first, second, store=0
    add \base, x19, #\start
    add x20, x19, #\finish
    ldr x13, =\first
    ldr x21, =\second
    .if \store
    stp x22, x22, [x19]
    stp x22, x22, [x19, #16]
    .else
    mov x11, #-1
    mov x15, #-1
    .endif
    msr NZCV, x12
    .inst \word
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    cmp \base, x20
    b.ne halt
    .if \store
    ldp x11, x15, [x19]
    ldp x14, x23, [x19, #16]
    cmp x14, x22
    b.ne halt
    cmp x23, x22
    b.ne halt
    .endif
    cmp x11, x13
    b.ne halt
    cmp x15, x21
    b.ne halt
.endm

    adr x19, .LpairMemory
    mov x12, #0xf0000000
    ldr x17, =0x0123456789abcdef
    ldr x18, =0xfedcba9876543210
    ldr x22, =0x1122334455667788
    pair_case 0x287e3d2b, x9, 16, 16, 0xf3e2d181, 0x07654321 // LDNP_32_ldstnapair_offs
    pair_case 0xa87f3feb, sp, 16, 16, 0x07654321f3e2d181, 0xfedcba9876543210 // LDNP_64_ldstnapair_offs
    pair_case 0x297e3d2b, x9, 16, 16, 0xf3e2d181, 0x07654321 // LDP_32_ldstpair_off
    pair_case 0x697e3feb, sp, 16, 16, 0xfffffffff3e2d181, 0x07654321 // LDPSW_64_ldstpair_off
    pair_case 0xa97f3d2b, x9, 16, 16, 0x07654321f3e2d181, 0xfedcba9876543210 // LDP_64_ldstpair_off
    pair_case 0x29fe3feb, sp, 16, 0, 0xf3e2d181, 0x07654321 // LDP_32_ldstpair_pre
    pair_case 0x69fe3d2b, x9, 16, 0, 0xfffffffff3e2d181, 0x07654321 // LDPSW_64_ldstpair_pre
    pair_case 0xa9ff3feb, sp, 16, 0, 0x07654321f3e2d181, 0xfedcba9876543210 // LDP_64_ldstpair_pre
    pair_case 0x28c23d2b, x9, 0, 16, 0xf3e2d181, 0x07654321 // LDP_32_ldstpair_post
#if FUMA_REGISTER_EXPECTED_EC == 21
    pair_case 0x68c23feb, sp, 0, 16, 0xfffffffff3e2d181, 0x07654321
#else
    pair_case 0x68c23feb, sp, 0, 16, 0xfffffffff3e2d181, 0x07654320
#endif
    pair_case 0xa8c13d2b, x9, 0, 16, 0x07654321f3e2d181, 0xfedcba9876543210 // LDP_64_ldstpair_post
    pair_case 0x283e4bf1, sp, 16, 16, 0x7654321089abcdef, 0x1122334455667788, 1 // STNP_32_ldstnapair_offs
    pair_case 0xa83f4931, x9, 16, 16, 0x0123456789abcdef, 0xfedcba9876543210, 1 // STNP_64_ldstnapair_offs
    pair_case 0x293e4bf1, sp, 16, 16, 0x7654321089abcdef, 0x1122334455667788, 1 // STP_32_ldstpair_off
    pair_case 0xa93f4931, x9, 16, 16, 0x0123456789abcdef, 0xfedcba9876543210, 1 // STP_64_ldstpair_off
    pair_case 0x29be4bf1, sp, 16, 0, 0x7654321089abcdef, 0x1122334455667788, 1 // STP_32_ldstpair_pre
    pair_case 0xa9bf4931, x9, 16, 0, 0x0123456789abcdef, 0xfedcba9876543210, 1 // STP_64_ldstpair_pre
    pair_case 0x28824bf1, sp, 0, 16, 0x7654321089abcdef, 0x1122334455667788, 1 // STP_32_ldstpair_post
    pair_case 0xa8814931, x9, 0, 16, 0x0123456789abcdef, 0xfedcba9876543210, 1 // STP_64_ldstpair_post
    b report
    .ltorg
    .balign 16
.LpairMemory:
    .quad 0x07654321f3e2d181, 0xfedcba9876543210, 0, 0
