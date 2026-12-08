// Проверка двоичного графа при двух размещениях относительно границы страницы.
.text
image:
    b start
    .long 0
    .quad 0
    .quad end-image
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
start:
    bl .Lgraph
    cmp x0, #FUMA_EXPECTED
    b.ne halt
    cmp x1, #1
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
.space FUMA_GRAPH_OFFSET
.globl _fum_arithmetic
_fum_arithmetic:
.Lgraph:
#ifdef FUMA_GRAPH_MACHINE
    .incbin FUMA_GRAPH_MACHINE
#else
    // Эталонные слова для смещений страниц (0, 0) или (+1, −1).
#if FUMA_GRAPH_OFFSET == 0
    .inst 0x90000009, 0x9000000a
#elif FUMA_GRAPH_OFFSET == 4092
    .inst 0xb0000009, 0xf0ffffea
#else
#error "Неподдерживаемое размещение проверочного графа"
#endif
    sub x0, x9, x10
    movz x1, #1
    ret
#endif
.size _fum_arithmetic, . - _fum_arithmetic
.balign 4096
end:
