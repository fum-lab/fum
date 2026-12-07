// Оба исхода проходят по одному машинному слову.
.macro conditional_branch word, not_taken, taken, not_flags=0xf0000000, taken_flags=0xf0000000
    mov x17, #0
1:
    ldr x9, =\not_taken
    mov x12, #\not_flags
    cbz x17, 2f
    ldr x9, =\taken
    mov x12, #\taken_flags
2:
    msr NZCV, x12
    .inst \word
    mov x13, #0
    b 3f
    mov x13, #1
3:
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    cmp x13, x17
    b.ne halt
    cbnz x17, 4f
    mov x17, #1
    b 1b
4:
.endm

    .inst 0x14000003 // B перескакивает через два слова.
    b halt
    b halt
    mov x13, #0
    .inst 0x94000003
1:
    b 2f
    b halt
    adr x14, 1b
    cmp x30, x14
    b.ne halt
    mov x13, #1
    ret
2:
    cmp x13, #1
    b.ne halt
    conditional_branch 0x54000060, 0, 0, 0, 0xf0000000      // B.EQ
    conditional_branch 0x34000069, 1, 0x100000000           // CBZ W9
    conditional_branch 0x35000069, 0x100000000, 1           // CBNZ W9
    conditional_branch 0xb4000069, 0x100000000, 0           // CBZ X9
    conditional_branch 0xb5000069, 0, 0x100000000           // CBNZ X9
    conditional_branch 0xb6080069, 0x200000000, 0           // TBZ X9, #33
#if FUMA_REGISTER_EXPECTED_EC == 21
    conditional_branch 0x37180069, 0, 8                     // TBNZ W9, #3
#else
    conditional_branch 0x37180069, 8, 0
#endif
    b report
    .ltorg
