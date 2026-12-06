    .p2align 2
.LcheckObjectField:
    adr x19, .LfieldCases
    adr x20, .LfieldCasesEnd
.LnextFieldCase:
    ldp x1, x21, [x19], #16 // Доступный размер и ожидаемая длина или -1.
    mov x0, x19
    bl .LprojectBytes
    cmn x21, #1
    b.eq .LexpectFieldRefusal
    add x9, x19, #8
    cmp x0, x9
    b.ne .Lfailure
    cmp x1, x21
    b.ne .Lfailure
    b .LfieldChecked
.LexpectFieldRefusal:
    orr x9, x0, x1
    cbnz x9, .Lfailure
.LfieldChecked:
    add x19, x19, #80
    cmp x19, x20
    b.lo .LnextFieldCase
    b .Lstop

    .include FUMA_A64_FIELD_CODE

    .balign 8
.LfieldCases:
    .quad 12, 4, 4
    .byte 0, 0x7f, 0xc3, 0xa9
    .zero 68
    .quad 8, 0, 0
    .zero 72
    .quad 72, 64, 64
    .fill 64, 1, 0xff
    .zero 8
    .quad 73, -1, 65
    .fill 65, 1, 0x61
    .zero 7
    .quad 11, -1, 4
    .byte 1, 2, 3
    .zero 69
    .quad 13, -1, 4
    .byte 1, 2, 3, 4, 5
    .zero 67
    .quad 7, -1, 0
    .zero 72
.LfieldCasesEnd:
