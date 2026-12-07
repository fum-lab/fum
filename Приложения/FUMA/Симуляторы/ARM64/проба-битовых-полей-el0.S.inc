// Перед операцией NZCV равен 1111. Для BFM исходные биты Rd чередуются.
.macro prepare_field
    mov x11, #-1
    msr NZCV, x12
.endm

.macro check_field expected
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    ldr x13, =\expected
    cmp x11, x13
    b.ne halt
.endm

.macro check_width dst, src, inverted, kept, merged
    prepare_field
    movn \dst, #0x12, lsl #16
    check_field \inverted
    prepare_field
    movz \dst, #0x1234, lsl #16
    check_field 0x12340000
    prepare_field
    movk \dst, #0x1234, lsl #16
    check_field \kept
    prepare_field
    ubfm \dst, \src, #4, #7
    check_field 9
    prepare_field
    mov x11, #0xaaaaaaaaaaaaaaaa
    bfm \dst, \src, #4, #7
    check_field \merged
.endm

    mov x9, #0x98
    mov x12, #0xf0000000
    check_width w11, w9, 0x00000000ffedffff, 0x000000001234ffff, 0x00000000aaaaaaa9
    prepare_field
    sbfm w11, w9, #4, #7
    check_field 0x00000000fffffff9
    check_width x11, x9, 0xffffffffffedffff, 0xffffffff1234ffff, 0xaaaaaaaaaaaaaaa9
    prepare_field
    sbfm x11, x9, #4, #7
#if FUMA_REGISTER_EXPECTED_EC == 21
    check_field 0xfffffffffffffff9
#else
    check_field 9
#endif
    b report
    .ltorg
