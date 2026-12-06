// Последовательность нажатий окна. Координаты отсчитываются от
// верхнего левого угла выхода GPU. Каждый выбор остаётся в снимке.
    .p2align 2
.LapplyWindowPointerJournal:
    adr x9, .LpointerJournalReturn
    str x30, [x9]
    adr x20, .LhidJournalPayload
    add x26, x20, #(HID_JOURNAL_COUNT * 8)
.LpointerJournalReport:
    ldp w23, w24, [x20], #8
    cmp w23, #GPU_FRAME_WIDTH
    b.hs .Lfailure
    cmp w24, #GPU_FRAME_HEIGHT
    b.hs .Lfailure
    bl .LapplyCanvasSelection
    cmp x20, x26
    b.lo .LpointerJournalReport
    adr x9, .LpointerJournalReturn
    ldr x30, [x9]
    ret

    .balign 8
.LpointerJournalReturn:
    .quad 0
