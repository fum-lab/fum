#ifdef FUMA_CHAIN_RECIPE
    .balign 8
.LextensionMagic:
    .ascii "FUMCHN01"
.LextensionBoundMagic:
    .ascii "FUMCHN02"
.LextensionEndMagic:
    .ascii "FUMEND02"
.LextensionPendingMagic:
    .ascii "FUMPEN02"
.LextensionResume:
    .quad 0 // 1 — только намерение, 2 — правило уже записано
.LextensionLegacy:
    .ascii "FUMADD01"
.LextensionAdd:
    .ascii "FUM+"
.LextensionXor:
    .ascii "FUM^"
.LextensionRequested:
    .quad 0
.LextensionCompact:
    cmp w10, #1
    b.ne .Lfailure
    ldr w10, .Lsector + 80
    sub w10, w10, #2
    cmp w10, #5
    b.hi .Lfailure
    ldr w10, .Lsector + 76
    cbnz w10, .Lfailure
    ldr x10, .Lsector + 40
    cbnz x10, .Lfailure
    mov x0, #4
    adr x1, .LpageJournal + 8192
    mov w13, #1024
    bl .LpageReadHistoryRange
    cbnz w0, .Lfailure
    adr x0, .LpageJournal + 8192
    mov w1, #1020
    bl .Lcrc32Bytes
    adr x10, .LpageJournal + 8192
    ldr w11, [x10, #1020]
    cmp w0, w11
    b.ne .LextensionInvalid
    ldr x11, [x10]
    ldr x12, .LextensionMagic
    cmp x11, x12
    b.eq 1f
    ldr x12, .LextensionBoundMagic
    cmp x11, x12
    b.ne .LextensionInvalid
    mov x0, #6
    adr x1, .LpageJournal + 9216
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LpageJournal + 8192
1:
    ldr w11, [x10, #8]
    sub w12, w11, #1
    cmp w12, #15
    b.hi .LextensionInvalid
    ldr w12, .Lsector + 80
    cmp w12, #6
    b.lo .LextensionRequestReady
    ldr x14, .LextensionLegacy
    b.eq 8f
    ldr w14, .Lsector + 108
    sub w14, w14, #1
    cmp w14, #1
    b.hi .LextensionBadKey
    adr x15, .LextensionAdd
    ldr w14, [x15, x14, lsl #2]
    ldr w15, .Lsector + 112
    orr x14, x14, x15, lsl #32
8:  adr x15, .LextensionRequested
    str x14, [x15]
    // У родителя один опубликованный преемник. При повторе сверяем правило.
    ldr x12, [x10]
    ldr x13, .LextensionBoundMagic
    cmp x12, x13
    b.ne .LextensionBadKey
    adr x13, .Lsector
    ldp w12, w14, [x13, #84]
    orr w12, w12, w14
    cbnz w12, .LextensionBadKey
    ldr w12, [x13, #104]
    ldr w14, [x10, #1020]
    cmp w12, w14
    b.ne .LextensionBadKey
    ldr x12, [x13, #96]
    loadPageAddress x14
    subs x12, x12, x14
    b.lo .LextensionBadKey
    tst x12, #4095
    b.ne .LextensionBadKey
    lsr x12, x12, #12
    cmp x12, x11
    b.ls .LextensionBadKey
    add x14, x11, #7
    cmp x12, x14
    b.hi .LextensionBadKey
    // Смещение родителя в страницах равно номеру его преемника.
    adr x14, .LpageJournal + 9216
    ldr w15, [x14, #8]
    add x15, x15, #1
    cmp x12, x15
    b.hi .LextensionBadKey
    mov w9, #2
    b.eq 7f
    ldr x14, [x14]
    ldr x15, .LextensionEndMagic
    cmp x14, x15
    b.ne .LextensionBadKey
    mov w9, #3
7:  stp w9, w12, [x13, #80]
.LextensionRequestReady:
    ldr w12, .Lsector + 84
    ldr x13, [x10]
    ldr x14, .LextensionBoundMagic
    cmp x13, x14
    b.eq .LextensionScan
    cbnz w12, .LextensionDepthReady
.LextensionScan:
    // Нулевая глубина запрашивает последний шаг либо продолжение.
    // Снимок начинается со смещения 8192, конец буфера его не затрагивает.
    mov x0, #17
    adr x1, .LpageJournal + 4608
    mov w13, #(7 * 512)
    bl .LpageReadHistoryRange
    cbnz w0, .Lfailure
    adr x10, .LpageJournal + 4608
    mov w11, #0
    mov w12, #0
.LextensionScanSector:
    mov x13, #64
    mov x14, #0
2:  ldr x15, [x10], #8
    orr x14, x14, x15
    subs x13, x13, #1
    b.ne 2b
    cbz x14, 3f
    cmp w11, w12
    b.ne .LextensionGap
    add w12, w12, #1
3:  add w11, w11, #1
    cmp w11, #7
    b.lo .LextensionScanSector
    adr x10, .LpageJournal + 8192
    ldr x13, [x10]
    ldr x14, .LextensionBoundMagic
    cmp x13, x14
    b.ne .LextensionAutomatic
    adr x13, .LpageJournal + 9216
    ldr x14, [x13]
    ldr x15, .LextensionEndMagic
    cmp x14, x15
    b.eq .LextensionConfirmed
    ldr x15, .LextensionPendingMagic
    cmp x14, x15
    b.ne .LextensionLost
    ldr w14, .Lsector + 80
    cmp w14, #2
    b.ne .LextensionLost
    ldr w11, [x10, #8]
    ldr w15, [x13, #8]
    sub w15, w15, w11
    cmp w15, #7
    b.hs .LextensionLost
    sub w14, w12, w15
    cmp w14, #1
    b.hi .LextensionLost
    add w14, w14, #1
    adr x12, .LextensionResume
    str w14, [x12]
    add w12, w11, w15
    add w12, w12, #1
    adr x14, .Lsector
    ldr w15, [x14, #84]
    cbz w15, 6f
    cmp w15, w12
    b.ne .LextensionLost
6:  str w12, [x14, #84]
    mov x14, #56
    b .LextensionCheckBinding
.LextensionConfirmed:
    ldr w11, [x10, #8]
    add w14, w11, w12
    ldr w15, [x13, #8]
    cmp w14, w15
    b.ne .LextensionLost
    mov x14, #16
.LextensionCheckBinding:
    ldr w9, [x10, #1020]
    ldr w15, [x13, #12]
    cmp w9, w15
    b.ne .LextensionLost
5:  ldr x15, [x13, x14]
    cbnz x15, .LextensionLost
    add x14, x14, #8
    cmp x14, #512
    b.lo 5b
    ldr w13, .Lsector + 84
    cbz w13, .LextensionAutomatic
    mov w12, w13
    b .LextensionDepthReady
.LextensionAutomatic:
    ldr w13, .Lsector + 80
    cmp w13, #3
    b.eq 4f
    cmp w12, #7
    b.eq .LextensionFull
    add w12, w12, #1
4:  adr x10, .LpageJournal + 8192
    ldr w11, [x10, #8]
    add w12, w12, w11
    adr x13, .Lsector
    str w12, [x13, #84]
.LextensionDepthReady:
    add w13, w11, #7
    cmp w12, w13
    b.hi .LextensionInvalid
    ldr w13, .Lsector + 80
    cmp w13, #3
    b.eq 1f
    cmp w12, w11
    b.ls .LextensionInvalid
    ldr w13, .Lsector + 88
    cbnz w13, .LextensionInvalid
1:
    // Восстанавливаем только параметры и запись по её прежнему адресу.
    adr x11, .LpageJournal
    add x10, x10, #16
    ldp x12, x13, [x10], #16
    stp x12, x13, [x11]
    ldr x12, [x10], #8
    str x12, [x11, #16]
    adr x11, .LpageJournal + 4120
    ldp x12, x13, [x10]
    stp x12, x13, [x11]
    ldp x12, x13, [x10, #16]
    stp x12, x13, [x11, #16]
    ldr x12, [x10, #32]
    cmn x12, #1
    b.ne .LextensionInvalid
    str x12, [x11, #32]
    adr x10, .LpageHistoryHeader
    mov x11, #4160
    str x11, [x10, #8]
    b .LpageHistoryCountReads
.LextensionInvalid:
    mov w11, #3
    b .LextensionReject
.LextensionGap:
    mov w11, #4
    b .LextensionReject
.LextensionFull:
    mov w11, #5
    b .LextensionReject
.LextensionLost:
    mov w11, #6
    b .LextensionReject
.LextensionBadKey:
    mov w11, #7
    b .LextensionReject
#endif
// Первый шаг хранится в секторе 87, следующие в 97–111.
.LextensionStart:
    adr x10, .Lsector
    ldr w11, [x10, #84]
#ifdef FUMA_CHAIN_RECIPE
    // У компактного диска граница уже проверена относительно длины снимка.
    ldr w12, [x10, #92]
    cbnz w12, 1f
#endif
    cmp w11, #16
    b.hi .Lfailure
1:
    cmp w11, #0
    cinc w11, w11, eq
    adr x10, .LextensionState
    str w11, [x10, #4]
    adr x11, .LpageCommon
    str x11, [x10, #16]
    ldr w11, .LpageReplayCRC
    adr x10, .LextensionRule
    str w11, [x10, #32]
.LextensionNext:
#ifdef FUMA_CHAIN_RECIPE
    ldr w10, .Lsector + 92
    cbz w10, 2f
    adr x10, .LextensionState
    ldr w11, [x10]
    ldr w12, .LpageJournal + 8200
    subs w11, w11, w12
    b.ls .LextensionBuild
    // Семь следующих правил занимают секторы 17–23 до общей страницы.
    add x11, x11, #16
    str x11, [x10, #8]
2:
#endif
    ldr x0, .LextensionState + 8
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LextensionState
    ldp w12, w11, [x10]
    cmp w12, w11
    b.lo .LextensionBuild
    adr x10, .Lsector
    ldr w11, [x10, #80]
    cmp w11, #5
    b.hi .Lfailure
    cmp w11, #3
    b.eq .LextensionBuild
#ifdef FUMA_CHAIN_RECIPE
    ldr w10, .LextensionResume
    cmp w10, #2
    b.eq .LextensionBuild
#endif
    adr x10, .LpageInput
    mov x12, #512
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    cbnz x13, .LextensionOccupied
    b.ne 1b
    cmp w11, #1
    b.eq .Lstop
.LextensionBuild:
#ifdef FUMA_CHAIN_RECIPE
    ldr x14, .LextensionLegacy
    ldr w10, .Lsector + 92
    cbz w10, .LextensionSetOperation
    ldr x10, .LpageJournal + 8192
    ldr x11, .LextensionBoundMagic
    cmp x10, x11
    b.ne .LextensionSetOperation
    adr x10, .LextensionState
    ldp w11, w12, [x10]
    ldr w13, .LpageJournal + 8200
    cmp w11, w13
    b.ls .LextensionSetOperation
    cmp w11, w12
    b.lo .LextensionReplayOperation
    ldr x15, .LextensionRequested
    ldr w10, .Lsector + 80
    cmp w10, #3
    b.eq 8f
    cbz x15, .LextensionSetOperation
    mov x14, x15
    b .LextensionSetOperation
8:  cbz x15, .LextensionReplayOperation
    ldr x14, .LpageInput
    cmp x14, x15
    b.ne .LextensionBadKey
.LextensionReplayOperation:
    ldr x14, .LpageInput
.LextensionSetOperation:
    adr x0, .LextensionRule
    str x14, [x0]
    str wzr, [x0, #28]
    ldr x15, .LextensionLegacy
    cmp x14, x15
    b.eq 9f
    ldr w15, .LextensionAdd
    cmp w14, w15
    b.eq 8f
    ldr w15, .LextensionXor
    cmp w14, w15
    b.ne .LextensionMismatch
8:  mov w1, #24
    bl .Lcrc32Bytes
    adr x10, .LextensionRule
    str w0, [x10, #28]
9:
#endif
    // Предыдущая страница читается по защищённому адресу.
    dsb sy
    msr SCTLR_EL1, x20
    isb
    ldr x10, .LextensionRule + 8
    ldr x11, .LextensionState + 16
    mov x12, #512
#ifdef FUMA_CHAIN_RECIPE
    ldr x14, .LextensionRule
    ldr x15, .LextensionLegacy
    cmp x14, x15
    lsr x15, x14, #32
    csinc x15, x15, xzr, ne
    ldr w9, .LextensionXor
    cmp w14, w9
#endif
1:  ldr x13, [x10], #8
#ifdef FUMA_CHAIN_RECIPE
    add x9, x13, x15
    eor x13, x13, x15
    csel x13, x13, x9, eq
#else
    add x13, x13, #1
#endif
    str x13, [x11], #8
#ifdef FUMA_CHAIN_RECIPE
    sub x12, x12, #1
    cbnz x12, 1b
#else
    subs x12, x12, #1
    b.ne 1b
#endif
    dsb sy
    msr SCTLR_EL1, x24
    isb
    ldr x0, .LextensionState + 16
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LextensionRule
    str w0, [x10, #36]
    adr x11, .LextensionState
    ldp w12, w13, [x11]
    cmp w12, w13
    b.lo .LextensionVerify
    adr x11, .Lsector
    ldr w12, [x11, #80]
    cmp w12, #3
    b.eq .LextensionVerify
#ifdef FUMA_CHAIN_RECIPE
    ldr w13, .Lsector + 92
    cbz w13, .LextensionWriteRule
    ldr x13, .LpageJournal + 8192
    ldr x14, .LextensionBoundMagic
    cmp x13, x14
    b.ne .LextensionWriteRule
    adr x1, .LpageJournal + 9216
    add x11, x1, #16
    ldr w13, .LextensionResume
    mov x14, #40
1:  subs x14, x14, #8
    ldr x15, [x10, x14]
    cbnz w13, 2f
    str x15, [x11, x14]
    b 3f
2:  ldr x9, [x11, x14]
    cmp x9, x15
    b.ne .LextensionMismatch
3:  cbnz x14, 1b
    cmp w13, #2
    b.eq .LextensionVerify
    cbnz w13, .LextensionWriteRule
    ldr x14, .LextensionPendingMagic
    str x14, [x1]
    b .LextensionFlushWitness
.LextensionWriteRule:
    adr x10, .LextensionRule
    ldr w12, .Lsector + 80
#endif
    cmp w12, #4
    b.eq .Lstop
    ldr x0, .LextensionState + 8
    mov x1, x10
    mov w2, #512
    bl .LpageWrite
    adr x11, .Lsector
    ldr w12, [x11, #80]
    cmp w12, #5
    b.eq .Lstop
    ldr x0, .LextensionState + 8
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
.LextensionVerify:
    adr x10, .LextensionRule
    adr x11, .LpageInput
    mov x12, #512
#ifdef FUMA_CHAIN_RECIPE
    ldr w13, .Lsector + 92
    cbz w13, 2f
    ldr w13, .LextensionState
    ldr w14, .LpageJournal + 8200
    cmp w13, w14
    b.hi 2f
    adr x11, .LpageJournal + 8192 + 40
    mov x12, #40
    madd x11, x13, x12, x11
2:
#endif
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    ldr x14, [x11, x12]
    cmp x13, x14
    b.ne .LextensionMismatch
    cbnz x12, 1b
#ifdef FUMA_CHAIN_RECIPE
    ldr w10, .Lsector + 92
    cbz w10, .LextensionInstall
    ldr x10, .LpageJournal + 8192
    ldr x11, .LextensionBoundMagic
    cmp x10, x11
    b.ne .LextensionInstall
    ldr w10, .Lsector + 80
    cmp w10, #2
    b.ne .LextensionInstall
    ldr w10, .LextensionState
    ldr w11, .LextensionState + 4
    cmp w10, w11
    b.ne .LextensionInstall
    // После FLUSH и сверки правила отдельно публикуем подтверждённую длину.
    adr x1, .LpageJournal + 9216
    str w10, [x1, #8]
    ldr x11, .LextensionEndMagic
    str x11, [x1]
    stp xzr, xzr, [x1, #16]
    stp xzr, xzr, [x1, #32]
    str xzr, [x1, #48]
.LextensionFlushWitness:
    mov x0, #6
    mov w2, #512
    bl .LpageWrite
    mov x0, #6
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LpageJournal + 9216
    adr x11, .LpageInput
    mov x12, #512
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    ldr x14, [x11, x12]
    cmp x13, x14
    b.ne .LextensionLost
    cbnz x12, 1b
    ldr x10, .LpageJournal + 9216
    ldr x11, .LextensionPendingMagic
    cmp x10, x11
    b.eq .LextensionWriteRule
.LextensionInstall:
#endif
    ldr x0, .LextensionRule + 16
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    ldr x12, [x10, x11, lsl #3]
    cbnz x12, .Lfailure
    ldr x12, .LextensionState + 16
    orr x12, x12, #0x780
    orr x12, x12, #3
    str x12, [x10, x11, lsl #3]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    msr SCTLR_EL1, x20
    isb
    b .LpageFaultLoad

.LextensionCompare:
    ldr x10, .LextensionRule + 8
#ifdef FUMA_CHAIN_RECIPE
    ldr x14, .LextensionRule
    lsr x15, x14, #32
    ldr x9, .LextensionLegacy
    cmp x14, x9
    b.ne 2f
    mov x15, #1
2:  ldr w9, .LextensionXor
#endif
    mov x12, #512
1:  ldr x11, [x10], #8
    ldr x13, [x0], #8
#ifdef FUMA_CHAIN_RECIPE
    cmp w14, w9
    b.eq 3f
    add x11, x11, x15
    b 4f
3:  eor x11, x11, x15
4:
#else
    add x11, x11, #1
#endif
    cmp x11, x13
    b.ne .Lfailure
    subs x12, x12, #1
    b.ne 1b
    dsb sy
    msr SCTLR_EL1, x24
    isb
    adr x10, .LextensionState
    ldp w11, w12, [x10]
    cmp w11, w12
    b.eq .LextensionOutput
    // Снимаем отображение предка до повторного использования его кадра.
    adr x12, .LextensionRule
    ldp x13, x14, [x12, #8]
    adr x15, .LpageL3
    ubfx x13, x13, #12, #9
    add x15, x15, x13, lsl #3
    ldr x13, [x15]
    tbz x13, #7, .Lfailure
    str xzr, [x15]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    and x13, x13, #-4096
    str x13, [x10, #16]
    add x13, x14, #4096
    stp x14, x13, [x12, #8]
    ldr w13, [x12, #36]
    str w13, [x12, #32]
    add w11, w11, #1
    str w11, [x10]
    add x11, x11, #95
    str x11, [x10, #8]
    b .LextensionNext
.LextensionOutput:
    ldr w12, .Lsector + 88
    cbz w12, .LextensionWriteOutput
    ldr x0, .LextensionDemandAddress
    cbnz x0, .LextensionRetry
    ldr w13, .Lsector + 80
    cmp w13, #3
    b.ne .Lfailure
    add x13, x12, #1
    cmp x13, x11
    b.hs .Lfailure
    loadPageAddress x0
    add x0, x0, x13, lsl #12
.LextensionRetry:
    dsb sy
    msr SCTLR_EL1, x20
    isb
.LextensionDemand:
    ldr x9, [x0]
    ldr x10, .LextensionDemandAddress
    cmp x0, x10
    b.ne .Lfailure
    ldr x10, .LextensionRule + 16
    cmp x0, x10
    b.ne .Lfailure
    // Сверяем всю страницу через восстановленное отображение.
    ldr x10, .LextensionState + 16
    mov x11, #512
1:  ldr x12, [x10], #8
    cmp x9, x12
    b.ne .Lfailure
    subs x11, x11, #1
    b.eq 2f
    ldr x9, [x0, #8]!
    b 1b
2:  dsb sy
    msr SCTLR_EL1, x24
    isb
.LextensionWriteOutput:
    // Отдельный буфер свидетельства для побайтной сверки на хосте.
    mov x0, #88
#ifdef FUMA_CHAIN_RECIPE
    ldr w10, .Lsector + 92
    cbz w10, 1f
    mov x0, #8
1:
#endif
    ldr x1, .LextensionState + 16
    mov w2, #page_bytes
    bl .LpageWrite
    b .Lstop

.LextensionDemandFault:
    mrs x10, FAR_EL1
    cmp x10, x0
    b.ne .Lfailure
    adr x10, .LextensionDemandAddress
    ldr x11, [x10]
    cbnz x11, .Lfailure
    str x0, [x10]
    adr x10, .LextensionRestore
    msr ELR_EL1, x10
    eret
.LextensionRestore:
    dsb sy
    msr SCTLR_EL1, x24
    isb
    // Освобождаем оба кадра до чтения A и повтора проверенного префикса.
    adr x12, .LextensionRule
    ldp x13, x14, [x12, #8]
    adr x15, .LpageL3
    ubfx x13, x13, #12, #9
    ubfx x14, x14, #12, #9
    str xzr, [x15, x13, lsl #3]
    str xzr, [x15, x14, lsl #3]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    // В кадре уже другой результат. Повторяем штатный выбор по записи A.
    adr x10, .LpageLazyState
    str wzr, [x10]
    bl .LpageLazyGet
    // Диск неизменен между двумя обращениями к A в этом опыте.
    ldr w10, .Lsector + 72
    ldr w11, .LpageComputeCount
    cmp w11, w10, lsl #1
    b.ne .Lfailure
    mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    ldr w11, .LpageReplayCRC
    cmp w0, w11
    b.ne .Lfailure
    loadPageAddress x13
    add x14, x13, #8192
    adr x12, .LextensionRule
    stp x13, x14, [x12, #8]
    adr x15, .LpageL3
    ubfx x13, x13, #12, #9
    orr x12, x19, #0x780
    orr x12, x12, #3
    str x12, [x15, x13, lsl #3]
    dsb ishst
    isb
    adr x10, .LextensionState
    mov w11, #1
    str w11, [x10]
    mov x11, #87
    str x11, [x10, #8]
    adr x10, .Lsector
    ldr w11, [x10, #88]
    str w11, [x10, #84]
    b .LextensionStart

    .balign 8
.LextensionDemandAddress:
    .quad 0
.LextensionOccupied:
    mov w11, #1
    b .LextensionReject
.LextensionMismatch:
    mov w11, #2
.LextensionReject:
    adr x1, .LextensionRejection
    str w11, [x1, #8]
    mov x0, #96
#ifdef FUMA_CHAIN_RECIPE
    ldr w10, .Lsector + 92
    cbz w10, 1f
    mov x0, #16
1:
#endif
    mov w2, #512
    bl .LpageWrite
    b .Lstop

    .balign 8
.LextensionState:
    .word 1, 0 // шаг, запрошенная длина
    .quad 87, 0 // сектор правила, физический кадр назначения
.LextensionRejection:
    .ascii "FUMREJ02"
    .space 504, 0
.LextensionRule:
    .ascii "FUMADD01"
    .quad page_address, page_address + 8192, 4120
    .space 480, 0
