// Проверяет сектор публикации. w0=0 при принятом заголовке.
.LpageReadHistoryPublication:
    mov x26, x30
    adr x1, .LpageHistoryHeader
    bl .LpageReadHistorySector
    cbnz w0, .LpageBadPublication
    adr x0, .LpageHistoryHeader
    ldr x10, [x0]
    ldr x11, .LpageHistoryHeaderMagic
    cmp x10, x11
#ifdef FUMA_PAGE_ARCHIVE
    b.eq .LpagePublicationCRC
    ldr x11, .LpageArchiveMagic
    cmp x10, x11
#ifdef FUMA_PAGE_TRUSTED_TABLE
    b.eq .LpagePublicationCRC
    ldr x11, .LpageObservationMagic
    cmp x10, x11
    b.eq .LpagePublicationCRC
    ldr x11, .LpageRangesMagic
    cmp x10, x11
#endif
#endif
    b.ne .LpageBadPublication
#ifdef FUMA_PAGE_ARCHIVE
.LpagePublicationCRC:
#endif
    mov w1, #508
    bl .Lcrc32Bytes
    adr x10, .LpageHistoryHeader
    ldr w11, [x10, #508]
    cmp w0, w11
    b.ne .LpageBadPublication
    ldr x11, [x10, #8]
    cbz x11, .LpageBadPublication
    cmp x11, #(3 * page_bytes)
    b.hi .LpageBadPublication
    mov w0, #0
    ret x26
.LpageBadPublication:
    mov w0, #1
    ret x26

    .set page_history_inputs, (3 * 8)
    .set page_history_links, (5 * 8)
    .set page_history_sector_result, 8
    .set page_history_sector_reserve, (512 - page_history_sector_result)

// 1 — опубликовать результат, 2 — остановиться после записи данных.
.LpagePublishHistory:
    cmp x11, #2
    b.hi .Lfailure
    cmp x21, #56
    b.ne .Lfailure
    mov x0, #83
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LpageInput
    mov x11, #512
.LpageCheckFreePublication:
    subs x11, x11, #8
    ldr x12, [x10, x11]
    cbnz x12, .Lfailure
    b.ne .LpageCheckFreePublication

    adr x10, .LpageHistoryHeader
    ldr x20, [x10, #8]
    tst x20, #7
    b.ne .Lfailure
    ldr x11, =(page_bytes + page_history_inputs + page_history_links)
    add x21, x20, x11
    cmp x21, #(3 * page_bytes)
    b.hi .Lfailure
#ifdef FUMA_PAGE_ADDRESS_TIMING
    ldr x11, .LpageAllocationMagic
    adr x12, .Lsector
    ldr x12, [x12, #80]
    cbz x12, .Lfailure
    stp x11, x12, [x10, #64]
    isb
    mrs x11, CNTFRQ_EL0
    cbz x11, .Lfailure
    mrs x12, CNTVCT_EL0
    stp x11, x12, [x10, #80]
    stp x20, x21, [x10, #104]
    mov x11, #(3 * page_bytes)
    str x11, [x10, #120]
    // В журнале отдельно храним полезные данные, резерв секторов
    // и выравнивание. Текущий писатель допускает уже выровненные начала.
    mov x11, #(page_history_inputs + page_history_links + page_sectors * page_history_sector_result)
    mov x12, #(page_sectors * page_history_sector_reserve)
    stp x11, x12, [x10, #128]
    str xzr, [x10, #144]
#endif
    str x21, [x10, #8]
    adr x22, .LpageJournal
    add x22, x22, x20
    adr x10, .Lsector
    ldp x23, x24, [x10, #48]
    ldr x26, [x10, #64]
    cbz x23, .Lfailure
    cmp x23, #15
    b.hi .Lfailure
    cmp x24, #15
    b.hi .Lfailure
    cmp x26, #15
    b.hi .Lfailure
    stp x24, x26, [x22], #16
    str x23, [x22], #8
    mov x21, #0
.LpageProduceSector:
    mov x0, x23
    mov x1, x24
    add x2, x26, x21
    bl .Lcompute
    cmp x1, #1
    b.ne .Lfailure
    str x0, [x22], #page_history_sector_result
    add w10, w21, #0x20
    mov w11, #page_history_sector_reserve
.LpageFillProducedSector:
    strb w10, [x22], #1
    subs w11, w11, #1
    b.ne .LpageFillProducedSector
    add x21, x21, #1
    cmp x21, #page_sectors
    b.lo .LpageProduceSector
    ldr x10, .LpageHistoryMagic
    ldr x11, =page_address
    stp x10, x11, [x22]
    add x10, x20, #16
    stp x20, x10, [x22, #16]
    add x10, x20, #24
    str x10, [x22, #32]

    mov x20, #0
.LpagePersistHistory:
    adr x22, .LpageJournal
    add x22, x22, x20, lsl #12
    mov x0, x22
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LpageHistoryHeader
    add x10, x10, #16
    str w0, [x10, x20, lsl #2]
    mov x0, #88
    add x0, x0, x20, lsl #3
    mov x1, x22
    mov w2, #page_bytes
    bl .LpageWrite
    add x20, x20, #1
    cmp x20, #3
    b.lo .LpagePersistHistory

    adr x10, .Lsector
    ldr x11, [x10, #40]
    cmp x11, #2
    b.eq .Lstop // Данные записаны, прежняя публикация всё ещё действует.
    adr x0, .LpageHistoryHeader
#ifdef FUMA_PAGE_ADDRESS_TIMING
    isb
    mrs x11, CNTVCT_EL0
    ldr x12, [x0, #88]
    cmp x11, x12
    b.ls .Lfailure
    str x11, [x0, #96]
#endif
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .LpageHistoryHeader
    str w0, [x1, #508]
    mov x0, #83
    mov w2, #512
    bl .LpageWrite
    b .Lstop
#ifdef FUMA_PAGE_ADDRESS_TIMING
    .balign 8
.LpageAllocationMagic:
    .ascii "FUMALC02"
#endif
