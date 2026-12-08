.macro check_flagm word, expected
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    ldr x14, =\expected
    cmp x13, x14
    b.ne halt
.endm

    ldr x10, =0x8000000000000006
    mov x12, #0xa0000000
    check_flagm 0xba1f8545, 0xf0000000
    check_flagm 0xba1f8540, 0xa0000000
    check_flagm 0xba1f854f, 0xd0000000
    mov x12, #0x20000000
    mov x10, #0x180
    check_flagm 0x3a00094d, 0xa0000000
    mov x10, #0x10000
    check_flagm 0x3a00494d, 0x70000000
    b report
    .ltorg
