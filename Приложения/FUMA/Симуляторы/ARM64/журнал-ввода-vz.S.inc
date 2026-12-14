#ifdef FUMA_A64_MIXED_JOURNAL
#define HID_JOURNAL_COUNT 1
#define HID_JOURNAL_LIMIT 30
#define HID_JOURNAL_SHIFT 4
#elif defined(FUMA_A64_HID_CHORD_JOURNAL)
#define HID_JOURNAL_COUNT 6
#define HID_JOURNAL_LIMIT 32
#elif defined(FUMA_A64_POINTER_JOURNAL)
#define HID_JOURNAL_COUNT 3
#else
#define HID_JOURNAL_COUNT 4
#endif
#ifndef HID_JOURNAL_SHIFT
#define HID_JOURNAL_SHIFT 3
#endif
    .p2align 2
.LcaptureWindowHID:
    bl .LreadOperand
    cbnz w0, .Lfailure
#ifdef FUMA_A64_MIXED_JOURNAL
    b .LinputCaptured
.LappendWindowInput:
    adr x10, .LinputResponse
    ldrb w9, [x10], #1
#ifdef FUMA_MEDIA_EDITOR
    adr x10, .LinputPage
    adr x11, .LmediaInputSlot
    ldrb w11, [x11]
    add x10, x10, x11, lsl #4
