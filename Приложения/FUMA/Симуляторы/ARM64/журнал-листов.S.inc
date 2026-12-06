// Восьмисекторный диск: событие, исходный снимок, шесть новых снимков.
// Снимок: три u64 (индекс, число листов, видимость), затем восемь
// записей по 61 байту (длина u8 и 60 байт строки). Пустые записи нулевые.
    .p2align 2
.LreplaySheetTransition:
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x19, .Lsector
    ldp x23, x24, [x19] // Клавиша и признак нажатия.
    cmp x23, #255
    b.hi .Lfailure
    cmp x24, #1
    b.hi .Lfailure
    add x20, x19, #1024
    add x25, x19, #4096
    mov x21, #2
.LsheetFindFree:
    cmp x20, x25
    b.hs .Lfailure
    ldr x10, [x20, #8]
    cbz x10, .LsheetCheckTail
    add x20, x20, #512
    add x21, x21, #1
    b .LsheetFindFree
.LsheetCheckTail:
    mov x10, x20
.LsheetTailWord:
    ldr x11, [x10], #8
    cbnz x11, .Lfailure
    cmp x10, x25
    b.lo .LsheetTailWord

    sub x20, x20, #512
    ldp x0, x1, [x20]
    ldr x2, [x20, #16]
    cmp x1, #8
    b.hi .Lfailure
    cmp x0, x1 // Также отклоняет снимок с нулевым числом листов.
    b.hs .Lfailure
    cmp x2, #1
    b.hi .Lfailure
    add x10, x20, #24
    mov x11, x1
.LsheetCheckRecord:
    ldrb w12, [x10]
    cmp w12, #60
    b.hi .Lfailure
    add x10, x10, #61
    subs x11, x11, #1
    b.ne .LsheetCheckRecord
    // Свободные записи должны быть пустыми, включая добавляемый лист.
    add x11, x20, #512
.LsheetCheckFreeRecord:
    cmp x10, x11
    b.hs .LsheetRestored
    ldrb w12, [x10], #1
    cbnz w12, .Lfailure
    b .LsheetCheckFreeRecord
.LsheetRestored:
    mov x3, x23
    mov x4, x24
    bl .LsheetTransition
    cmp x1, #8
    b.hi .Lfailure
    stp x0, x1, [x19]
    str x2, [x19, #16]
    add x10, x20, #24
    add x11, x19, #24
    add x12, x19, #512
.LsheetCopyRecord:
    ldr x13, [x10], #8
    str x13, [x11], #8
    cmp x11, x12
    b.lo .LsheetCopyRecord
    mov x0, x21
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
#ifdef FUMA_A64_SHEET_DISPLAY
    mov x6, #1
    b .LselectVirtioPCI
#else
    b .Lstop
#endif

    .include FUMA_A64_SHEET_CODE
