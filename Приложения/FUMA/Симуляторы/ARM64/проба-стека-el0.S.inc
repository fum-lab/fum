// Перед каждой инструкцией SP равен 0x100000010.
.macro stack_case word, flags
    mov sp, x12
    msr NZCV, x15
    .inst \word
    mrs x14, NZCV
    mov x10, #\flags
    cmp x14, x10
    b.ne halt
    mov x11, sp
    cmp x11, x13
    b.ne halt
.endm

// В варианте с флагами Rd=31 отбрасывает результат, а SP сохраняется.
.macro stack_forms add_word, adds_word, sub_word, subs_word, subs_flags
    add x13, x17, #32
    stack_case \add_word, 0xf0000000
    mov x13, x12
    stack_case \adds_word, 0
    mov x13, x17
    stack_case \sub_word, 0xf0000000
    mov x13, x12
    stack_case \subs_word, \subs_flags
.endm

    mov x16, #0x100000000
    add x9, x16, #8
    add x12, x16, #16
    mov x15, #0xf0000000
    mov x17, #0
    stack_forms 0x110043ff, 0x310043ff, 0x510043ff, 0x710043ff, 0x60000000
    // UXTW #1 для W9 даёт 16, старшая половина X9 не участвует.
    stack_forms 0x0b2947ff, 0x2b2947ff, 0x4b2947ff, 0x6b2947ff, 0x60000000
    mov x17, x16
    stack_forms 0x910043ff, 0xb10043ff, 0xd10043ff, 0xf10043ff, 0x20000000
#if FUMA_REGISTER_EXPECTED_EC == 21
    stack_forms 0x8b2947ff, 0xab2947ff, 0xcb2947ff, 0xeb2947ff, 0x20000000
#else
    stack_forms 0x8b2947ff, 0xab2947ff, 0xcb2947ff, 0xeb2947ff, 0x60000000
#endif
