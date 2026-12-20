// Первый шаг хранится в секторе 87, следующие в 97–111.
.LextensionStart:
    adr x10, .Lsector
    ldr w11, [x10, #84]
    cmp w11, #16
    b.hi .Lfailure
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
    adr x10, .LpageInput
    mov x12, #512
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    cbnz x13, .LextensionOccupied
    b.ne 1b
    cmp w11, #1
    b.eq .Lstop
.LextensionBuild:
    // Предыдущая страница читается по защищённому адресу.
    dsb sy
    msr SCTLR_EL1, x20
    isb
    ldr x10, .LextensionRule + 8
    ldr x11, .LextensionState + 16
    mov x12, #512
1:  ldr x13, [x10], #8
    add x13, x13, #1
    str x13, [x11], #8
    subs x12, x12, #1
    b.ne 1b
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
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    ldr x14, [x11, x12]
    cmp x13, x14
    b.ne .LextensionMismatch
    cbnz x12, 1b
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
    mov x12, #512
1:  ldr x11, [x10], #8
    ldr x13, [x0], #8
    add x11, x11, #1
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
