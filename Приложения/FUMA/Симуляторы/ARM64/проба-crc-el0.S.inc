.macro check_crc word, expected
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

    ldr x10, =0x12345678
    ldr x11, =0x8123456581234566
    mov x12, #0xa0000000
    check_crc 0x1acb4149, 0xfa1d0935
    check_crc 0x1acb4549, 0x50ff6c35
    check_crc 0x1acb4949, 0xc2237bed
    check_crc 0x9acb4d49, 0xe9cd4664
    check_crc 0x1acb5149, 0xbc344c1e
    check_crc 0x1acb5549, 0xc81045a4
    check_crc 0x1acb5949, 0x85b94a77
    check_crc 0x9acb5d49, 0xa36fa721
    b report
    .ltorg
