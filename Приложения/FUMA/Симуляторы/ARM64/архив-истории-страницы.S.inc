#ifdef FUMA_PAGE_SEGMENT_INDEX
// Сектор 84: корень FUMIDX02 с двумя включительными диапазонами.
// Секторы 85 и 87: листья FUMLEF01. Их позиция задаёт банк публикации.
.LpageSelectHistorySegment:
    mov x17, x30
    mov x0, #84
    bl .LpageReadIndexSector
    cbnz w0, .LpageSegmentInvalid
    ldr x11, [x10]
    ldr x12, .LpageSegmentMagic
    cmp x11, x12
    b.ne .LpageSegmentInvalid
    ldp x11, x12, [x10, #8]
    ldp x13, x14, [x10, #24]
    cmp x11, x12
    b.hi .LpageSegmentInvalid
    cmp x12, x13
    b.hs .LpageSegmentInvalid
    cmp x13, x14
    b.hi .LpageSegmentInvalid

    adr x10, .Lsector
    ldr x10, [x10, #32]
    cmp x10, x11
    b.lo .LpageSegmentInvalid
    cmp x10, x12
    b.ls .LpageSegmentEarly
    cmp x10, x13
    b.lo .LpageSegmentInvalid
    cmp x10, x14
    b.hi .LpageSegmentInvalid
    mov x20, x13
    mov x22, x14
    mov x21, #88
    mov x23, #83
    mov x0, #87
    b .LpageSegmentLeaf
.LpageSegmentEarly:
    mov x20, x11
    mov x22, x12
    mov x21, #56
    mov x23, #82
    mov x0, #85
.LpageSegmentLeaf:
    bl .LpageReadIndexSector
    cbnz w0, .LpageSegmentInvalid
    ldr x11, [x10]
    ldr x12, .LpageSegmentLeafMagic
    cmp x11, x12
    b.ne .LpageSegmentInvalid
    ldp x11, x12, [x10, #8]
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
    mov x0, x23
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
    .ascii "FUMIDX02"
.LpageSegmentLeafMagic:
    .ascii "FUMLEF01"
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
