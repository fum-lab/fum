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
    add x0, x0, #512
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
    // Предыдущая функция на единице определяет программу следующей страницы.
    add x20, x19, #8192
    mov w21, wzr
    mov w24, wzr
.LnextVersion:
    cmp w21, w24
    b.ne .Lfailure
    bl .LpublishVersion
    mov w25, #17
    bl .Lcompare
    mov w25, #256
    bl .Lcompare
    mov w0, #1
    blr x20
    mov w21, w0
    add w24, w24, #1
    add x20, x20, #4096
    cmp w24, #64
    b.lo .LnextVersion
    cmp w21, #64
    b.ne .Lfailure
    // Обратный обход проверяет доступность старых версий.
.LreplayVersion:
    sub x20, x20, #4096
    sub w24, w24, #1
    mov w0, #17
    blr x20
    add w9, w24, #17
    cmp w0, w9
    b.ne .Lfailure
    mov w0, #256
    blr x20
    add w9, w24, #256
    cmp w0, w9
    b.ne .Lfailure
    cbnz w24, .LreplayVersion
    ldr x9, [x19]
    cmp x9, x22
    b.ne .Lfailure
    b .Lstop

// В eval_buffer: код JSON с 512, выражение с 2048, перед ним заголовок
// графа эталонного исполнения, за ним отдельный буфер ответа интерпретатора.
.Ltranslate:
    adrp x0, .Ltranslator
    add x0, x0, :lo12:.Ltranslator
    mov x1, #(.LtranslatorEnd - .Ltranslator)
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #512
    b .Levaluate
.LrunGraph:
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #2048
.Levaluate:
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    mov x7, #512
    b fuma_guest_evaluate

.Lcompare:
    // Исполняем исходное выражение из первого графа независимо от выпуска.
    stp x24, x30, [sp, #-16]!
    mov w0, w25
    blr x20
#ifdef FUMA_BAD_LAST_COMPARE
    cmp w24, #63
    b.ne 1f
    cmp w25, #256
    cinc w0, w0, eq
1:
#endif
    mov w27, w0
    sub sp, sp, #16
    mov w8, w25
    bl .Lformat
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    mov x1, #(.LprefixEnd - .Lprefix)
    add x0, x0, #2048
    sub x0, x0, x1
    add x1, x1, x28
    add x1, x1, #1
    add x6, x0, #1536
    mov x23, x6
    bl .Levaluate
    cmp x0, #10
    b.hi .Lfailure
    mov x24, x0
    mov w8, w27
    bl .Lformat
    cmp x3, x24
    b.ne .Lfailure
    mov x0, x23
    mov x1, x2
    mov x2, x3
    bl memcmp
    add sp, sp, #16
    cbnz w0, .Lfailure
    ldp x24, x30, [sp], #16
    ret

.Lformat:
    add x2, sp, #16
    mov w9, #10
    mov x3, #0
.Ldecimal:
    udiv w10, w8, w9
    msub w11, w10, w9, w8
    add w11, w11, #48
    strb w11, [x2, #-1]!
    add x3, x3, #1
    mov w8, w10
    cbnz w8, .Ldecimal
    ret

.LpublishVersion:
    mov x23, x30
    sub sp, sp, #16
    mov w8, w21
    bl .Lformat
    adrp x0, .LnextSum
    add x0, x0, :lo12:.LnextSum
    mov x1, #(.LnextSumEnd - .LnextSum)
    bl .LrunGraph
    add sp, sp, #16
    cmp x0, #511
    b.hi .Lfailure
    cbz x0, .Lfailure
    mov x3, x0
    // Результат первого графа остаётся входом второго до конца вызова.
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #2048
    mov x28, x3
    bl .Ltranslate
    mov x26, x0
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #2048
    mov w9, #125
    strb w9, [x0, x28]
    adr x1, .Lprefix
    mov x2, #(.LprefixEnd - .Lprefix)
    sub x0, x0, x2
    bl memcpy
    mov x0, x26
    cmp x0, #512
    b.hi .Lfailure
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #512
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
.Lprefix:
    .ascii "{\"схема\":\"fuma.граф-JSON.2\",\"числа\":\"целые64-без-дробей\",\"переменные\":[],\"результат\":"
.LprefixEnd:
.Ltranslator:
    .incbin FUMA_CYCLE_GRAPH
.LtranslatorEnd:
.LbadInput:
    .ascii "[\"сложить\",[\"переменная\",\"вход\"],64]"
.LbadEnd:
.LrangeError:
    .ascii "диапазон-JSON"
.LerrorEnd:
.LnextSum:
    .incbin FUMA_NEXT_SUM
.LnextSumEnd:
.section .bss.probe, "aw", %nobits
.balign 4096
.LversionA:
    .space 66 * 4096
.text
