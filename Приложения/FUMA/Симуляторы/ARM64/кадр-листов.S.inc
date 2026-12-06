// Отображение снимка из журнала. Строка показана полосой по длине UTF-8.
.LdrawSheetSnapshot:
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
    add x6, x6, #24
    mov w8, #20
.LdrawHistoryCard:
    mov w10, #48
    mov w11, w8
    mov w12, #544
    mov w13, #40
    movz w14, #0xe4ee
    movk w14, #0xdb, lsl #16
    bl .LfillSheetRectangle
    ldrb w12, [x6], #61
    cbz w12, .LnextHistoryCard
    mov w10, #72
    add w11, w8, #16
    lsl w12, w12, #2
    mov w13, #8
    movz w14, #0x637b
    movk w14, #0x3c, lsl #16
    bl .LfillSheetRectangle
.LnextHistoryCard:
    add w8, w8, #55
    subs x7, x7, #1
    b.ne .LdrawHistoryCard
    ret x5

.LdrawCurrentSheet:
    ldr x7, [x6]
    add x6, x6, #24
    mov x10, #61
    madd x6, x7, x10, x6
    ldrb w12, [x6]
    cbz w12, .LsheetFrameDone
    mov w10, #72
    mov w11, #100
    lsl w12, w12, #2
    mov w13, #8
    movz w14, #0x637b
    movk w14, #0x3c, lsl #16
    bl .LfillSheetRectangle
.LsheetFrameDone:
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
