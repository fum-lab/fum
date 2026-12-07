// Один вход различает операции над W и X и их флаги вычитания.
.macro shifted_case instruction, dst, lhs, rhs, flags
    mov x11, #-1
    msr NZCV, x12
    \instruction \dst, \lhs, \rhs, lsl #1
    mrs x14, NZCV
    mov x15, #\flags
    cmp x14, x15
    b.ne halt
    cmp x11, x13
    b.ne halt
.endm

.macro shifted_width dst, lhs, rhs, high, sub_flags
    mov x13, \high
    add x13, x13, #13
    shifted_case add,  \dst, \lhs, \rhs, 0xf0000000
    shifted_case adds, \dst, \lhs, \rhs, 0
    sub x13, x16, #7
    shifted_case sub,  \dst, \lhs, \rhs, 0xf0000000
    shifted_case subs, \dst, \lhs, \rhs, \sub_flags
.endm

    mov x16, #0x100000000
    add x9, x16, #3
    mov x10, #5
    mov x12, #0xf0000000
    shifted_width w11, w9, w10, xzr, 0x80000000
#if FUMA_REGISTER_EXPECTED_EC == 21
    shifted_width x11, x9, x10, x16, 0x20000000
#else
    shifted_width x11, x9, x10, x16, 0x80000000
#endif
