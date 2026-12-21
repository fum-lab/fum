#define GPU_FRAME_WIDTH 640
#define GPU_FRAME_HEIGHT 480
#define FUMA_A64_MIXED_JOURNAL
#define FUMA_A64_SHEET_CHORD
#define FUMA_A64_EDITOR_GRAPHEMES
#include "загрузка-графа-json-a64.S"
.text
#include "кадр-листов.S.inc"
fuma_check_graph:
    stp x29, x30, [sp, #-16]!
    bl .LdrawSheetSnapshot
    adr x0, .LgpuPixels
    mov x1, #2560
    mov x2, #96
    madd x0, x1, x2, x0
    add x0, x0, #288
    movz w2, #0x2635
    movk w2, #0x18, lsl #16
    // Первая строка тестового атласа ставит точку со сдвигом по номеру знака.
#ifdef FUMA_SHEET_LATN
    .irp offset,0,36,72,108,96
#else
    .irp offset,16,32
#endif
    ldr w1, [x0, #\offset]
    cmp w1, w2
    b.ne .Lfailure
    .endr
    adr x1, .Lsector
    mov w2, #0
    .irp n,0,1,2,3
    ldrb w4, [x1, #(25+\n)]
    orr w2, w2, w4, lsl #(8*\n)
    .endr
    movz w3, #0x89d1
    movk w3, #0xb0d0, lsl #16
    cmp w2, w3
    b.ne .Lfailure
    sub sp, sp, #64
.macro check_click x, expected
    sheet_sources
    adr x1, .Lsector
    add x1, x1, #25
    mov w2, #4
    mov w3, #\x
    mov w4, #96
    mov x5, sp
    bl fuma_editor_click
    cbnz w0, .Lfailure
    ldr w1, [sp]
    cmp w1, #\expected
    b.ne .Lfailure
.endm
#ifdef FUMA_SHEET_LATN
    check_click 80, 0
    check_click 88, 2
    check_click 104, 4
#else
    check_click 72, 0
    check_click 80, 2
    check_click 88, 4
#endif
    add sp, sp, #64
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
    .balign 8
.LhidJournal:
    .ascii "FUMAINP2"
.Lsector:
    .quad 0,1,1
    .byte 4
    .ascii "ща"
    .zero 439
    .byte 3
    .zero 43
    .balign 4
.LgpuPixels:
    .zero 640*480*4
.LeditorGCB:
    .incbin FUMA_EDITOR_GCB
.LeditorGCBEnd:
.LeditorInCB:
    .incbin FUMA_EDITOR_INCB
.LeditorInCBEnd:
.LeditorEmoji:
    .incbin FUMA_EDITOR_EMOJI
.LeditorEmojiEnd:
.bss
.balign 16
    .zero 65536
.LeditorGraphemeStackEnd:
