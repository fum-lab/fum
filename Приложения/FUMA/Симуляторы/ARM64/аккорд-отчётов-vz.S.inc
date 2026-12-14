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
#ifdef FUMA_MEDIA_EDITOR
    cmp x9, #6
    b.eq .LmediaReturn
#endif
    cmp x9, #2
    b.eq .LwindowChordScalar
    cmp x9, #3
    b.eq .LwindowChordCaret
    cmp x9, #4
    b.eq .LwindowChordDeleteRange
#ifdef FUMA_A64_EDITOR_GRAPHEMES
    cmp x9, #5
    b.eq .LwindowChordGrapheme
#endif
    cmp x9, #1
    b.ne .Lfailure
#ifdef FUMA_A64_EDITOR_GRAPHEMES
    cbnz w24, .LwindowChordCanvas
    adr x9, .LfreshGraphemeInput
    ldrb w9, [x9]
    cbz w9, .LwindowChordCanvas
    ldr x9, [x19, #16]
    cbnz x9, .LwindowChordClick
.LwindowChordCanvas:
#endif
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
#ifdef FUMA_A64_EDITOR_GRAPHEMES
// Запрос 5 допустим только из живого пакета. В историю попадает
// уже вычисленный переход 3/4 либо пустой отчёт.
.LwindowChordGrapheme:
    cbnz w24, .Lfailure
    adr x9, .LfreshGraphemeInput
    ldrb w9, [x9]
    cbz w9, .Lfailure
    ldr x0, [x20], #8
    cmp x0, #42
    b.eq .LwindowGraphemeUsageValid
    sub x9, x0, #79
    cmp x9, #1
    b.hi .Lfailure
    b .LwindowGraphemeUsageValid
.LwindowChordClick:
    mov w23, #0
    ldp w14, w15, [x20], #8
    b .LwindowGraphemePrepare
.LwindowGraphemeUsageValid:
    mov w23, w0
.LwindowGraphemePrepare:
    stp xzr, xzr, [x20, #-16]
    ldr x9, [x19, #16]
    cbz x9, .LwindowChordNext
    ldr x9, [x19]
    mov x10, #61
    add x1, x19, #24
    madd x1, x9, x10, x1
    ldrb w2, [x1], #1
    ldrb w3, [x19, #468] // Каретка снимка FUMAINP2.
    subs w3, w3, #1
    csel w3, w2, w3, lo
    mov x11, sp
    adrp x10, .LeditorGraphemeStackEnd
    add x10, x10, :lo12:.LeditorGraphemeStackEnd
    sub sp, x10, #80
    str x11, [sp, #64]
    stp w14, w15, [sp, #72]
    mov x4, sp
    str w3, [sp, #12]
    adrp x0, .LeditorGCB
    add x0, x0, :lo12:.LeditorGCB
    adrp x9, .LeditorGCBEnd
    add x9, x9, :lo12:.LeditorGCBEnd
    stp x0, x9, [sp, #16]
    adrp x0, .LeditorInCB
    add x0, x0, :lo12:.LeditorInCB
    adrp x9, .LeditorInCBEnd
    add x9, x9, :lo12:.LeditorInCBEnd
    stp x0, x9, [sp, #32]
    adrp x0, .LeditorEmoji
    add x0, x0, :lo12:.LeditorEmoji
    adrp x9, .LeditorEmojiEnd
    add x9, x9, :lo12:.LeditorEmojiEnd
    stp x0, x9, [sp, #48]
    add x0, sp, #16
    cbnz w23, .LwindowGraphemeKeyCall
    ldp w3, w4, [sp, #72]
    mov x5, sp
    bl fuma_editor_click
    b .LwindowGraphemeReturn
.LwindowGraphemeKeyCall:
    bl fuma_editor_grapheme_bounds
.LwindowGraphemeReturn:
    ldp w14, w10, [sp]
    ldp w11, w13, [sp, #8]
    ldr x9, [sp, #64]
    mov sp, x9
    cbnz w0, .Lfailure
    cbz w23, .LwindowGraphemePoint
    cmp w23, #42
    b.eq .LwindowGraphemeDelete
    cmp w23, #79
    csel w14, w10, w14, eq
.LwindowGraphemePoint:
    mov w0, w14
    mov x9, #3
    stp x9, x0, [x20, #-16]
    bl .LpositionWindowCaret
    b .LwindowChordNext
.LwindowGraphemeDelete:
    cbz w13, .LwindowChordNext
    mov x9, #4
    str x9, [x20, #-16]
    stp w14, w11, [x20, #-8]
    bl .LdeleteWindowRange
    b .LwindowChordNext

    .pushsection .rodata.editor_ucd,"a",@progbits
.LeditorGCB:
    .incbin FUMA_EDITOR_GCB
.LeditorGCBEnd:
.LeditorInCB:
    .incbin FUMA_EDITOR_INCB
.LeditorInCBEnd:
.LeditorEmoji:
    .incbin FUMA_EDITOR_EMOJI
.LeditorEmojiEnd:
    .popsection
    .pushsection .bss.editor_graphemes,"aw",@nobits
    .balign 16
    .zero 65536
.LeditorGraphemeStackEnd:
    .popsection
#endif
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
#ifdef FUMA_MEDIA_EDITOR
.LmediaReturn:
    cbnz w24, .Lfailure
    ldr x9, [x20], #8
    cmp x9, #255
    b.hi .Lstop
    ldp x0, x1, [x19]
    ldr x2, [x19, #16]
    ldrb w10, [x19, #SHEET_EXTENDED_OFFSET]
    cmp x1, #CANVAS_SHEET_LIMIT
    cset w11, hs
    orr w10, w10, w11
    add x9, x9, x10, lsl #8
    adr x10, .LmediaReturnAction
    ldrb w9, [x10, x9]
    // 0 — отказ, 1 — строка, 2 — лист, 3 — лист в новой группе.
    cbz w9, .Lstop
    cmp w9, #2
    b.eq .LmediaAddSheet
    b.hi .LmediaRollSheets
    mov w9, #10
    mov w17, #1
    bl .LinsertSheetUTF8
    b .LwindowChordNext
.LmediaRollSheets:
    // Предыдущий снимок уже опубликован в журнале. Начинаем следующую группу.
    add x9, x19, #24
    add x10, x19, #456 // Начало аккорда
1:  str xzr, [x9], #8
    cmp x9, x10
    b.lo 1b
    strb wzr, [x19, #SHEET_EXTENDED_OFFSET]
    mov x1, #0
.LmediaAddSheet:
    mov x3, #40
    mov x4, #1
    bl .LsheetTransition
    stp x0, x1, [x19]
    str x2, [x19, #16]
    mov w9, #1
    strb w9, [x19, #SHEET_CARET_OFFSET]
    b .LwindowChordNext
#endif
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
