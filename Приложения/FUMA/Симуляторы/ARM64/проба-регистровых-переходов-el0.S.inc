    mov x12, #0xa0000000
    mov x30, #0x125
    adr x9, 1f
    msr NZCV, x12
    .inst 0xd61f0120 // BR X9
    b halt
1:
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x30, #0x125
    b.ne halt

    adr x10, 3f
    adr x11, 2f
    msr NZCV, x12
    .inst 0xd63f0140 // BLR X10
2:
    b 4f
    b halt
3:
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
#if FUMA_REGISTER_EXPECTED_EC == 21
    cmp x30, x11
#else
    add x14, x11, #4
    cmp x30, x14
#endif
    b.ne halt
    mov x30, #0x125
    msr NZCV, x12
    .inst 0xd65f0160 // RET X11, независимо от X30.
    b halt
4:
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x30, #0x125
    b.ne halt
    b report
