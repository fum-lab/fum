// Сверяем полный X11 и сохранение NZCV.
.macro multiply_divide_word word
    mov x11, #-1
    msr NZCV, x12
    .inst \word
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    cmp x11, x13
    b.ne halt
.endm

.macro multiply_case word, expected
    ldr x13, =\expected
    multiply_divide_word \word
.endm

// Первая итерация делит на 5, вторая проходит через то же слово с нулём.
.macro divide_case word, quotient
    mov x10, #5
1:
    ldr x13, =\quotient
    cmp x10, #0
    csel x13, x13, xzr, ne
    multiply_divide_word \word
    cbz x10, 2f
    mov x10, #0
    b 1b
2:
.endm

    mov x9, #-13
    mov x10, #5
    mov x17, #7
    mov x12, #0xf0000000
    multiply_case 0x1b0a452b, 0x00000000ffffffc6 // MADD W11, W9, W10, W17
    multiply_case 0x1b0ac52b, 72                 // MSUB W11, W9, W10, W17
    multiply_case 0x9b0a452b, -58                // MADD X11, X9, X10, X17
    multiply_case 0x9b0ac52b, 72                 // MSUB X11, X9, X10, X17
    multiply_case 0x9b2a452b, -58                // SMADDL X11, W9, W10, X17
    multiply_case 0x9b2ac52b, 72                 // SMSUBL X11, W9, W10, X17
    multiply_case 0x9baa452b, 0x00000004ffffffc6 // UMADDL X11, W9, W10, X17
    multiply_case 0x9baac52b, 0xfffffffb00000048 // UMSUBL X11, W9, W10, X17
    multiply_case 0x9b4a7d2b, -1                 // SMULH X11, X9, X10
    multiply_case 0x9bca7d2b, 4                  // UMULH X11, X9, X10
    divide_case 0x1aca092b, 0x0000000033333330    // UDIV W11, W9, W10
    divide_case 0x1aca0d2b, 0x00000000fffffffe    // SDIV W11, W9, W10
    divide_case 0x9aca092b, 0x3333333333333330    // UDIV X11, X9, X10
#if FUMA_REGISTER_EXPECTED_EC == 21
    divide_case 0x9aca0d2b, -2                   // SDIV X11, X9, X10
#else
    divide_case 0x9aca0d2b, -3
#endif
    b report
    .ltorg
