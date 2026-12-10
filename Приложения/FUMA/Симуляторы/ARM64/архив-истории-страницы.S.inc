#ifdef FUMA_PAGE_SEGMENT_INDEX
// FUMIDX03: число записей и тройки [начало, конец, сектор].
// Корень лежит в 84, дочерние узлы — в выделенной области 112…127.
.LpageSelectHistorySegment:
    mov x17, x30
    mov x20, #0
    mov x22, #-1
    mov x21, #84
    mov w23, #0
.LpageIndexNext:
    add w23, w23, #1
    cmp w23, #17
    b.hi .LpageSegmentInvalid
#ifdef FUMA_PAGE_TRUSTED_TABLE
    adr x10, .Lsector
    ldr x11, [x10, #88] // Предел чтений внутри обработчика промаха.
    cmp x23, x11
    b.hi .LpageSegmentInvalid
#endif
    mov x0, x21
    bl .LpageReadIndexSector
    cbnz w0, .LpageSegmentInvalid
    ldr x12, [x10]
    ldr x13, .LpageSegmentLeafMagic
    cmp x12, x13
    b.eq .LpageSegmentLeaf
    ldr x13, .LpageSegmentMagic
    cmp x12, x13
    b.ne .LpageSegmentInvalid
    ldr x2, [x10, #8]
    cbz x2, .LpageSegmentInvalid
    cmp x2, #20
    b.hi .LpageSegmentInvalid
    add x1, x10, #16
    adr x11, .Lsector
    ldr x11, [x11, #32]
    mov x4, #0
    ldr x3, [x1]
    b .LpageIndexFirst
.LpageIndexRange:
    ldr x7, [x1]
    cmp x7, x3
    b.ls .LpageSegmentInvalid
.LpageIndexFirst:
    ldp x7, x8, [x1], #16
    ldr x9, [x1], #8
    cmp x7, x8
    b.hi .LpageSegmentInvalid
    cmp x7, x20
    b.lo .LpageSegmentInvalid
    cmp x8, x22
    b.hi .LpageSegmentInvalid
    cmp x9, #112
    b.lo .LpageSegmentInvalid
    cmp x9, #127
    b.hi .LpageSegmentInvalid
    cmp x9, x21
    b.ls .LpageSegmentInvalid
    mov x3, x8
    cmp x11, x7
    b.lo .LpageIndexRangeDone
    cmp x11, x8
    b.hi .LpageIndexRangeDone
    mov x4, x9
    mov x5, x7
    mov x6, x8
.LpageIndexRangeDone:
    subs x2, x2, #1
    b.ne .LpageIndexRange
    cbz x4, .LpageSegmentInvalid
    mov x21, x4
    mov x20, x5
    mov x22, x6
    b .LpageIndexNext

// Лист хранит включительный диапазон и номер банка 0…17.
.LpageSegmentLeaf:
    cmp w23, #1
    b.eq .LpageSegmentInvalid
    ldp x11, x12, [x10, #8]
    ldr x13, [x10, #24]
    cmp x13, #17
    b.hi .LpageSegmentInvalid
    cmp x11, x20
    b.lo .LpageSegmentInvalid
    cmp x12, x22
    b.hi .LpageSegmentInvalid
    adr x10, .Lsector
    ldr x10, [x10, #32]
    cmp x10, x11
    b.lo .LpageSegmentInvalid
    cmp x10, x12
    b.hi .LpageSegmentInvalid
#ifdef FUMA_PAGE_TRUSTED_TABLE
    // До запроса заголовка резервируем заголовок и весь архив.
    adr x10, .Lsector
    ldr x11, [x10, #88]
    add x12, x23, #(1 + page_sectors)
    cmp x12, x11
    b.hi .LpageSegmentInvalid
#endif
    adr x10, .LpageIndexReads
    str w23, [x10]
    cmp x13, #2
    b.hs .LpageSegmentExtraBank
    mov x21, #56
    add x21, x21, x13, lsl #5
    add x0, x13, #82
    b .LpageSegmentPublication
.LpageSegmentExtraBank:
    // После области индекса каждый архив занимает восемь секторов
    // данных и сектор публикации.
    sub x13, x13, #2
    add x21, x13, x13, lsl #3
    add x21, x21, #128
    add x0, x21, #8
.LpageSegmentPublication:
    bl .LpageReadHistoryPublication
    ret x17
.LpageSegmentInvalid:
    mov w0, #1
    ret x17

// Успех возвращает адрес проверенного сектора в x10.
.LpageReadIndexSector:
    mov x15, x30
    adr x1, .LpageArchivePayload
    bl .LpageReadHistorySector
    cbnz w0, .LpageIndexSectorReturn
    adr x0, .LpageArchivePayload
    mov w1, #508
    bl .Lcrc32Bytes
    adr x10, .LpageArchivePayload
    ldr w11, [x10, #508]
    cmp w0, w11
    cset w0, ne
.LpageIndexSectorReturn:
    ret x15

    .balign 8
.LpageSegmentMagic:
    .ascii "FUMIDX03"
.LpageSegmentLeafMagic:
    .ascii "FUMLEF02"
.LpageIndexReads:
    .word 0
#endif

// Архив хранит пары «число повторов, байт» в одной странице носителя.
.LpageLoadArchive:
    mov x26, x30
    adr x10, .LpageHistoryHeader
    ldr x20, [x10, #32]
    cbz x20, .LpageArchiveBad
    cmp x20, #page_bytes
    b.hi .LpageArchiveBad
    tbnz x20, #0, .LpageArchiveBad
    ldr w2, [x10, #40]
    mov x0, x21
    adr x1, .LpageArchivePayload
    bl .LpageFetch
    cbnz w0, .LpageArchiveBad
    adr x8, .LpageArchivePayload
    add x9, x8, x20
    adr x10, .LpageJournal
    adr x11, .LpageHistoryHeader
    ldr x12, [x11, #8]
    add x12, x10, x12
.LpageArchiveRun:
    ldrb w13, [x8], #1
    ldrb w14, [x8], #1
    cbz w13, .LpageArchiveBad
    add x15, x10, x13
    cmp x15, x12
    b.hi .LpageArchiveBad
.LpageArchiveRepeat:
    strb w14, [x10], #1
    cmp x10, x15
    b.lo .LpageArchiveRepeat
    cmp x8, x9
    b.lo .LpageArchiveRun
    cmp x10, x12
    b.ne .LpageArchiveBad
    adr x11, .LpageJournal
    add x11, x11, #(3 * page_bytes)
.LpageArchiveZero:
    cmp x10, x11
    b.eq .LpageArchiveVerify
    strb wzr, [x10], #1
    b .LpageArchiveZero

.LpageArchiveVerify:
    mov x20, #0
.LpageArchiveVerifyBlock:
    adr x0, .LpageJournal
    add x0, x0, x20, lsl #12
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LpageHistoryHeader
    add x10, x10, #16
    ldr w11, [x10, x20, lsl #2]
    cmp w0, w11
    b.ne .LpageArchiveBad
    add x20, x20, #1
    cmp x20, #3
    b.lo .LpageArchiveVerifyBlock
    mov w0, #0
    ret x26
.LpageArchiveBad:
    mov w0, #1
    ret x26

    .balign 16
.LpageArchiveMagic:
    .ascii "FUMHIS02"
    .balign 16
.LpageArchivePayload:
    .space page_bytes, 0
