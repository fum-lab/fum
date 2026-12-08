// Вход из разбора истории: x8 — база, x9 — заголовок,
// x12 — смещение представления, x14 — виртуальный адрес.
.LpageView:
    ldr x11, =page_address
    cmp x14, x11
    b.ne .Lfailure
    ldp w20, w21, [x9, #16]
    cbz w20, .Lfailure
    cmp w20, #16
    b.hi .Lfailure
    mov x11, #24
    madd x13, x20, x11, x12
    add x13, x13, #24
    adr x11, .LpageHistoryHeader
    ldr x11, [x11, #8]
    cmp x13, x11
    b.hi .Lfailure
    adr x11, .LpageViewChecksum
    str w21, [x11]
    add x9, x9, #24
    mov x22, #0
.LpageViewRange:
    ldp x4, x5, [x9], #16 // Адрес неизменяемого результата и смещение в странице.
    ldr x6, [x9], #8
    tst x4, #7
    b.ne .Lfailure
    adds x7, x4, #40
    b.cs .Lfailure
    cmp x7, x12
    b.hi .Lfailure
    add x7, x8, x4
    ldr x10, [x7]
    ldr x11, .LpageHistoryMagic
    cmp x10, x11
    b.ne .Lfailure
    ldr x7, [x7, #32]
    adds x10, x7, #page_bytes
    b.cs .Lfailure
    cmp x10, x4
    b.hi .Lfailure
    cbz x6, .Lfailure
    adds x10, x5, x6
    b.cs .Lfailure
    cmp x10, #page_bytes
    b.hi .Lfailure
    add x10, x22, x6
    cmp x10, #page_bytes
    b.hi .Lfailure
    add x7, x8, x7
    add x7, x7, x5
    add x11, x19, x22
    mov x22, x10
.LpageViewCopy:
    ldrb w10, [x7], #1
    strb w10, [x11], #1
    subs x6, x6, #1
    b.ne .LpageViewCopy
    subs w20, w20, #1
    b.ne .LpageViewRange
    cmp x22, #page_bytes
    b.ne .Lfailure
    adr x10, .LpageLazyState
    mov w11, #page_sectors
    str w11, [x10]
    ret x26

    .balign 8
.LpageViewMagic:
    .ascii "FUMVIE01"
.LpageViewChecksum:
    .word 0
