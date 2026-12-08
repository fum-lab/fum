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
    mov x0, #86
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .LpageCacheUnavailable
    adr x0, .LpageInput
    ldp x10, x11, [x0]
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
.LpageCacheMagic:
    .ascii "FUMPGC02"
.LpageCacheRegisters:
    .quad 0, 0, 0, 0, 0
.LpageCacheReads:
    .word 0
.LpageComputeCount:
    .word 0
