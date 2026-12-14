// x0 — первый сектор, x1 — кадр, w2 — CRC всех байтов из каталога.
.LpageFetch:
    mov x25, x30
    mov x22, x1
    mov w23, w2
    mov x15, x0
    mov x4, #page_bytes
    mov x5, #0xaaaaaaaaaaaaaaaa
1:  subs x4, x4, #8
    str x5, [x22, x4]
    b.ne 1b

#ifdef FUMA_TEST_PAGE_SKIP_READ
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    cmp w12, #(1 + 3 * page_sectors)
    b.eq .LpageCheckFetch
#endif
    mov x14, #0
.LpageFetchSector:
    adr x10, .Lrequest
    str wzr, [x10]
    add x0, x15, x14
    str x0, [x10, #8]
    adr x10, .Ldesc
    adr x11, .LpageInput
    str x11, [x10, #16]
    mov w11, #512
    str w11, [x10, #24]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    mov x9, x27
    mov x16, x28
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    mov w13, #513
    bl .LsubmitBlock
#ifdef FUMA_PAGE_HISTORY_DISK
    cbnz w0, .LpageFetchBad
#else
    cbnz w0, .Lfailure
#endif
    adr x0, .LpageInput
    add x1, x22, x14, lsl #9
    mov x2, #32
    bl .LpageCopyChunks
    add x14, x14, #1
    cmp x14, #page_sectors
    b.lo .LpageFetchSector
.LpageCheckFetch:
    mov x0, x22
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    cmp w0, w23
#ifdef FUMA_SESSION_PAGE
    b.ne 8f
    ret x25
    // Отказ при загрузке страницы сеанса. Не устанавливаем дескриптор.
8:  adr x10, .LsessionCRC
.LsessionReject:
    adr x1, .LpageInput
    ldr x10, [x10]
    str x10, [x1]
    stp w23, w0, [x1, #8]
    mov x10, #16
7:  str xzr, [x1, x10]
    add x10, x10, #8
    cmp x10, #512
    b.lo 7b
    mov x0, #4
    mov w2, #512
    bl .LpageWrite
    b .Lstop
    .balign 8
.LsessionCRC:
    .ascii "FUMCRC01"
#elif defined(FUMA_PAGE_HISTORY_DISK)
    b.ne .LpageFetchBad
    mov w0, #0
    ret x25
.LpageFetchBad:
    mov w0, #1
#else
    b.ne .Lfailure
#endif
    ret x25
