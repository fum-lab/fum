// Основание воспроизведения — отпущенные клавиши. Профиль поддерживает
// один изменившийся бит за отчёт и до двух обычных клавиш.
    .p2align 2
.LapplyWindowChordJournal:
#ifdef FUMA_A64_MIXED_JOURNAL
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x28
#else
    adr x9, .LwindowInputState
#endif
    str x30, [x9]
#else
    mov x25, x30
#endif
#ifdef FUMA_A64_UNIX_REPLAY
    mov x20, x27
#else
    adr x20, .LhidJournal
#endif
    ldr x26, [x20, #8]
    add x20, x20, #16
    add x26, x20, x26, lsl #HID_JOURNAL_SHIFT
#ifdef FUMA_A64_MIXED_JOURNAL
#ifndef FUMA_A64_UNIX_REPLAY
    adr x9, .LinputAppliedCount
    ldr x9, [x9]
    add x20, x20, x9, lsl #HID_JOURNAL_SHIFT
#endif
#endif
    mov w24, #0
    cmp x20, x26
    b.eq .LwindowChordDone
.LwindowChordReport:
#ifdef FUMA_A64_MIXED_JOURNAL
    ldr x9, [x20], #8
    cbz x9, .LwindowChordKeyboard
    cmp x9, #2
    b.eq .LwindowChordScalar
    cmp x9, #3
    b.eq .LwindowChordCaret
    cmp x9, #4
    b.eq .LwindowChordDeleteRange
    cmp x9, #1
    b.ne .Lfailure
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x28
#else
    adr x9, .LwindowInputState
#endif
    str x24, [x9, #8]
    ldp w23, w24, [x20], #8
    bl .LapplyCanvasSelection
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x28
#else
    adr x9, .LwindowInputState
#endif
    ldr x24, [x9, #8]
    b .LwindowChordNext
// Адрес байта из адаптера раскладки. Сам переход фиксирует FUMOS.
.LwindowChordCaret:
    cbnz w24, .Lfailure
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x27
#else
    adr x9, .LhidJournal
#endif
    ldrb w9, [x9, #7]
    cmp w9, #'2'
    b.ne .Lfailure
    ldr x0, [x20], #8
    bl .LpositionWindowCaret
    b .LwindowChordNext
// Две границы UTF-8 вычисляются закреплённым графом сегментации.
.LwindowChordDeleteRange:
    cbnz w24, .Lfailure
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x27
#else
    adr x9, .LhidJournal
#endif
    ldrb w9, [x9, #7]
    cmp w9, #'2'
    b.ne .Lfailure
    ldp w14, w11, [x20], #8
    bl .LdeleteWindowRange
    b .LwindowChordNext
.LwindowChordScalar:
    cbnz w24, .Lfailure // Символ не входит в незавершённый аккорд.
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x27
#else
    adr x9, .LhidJournal
#endif
    ldrb w9, [x9, #7]
    cmp w9, #'2'
    b.ne .Lfailure
    ldr x0, [x20], #8
    bl .LinsertWindowScalar
    b .LwindowChordNext
.LwindowChordKeyboard:
#endif
    ldr w9, [x20]
    ldr w10, [x20, #4]
    cbnz w10, .Lfailure
    add x20, x20, #8
    tst w9, #0xff00
    b.ne .Lfailure
    and w10, w9, #255
    cbz w10, .LwindowChordModifierReady
    cmp w10, #8
    b.ne .Lfailure
    mov w10, #2 // Левый Command занимает бит 1 маски событий.
.LwindowChordModifierReady:
    ubfx w0, w9, #16, #8
    bl .LwindowChordKeyBit
    orr w10, w10, w0
    lsr w0, w9, #24
    bl .LwindowChordKeyBit
    tst w10, w0
    b.ne .Lfailure
    orr w10, w10, w0
    eor w11, w24, w10
    cbz w11, .LwindowChordNext
    sub w12, w11, #1
    tst w11, w12
    b.ne .Lfailure
    rbit w12, w11
    clz w12, w12
    adr x13, .LwindowChordUsages
    ldrb w23, [x13, w12, uxtw]
    mov w12, #1 // вниз
    mov w13, #2 // вверх
    tst w10, w11
    csel w12, w12, w13, ne
    orr w23, w23, w12, lsl #16
    and w12, w10, #2
    orr w23, w23, w12, lsl #10
    and w12, w23, #255
    cmp w12, #13 // Символ j в латинице.
    b.ne .LwindowChordApply
    movz w12, #(106 << 8), lsl #16
    orr w23, w23, w12
.LwindowChordApply:
    mov w24, w10
#ifdef FUMA_A64_MIXED_JOURNAL
    and w12, w23, #255
    cmp w12, #42
    b.eq .LwindowChordEdit
    sub w13, w12, #79
    cmp w13, #1
    b.hi .LwindowChordApplyGraph
.LwindowChordEdit:
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x27
#else
    adr x9, .LhidJournal
#endif
    ldrb w9, [x9, #7]
    cmp w9, #'2'
    b.ne .Lfailure
    // Правка только одиночным нажатием: bit 5, 6 или 7.
    cmp w24, #32
    b.lo .LwindowChordNext
    sub w13, w24, #1
    tst w24, w13
    b.ne .LwindowChordNext
    cmp w12, #42
    b.ne .LwindowChordMoveCaret
    bl .LdeleteWindowScalar
    b .LwindowChordNext
.LwindowChordMoveCaret:
    bl .LmoveWindowScalar
    b .LwindowChordNext
.LwindowChordApplyGraph:
#endif
    bl .LapplySheetChord
.LwindowChordNext:
    cmp x20, x26
    b.lo .LwindowChordReport
.LwindowChordDone:
    cbnz w24, .Lfailure
#ifdef FUMA_A64_MIXED_JOURNAL
#ifdef FUMA_A64_UNIX_REPLAY
    mov x9, x28
#else
    adr x9, .LwindowInputState
#endif
    ldr x30, [x9]
    ret
#else
    ret x25
#endif

.LwindowChordKeyBit:
    cbz w0, .LwindowChordKeyDone
    cmp w0, #227 // Command приходит только в байте модификаторов.
    b.eq .Lfailure
    adr x2, .LwindowChordUsages
    adr x5, .LwindowChordUsagesEnd
    mov w3, #1
.LwindowChordSearch:
    ldrb w4, [x2], #1
    cmp w4, w0
    b.eq .LwindowChordKeyFound
    lsl w3, w3, #1
    cmp x2, x5
    b.lo .LwindowChordSearch
    b .Lfailure
.LwindowChordKeyFound:
    mov w0, w3
.LwindowChordKeyDone:
    ret

.LwindowChordUsages:
    .byte 44,227,13,40,41
#ifdef FUMA_A64_MIXED_JOURNAL
    .byte 42,79,80
#endif
.LwindowChordUsagesEnd:
    .p2align 2

#if defined(FUMA_A64_MIXED_JOURNAL) && !defined(FUMA_A64_UNIX_REPLAY)
    .balign 8
.LwindowInputState:
    .zero 16
#endif
