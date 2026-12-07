// BL наблюдает PC проверяемого слова независимо от ADR и ADRP.
.macro check_pc_relative word, operation, distance, page=0
    msr NZCV, x12
    bl 1f
1:
    .inst \word
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
    .if \page
    tst x30, #0xfff
    b.eq halt
    and x14, x30, #0xfffffffffffff000
    .else
    mov x14, x30
    .endif
    \operation x14, x14, #\distance
    cmp x9, x14
    b.ne halt
.endm

    mov x12, #0xa0000000
    check_pc_relative 0x30000069, add, 13
    check_pc_relative 0x70ffff89, sub, 13
    check_pc_relative 0xb0000009, add, 4096, 1
#if FUMA_REGISTER_EXPECTED_EC == 21
    check_pc_relative 0xf0ffffe9, sub, 4096, 1
#else
    check_pc_relative 0xf0ffffe9, sub, 8192, 1
#endif
    b report
