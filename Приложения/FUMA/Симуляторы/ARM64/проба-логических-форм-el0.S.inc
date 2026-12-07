// Сверяем весь X11 после записи, включая очистку старшей половины W-форм.
.macro prepare_logic
    mov x11, #-1
    msr NZCV, x12
.endm

.macro check_logic flags
    mrs x14, NZCV
    mov x15, #\flags
    cmp x14, x15
    b.ne halt
    cmp x11, x13
    b.ne halt
.endm

.macro check_width dst, lhs, rhs, expected, zero_flags
    prepare_logic
    orn \dst, \lhs, \rhs, lsl #1
    mov \expected, #-9
    check_logic 0xf0000000

    prepare_logic
    eon \dst, \lhs, \rhs, lsl #1
    mov \expected, #-10
    check_logic 0xf0000000

    prepare_logic
    ands \dst, \lhs, \rhs, lsl #1
    mov x13, #2
    check_logic 0

    prepare_logic
    bics \dst, \lhs, \lhs
    mov x13, #0
    check_logic \zero_flags
.endm

    mov x9, #3
    mov x10, #5
    mov x12, #0xf0000000
    check_width w11, w9, w10, w13, 0x40000000
#if FUMA_REGISTER_EXPECTED_EC == 21
    check_width x11, x9, x10, x13, 0x40000000
#else
    check_width x11, x9, x10, x13, 0
#endif

    // Старший бит отличает настоящую X-форму от W-формы.
    mov x16, #0x100000000
    add x9, x16, #3

    prepare_logic
    and x11, x9, x10, lsl #1
    mov x13, #2
    check_logic 0xf0000000

    prepare_logic
    bic x11, x9, x10, lsl #1
    add x13, x16, #1
    check_logic 0xf0000000

    prepare_logic
    orr x11, x9, x10, lsl #1
    add x13, x16, #11
    check_logic 0xf0000000

    prepare_logic
    eor x11, x9, x10, lsl #1
    add x13, x16, #9
    check_logic 0xf0000000
