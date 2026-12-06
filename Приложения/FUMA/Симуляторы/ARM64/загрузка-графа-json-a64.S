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
    bl fuma_check_graph
    cbnz w0, .Lwait
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lwait:
    wfe
    b .Lwait
    .section .bss.stack,"aw",@nobits
    .balign 16
    .zero 65536
.LstackEnd:
