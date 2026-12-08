// Два выделенных сектора стенда после истории в секторах 56–79.
    .set page_mismatch_first, 80
    .set page_mismatch_end, 82

.LpagePersistMismatch:
    // Не публикуем кадр. Подтверждаем недоступность адреса перед записью.
    ldr x10, =page_address
    at S1E1R, x10
    isb
    mrs x10, PAR_EL1
    tbz x10, #0, .Lfailure
    adr x10, .LpageMismatchReceipt
    stp x11, x12, [x10, #24]
    str x13, [x10, #40]
    adr x12, .Lsector
    ldr x12, [x12, #32]
    str x12, [x10, #8]
    ldr x12, =page_address
    str x12, [x10, #16]
    mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LpageMismatchReceipt
    str w0, [x10, #48]
    adr x10, .LpageJournalReference
    ldr x0, [x10]
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LpageMismatchReceipt
    str w0, [x10, #52]
    mov x0, x10
    mov w1, #508
    bl .Lcrc32Bytes
    adr x10, .LpageMismatchReceipt
    str w0, [x10, #508]
    dsb sy
    msr SCTLR_EL1, x24
    isb
    mov x20, #page_mismatch_first
.LpageMismatchSlot:
    mov x0, x20
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x0, .LpageInput
    ldr x10, [x0]
    cbz x10, .LpageCheckEmptySlot
    ldr x11, .LpageMismatchReceipt
    cmp x10, x11
    b.ne .Lfailure
    mov w1, #508
    bl .Lcrc32Bytes
    adr x10, .LpageInput
    ldr w11, [x10, #508]
    cmp w0, w11
    b.ne .Lfailure
    add x20, x20, #1
    cmp x20, #page_mismatch_end
    b.lo .LpageMismatchSlot
    b .Lfailure
.LpageCheckEmptySlot:
    mov x11, #512
.LpageEmptyByte:
    subs x11, x11, #8
    ldr x12, [x0, x11]
    cbnz x12, .Lfailure
    b.ne .LpageEmptyByte
    mov x0, x20
    adr x1, .LpageMismatchReceipt
    mov w2, #512
    bl .LpageWrite
    b .Lfailure

    .balign 16
.LpageMismatchReceipt:
    .ascii "FUMMIS01"
    .space 504, 0
