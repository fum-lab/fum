    .section .text.boot,"ax"
    .global _start
_start:
    b .Lentry
    .long 0
    .quad 0
    .quad image_end - _start
    .quad 0xA
    .quad 0
    .quad 0
    .quad 0
    .long 0x644d5241
    .long 0
.Lentry:
    adrp x9, .LstackEnd
    add x9, x9, :lo12:.LstackEnd
    mov sp, x9
#if defined(FUMA_A64_UCD_JOURNAL) || defined(FUMA_A64_CLDR_JOURNAL)
    adr x19, .LinitialJournal
    ldp x0, x21, [x19]
    ldr x1, .LinitialMagic
    cmp x0, x1
    b.ne .Lfailure
    ldr x22, .LinitialSize
    add x23, x19, #16
    ldr x24, .LinitialQueryCount
    cmp x21, x24
    b.ne .Lfailure
#endif
#ifdef FUMA_A64_CLDR_JOURNAL
    mov x2, #5
    mov x3, #0x200
    movk x3, #0x30, lsl #16
    bl .LresolveInitialData
    mov x25, x0
    mov x26, x1
    mov x2, #6
    bl .LresolveInitialData
    mov x27, x0
    mov x28, x1
    mov x2, #7
    bl .LresolveInitialData
    mov x4, x0
    mov x5, x1
    mov x0, x25
    mov x1, x26
    mov x2, x27
    mov x3, x28
    bl fuma_check_cldr
#elif defined(FUMA_A64_UCD_JOURNAL)
    mov x2, #1
    mov x3, #0x110000
    bl .LresolveInitialData
    adrp x2, .LucdRows
    add x2, x2, :lo12:.LucdRows
    adrp x3, .LucdRowsEnd
    add x3, x3, :lo12:.LucdRowsEnd
    adrp x4, .LucdIntervals
    add x4, x4, :lo12:.LucdIntervals
    adrp x5, .LucdIntervalsEnd
    add x5, x5, :lo12:.LucdIntervalsEnd
    adrp x6, .LucdErrors
    add x6, x6, :lo12:.LucdErrors
    adrp x7, .LucdErrorsEnd
    add x7, x7, :lo12:.LucdErrorsEnd
    bl fuma_check_ucd
#else
    bl fuma_check_graph
#endif
#ifdef FUMA_A64_CLDR_EXPECT_REJECTION
    cmp w0, #FUMA_A64_CLDR_REJECTION
    b.ne .Lwait
#else
    cbnz w0, .Lwait
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lfailure:
.Lwait:
    wfe
    b .Lwait
#if defined(FUMA_A64_UCD_JOURNAL) || defined(FUMA_A64_CLDR_JOURNAL)
#include "начальный-журнал.S.inc"
#endif
#ifdef FUMA_A64_UCD_JOURNAL
    .section .rodata.ucd, "a"
.LucdRows:
    .incbin FUMA_UCD_ROWS
.LucdRowsEnd:
.LucdIntervals:
    .incbin FUMA_UCD_INTERVALS
.LucdIntervalsEnd:
.LucdErrors:
    .incbin FUMA_UCD_ERRORS
.LucdErrorsEnd:
#endif
    .section .bss.stack,"aw",@nobits
    .balign 16
    .zero 65536
.LstackEnd:
