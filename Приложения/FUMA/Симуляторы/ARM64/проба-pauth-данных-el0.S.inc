.macro check_pauth sign, authenticate, saved
    mov x9, x11
    msr NZCV, x12
    .inst \sign
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x9, x11
    b.eq halt
    mov \saved, x9
    msr NZCV, x12
    .inst \authenticate
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x9, x11
    b.ne halt
.endm

    adr x11, first_access
    ldr x10, =0x13572468abcdef01
    mov x12, #0xa0000000
    check_pauth 0xdac103e9, 0xdac113e9, x15
    check_pauth 0xdac10549, 0xdac11549, x14
    check_pauth 0xdac10be9, 0xdac11be9, x16
    check_pauth 0xdac10d49, 0xdac11d49, x14
    check_pauth 0xdac123e9, 0xdac133e9, x14
    check_pauth 0xdac127e9, 0xdac137e9, x14
    check_pauth 0xdac12be9, 0xdac13be9, x14
    check_pauth 0xdac12fe9, 0xdac13fe9, x14

    mov x9, x15
    msr NZCV, x12
    .inst 0xdac143e9
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x9, x11
    b.ne halt

    mov x9, x16
    msr NZCV, x12
    .inst 0xdac147e9
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x9, x11
    b.ne halt

    mov x9, #-1
    msr NZCV, x12
    .inst 0x9adf3149
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cbnz w9, halt
    lsr x9, x9, #32
    cbz x9, halt
    b report
    .ltorg
