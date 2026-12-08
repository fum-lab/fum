.macro check_extract word, expected
    mov x9, #-1
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    ldr x14, =\expected
    cmp x9, x14
    b.ne halt
.endm

    ldr x10, =0x8123456581234566
    ldr x11, =0x0fedcba9fedcba98
    mov x12, #0xa0000000
    check_extract 0x138b0149, 0x00000000fedcba98
    check_extract 0x138b7d49, 0x0000000002468acd
    check_extract 0x93cb0149, 0x0fedcba9fedcba98
    check_extract 0x93cbfd49, 0x02468acb02468acc
    b report
    .ltorg
