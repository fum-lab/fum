// Изолированное вычисление после инициализации постоянной памяти.
.LevaluateIsolated:
#ifdef FUMA_BRANCH_FOLD
    mov x8, #0
    b .LenterRequest
.LmeasureIsolated:
    mov x8, #1
.LenterRequest:
#endif
#ifdef fuma_guest_evaluate
    // Подменённые точки входа используют собственный протокол.
    b fuma_guest_evaluate
#else
#ifndef FUMA_VZ_STATE_PROGRAM
    cmp x7, #(.LmemoryErrorEnd - .LmemoryError)
    b.lo .Lfailure
#endif
// Весь стек Swift и вся арена запроса отбрасываются вместе при исчерпании.
// За пределы запроса выходят только байты ответа. Вложение запрещено.
    adrp x9, fuma_guest_exhausted
    add x9, x9, :lo12:fuma_guest_exhausted
    ldr x10, [x9]
    cbnz x10, .Lfailure
    stp x19, x25, [sp, #-176]!
    stp x20, x24, [sp, #64]
    stp x28, x29, [sp, #80]
    str x30, [sp, #96]
    stp d8, d9, [sp, #112]
    stp d10, d11, [sp, #128]
    stp d12, d13, [sp, #144]
    stp d14, d15, [sp, #160]
    stp x21, x22, [sp, #16]
    stp x23, x26, [sp, #32]
    stp x27, x6, [sp, #48]
    adrp x10, .LrequestStack
    mov x11, sp
    str x11, [x10, :lo12:.LrequestStack]
    adr x10, .Lexhausted
    str x10, [x9]
#ifdef FUMA_VZ_STATE_PROGRAM
#ifdef FUMA_VZ_OPTIONAL_SNAPSHOT
    bl fuma_guest_optional_transition
#else
    bl fuma_guest_transition
#endif
    mov x8, #0
#else
#ifdef FUMA_BRANCH_FOLD
    str x8, [sp, #104]
    cbz x8, 2f
    bl fuma_guest_measure
    b .LrequestDone
2:
#endif
    bl fuma_guest_evaluate
#endif
    b .LrequestDone
.Lexhausted:
    adrp x10, .LrequestStack
    ldr x11, [x10, :lo12:.LrequestStack]
    mov sp, x11
#ifdef FUMA_VZ_STATE_PROGRAM
    mov x8, #1
#else
#ifdef FUMA_BRANCH_FOLD
    // Для измерения ноль означает недоступную стоимость, без байтов ответа.
    ldr x8, [sp, #104]
    cbz x8, 2f
    mov x0, #0
    b .LrequestDone
2:
#endif
    // Вместимость проверена до установки обработчика. Swift больше не вызываем.
    ldr x6, [sp, #56]
    adr x10, .LmemoryError
    mov x11, #(.LmemoryErrorEnd - .LmemoryError)
    mov x0, x11
    orr x0, x0, #(1 << 32)
1:  ldrb w12, [x10], #1
    strb w12, [x6], #1
    subs x11, x11, #1
    b.ne 1b
#endif
.LrequestDone:
    adrp x9, fuma_guest_exhausted
    str xzr, [x9, :lo12:fuma_guest_exhausted]
    adrp x10, .LrequestStack
    str xzr, [x10, :lo12:.LrequestStack]
    ldp x21, x22, [sp, #16]
    ldp x23, x26, [sp, #32]
    ldr x27, [sp, #48]
    ldp x20, x24, [sp, #64]
    ldp x28, x29, [sp, #80]
    ldr x30, [sp, #96]
    ldp d8, d9, [sp, #112]
    ldp d10, d11, [sp, #128]
    ldp d12, d13, [sp, #144]
    ldp d14, d15, [sp, #160]
    ldp x19, x25, [sp], #176
    ret
.LmemoryError:
    .ascii "предел-памяти"
.LmemoryErrorEnd:
    .pushsection .bss.probe, "aw", %nobits
    .balign 8
.LrequestStack: .space 8
    .popsection
    .p2align 2
#endif
