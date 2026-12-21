#include "разметка-холста.h"

// Отображение строк UTF-8 из снимка журнала.
.LdrawSheetSnapshot:
#ifdef FUMA_MEDIA_EDITOR
    adr x10, .LgpuPixels
    add x10, x10, #441, lsl #12
    mov w11, #24000
.LclearCoverage:
    stp xzr, xzr, [x10], #16
    subs w11, w11, #1
    b.ne .LclearCoverage
#endif
    mov x5, x30
    adr x6, .Lsector
    ldr x7, [x6, #16]
    movz w14, #0xfafa
    movk w14, #0xfa, lsl #16
    cbnz x7, .LsheetFillBackground
    movz w14, #0x2635
    movk w14, #0x18, lsl #16
.LsheetFillBackground:
    adr x10, .LgpuPixels
    mov w11, #GPU_FRAME_HEIGHT
.LsheetBackgroundRow:
    mov w12, #GPU_FRAME_WIDTH
.LsheetBackgroundPixel:
    str w14, [x10], #4
    subs w12, w12, #1
    b.ne .LsheetBackgroundPixel
    subs w11, w11, #1
    b.ne .LsheetBackgroundRow
    cbnz x7, .LdrawCurrentSheet

    ldr x7, [x6, #8]
#ifdef FUMA_A64_CANVAS_JOURNAL
    ldrb w24, [x6, #CANVAS_SELECTION_OFFSET]
    mov w25, #1
#endif
    add x6, x6, #24
    mov w8, #CANVAS_CARD_Y
.LdrawHistoryCard:
    mov w10, #CANVAS_CARD_X
    mov w11, w8
    mov w12, #CANVAS_CARD_WIDTH
    mov w13, #CANVAS_CARD_HEIGHT
    movz w14, #0xe4ee
    movk w14, #0xdb, lsl #16
#ifdef FUMA_A64_CANVAS_JOURNAL
    movz w0, #0xcaff
    movk w0, #0x91, lsl #16
    cmp w24, w25
    csel w14, w0, w14, eq
    add w25, w25, #1
#endif
    bl .LfillSheetRectangle
    mov x3, x6
    mov w10, #72
    add w11, w8, #12
    mov w23, #1 // Карточка показывает первую строку.
    bl .LdrawSheetString
    add x6, x6, #61
    add w8, w8, #CANVAS_CARD_STEP
    subs x7, x7, #1
    b.ne .LdrawHistoryCard
#ifdef FUMA_A64_CANVAS_JOURNAL
    mov w10, #CANVAS_CARD_X
    mov w11, #CANVAS_BUTTON_Y
    mov w12, #CANVAS_BUTTON_WIDTH
    mov w13, #CANVAS_BUTTON_HEIGHT
    movz w14, #0xbc9b
    movk w14, #0x40, lsl #16
    bl .LfillSheetRectangle
    adr x3, .LcanvasButtonLabel
    mov w10, #(CANVAS_CARD_X + 24)
    mov w11, #(CANVAS_BUTTON_Y + 12)
    mov w23, #1
    bl .LdrawSheetString
#endif
    ret x5

#ifdef FUMA_A64_CANVAS_JOURNAL
.LcanvasButtonLabel:
    .byte .LcanvasButtonLabelEnd - .LcanvasButtonLabel - 1
    .ascii "Следующий"
.LcanvasButtonLabelEnd:
    .p2align 2
#endif

#ifdef FUMA_A64_EDITOR_GRAPHEMES
.macro sheet_span label
    adrp x8, .Leditor\label
    add x8, x8, :lo12:.Leditor\label
    adrp x9, .Leditor\label\()End
    add x9, x9, :lo12:.Leditor\label\()End
    stp x8, x9, [x10], #16
.endm
.macro sheet_sources
    add x0, sp, #16
    mov x10, x0
    sheet_span GCB
    sheet_span InCB
    sheet_span Emoji
.endm
#endif
.LdrawCurrentSheet:
    ldr x7, [x6]
    add x6, x6, #24
    mov x10, #61
    madd x6, x7, x10, x6
#if defined(FUMA_A64_EDITOR_GRAPHEMES) && defined(FUMA_A64_MIXED_JOURNAL)
    mov x11, sp
    adrp x10, .LeditorGraphemeStackEnd
    add x10, x10, :lo12:.LeditorGraphemeStackEnd
    sub sp, x10, #80
    str x11, [sp]
    stp x5, x6, [sp, #64]
    sheet_sources
    mov x1, x6
    adr x2, .Lsector
    ldrb w2, [x2, #SHEET_CARET_OFFSET]
    bl fuma_sheet_forms
    ldp x5, x6, [sp, #64]
    ldr x11, [sp]
    mov sp, x11
    cmp x0, #0
    csel x6, x0, x6, ne
#endif
    mov x3, x6
    mov w10, #SHEET_TEXT_X
    mov w11, #SHEET_TEXT_Y
    mov w23, #((GPU_FRAME_HEIGHT - SHEET_TEXT_Y) / SHEET_TEXT_LINE_HEIGHT)
#if defined(FUMA_A64_EDITOR_GRAPHEMES) && defined(FUMA_A64_MIXED_JOURNAL)
    cbz x0, .LdrawPlainSheet
    adr x1, .LhidJournal
    ldrb w1, [x1, #7]
    cmp w1, #'2'
    b.ne .LdrawPlainSheet
    adr x1, .Lsector
    ldr x1, [x1, #8]
    cmp x1, #1
    b.ne .LdrawPlainSheet
    ldrb w16, [x6, #257]
    cbz w16, .LdrawPlainSheet
    add x16, x6, x16
    ldrb w9, [x6, #256]
    ldrb w12, [x3], #1
    add x9, x6, x9
    bl .LdrawTargetBytes
    adr x0, .Lsector
    b .LsheetCaretRecord
.LdrawPlainSheet:
#endif
    bl .LdrawSheetString
#ifdef FUMA_A64_MIXED_JOURNAL
    adr x0, .LhidJournal
    ldrb w9, [x0, #7]
    cmp w9, #'2'
    b.ne .LsheetDrawDone
    adr x0, .Lsector
    ldr x7, [x0, #8]
    cmp x7, #1
    b.ne .LsheetDrawDone

.LsheetCaretRecord:
    // Смещение хранится в байтах UTF-8 плюс один.
    ldrb w9, [x0, #SHEET_CARET_OFFSET]
#if defined(FUMA_A64_EDITOR_GRAPHEMES) && defined(FUMA_A64_MIXED_JOURNAL)
    add x8, x0, #24
    cmp x6, x8
    b.eq 1f
    ldrb w9, [x6, #256]
1:
#endif
    ldrb w12, [x6], #1
    add x8, x6, x12
    subs w9, w9, #1
    csel w9, w12, w9, lo
    cmp w9, w12
    b.hi .LsheetDrawDone
    mov w10, #SHEET_TEXT_X
    mov w11, #SHEET_TEXT_Y
.LsheetCaretPosition:
    cbz w9, .LsheetDrawCaret
    ldrb w12, [x6], #1
    sub w9, w9, #1
    cmp w12, #10
    b.eq .LsheetCaretNextLine
    and w12, w12, #0xc0
    cmp w12, #0x80
    b.eq .LsheetCaretPosition
    cmp w10, #GPU_FRAME_WIDTH
    b.lo .LsheetCaretAdvance
    mov w10, #SHEET_TEXT_X
    add w11, w11, #SHEET_TEXT_LINE_HEIGHT
    cmp w11, #(GPU_FRAME_HEIGHT - 16)
    b.hi .LsheetDrawDone
.LsheetCaretAdvance:
    add w10, w10, #SHEET_TEXT_CELL_WIDTH
    b .LsheetCaretPosition
.LsheetCaretNextLine:
    mov w10, #SHEET_TEXT_X
    add w11, w11, #SHEET_TEXT_LINE_HEIGHT
    cmp w11, #(GPU_FRAME_HEIGHT - 16)
    b.ls .LsheetCaretPosition
    b .LsheetDrawDone
.LsheetDrawCaret:
    // На мягком переносе та же байтовая граница открывает новый ряд.
    cmp w10, #GPU_FRAME_WIDTH
    b.lo .LsheetPaintCaret
    cmp x6, x8
    b.hs .LsheetPaintCaret
    ldrb w12, [x6]
    cmp w12, #10
    b.eq .LsheetPaintCaret
    mov w10, #SHEET_TEXT_X
    add w11, w11, #SHEET_TEXT_LINE_HEIGHT
    cmp w11, #(GPU_FRAME_HEIGHT - SHEET_TEXT_LINE_HEIGHT)
    b.hi .LsheetDrawDone
.LsheetPaintCaret:
#ifdef FUMA_MEDIA_EDITOR
    mov w12, #638
    cmp w10, w12
    csel w10, w10, w12, lo
    adr x15, .LgpuPixels
    mov w12, #2560
    madd x15, x11, x12, x15
    add x15, x15, x10, lsl #2
    mov w12, #191
    bl .LpaintCoverage
    b .LsheetDrawDone
#endif
    mov w12, #(GPU_FRAME_WIDTH - 2)
    cmp w10, w12
    csel w10, w10, w12, lo
    mov w12, #2
    mov w13, #16
    movz w14, #0x2635
    movk w14, #0x18, lsl #16
    bl .LfillSheetRectangle
.LsheetDrawDone:
#endif
    ret x5

// w10–w14: x, y, ширина, высота, BGRX. Координаты внутри 640×480.
.LfillSheetRectangle:
    adr x15, .LgpuPixels
    mov w0, #(GPU_FRAME_WIDTH * 4)
    madd x15, x11, x0, x15
    add x15, x15, x10, lsl #2
.LsheetRectangleRow:
    mov x1, x15
    mov w2, w12
.LsheetRectanglePixel:
    str w14, [x1], #4
    subs w2, w2, #1
    b.ne .LsheetRectanglePixel
    add x15, x15, x0
    subs w13, w13, #1
    b.ne .LsheetRectangleRow
    ret

// x3 — запись длины и байтов UTF-8, w10/w11 — координаты, w23 — предел строк.
// Атлас хранит 16 строк по 8 пикселей на глиф. Неподдерживаемые
// символы показываются вопросительным знаком.
.LdrawSheetString:
    ldrb w12, [x3], #1
    cbz w12, .LsheetStringDone
.LdrawSheetBytes:
#ifdef FUMA_A64_EDITOR_GRAPHEMES
    mov x16, #0
    mov x9, #0
.LdrawTargetBytes:
#endif
    add x4, x3, x12
    adr x17, .LsheetFont
    adr x15, .LgpuPixels
    mov w18, #(GPU_FRAME_WIDTH * 4)
    madd x15, x11, x18, x15
    add x15, x15, x10, lsl #2
    mov x22, x15
    movz w14, #0x2635
    movk w14, #0x18, lsl #16
.LsheetReadCode:
    ldrb w12, [x3], #1
    cmp w12, #10
    b.eq .LsheetNewLine
    cmp w12, #0x20
    b.lo .LsheetUnknownGlyph
    cmp w12, #0x7e
    b.ls .LsheetASCIIGlyph
    sub w13, w12, #0xd0
    cmp w13, #1
    b.hi .LsheetSkipContinuation
    cmp x3, x4
    b.hs .LsheetUnknownGlyph
    ldrb w12, [x3]
    and w11, w12, #0xc0
    cmp w11, #0x80
    b.ne .LsheetUnknownGlyph
    add x3, x3, #1
    and w12, w12, #0x3f
    add w12, w12, w13, lsl #6
    cmp w12, #0x60
    b.hs .LsheetUnknownGlyph
    add w12, w12, #95
    b .LsheetGlyphAddress
.LsheetSkipContinuation:
    cmp x3, x4
    b.hs .LsheetUnknownGlyph
    ldrb w12, [x3]
    and w12, w12, #0xc0
    cmp w12, #0x80
    b.ne .LsheetUnknownGlyph
    add x3, x3, #1
    b .LsheetSkipContinuation
.LsheetUnknownGlyph:
    mov w12, #0x3f
.LsheetASCIIGlyph:
    sub w12, w12, #0x20
.LsheetGlyphAddress:
    cmp w10, #GPU_FRAME_WIDTH
    b.lo .LsheetPlaceGlyph
    subs w23, w23, #1
    b.eq .LsheetStringDone
    add x22, x22, x18, lsl #4
    mov x15, x22
    mov w10, #SHEET_TEXT_X
.LsheetPlaceGlyph:
#ifdef FUMA_MEDIA_EDITOR
    mov x14, x30
    bl .LpaintCoverage
    mov x30, x14
#else
    add x0, x17, x12, lsl #4
    mov x1, x15
    mov w13, #16
#ifdef FUMA_A64_EDITOR_GRAPHEMES
    // x3 уже за скаляром. Закрашиваем только ячейки предыдущей графемы.
    cmp x3, x16
    ccmp x3, x9, #2, hi
    b.hi .LsheetGlyphRow
    movz w11, #0xaaaa
    movk w11, #0xaa, lsl #16
.LtargetBackground:
    .irp pixel,0,8,16,24
    stp w11, w11, [x1, #\pixel]
    .endr
    add x1, x1, x18
    subs w13, w13, #1
    b.ne .LtargetBackground
    mov x1, x15
    mov w13, #16
#endif
.LsheetGlyphRow:
    ldrb w12, [x0], #1
    mov x2, x1
    mov w11, #8
.LsheetGlyphPixel:
    tbz w12, #7, .LsheetGlyphAdvance
    str w14, [x2]
.LsheetGlyphAdvance:
    add x2, x2, #4
    lsl w12, w12, #1
    subs w11, w11, #1
    b.ne .LsheetGlyphPixel
    add x1, x1, x18
    subs w13, w13, #1
    b.ne .LsheetGlyphRow

#endif
    add x15, x15, #32
    add w10, w10, #SHEET_TEXT_CELL_WIDTH
    b .LsheetNextCode
.LsheetNewLine:
    subs w23, w23, #1
    b.eq .LsheetStringDone
    add x22, x22, x18, lsl #4
    mov x15, x22
    mov w10, #SHEET_TEXT_X
.LsheetNextCode:
    cmp x3, x4
    b.lo .LsheetReadCode
.LsheetStringDone:
    ret

#ifdef FUMA_MEDIA_EDITOR
// Перевод координат гостя в полосу 1600×240 с покрытием 8 бит.
.LpaintCoverage:
    adr x0, .LgpuPixels
    sub x1, x15, x0
    mov x2, #2560
    udiv x9, x1, x2
    msub x1, x9, x2, x1
    adr x2, .LinputRequest
    ldrb w2, [x2, #8]
    cmp w2, #5
    b.eq .LcoveragePosition
    sub x9, x9, #80
    cmp x9, #80
    b.hi .LcoverageDone
    add x0, x0, #441, lsl #12
.LcoveragePosition:
    mov x2, #4000
    madd x0, x9, x2, x0
    add x1, x1, x1, lsl #2
    add x0, x0, x1, lsr #3
    mov x2, #1600
    mov w9, #40
    cmp w12, #191
    b.eq .LcoverageCaret
    mov x1, #800
    madd x1, x12, x1, x17
.LcoverageRow:
    .rept 5
    ldr w7, [x1], #4
    str w7, [x0], #4
    .endr
    sub x0, x0, #20
    add x0, x0, x2
    subs w9, w9, #1
    b.ne .LcoverageRow
    ret
.LcoverageCaret:
fuma_coverage_caret:
    // x0 — адрес с байтовым выравниванием, x2 — шаг, w9 — положительная высота.
    .include FUMA_MEDIA_CARET
fuma_coverage_caret_end:
.LcoverageDone:
    ret
#endif
.LsheetFont:
    .incbin FUMA_A64_SHEET_FONT
.LsheetFontEnd:
#ifdef FUMA_MEDIA_EDITOR
    .if .LsheetFontEnd - .LsheetFont != 191 * 800
#else
    .if .LsheetFontEnd - .LsheetFont != (95 + 96) * 16
#endif
    .error "Неверный размер атласа глифов"
    .endif
    .p2align 2
