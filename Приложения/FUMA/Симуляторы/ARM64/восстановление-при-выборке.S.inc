    // Отдельный профиль EL1. Сохраняем контрольную сумму, но не копию кода.
    mrs x9, VBAR_EL1
    stp x9, xzr, [sp, #-32]!
#ifdef FUMA_FETCH_LOAD
    // До промаха вторая страница должна быть пустой.
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
    ldr w10, [x9, #4628]
    str w10, [sp, #16]
    ldr w10, [x9, #4632]
    str w10, [sp, #20]
    FUMA_CODE_PTE x20
    mov x10, #4096
1:  sub x10, x10, #8
    ldr x11, [x20, x10]
    cbnz x11, .LbadBankGrant
    cbnz x10, 1b
#else
    mov x0, x20
    mov w1, #4096
    bl .Lcrc32Bytes
    str w0, [sp, #16]
#ifdef FUMA_FETCH_SAVE
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
    // Сохраняем адрес для прежнего читателя и базу для переноса между образами.
    adrp x10, image_end
    add x10, x10, :lo12:image_end
    str x10, [x9, #4640]
    ldr w10, .LverifiedCRC
    str w10, [x9, #4648]
    mov w10, #1
    str w10, [x9, #4652]
    str w0, [x9, #4628]
    str w28, [x9, #4624]
    add x0, x9, #4096
    add x0, x0, #16
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #2048
    mov x2, x28
    bl memcpy
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
    mov x0, x9
    ldr w1, =5116
    bl .Lcrc32Bytes
    str w0, [x9, #5116]
    bl .LrestoreIO
    adrp x9, .LrecipeSector
    ldr x0, [x9, :lo12:.LrecipeSector]
    adrp x1, .LfetchRecipe
    add x1, x1, :lo12:.LfetchRecipe
    mov w2, #5120
    bl .LpageWrite
    b .Lstop
#endif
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
#endif
    mov x3, xzr
    mov x14, xzr
    bl .LchangeCodeAccess
    adr x9, .LfetchVectors
    msr VBAR_EL1, x9
    isb
.macro FUMA_FETCH_CALL
#ifdef FUMA_FETCH_LOAD
    ldr w10, [sp, #20]
    add x10, x20, x10
    blr x10
#else
    blr x20
#endif
.endm
    mov w0, #FUMA_FETCH_FIRST
    FUMA_FETCH_CALL
    str w0, [sp, #24]
    mov w0, #FUMA_FETCH_SECOND
    FUMA_FETCH_CALL
    str w0, [sp, #28]
#ifdef FUMA_FETCH_LOAD
    ldr w10, [sp, #20]
    add x20, x20, x10
#endif
    ldp x9, x10, [sp]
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
#ifndef FUMA_TEST_FETCH_PXN
    and x9, x9, #63
    cmp x9, #7 // Нет отображения L3.
    b.ne .LbadBankGrant
#endif
    mrs x9, ELR_EL1
#ifdef FUMA_FETCH_LOAD
    ldr w10, [sp, #20]
    add x10, x20, x10
    cmp x9, x10
#else
    cmp x9, x20
#endif
    b.ne .LbadBankGrant
    mrs x10, FAR_EL1
#ifdef FUMA_FETCH_LOAD
    cmp x10, x9
#else
    cmp x10, x20
#endif
    b.ne .LbadBankGrant
#ifdef FUMA_TEST_FETCH_PXN
    mrs x10, ESR_EL1
    and x10, x10, #63
    cmp x10, #7 // Нет отображения L3.
    b.eq .LfetchAbsent
    cmp x10, #15 // Запрет исполнения L3 после единственного восстановления.
    b.ne .LbadBankGrant
    ldr x10, [sp, #8]
    cmp x10, #1
    b.ne .LbadBankGrant
    ldr x10, [x17]
    tbz x10, #53, .LbadBankGrant
    mov w0, #32
    b .LchoiceFault
.LfetchAbsent:
#endif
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
#ifdef FUMA_TEST_FETCH_NEXT
    // Сравниваем версии до выдачи прав записи и до вызова транслятора.
    adrp x12, .LfetchRecipe
    add x12, x12, :lo12:.LfetchRecipe
    ldr x10, [x12]
    cmp x10, x20
    b.ne .LbadBankGrant
    adrp x0, .LnewTranslator
    add x0, x0, :lo12:.LnewTranslator
    ldr w1, =(.LnewTranslatorEnd - .LnewTranslator)
    bl .Lcrc32Bytes
    mov w13, w0
    ldr w1, [x12, #8]
#ifdef FUMA_TEST_FETCH_MISSING
    mov w1, wzr
#endif
    mov x8, #0x100000000
    cbz x1, 1f
    cmp x1, #4096
    b.hi .LbadBankGrant
    add x0, x12, #16
    bl .Lcrc32Bytes
    mov w8, w0
1:  ldr w12, [x12, #12]
    adrp x0, .LfetchSelector
    add x0, x0, :lo12:.LfetchSelector
    ldr w1, =(.LfetchSelectorEnd - .LfetchSelector)
    str x17, [sp, #-16]!
    bl .LnumericTriple
    ldr x17, [sp], #16
    cbnz w0, 1f
    mov w0, #29
    b .LchoiceFault
1:  cmp w0, #2
    b.ne .LbadBankGrant
    str w0, [sp, #56]
#endif
    orr x14, x20, #0x700
    orr x14, x14, #3
    orr x14, x14, #0x60000000000000
    bl .LchangeCodeAccess
    // Проба подмены меняет операнд до повторной трансляции.
#ifdef FUMA_TEST_FETCH_CHANGED
    add w21, w21, #1
#endif
    bl .LpublishVersion
#ifdef FUMA_TEST_FETCH_NEXT
    ldr w10, [sp, #56]
    cbnz w10, .LbadBankGrant
#endif
#ifdef FUMA_TEST_FETCH_PXN
    // Отзываем право исполнения перед возвратом на восстановленный адрес.
    ldr x14, [x17]
    orr x14, x14, #0x20000000000000
    bl .LchangeCodeAccess
#endif
    at s1e1w, x20
    isb
    mrs x9, PAR_EL1
    and w9, w9, #127
    cmp w9, #31
    b.ne .LbadBankGrant
#ifdef FUMA_FETCH_LOAD
#ifdef FUMA_TEST_FETCH_BLOCK
    // Последний блок RAM заведомо вне резерва. Подменяем его только в пробе.
    adrp x10, .LcodeL2
    add x10, x10, :lo12:.LcodeL2
    ldr x9, [x10, #4088]
    and x11, x9, #3
    cmp x11, #1
    b.ne .LbadBankGrant
    str xzr, [x10, #4088]
    dsb ishst
    tlbi vmalle1
    dsb ish
    isb
    and x9, x20, #-2097152
    orr x9, x9, #0x700
    orr x9, x9, #1
    orr x9, x9, #0x60000000000000
#ifdef FUMA_TEST_FETCH_READONLY
    orr x9, x9, #0x80
#endif
    str x9, [x10, #4088]
    dsb ishst
    isb
#elif defined(FUMA_TEST_FETCH_ALIAS)
    // Третий кадр банка временно адресует восстановленный второй.
    stp x17, x20, [sp, #-16]!
    ldr x14, [x17]
#ifndef FUMA_TEST_FETCH_READONLY
    bic x14, x14, #0x80
#endif
    orr x14, x14, #0x20000000000000
    add x20, x20, #4096
    FUMA_CODE_PTE x20
    bl .LchangeCodeAccess
    ldp x17, x20, [sp], #16
#endif
    bl .LtryMappingLock
    cbnz w9, .LbadBankGrant
    // TTBR0 профиля выпуска, 39 бит, страницы 4 КиБ. Другую схему не принимаем.
    mrs x0, TCR_EL1
    tbz x0, #23, .LbadBankGrant
    and x0, x0, #0xffff
    mov x1, #0x3519
    cmp x0, x1
    b.ne .LbadBankGrant
    mrs x0, TTBR0_EL1
    adrp x1, .LramTable
    add x1, x1, :lo12:.LramTable
    cmp x0, x1
    b.ne .LbadBankGrant
    adrp x1, .LcodeL2
    add x1, x1, :lo12:.LcodeL2
    adrp x2, .LnotifyL2
    add x2, x2, :lo12:.LnotifyL2
    mov x3, xzr
    mov w12, wzr
    mov w13, wzr
    mov w8, wzr
.LscanRoot:
    ldr x4, [x0, x3, lsl #3]
    cbz x4, .LnextRoot
    // Не разыменовываем посторонние таблицы. Блоки L1 в профиле запрещены.
    sub x4, x4, #3
    cmp x4, x1
    ccmp x4, x2, #4, ne
    b.ne .LbadBankGrant
    mov x5, xzr
.LscanBlock:
    ldr x6, [x4, x5, lsl #3]
    cbz x6, .LnextBlock
    tbz x6, #0, .LbadBankGrant
    lsl x11, x3, #30
    orr x11, x11, x5, lsl #21
    mov x14, #512
    tbnz x6, #1, .LscanCodeMapping
    // Блок L2 сохраняет младшие 21 бит. Возможен только один адрес кадра.
    bfxil x11, x20, #0, #21
    mov x14, #1
.LscanCodeMapping:
    at s1e1r, x11
    isb
    mrs x9, PAR_EL1
    tbz x9, #0, .LmappingPresent
    and w9, w9, #127
    cmp w9, #15 // Нет отображения L3 в разрежённой таблице.
    b.ne .LbadBankGrant
    b .LnextCodeMapping
.LmappingPresent:
    ubfx x9, x9, #12, #36
    cmp x9, x20, lsr #12
    b.ne .LnextCodeMapping
    cmp x11, x20
    cinc w12, w12, eq
    add w13, w13, #1
    at s1e1w, x11
    isb
    mrs x9, PAR_EL1
    and w9, w9, #127
    cmp w9, #31
    ccmp w9, #29, #4, ne // Отказ в записи L3 или L2.
    b.eq .LnextCodeMapping
    tbnz w9, #0, .LbadBankGrant
    add w8, w8, #1
.LnextCodeMapping:
    add x11, x11, #4096
    subs x14, x14, #1
    b.ne .LscanCodeMapping
.LnextBlock:
    add x5, x5, #1
    cmp x5, #512
    b.lo .LscanBlock
.LnextRoot:
    add x3, x3, #1
    cmp x3, #512
    b.lo .LscanRoot
#if defined(FUMA_TEST_FETCH_ALIAS) || defined(FUMA_TEST_FETCH_BLOCK)
    cmp w12, #1
    b.ne .LbadBankGrant
    cmp w13, #2
    b.ne .LbadBankGrant
#ifdef FUMA_TEST_FETCH_READONLY
    cbnz w8, .LbadBankGrant
#else
    cmp w8, #1
    b.ne .LbadBankGrant
#endif
#endif
    adrp x0, .LcodeMappings
    add x0, x0, :lo12:.LcodeMappings
    ldr w1, =(.LcodeMappingsEnd - .LcodeMappings)
    str x17, [sp, #-16]!
    bl .LnumericTriple
    ldr x17, [sp], #16
    cbnz w0, .LcheckMappingDecision
    mov w0, #33
    b .LchoiceFault
.LcheckMappingDecision:
    cmp w0, #1
    b.ne .LbadBankGrant
#endif
#ifdef FUMA_TEST_FETCH_LATE
    // Писатель запрашивает RW+NX между решением графа и ERET.
    ldr x14, [x17]
    bic x14, x14, #0x80
    orr x14, x14, #0x20000000000000
    bl .LtryChangeCodeAccess
    cbz w9, .LbadBankGrant
    at s1e1w, x20
    isb
    mrs x9, PAR_EL1
    and w9, w9, #127
    cmp w9, #31
    b.ne .LbadBankGrant
#endif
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
    // Сначала сравнение с исходником, затем его буфер доступен графу приёмки.
    ldp w12, w13, [sp, #24]
    add sp, sp, #32
#ifdef FUMA_FETCH_LOAD
    mov w8, #1
#else
    mov w8, #0
#endif
    adrp x0, .LfetchResult
    add x0, x0, :lo12:.LfetchResult
    ldr w1, =(.LfetchResultEnd - .LfetchResult)
    bl .LnumericTriple
#ifdef FUMA_FETCH_LOAD
    cmp w0, #2
    b.ne .LbadBankGrant
    bl .LreleaseMappingLock
#ifdef FUMA_TEST_FETCH_LATE
    bl .LtryMappingLock
    cbnz w9, .LbadBankGrant
    bl .LreleaseMappingLock
#endif
    b .Lstop
#else
    cmp w0, #1
    b.ne .LbadBankGrant
#endif
