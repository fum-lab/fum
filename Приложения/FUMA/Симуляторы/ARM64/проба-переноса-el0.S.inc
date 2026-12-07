// Считываем NZCV до первой проверки, которая сама меняет флаги.
.macro carry_case instruction, dst, lhs, rhs, expected, input, result, initial, flags
    mov x9, #\input
    mov x11, #-1
    mov \expected, #\result
    mov x12, #\initial
    msr NZCV, x12
    \instruction \dst, \lhs, \rhs
    mrs x14, NZCV
    mov x15, #\flags
    cmp x14, x15
    b.ne halt
    cmp x11, x13
    b.ne halt
.endm

.macro carry_width dst, lhs, rhs, expected, borrow_flags
    carry_case adc,  \dst, \lhs, \rhs, \expected, -1, 0, 0xb0000000, 0xb0000000
    carry_case adcs, \dst, \lhs, \rhs, \expected, -1, 0, 0xb0000000, 0x60000000
    carry_case sbc,  \dst, \lhs, \rhs, \expected,  0, -1, 0x10000000, 0x10000000
    carry_case sbcs, \dst, \lhs, \rhs, \expected,  0, -1, 0x10000000, \borrow_flags
.endm

    mov x10, #0
    carry_width w11, w9, w10, w13, 0x80000000
#if FUMA_REGISTER_EXPECTED_EC == 21
    carry_width x11, x9, x10, x13, 0x80000000
#else
    carry_width x11, x9, x10, x13, 0xa0000000
#endif
