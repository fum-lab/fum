#include "проба-формы-памяти-el0.S.inc"

    adr x19, .LoffsetMemory
    mov x12, #0xf0000000
    ldr x16, =0x0123456789abcdef
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
    memory_case 0x385f012b, x9, 16, 16, 0x81 // LDURB_32_ldst_unscaled
    ldr x10, =0x12340000fffffff0
    memory_case 0x386acbeb, sp, 16, 16, 0x81 // LDRB_32B_ldst_regoff
    mov x10, #-16
    memory_case 0x386a6beb, sp, 16, 16, 0x81 // LDRB_32BL_ldst_regoff
    memory_case 0x38df03eb, sp, 16, 16, 0x00000000ffffff81 // LDURSB_32_ldst_unscaled
    ldr x10, =0x12340000fffffff0
    memory_case 0x38eac92b, x9, 16, 16, 0x00000000ffffff81 // LDRSB_32B_ldst_regoff
    mov x10, #-16
    memory_case 0x38ea692b, x9, 16, 16, 0x00000000ffffff81 // LDRSB_32BL_ldst_regoff
    memory_case 0x389f012b, x9, 16, 16, -127 // LDURSB_64_ldst_unscaled
    ldr x10, =0x12340000fffffff0
    memory_case 0x38aacbeb, sp, 16, 16, -127 // LDRSB_64B_ldst_regoff
    mov x10, #-16
    memory_case 0x38aa6beb, sp, 16, 16, -127 // LDRSB_64BL_ldst_regoff
    memory_case 0x785f03eb, sp, 16, 16, 0xd181 // LDURH_32_ldst_unscaled
    ldr x10, =0x12340000fffffff8
    memory_case 0x786ad92b, x9, 16, 16, 0xd181 // LDRH_32_ldst_regoff
    memory_case 0x78df012b, x9, 16, 16, 0x00000000ffffd181 // LDURSH_32_ldst_unscaled
    ldr x10, =0x12340000fffffff8
    memory_case 0x78eadbeb, sp, 16, 16, 0x00000000ffffd181 // LDRSH_32_ldst_regoff
    memory_case 0x789f03eb, sp, 16, 16, -11903 // LDURSH_64_ldst_unscaled
    ldr x10, =0x12340000fffffff8
    memory_case 0x78aad92b, x9, 16, 16, -11903 // LDRSH_64_ldst_regoff
    memory_case 0xb85f012b, x9, 16, 16, 0xf3e2d181 // LDUR_32_ldst_unscaled
    ldr x10, =0x12340000fffffffc
    memory_case 0xb86adbeb, sp, 16, 16, 0xf3e2d181 // LDR_32_ldst_regoff
    memory_case 0xb89f03eb, sp, 16, 16, 0xfffffffff3e2d181 // LDURSW_64_ldst_unscaled
    ldr x10, =0x12340000fffffffc
    memory_case 0xb8aad92b, x9, 16, 16, 0xfffffffff3e2d181 // LDRSW_64_ldst_regoff
    memory_case 0xf85f012b, x9, 16, 16, 0x88776655f3e2d181 // LDUR_64_ldst_unscaled
    ldr x10, =0x12340000fffffffe
#if FUMA_REGISTER_EXPECTED_EC == 21
    memory_case 0xf86adbeb, sp, 16, 16, 0x88776655f3e2d181 // LDR_64_ldst_regoff
#else
    memory_case 0xf86adbeb, sp, 16, 16, 0x88776655f3e2d180 // LDR_64_ldst_regoff
#endif
    memory_case 0x381f03f0, sp, 16, 16, 0x11223344556677ef, 1 // STURB_32_ldst_unscaled
    ldr x10, =0x12340000fffffff0
    memory_case 0x382ac930, x9, 16, 16, 0x11223344556677ef, 1 // STRB_32B_ldst_regoff
    mov x10, #-16
    memory_case 0x382a6930, x9, 16, 16, 0x11223344556677ef, 1 // STRB_32BL_ldst_regoff
    memory_case 0x781f0130, x9, 16, 16, 0x112233445566cdef, 1 // STURH_32_ldst_unscaled
    ldr x10, =0x12340000fffffff8
    memory_case 0x782adbf0, sp, 16, 16, 0x112233445566cdef, 1 // STRH_32_ldst_regoff
    memory_case 0xb81f03f0, sp, 16, 16, 0x1122334489abcdef, 1 // STUR_32_ldst_unscaled
    ldr x10, =0x12340000fffffffc
    memory_case 0xb82ad930, x9, 16, 16, 0x1122334489abcdef, 1 // STR_32_ldst_regoff
    memory_case 0xf81f0130, x9, 16, 16, 0x0123456789abcdef, 1 // STUR_64_ldst_unscaled
    ldr x10, =0x12340000fffffffe
    memory_case 0xf82adbf0, sp, 16, 16, 0x0123456789abcdef, 1 // STR_64_ldst_regoff
    b report
    .ltorg
    .balign 16
.LoffsetMemory:
    .quad 0x88776655f3e2d181, 0, 0, 0
