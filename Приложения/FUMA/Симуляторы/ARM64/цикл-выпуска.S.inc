    bl .LprepareEvaluator
    // До выдачи адреса отвергаем недопустимую константу.
    adr x2, .LbadInput
    mov x3, #(.LbadEnd - .LbadInput)
    bl .Ltranslate
    mov x2, #(.LerrorEnd - .LrangeError)
    orr x1, x2, #0x100000000
    cmp x0, x1
    b.ne .Lfailure
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    adr x1, .LrangeError
    bl memcmp
    cbnz w0, .Lfailure
    adrp x19, .LversionA
    add x19, x19, :lo12:.LversionA
    mov x20, x19
    mov w21, #2
    bl .LpublishVersion
    ldr x22, [x19]
    mov w0, #3
    blr x19
    cmp w0, #5
    b.ne .Lfailure
    mov w21, w0
    add x20, x19, #4096
    bl .LpublishVersion
    mov w0, w21
    blr x20
    cmp w0, #FUMA_CYCLE_EXPECTED
    b.ne .Lfailure
    ldr x9, [x19]
    cmp x9, x22
    b.ne .Lfailure
    mov w0, #7
    blr x19
    cmp w0, #9
    b.ne .Lfailure
    b .Lstop

.Ltranslate:
    adrp x0, .Ltranslator
    add x0, x0, :lo12:.Ltranslator
    mov x1, #(.LtranslatorEnd - .Ltranslator)
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    mov x7, #512
    b fuma_guest_evaluate

.LpublishVersion:
    mov x23, x30
    cmp w21, #9
    b.hi .Lfailure
    add w8, w21, #48
    adr x2, .Lprogram
    strb w8, [x2, #(.Ldigit - .Lprogram)]
    mov x3, #(.LprogramEnd - .Lprogram)
    bl .Ltranslate
    cmp x0, #512
    b.hi .Lfailure
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x2, x1, x0
    // Декодируем восемь байтов JSON в регистр до единственной записи кода.
    mov x3, #0
    mov x4, #0
    mov w5, #91
    mov w6, #10
.Lbyte:
    cmp x1, x2
    b.hs .Lfailure
    ldrb w7, [x1], #1
    cmp w7, w5
    b.ne .Lfailure
    mov w8, #0
    mov x9, x1
.LdigitLoop:
    cmp x1, x2
    b.hs .Lfailure
    ldrb w7, [x1]
    sub w7, w7, #48
    cmp w7, #9
    b.hi .LbyteEnd
    madd w8, w8, w6, w7
    cmp w8, #255
    b.hi .Lfailure
    add x1, x1, #1
    b .LdigitLoop
.LbyteEnd:
    cmp x9, x1
    b.eq .Lfailure
    lsl x8, x8, x4
    orr x3, x3, x8
    add x4, x4, #8
    mov w5, #44
    cmp x4, #64
    b.ne .Lbyte
    ldrb w7, [x1], #1
    cmp w7, #93
    b.ne .Lfailure
    cmp x1, x2
    b.ne .Lfailure
    // Разрешены только ADD W0,W0,#imm6 и RET.
    mov x8, x3
    bfc x8, #10, #6
    movz x9, #0x1100, lsl #16
    movk x9, #0x03c0, lsl #32
    movk x9, #0xd65f, lsl #48
    cmp x8, x9
    b.ne .Lfailure
    ldr x8, [x20]
    cbnz x8, .Lfailure
    str x3, [x20]
    dc cvau, x20
    dsb ish
    ic ivau, x20
    dsb ish
    isb
    ret x23

.section .rodata.cases, "a"
.Ltranslator:
    .incbin FUMA_CYCLE_GRAPH
.LtranslatorEnd:
.LbadInput:
    .ascii "[\"сложить\",[\"переменная\",\"вход\"],64]"
.LbadEnd:
.LrangeError:
    .ascii "диапазон-JSON"
.LerrorEnd:
.data
.Lprogram:
    .ascii "[\"сложить\",[\"переменная\",\"вход\"],"
.Ldigit:
    .ascii "0]"
.LprogramEnd:
.section .bss.probe, "aw", %nobits
.balign 4096
.LversionA:
    .space 8192
.text
