// Последняя запись снимка в этом режиме хранит состояние аккорда.
// u8 count/command/letter/mask, затем до двух событий по четыре байта.
// Следующий байт хранит позицию каретки плюс один. Ноль означает старый снимок.
.set SHEET_LIMIT, 7
.set CHORD_OFFSET, 456 // Следующая 8-байтовая граница после строк.

    .p2align 2
.LapplySheetChord:
    adr x9, .LsheetChordStackEnd
    mov sp, x9
    sub sp, sp, #32
    str x30, [sp, #16]
    add x22, x19, #CHORD_OFFSET
    ldrb w9, [x22]
    cmp w9, #2
    b.hi .Lfailure
    ldrb w9, [x22, #3]
    cmp w9, #7
    b.hi .Lfailure
    ldur w9, [x22]
    str w9, [sp]
    str w23, [sp, #4]
    mov x0, sp
    add x1, sp, #8
    bl .Lcompute

    // Выборка сохраняемых событий по той же маске, что возвращает граф.
    ldrb w9, [sp, #8]
    ldrb w10, [x22]
    mov w11, #1
    lsl w11, w11, w10
    sub w11, w11, #1
    orr w11, w11, #4
    bic w11, w9, w11
    cbnz w11, .Lfailure
    ldur w10, [x22, #4]
    ldur w11, [x22, #8]
    stp wzr, wzr, [x22, #4]
    add x12, x22, #4
    mov w13, #0
    tbz w9, #0, .LsheetChordSecond
    str w10, [x12], #4
    add w13, w13, #1
.LsheetChordSecond:
    tbz w9, #1, .LsheetChordCurrent
    str w11, [x12], #4
    add w13, w13, #1
.LsheetChordCurrent:
    tbz w9, #2, .LsheetChordStore
    cmp w13, #2
    b.hs .Lfailure
    str w23, [x12]
    add w13, w13, #1
.LsheetChordStore:
    strb w13, [x22]
    ldrb w9, [sp, #9]
    strb w9, [x22, #1]
    ldrb w9, [sp, #10]
    strb w9, [x22, #2]
    ldrb w9, [sp, #11]
    strb w9, [x22, #3]

    // Отложенные Space и Command не изменяют выбор листа.
    // Само текущее событие поступает к графу листов по биту 2.
    ldrb w9, [sp, #12]
    tbz w9, #2, .LsheetChordInsert
    ldp x0, x1, [x19]
    ldr x2, [x19, #16]
    and w3, w23, #255
    ubfx w4, w23, #16, #8
    cmp w4, #1
    cset w4, eq
#ifdef FUMA_A64_MIXED_JOURNAL
    cmp w3, #40
    b.ne .LsheetChordLegacyLimit
    cbz w4, .LsheetChordLegacyLimit
    adr x10, .LhidJournal
    ldrb w10, [x10, #7]
    cmp w10, #'2'
    b.ne .LsheetChordLegacyLimit
    mov w9, #10
    b .LsheetChordInsertByte
.LsheetChordLegacyLimit:
    // В старом журнале на пределе листов Enter оставляет текущий снимок.
    cmp x1, #SHEET_LIMIT
    b.lo .LsheetChordTransition
    cmp w3, #40
    b.ne .LsheetChordTransition
    cbnz w4, .LsheetChordInsert
.LsheetChordTransition:
#endif
    bl .LsheetTransition
    cmp x1, #SHEET_LIMIT
    b.hi .Lfailure
    ldr x10, [x19]
    cmp x0, x10
    b.eq .LsheetChordKeepCaret
    mov w10, #1 // Каретка нового пустого листа.
    strb w10, [x22, #12]
.LsheetChordKeepCaret:
    stp x0, x1, [x19]
    str x2, [x19, #16]
.LsheetChordInsert:
    ldrb w9, [sp, #13]
    cbz w9, .LsheetChordDone
.LsheetChordInsertByte:
    cmp w9, #10
    b.ne .Lfailure
    ldr x10, [x19]
    mov x11, #61
    add x12, x19, #24
    madd x12, x10, x11, x12
    ldrb w10, [x12]
    cmp w10, #60
    b.hs .Lfailure
    ldrb w11, [x22, #12]
    subs w11, w11, #1
    csel w11, w10, w11, lo // Снимки без каретки вставляют в конец.
    cmp w11, w10
    b.hi .Lfailure
    add x13, x12, #1
    b.eq .LsheetChordWriteLF
    ldrb w14, [x13, x11]
    and w14, w14, #0xc0
    cmp w14, #0x80 // Нельзя разрывать многобайтовый символ UTF-8.
    b.eq .Lfailure
    mov w14, w10
.LsheetChordMoveSuffix:
    sub w15, w14, #1
    ldrb w16, [x13, x15]
    strb w16, [x13, x14]
    mov w14, w15
    cmp w14, w11
    b.hi .LsheetChordMoveSuffix
.LsheetChordWriteLF:
    strb w9, [x13, x11]
    add w10, w10, #1
    strb w10, [x12]
    add w11, w11, #2 // Каретка сразу после LF в формате «позиция + 1».
    strb w11, [x22, #12]
#ifdef FUMA_A64_MIXED_JOURNAL
    adr x10, .LhidJournal
    ldrb w10, [x10, #7]
    cmp w10, #'2'
    b.ne .LsheetChordDone
    mov x10, #1
    str x10, [x19, #16]
#endif
.LsheetChordDone:
    ldr x30, [sp, #16]
    add sp, sp, #32
    ret

    .balign 16
    .zero 4096
.LsheetChordStackEnd:
