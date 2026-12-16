    // Отдельный профиль EL1. Сохраняем контрольную сумму, но не копию кода.
    mrs x9, VBAR_EL1
    stp x9, xzr, [sp, #-32]!
    mov x0, x20
    mov w1, #4096
    bl .Lcrc32Bytes
    str w0, [sp, #16]
    ldr x14, [x17]
    bic x14, x14, #0x80
    orr x14, x14, #0x60000000000000
    bl .LchangeCodeAccess
    mov x10, #4096
1:  sub x10, x10, #8
    str xzr, [x20, x10]
    cbnz x10, 1b
    dsb ish
    ic ivau, x20
    dsb ish
    isb
    mov x3, xzr
    mov x14, xzr
    bl .LchangeCodeAccess
    adr x9, .LfetchVectors
    msr VBAR_EL1, x9
    isb
    mov w0, #27
    blr x20
    cmp w0, #22
    b.ne .LbadBankGrant
    mov w0, #39
    blr x20
    cmp w0, #34
    b.ne .LbadBankGrant
    ldp x9, x10, [sp], #32
    msr VBAR_EL1, x9
    isb
    cmp x10, #1
    b.ne .LbadBankGrant
    b .LfetchVerified
    .balign 2048
.LfetchVectors:
    .rept 16
    b .LfetchException
    .space 124
    .endr
.LfetchException:
    mrs x9, ESR_EL1
    ubfx x10, x9, #26, #6
    cmp x10, #0x21
    b.ne .LbadBankGrant
    and x9, x9, #63
    cmp x9, #7 // Нет отображения L3.
    b.ne .LbadBankGrant
    mrs x9, ELR_EL1
    cmp x9, x20
    b.ne .LbadBankGrant
    mrs x10, FAR_EL1
    cmp x10, x20
    b.ne .LbadBankGrant
    ldr x10, [sp, #8]
    cbnz x10, .LbadBankGrant
    mov x10, #1
    str x10, [sp, #8]
    // Сохраняем адрес повтора, режим, аргумент и адрес возврата вызывающей стороны.
    mrs x10, SPSR_EL1
    stp x9, x10, [sp, #-32]!
    stp x0, x30, [sp, #16]
    ldr x10, [x17]
    cbnz x10, .LbadBankGrant
    orr x14, x20, #0x700
    orr x14, x14, #3
    orr x14, x14, #0x60000000000000
    bl .LchangeCodeAccess
    // Граф и операнд текущего поколения доступны до смены версии.
#ifdef FUMA_TEST_FETCH_CHANGED
    add w21, w21, #1
#endif
    bl .LpublishVersion
    at s1e1w, x20
    isb
    mrs x9, PAR_EL1
    and w9, w9, #127
    cmp w9, #31
    b.ne .LbadBankGrant
    ldp x0, x30, [sp, #16]
    ldp x9, x10, [sp], #32
    msr ELR_EL1, x9
    msr SPSR_EL1, x10
    eret
.LfetchVerified:
    // После двух прямых вызовов сверяем машинный код с исходным графом FUMA.
    stp x25, x27, [sp, #-16]!
    mov w25, #4096
    bl .Lcompare
    ldp x25, x27, [sp], #16