#endif
    cbz w9, .Lfailure
    adr x11, .LhidJournal
    ldr x13, [x11, #8]
    add x14, x13, x9
    cmp x14, #HID_JOURNAL_LIMIT
#ifdef FUMA_A64_INPUT_LF
    b.ls .LinputFits
    cmp x9, #HID_JOURNAL_LIMIT
    b.hi .Lfailure
    adr x12, .LinputAppliedCount
    ldr x14, [x12]
    cmp x14, x13
    b.ne .Lfailure
    str xzr, [x12]
    adr x12, .LinputRolled
    mov w14, #1
    strb w14, [x12]
    mov x13, #0
    mov x14, x9
.LinputFits:
#else
    b.hi .Lfailure
#endif
    str x14, [x11, #8]
    adr x11, .LhidJournalPayload
    add x11, x11, x13, lsl #HID_JOURNAL_SHIFT
    lsl w12, w9, #HID_JOURNAL_SHIFT
#else
    adr x10, .LinputResponse
    ldrb w9, [x10], #1
#ifdef FUMA_A64_HID_CHORD_JOURNAL
    cmp w9, #HID_JOURNAL_COUNT
    b.lo .Lfailure
    cmp w9, #HID_JOURNAL_LIMIT
    b.hi .Lfailure
    adr x11, .LhidJournal
    str x9, [x11, #8]
    lsl w12, w9, #HID_JOURNAL_SHIFT
#elif defined(FUMA_A64_POINTER_JOURNAL)
    cmp w9, #HID_JOURNAL_COUNT
    b.ne .Lfailure
    mov w12, #(HID_JOURNAL_COUNT * 8)
#else
    cmp w9, #(48 + HID_JOURNAL_COUNT)
    b.ne .Lfailure
    mov w12, #(HID_JOURNAL_COUNT * 8)
#endif
    adr x11, .LhidJournalPayload
#endif
.LcaptureHIDByte:
    ldrb w9, [x10], #1
    strb w9, [x11], #1
    subs w12, w12, #1
    b.ne .LcaptureHIDByte
#ifdef FUMA_A64_MIXED_JOURNAL
    ret
.LinputCaptured:
#endif
    adr x9, .LhidJournalFresh
    mov w10, #1
    strb w10, [x9]

    mov x6, #0
    b .LselectVirtioPCI

.LinitInputQueue:
    adr x10, .LinputDesc
    adr x11, .LinputRequest
    str x11, [x10]
    adr x11, .LinputResponse
    str x11, [x10, #16]
    adr x11, .LinputStatus
    str x11, [x10, #32]
    adr x10, .LinputCommon
    stp x9, x16, [x10]
    dmb sy
    mov w10, #1
    strh w10, [x9, #0x1c]
    mov w10, #15
    strb w10, [x9, #0x14]
    dsb sy
    ldrb w10, [x9, #0x14]
    cmp w10, #15
    b.ne .LblockError
#ifdef FUMA_A64_MIXED_JOURNAL
    // Сначала предъявляем восстановленный лист, затем запрашиваем первое действие.
    mov w0, #0
    ret
#endif

// Один запрос одновременно. Кольцо, буфер и уведомление принадлежат только вводу.
.LreadWindowInput:
    adr x10, .LinputNotify
    ldr x16, [x10]
    adr x10, .LinputStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .LinputAvail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    uxth w12, w12
#ifdef FUMA_MEDIA_EDITOR
    adr x13, .LinputDesc
    ldr w13, [x13, #24]
    add w13, w13, #1
#else
    mov w13, #513
#endif
    b .LsubmitInput

.LloadHIDJournal:
    adr x10, .LhidJournalFresh
    ldrb w10, [x10]
    cbnz w10, .LhidJournalLoaded
    adr x10, .LhidJournal
    ldr x11, [x10]
    ldp x12, x13, [x19]
    cmp x11, x12
#ifdef FUMA_A64_MIXED_JOURNAL
    b.eq .LloadMixedInputVersion
    // FUMAINP1 и FUMAINP2 отличаются только последним байтом.
    eor x11, x11, #0x0300000000000000
    cmp x11, x12
    b.ne .Lfailure
.LloadMixedInputVersion:
    str x12, [x10]
#else
    b.ne .Lfailure
#endif
#ifdef FUMA_A64_HID_CHORD_JOURNAL
    cmp x13, #HID_JOURNAL_COUNT
    b.lo .Lfailure
    cmp x13, #HID_JOURNAL_LIMIT
    b.hi .Lfailure
#else
    cmp x13, #HID_JOURNAL_COUNT
    b.ne .Lfailure
#endif
    str x13, [x10, #8]
    add x9, x19, #16
    add x10, x10, #16
    lsl x13, x13, #(HID_JOURNAL_SHIFT - 3)
.LloadHIDReports:
    ldr x11, [x9], #8
    str x11, [x10], #8
    subs x13, x13, #1
    b.ne .LloadHIDReports
.LhidJournalLoaded:
    ret

#ifdef FUMA_A64_HID_CHORD_JOURNAL
#include "аккорд-отчётов-vz.S.inc"
#elif defined(FUMA_A64_POINTER_JOURNAL)
#include "указатель-журнала-vz.S.inc"
#else
// Профиль проверяет отчёты без модификаторов, с Enter или Esc.
// Новое нажатие и отпускание проходят через граф перехода листов.
.LapplyHIDJournal:
    mov x25, x30
    adr x10, .LhidJournalPayload
    add x11, x10, #32
    mov x12, #0
.LhidJournalReport:
    ldr x13, [x10], #8
    ubfx x14, x13, #16, #8
    cmp x13, x14, lsl #16
    b.ne .Lfailure
    cmp x14, x12
    b.eq .LhidJournalNext
    cbz x12, .LhidJournalPress
    mov x3, x12
    mov x4, #0
    bl .LsheetTransition
.LhidJournalPress:
    cbz x14, .LhidJournalSavePrevious
    cmp x14, #40
    b.eq .LhidJournalAcceptKey
    cmp x14, #41
    b.ne .Lfailure
.LhidJournalAcceptKey:
    mov x3, x14
    mov x4, #1
    bl .LsheetTransition
.LhidJournalSavePrevious:
    mov x12, x14
.LhidJournalNext:
    cmp x10, x11
    b.lo .LhidJournalReport
    cbnz x12, .Lfailure
    ret x25

#endif
.LwriteHIDJournal:
    adr x10, .LhidJournalFresh
    ldrb w10, [x10]
    cbz w10, .LhidJournalNoWrite
    mov x24, x30
    adr x10, .Ldesc
    adr x11, .LhidJournal
    str x11, [x10, #16]
#if defined(FUMA_A64_INPUT_LF) && defined(FUMA_A64_MIXED_JOURNAL)
    adr x12, .LinputRolled
    ldrb w12, [x12]
    cbz w12, .LsingleInputSector
    // Отдельный поток хранит все порции. Не выдавать хвост за полный журнал.
    mov w12, #'3'
    strb w12, [x11, #7]
    mov x12, #8
.LclearInputTail:
    str xzr, [x11, x12]
    add x12, x12, #8
    cmp x12, #512
    b.lo .LclearInputTail
.LsingleInputSector:
#endif
    mov x0, #0
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    adr x10, .Ldesc
    adr x11, .Lsector
    str x11, [x10, #16]
    ret x24
.LhidJournalNoWrite:
    ret

    .balign 8
.LhidJournal:
#ifdef FUMA_A64_MIXED_JOURNAL
#ifdef FUMA_A64_INPUT_LF
    .ascii "FUMAINP2"
#else
    .ascii "FUMAINP1"
#endif
#elif defined(FUMA_A64_POINTER_JOURNAL)
    .ascii "FUMAPTR1"
#else
    .ascii "FUMAHID1"
#endif
#ifdef FUMA_A64_MIXED_JOURNAL
    .quad 0
#else
    .quad HID_JOURNAL_COUNT
#endif
.LhidJournalPayload:
    .zero 496
.LhidJournalFresh:
    .byte 0
.LinputRolled:
    .byte 0
    .p2align 2

    .balign 16
.LinputDesc:
    .quad 0
    .long 16
    .short 1, 1
    .quad 0
    .long 512
    .short 3, 2
    .quad 0
    .long 1
    .short 2, 0
    .zero 16
.LinputAvail:
    .zero 14
    .balign 4
.LinputUsed:
    .zero 38
    .balign 8
.LinputCommon:
    .quad 0
.LinputNotify:
    .quad 0
.LinputRequest:
    .zero 16
#ifdef FUMA_MEDIA_EDITOR
    .zero 256
#endif
.LinputResponse:
    .zero 512
#ifdef FUMA_MEDIA_EDITOR
.LinputPage:
    .zero 4096
.LinputRemaining:
    .short 0
#endif
.LinputStatus:
    .byte 0xff
    .p2align 2
