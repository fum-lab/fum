// Сначала EQ ложно, затем истинно. Обе ветви проходят через то же слово.
.macro select_case instruction, dst, lhs, rhs, otherwise
    mov x18, #0
1:
    lsl x12, x18, #30
    msr NZCV, x12
    mov x11, #-1
    \instruction \dst, \lhs, \rhs, eq
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    ldr x13, =\otherwise
    cbz x18, 2f
    mov x13, #3
2:
    cmp x11, x13
    b.ne halt
    add x18, x18, #1
    tbz x18, #1, 1b
.endm

.macro compare_case word, if_eq
    mov x18, #0
1:
    lsl x12, x18, #30
    msr NZCV, x12
    .inst \word
    mrs x14, NZCV
    mov x13, #0x50000000
    cbz x18, 2f
    mov x13, #\if_eq
2:
    cmp x14, x13
    b.ne halt
    add x18, x18, #1
    tbz x18, #1, 1b
.endm

    mov x9, #3
    mov x10, #5
    select_case csel,  w11, w9, w10, 5
    select_case csinc, w11, w9, w10, 6
    select_case csinv, w11, w9, w10, 0x00000000fffffffa
    select_case csneg, w11, w9, w10, 0x00000000fffffffb
    select_case csel,  x11, x9, x10, 5
    select_case csinc, x11, x9, x10, 6
    select_case csinv, x11, x9, x10, 0xfffffffffffffffa
    select_case csneg, x11, x9, x10, 0xfffffffffffffffb

    compare_case 0x3a4a0125, 0          // CCMN W9, W10, #5, EQ
    compare_case 0x7a4a0125, 0x80000000 // CCMP W9, W10, #5, EQ
    compare_case 0x3a450925, 0          // CCMN W9, #5, #5, EQ
    compare_case 0x7a450925, 0x80000000 // CCMP W9, #5, #5, EQ
    compare_case 0xba4a0125, 0          // CCMN X9, X10, #5, EQ
    compare_case 0xfa4a0125, 0x80000000 // CCMP X9, X10, #5, EQ
    compare_case 0xba450925, 0          // CCMN X9, #5, #5, EQ
#if FUMA_REGISTER_EXPECTED_EC == 21
    compare_case 0xfa450925, 0x80000000 // CCMP X9, #5, #5, EQ
#else
    compare_case 0xfa450925, 0x50000000
#endif
    b report
    .ltorg
