// Координаты указывают на номер карточки или кнопку. Граф FUMA
// проверяет выбор и возвращает номер для нового снимка.
    .p2align 2
.LapplyCanvasSelection:
#if defined(FUMA_A64_POINTER_JOURNAL) || defined(FUMA_A64_MIXED_JOURNAL)
    cmp x23, #GPU_FRAME_WIDTH
    b.hs .Lfailure
    cmp x24, #GPU_FRAME_HEIGHT
    b.hs .Lfailure
#endif
    mov x25, x30
    ldr x0, [x19, #16]
    ldr x1, [x19, #8]
    ldrb w2, [x19, #CANVAS_SELECTION_OFFSET]
    cmp x2, x1
    b.hi .Lfailure
    mov x3, #0
    mov x4, #0
    cmp x23, #CANVAS_CARD_X
    b.lo .LcanvasRunGraph
    cmp x23, #(CANVAS_CARD_X + CANVAS_CARD_WIDTH)
    b.hs .LcanvasRunGraph
    cmp x24, #CANVAS_CARD_Y
    b.lo .LcanvasRunGraph
    cmp x24, #CANVAS_BUTTON_Y
    b.hs .LcanvasTestButton
    sub x9, x24, #CANVAS_CARD_Y
    mov x10, #CANVAS_CARD_STEP
    udiv x4, x9, x10
    msub x9, x4, x10, x9
    cmp x9, #CANVAS_CARD_HEIGHT
    b.hs .LcanvasRunGraph
    mov x3, #1
    add x4, x4, #1
    b .LcanvasRunGraph
.LcanvasTestButton:
    cmp x23, #(CANVAS_CARD_X + CANVAS_BUTTON_WIDTH)
    b.hs .LcanvasRunGraph
    cmp x24, #(CANVAS_BUTTON_Y + CANVAS_BUTTON_HEIGHT)
    b.hs .LcanvasRunGraph
    mov x3, #2
.LcanvasRunGraph:
    ldr x24, [x19, #8]
#ifndef FUMA_A64_UNIX_REPLAY
    adr x9, .LcanvasStackEnd
    mov sp, x9
#endif
#ifdef FUMA_A64_CANVAS_MACHINE
    bl .LcanvasCompute
#else
    bl .Lcompute
#endif
    cmp x0, x24
    b.hi .Lfailure
    strb w0, [x19, #CANVAS_SELECTION_OFFSET]
    ret x25

#ifndef FUMA_A64_UNIX_REPLAY
    .balign 16
    .zero 4096
.LcanvasStackEnd:
#endif

#ifdef FUMA_A64_CANVAS_MACHINE
    .p2align 2
.LcanvasCompute:
    .incbin FUMA_A64_CANVAS_MACHINE
#endif
