#define FUMA_A64_UNIX_REPLAY 1
#define FUMA_A64_MIXED_JOURNAL 1
#define FUMA_A64_SHEET_CHORD 1
#define HID_JOURNAL_SHIFT 4
#define GPU_FRAME_WIDTH 640
#define GPU_FRAME_HEIGHT 480
#include "разметка-холста.h"

.text
.p2align 2
.globl _fum_replay_input
// x0 — журнал, x1 — рабочий снимок. Вход проверяет адаптер носителя.
_fum_replay_input:
    stp x29, x30, [sp, #-112]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp x27, x28, [sp, #80]
    mov x27, x0
    mov x19, x1
    add x28, sp, #96
    bl .LapplyWindowChordJournal
    mov w0, #0
    b .LreturnUnix
.Lfailure:
    mov w0, #1
.LreturnUnix:
    mov sp, x29
    ldp x19, x20, [sp, #16]
    ldp x21, x22, [sp, #32]
    ldp x23, x24, [sp, #48]
    ldp x25, x26, [sp, #64]
    ldp x27, x28, [sp, #80]
    ldp x29, x30, [sp], #112
    ret

#include "аккорд-журнала.S.inc"
#include "аккорд-отчётов-vz.S.inc"
#include "выбор-журнала-холста.S.inc"
#include FUMA_A64_SHEET_CODE

.p2align 2
.Lcompute:
    .incbin FUMA_GRAPH_MACHINE
