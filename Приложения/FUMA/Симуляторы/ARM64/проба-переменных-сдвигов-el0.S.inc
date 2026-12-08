.macro check_variable_shift word, width, unchanged, shifted
    mov x11, #\width
    ldr x14, =\unchanged
1:
    mov x9, #-1
    msr NZCV, x12
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    cmp x9, x14
    b.ne halt
    cmp x11, #(\width + 2)
    b.eq 2f
    add x11, x11, #2
    ldr x14, =\shifted
    b 1b
2:
.endm

    ldr x10, =0x8123456581234566
    mov x12, #0xa0000000
    check_variable_shift 0x1acb2149, 32, 0x81234566, 0x048d1598
    check_variable_shift 0x1acb2549, 32, 0x81234566, 0x2048d159
    check_variable_shift 0x1acb2949, 32, 0x81234566, 0xe048d159
    check_variable_shift 0x1acb2d49, 32, 0x81234566, 0xa048d159
    check_variable_shift 0x9acb2149, 64, 0x8123456581234566, 0x048d1596048d1598
    check_variable_shift 0x9acb2549, 64, 0x8123456581234566, 0x2048d1596048d159
    check_variable_shift 0x9acb2949, 64, 0x8123456581234566, 0xe048d1596048d159
#if FUMA_REGISTER_EXPECTED_EC == 21
    check_variable_shift 0x9acb2d49, 64, 0x8123456581234566, 0xa048d1596048d159
#else
    check_variable_shift 0x9acb2d49, 64, 0x8123456581234566, 0x2048d1596048d159
#endif
    b report
    .ltorg
