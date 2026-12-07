#include "проба-формы-памяти-el0.S.inc"

    adr x19, .LindexedMemory
    mov x12, #0xf0000000
    ldr x16, =0x0123456789abcdef
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
    memory_case 0x385f0d2b, x9, 16, 0, 0x81 // LDRB_32_ldst_immpre
    memory_case 0x384107eb, sp, 0, 16, 0x81 // LDRB_32_ldst_immpost
    memory_case 0x38df0feb, sp, 16, 0, 0x00000000ffffff81 // LDRSB_32_ldst_immpre
    memory_case 0x38c1052b, x9, 0, 16, 0x00000000ffffff81 // LDRSB_32_ldst_immpost
    memory_case 0x389f0d2b, x9, 16, 0, -127 // LDRSB_64_ldst_immpre
    memory_case 0x388107eb, sp, 0, 16, -127 // LDRSB_64_ldst_immpost
    memory_case 0x785f0feb, sp, 16, 0, 0xd181 // LDRH_32_ldst_immpre
    memory_case 0x7841052b, x9, 0, 16, 0xd181 // LDRH_32_ldst_immpost
    memory_case 0x78df0d2b, x9, 16, 0, 0x00000000ffffd181 // LDRSH_32_ldst_immpre
    memory_case 0x78c107eb, sp, 0, 16, 0x00000000ffffd181 // LDRSH_32_ldst_immpost
    memory_case 0x789f0feb, sp, 16, 0, -11903 // LDRSH_64_ldst_immpre
    memory_case 0x7881052b, x9, 0, 16, -11903 // LDRSH_64_ldst_immpost
    memory_case 0xb85f0d2b, x9, 16, 0, 0xf3e2d181 // LDR_32_ldst_immpre
    memory_case 0xb84107eb, sp, 0, 16, 0xf3e2d181 // LDR_32_ldst_immpost
    memory_case 0xb89f0feb, sp, 16, 0, 0xfffffffff3e2d181 // LDRSW_64_ldst_immpre
    memory_case 0xb881052b, x9, 0, 16, 0xfffffffff3e2d181 // LDRSW_64_ldst_immpost
    memory_case 0xf85f0d2b, x9, 16, 0, 0x88776655f3e2d181 // LDR_64_ldst_immpre
#if FUMA_REGISTER_EXPECTED_EC == 21
    memory_case 0xf84107eb, sp, 0, 16, 0x88776655f3e2d181
#else
    memory_case 0xf84107eb, sp, 0, 0, 0x88776655f3e2d181
#endif
    memory_case 0x381f0ff0, sp, 16, 0, 0x11223344556677ef, 1 // STRB_32_ldst_immpre
    memory_case 0x38010530, x9, 0, 16, 0x11223344556677ef, 1 // STRB_32_ldst_immpost
    memory_case 0x781f0d30, x9, 16, 0, 0x112233445566cdef, 1 // STRH_32_ldst_immpre
    memory_case 0x780107f0, sp, 0, 16, 0x112233445566cdef, 1 // STRH_32_ldst_immpost
    memory_case 0xb81f0ff0, sp, 16, 0, 0x1122334489abcdef, 1 // STR_32_ldst_immpre
    memory_case 0xb8010530, x9, 0, 16, 0x1122334489abcdef, 1 // STR_32_ldst_immpost
    memory_case 0xf81f0d30, x9, 16, 0, 0x0123456789abcdef, 1 // STR_64_ldst_immpre
    memory_case 0xf80107f0, sp, 0, 16, 0x0123456789abcdef, 1 // STR_64_ldst_immpost
    b report
    .ltorg
    .balign 16
.LindexedMemory:
    .quad 0x88776655f3e2d181, 0, 0, 0
