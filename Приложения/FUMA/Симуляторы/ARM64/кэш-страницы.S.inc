    .set page_auto_cache_record, 86

// Записывает копию только после проверки результата и только в пустой слот.
.LpagePublishAutoCache:
    mov x26, x30
    mov x0, #page_auto_cache_record
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LpageInput
    mov x11, #512
.LpageAutoCacheSlot:
    subs x11, x11, #8
    ldr x12, [x10, x11]
    cbnz x12, .Lfailure
    b.ne .LpageAutoCacheSlot
    mov x0, #page_cache_sector
    mov x1, x19
    mov w2, #page_bytes
    bl .LpageWrite

    adr x10, .Lsector
    ldr w11, [x10, #76]
    cmp w11, #2
    b.eq .LpageAutoCachePublished

    adr x1, .LpageInput
    ldr x11, .LpageCacheMagic
    ldr x12, =page_address
    stp x11, x12, [x1]
    ldr x11, [x10, #32]
    str x11, [x1, #16]
    ldr w11, .LpageReplayCRC
    str w11, [x1, #24]
    mov x0, x1
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .LpageInput
    str w0, [x1, #508]
    mov x0, #page_auto_cache_record
    mov w2, #512
    bl .LpageWrite
.LpageAutoCachePublished:
    ret x26

// Проверяет необязательную копию уже разрешённой записи истории.
.LpageTryCache:
    adr x10, .LpageCacheRegisters
    stp x17, x23, [x10]
    stp x25, x26, [x10, #16]
    mov x26, x30
    // MMIO не входит в отображение RAM этого стенда. Целевой PTE остаётся пустым.
    mrs x11, SCTLR_EL1
    str x11, [x10, #32]
    dsb sy
    msr SCTLR_EL1, x24
    isb
    adr x10, .Lused
    ldrh w11, [x10, #2]
    adr x10, .LpageCacheReads
    str w11, [x10]
#ifdef FUMA_PAGE_CACHE_LEGACY
    mov x0, #page_cache_record
#else
    mov x0, #page_auto_cache_record
#endif
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .LpageCacheUnavailable
    adr x0, .LpageInput
    ldp x10, x11, [x0]
#ifdef FUMA_PAGE_CACHE_LEGACY
    ldr x12, .LpageLegacyCacheMagic
    cmp x10, x12
    b.ne .LpageCacheUnavailable
    ldr x12, =page_address
    cmp x11, x12
    b.ne .LpageCacheUnavailable
    ldp w10, w2, [x0, #16]
    cmp w10, #2
    b.ne .LpageCacheUnavailable
#else
    ldr x12, .LpageCacheMagic
    cmp x10, x12
    b.ne .LpageCacheUnavailable
    ldr x12, =page_address
    cmp x11, x12
    b.ne .LpageCacheUnavailable
    ldr x11, [x0, #16]
    adr x12, .Lsector
    ldr x12, [x12, #32]
    cmp x11, x12
    b.ne .LpageCacheUnavailable
    mov w1, #508
    bl .Lcrc32Bytes
    adr x10, .LpageInput
    ldr w11, [x10, #508]
    cmp w0, w11
    b.ne .LpageCacheUnavailable
    ldr w2, [x10, #24]
#endif
    mov x0, #page_cache_sector
    mov x1, x19
    bl .LpageFetch
    cbnz w0, .LpageCacheUnavailable
    adr x10, .LpageJournalReference
    ldr x10, [x10]
    mov x11, #0
.LpageCacheCheckByte:
    ldrb w12, [x19, x11]
    ldrb w13, [x10, x11]
    cmp w12, w13
    b.ne .LpageCacheUnavailable
    add x11, x11, #1
    cmp x11, #page_bytes
    b.lo .LpageCacheCheckByte
    mov w0, #0
    b .LpageCacheReturn
.LpageCacheUnavailable:
    mov w0, #1
.LpageCacheReturn:
    adr x10, .Lused
    ldrh w11, [x10, #2]
    adr x10, .LpageCacheReads
    ldr w12, [x10]
    sub w11, w11, w12
    and w11, w11, #0xffff
    str w11, [x10]
    mov x16, x26
    adr x10, .LpageCacheRegisters
    ldr x11, [x10, #32]
    dsb sy
    msr SCTLR_EL1, x11
    isb
    ldp x17, x23, [x10]
    ldp x25, x26, [x10, #16]
    ret x16

    .balign 8
#ifdef FUMA_PAGE_CACHE_LEGACY
.LpageLegacyCacheMagic:
    .ascii "FUMPGC01"
#endif
.LpageCacheMagic:
    .ascii "FUMPGC02"
.LpageCacheRegisters:
    .quad 0, 0, 0, 0, 0
.LpageCacheReads:
    .word 0
.LpageComputeCount:
    .word 0
