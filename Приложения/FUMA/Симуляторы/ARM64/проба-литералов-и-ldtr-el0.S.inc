#include "проба-формы-памяти-el0.S.inc"

// Каждый литерал отстоит от своего машинного слова ровно на восемь байт.
.macro literal_case word, expected, backward
    ldr x13, =\expected
    mov x11, #-1
    msr NZCV, x12
    .if \backward
    b 1f
    .balign 8
    .quad 0x88776655f3e2d181
1:
    .inst \word
    .else
    .balign 8
    .inst \word
    b 1f
    .quad 0x88776655f3e2d181
1:
    .endif
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    cmp x11, x13
    b.ne halt
.endm

    mov x12, #0xf0000000
    literal_case 0x18ffffcb, 0xf3e2d181, 1
    literal_case 0x5800004b, 0x88776655f3e2d181, 0
#if FUMA_REGISTER_EXPECTED_EC == 21
    literal_case 0x98ffffcb, 0xfffffffff3e2d181, 1
#else
    literal_case 0x98ffffcb, 0x00000000f3e2d181, 1
#endif

    adr x19, .LunprivMemory
    ldr x16, =0x0123456789abcdef
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
    memory_case 0x385f092b, x9, 16, 16, 0x81 // LDTRB_32_ldst_unpriv
    memory_case 0x38df0beb, sp, 16, 16, 0x00000000ffffff81 // LDTRSB_32_ldst_unpriv
    memory_case 0x389f092b, x9, 16, 16, -127 // LDTRSB_64_ldst_unpriv
    memory_case 0x785f0beb, sp, 16, 16, 0xd181 // LDTRH_32_ldst_unpriv
    memory_case 0x78df092b, x9, 16, 16, 0x00000000ffffd181 // LDTRSH_32_ldst_unpriv
    memory_case 0x789f0beb, sp, 16, 16, -11903 // LDTRSH_64_ldst_unpriv
    memory_case 0xb85f092b, x9, 16, 16, 0xf3e2d181 // LDTR_32_ldst_unpriv
    memory_case 0xb89f0beb, sp, 16, 16, 0xfffffffff3e2d181 // LDTRSW_64_ldst_unpriv
    memory_case 0xf85f092b, x9, 16, 16, 0x88776655f3e2d181 // LDTR_64_ldst_unpriv
    memory_case 0x381f0bf0, sp, 16, 16, 0x11223344556677ef, 1 // STTRB_32_ldst_unpriv
    memory_case 0x781f0930, x9, 16, 16, 0x112233445566cdef, 1 // STTRH_32_ldst_unpriv
    memory_case 0xb81f0bf0, sp, 16, 16, 0x1122334489abcdef, 1 // STTR_32_ldst_unpriv
    memory_case 0xf81f0930, x9, 16, 16, 0x0123456789abcdef, 1 // STTR_64_ldst_unpriv
    b report
    .ltorg
    .balign 16
.LunprivMemory:
    .quad 0x88776655f3e2d181, 0, 0, 0
