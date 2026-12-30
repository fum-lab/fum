// Граница изолированной пробы после инициализации постоянной памяти.
// Весь стек Swift и вся арена запроса отбрасываются вместе при исчерпании.
// За пределы запроса выходят только байты ответа. Вложение запрещено.
    adrp x9, fuma_guest_exhausted
    add x9, x9, :lo12:fuma_guest_exhausted
    ldr x10, [x9]
    cbnz x10, .Lfailure
    stp x19, x25, [sp, #-64]!
    stp x21, x22, [sp, #16]
    stp x23, x26, [sp, #32]
    stp x27, x6, [sp, #48]
    adrp x10, .LrequestStack
    mov x11, sp
    str x11, [x10, :lo12:.LrequestStack]
    adr x10, .Lexhausted
    str x10, [x9]
    bl fuma_guest_evaluate
    b .LrequestDone
.Lexhausted:
    adrp x10, .LrequestStack
    ldr x11, [x10, :lo12:.LrequestStack]
    mov sp, x11
    // Буфер стенда всегда вмещает 65536 байт. Копирование без вызовов.
    ldr x6, [sp, #56]
    adr x10, .LmemoryError
    mov x11, #(.LmemoryErrorEnd - .LmemoryError)
    mov x0, x11
    orr x0, x0, #(1 << 32)
1:  ldrb w12, [x10], #1
    strb w12, [x6], #1
    subs x11, x11, #1
    b.ne 1b
.LrequestDone:
    adrp x9, fuma_guest_exhausted
    str xzr, [x9, :lo12:fuma_guest_exhausted]
    adrp x10, .LrequestStack
    str xzr, [x10, :lo12:.LrequestStack]
    ldp x21, x22, [sp, #16]
    ldp x23, x26, [sp, #32]
    ldr x27, [sp, #48]
    ldp x19, x25, [sp], #64
    b .LcheckRequest
.LmemoryError:
    .ascii "предел-памяти"
.LmemoryErrorEnd:
    .pushsection .bss.probe, "aw", %nobits
    .balign 8
.LrequestStack: .space 8
    .popsection
    .p2align 2
.LcheckRequest:
