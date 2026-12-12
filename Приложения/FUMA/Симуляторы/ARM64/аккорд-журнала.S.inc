// Последняя запись снимка в этом режиме хранит состояние аккорда.
// u8 count/command/letter/mask, затем до двух событий по четыре байта.
// Следующий байт хранит позицию каретки плюс один. Ноль означает старый снимок.
.set SHEET_LIMIT, 7
.set CHORD_OFFSET, 456 // Следующая 8-байтовая граница после строк.

    .p2align 2
.LapplySheetChord:
#ifndef FUMA_A64_UNIX_REPLAY
    adr x9, .LsheetChordStackEnd
    mov sp, x9
#endif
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
#ifdef FUMA_A64_UNIX_REPLAY
    mov x10, x27
#else
    adr x10, .LhidJournal
#endif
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
    mov w17, #1
    bl .LinsertSheetUTF8
.LsheetChordDone:
    ldr x30, [sp, #16]
    add sp, sp, #32
    ret

#ifdef FUMA_A64_MIXED_JOURNAL
// x0 — скаляр Unicode. w9 — байты UTF-8 от младшего к старшему, w17 — длина.
.LinsertWindowScalar:
    mov x10, #0x110000
    cmp x0, x10
    b.hs .Lfailure
    sub w10, w0, #0xd000
    sub w10, w10, #0x800
    cmp w10, #0x800
    b.lo .Lfailure // Суррогаты.
    cmp w0, #0x20
    b.lo .Lfailure
    sub w10, w0, #0x7f
    cmp w10, #0x21
    b.lo .Lfailure // DEL и C1.
    mov w9, w0
    mov w17, #1
    cmp w0, #0x80
    b.lo .LinsertSheetUTF8
    mov w17, #2
    mov w10, #0xc0
    cmp w0, #0x800
    b.lo .LscalarTail
    mov w17, #3
    mov w10, #0xe0
    cmp w0, #0x10000
    b.lo .LscalarTail
    mov w17, #4
    mov w10, #0xf0
.LscalarTail:
    mov w11, w17
    mov w9, #0
.LscalarByte:
    and w12, w0, #0x3f
    orr w12, w12, #0x80
    lsl w9, w9, #8
    orr w9, w9, w12
    lsr w0, w0, #6
    sub w11, w11, #1
    cmp w11, #1
    b.hi .LscalarByte
    lsl w9, w9, #8
    orr w9, w9, w10
    orr w9, w9, w0
#endif
.LinsertSheetUTF8:
    add x22, x19, #CHORD_OFFSET
    ldr x10, [x19]
    mov x11, #61
    add x12, x19, #24
    madd x12, x10, x11, x12
    ldrb w10, [x12]
    add w15, w10, w17
    cmp w15, #60
    b.ls .LsheetLengthAccepted
#ifdef FUMA_A64_MIXED_JOURNAL
    cmp w15, #SHEET_EXTENDED_LIMIT
    b.hi .Lfailure
    ldr x10, [x19, #8]
    cmp x10, #1
    b.ne .Lfailure
#ifdef FUMA_A64_UNIX_REPLAY
    mov x10, x27
#else
    adr x10, .LhidJournal
#endif
    ldrb w10, [x10, #7]
    cmp w10, #'2'
    b.ne .Lfailure
    mov w10, #1
    strb w10, [x19, #SHEET_EXTENDED_OFFSET]
    ldrb w10, [x12]
#else
    b .Lfailure
#endif
.LsheetLengthAccepted:
    ldrb w11, [x22, #12]
    subs w11, w11, #1
    csel w11, w10, w11, lo // Снимки без каретки вставляют в конец.
    cmp w11, w10
    b.hi .Lfailure
    add x13, x12, #1
    b.eq .LsheetChordWriteUTF8
    ldrb w14, [x13, x11]
    and w14, w14, #0xc0
    cmp w14, #0x80 // Нельзя разрывать многобайтовый символ UTF-8.
    b.eq .Lfailure
    mov w14, w10
.LsheetChordMoveSuffix:
    sub w15, w14, #1
    ldrb w16, [x13, x15]
    add w15, w15, w17
    strb w16, [x13, x15]
    sub w15, w15, w17
    mov w14, w15
    cmp w14, w11
    b.hi .LsheetChordMoveSuffix
.LsheetChordWriteUTF8:
    add w10, w10, w17
    strb w10, [x12]
    add x13, x13, x11
    add w11, w11, w17
    add w11, w11, #1 // Каретка после вставки в формате «позиция + 1».
    strb w11, [x22, #12]
.LsheetChordWriteByte:
    strb w9, [x13], #1
    lsr w9, w9, #8
    subs w17, w17, #1
    b.ne .LsheetChordWriteByte
#ifdef FUMA_A64_MIXED_JOURNAL
#ifdef FUMA_A64_UNIX_REPLAY
    mov x10, x27
#else
    adr x10, .LhidJournal
#endif
    ldrb w10, [x10, #7]
    cmp w10, #'2'
    b.ne .LsheetInputInserted
    mov x10, #1
    str x10, [x19, #16]
.LsheetInputInserted:
#endif
    ret

#ifdef FUMA_A64_MIXED_JOURNAL
// x0 — смещение UTF-8 в текущем видимом листе.
.LpositionWindowCaret:
    ldr x9, [x19, #16]
    cbz x9, .Lfailure
    ldr x9, [x19]
    mov x10, #61
    add x13, x19, #24
    madd x13, x9, x10, x13
    ldrb w10, [x13], #1
    cmp x0, x10
    b.hi .Lfailure
    b.eq .LpositionStore
    ldrb w9, [x13, x0]
    and w9, w9, #0xc0
    cmp w9, #0x80
    b.eq .Lfailure
.LpositionStore:
    add w0, w0, #1
    strb w0, [x19, #(CHORD_OFFSET + 12)]
    ret

// w12 — HID Right (79) либо Left (80).
.LmoveWindowScalar:
    ldr x9, [x19, #16]
    cbz x9, .LmoveDone
    ldr x9, [x19]
    mov x10, #61
    add x13, x19, #24
    madd x13, x9, x10, x13
    ldrb w10, [x13], #1
    add x22, x19, #CHORD_OFFSET
    ldrb w11, [x22, #12]
    subs w11, w11, #1
    csel w11, w10, w11, lo
    cmp w11, w10
    b.hi .Lfailure
    cmp w12, #79
    b.eq .LmoveRight
    cbz w11, .LmoveDone
.LmoveLeftByte:
    cbz w11, .Lfailure
    sub w11, w11, #1
    ldrb w9, [x13, w11, uxtw]
    and w9, w9, #0xc0
    cmp w9, #0x80
    b.eq .LmoveLeftByte
    b .LmoveStore
.LmoveRight:
    cmp w11, w10
    b.eq .LmoveDone
.LmoveRightByte:
    add w11, w11, #1
    cmp w11, w10
    b.eq .LmoveStore
    ldrb w9, [x13, w11, uxtw]
    and w9, w9, #0xc0
    cmp w9, #0x80
    b.eq .LmoveRightByte
.LmoveStore:
    add w11, w11, #1
    strb w11, [x22, #12]
.LmoveDone:
    ret

// Удалить один скаляр перед байтовой кареткой в видимом листе.
.LdeleteWindowScalar:
    ldr x9, [x19, #16]
    cbz x9, .LdeleteDone
    ldr x9, [x19]
    mov x10, #61
    add x12, x19, #24
    madd x12, x9, x10, x12
    ldrb w10, [x12]
    add x13, x12, #1
    add x22, x19, #CHORD_OFFSET
    ldrb w11, [x22, #12]
    subs w11, w11, #1
    csel w11, w10, w11, lo
    cmp w11, w10
    b.hi .Lfailure
    cbz w11, .LdeleteDone
    b.eq .LdeleteFindStart
    ldrb w15, [x13, w11, uxtw]
    and w15, w15, #0xc0
    cmp w15, #0x80
    b.eq .Lfailure
.LdeleteFindStart:
    mov w14, w11
.LdeletePreviousByte:
    cbz w14, .Lfailure
    sub w14, w14, #1
    ldrb w15, [x13, w14, uxtw]
    and w15, w15, #0xc0
    cmp w15, #0x80
    b.eq .LdeletePreviousByte
    sub w16, w11, w14
    add w15, w14, #1
    strb w15, [x22, #12]
.LdeleteMoveSuffix:
    cmp w11, w10
    b.hs .LdeleteZeroSuffix
    ldrb w15, [x13, w11, uxtw]
    strb w15, [x13, w14, uxtw]
    add w11, w11, #1
    add w14, w14, #1
    b .LdeleteMoveSuffix
.LdeleteZeroSuffix:
    strb wzr, [x13, w14, uxtw]
    add w14, w14, #1
    cmp w14, w10
    b.lo .LdeleteZeroSuffix
    sub w10, w10, w16
    strb w10, [x12]
.LdeleteDone:
    ret
// w14 — начало, w11 — конец удаляемого диапазона.
.LdeleteWindowRange:
    ldr x9, [x19, #16]
    cbz x9, .Lfailure
    ldr x9, [x19]
    mov x10, #61
    add x12, x19, #24
    madd x12, x9, x10, x12
    ldrb w10, [x12]
    cmp w11, w10
    b.hi .Lfailure
    cmp w14, w11
    b.hs .Lfailure
    add x13, x12, #1
    ldrb w15, [x13, w14, uxtw]
    and w15, w15, #0xc0
    cmp w15, #0x80
    b.eq .Lfailure
    cmp w11, w10
    b.eq .LdeleteRangeStore
    ldrb w15, [x13, w11, uxtw]
    and w15, w15, #0xc0
    cmp w15, #0x80
    b.eq .Lfailure
.LdeleteRangeStore:
    add x22, x19, #CHORD_OFFSET
    sub w16, w11, w14
    add w15, w14, #1
    strb w15, [x22, #12]
    b .LdeleteMoveSuffix
#endif

#ifndef FUMA_A64_UNIX_REPLAY
    .balign 16
    .zero 4096
.LsheetChordStackEnd:
#endif
