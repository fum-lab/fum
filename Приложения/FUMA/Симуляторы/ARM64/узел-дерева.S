// Родитель публикует снимок, листья возвращают пару (поколение, бит).
.section .text.boot,"ax"
.global _start
_start:
.Limage:
    b primary
    .long 0
    .quad 0
    .quad image_end - _start
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
primary:
    bl .LmapNormalRAM
    adr x19, slots
    adr x9, stacks
    add sp, x9, #4, lsl #12
    mov x21, #1
1:
    movz x0, #3
    movk x0, #0xc400, lsl #16
    mov x1, x21
    adr x2, child
    mov x3, x21
    hvc #0
    cbnz x0, .Lfailure
    add x21, x21, #1
    cmp x21, #3
    b.ne 1b
    mov x21, #1
    mov x22, #0
    add x23, x19, #128
    add x24, x19, #256
round:
    orr x9, x22, x21, lsl #1
    stlr x9, [x19]
2:
    ldar x9, [x23]
    ldar x10, [x24]
    lsr x11, x9, #1
    cmp x11, x21
    b.ne 2b
    lsr x11, x10, #1
    cmp x11, x21
    b.ne 2b
    and x9, x9, #1
    and x10, x10, #1
    cmp x9, x22
    b.ne .Lfailure
    cmp x10, x22
    b.eq .Lfailure
    orr x0, x9, x10, lsl #1
    bl run_merge
    cmp x0, #1
    b.hi .Lfailure
#ifndef FUMA_DROP_FEEDBACK
    mov x22, x0
#else
    mov x22, #0
#endif
    // Независимая проверка всей траектории.
    and x9, x21, #1
    cmp x22, x9
    b.ne .Lfailure
    // Передаём принятое действие рабочему получателю только после согласования.
    add x12, x19, #512
    orr x9, x22, x21, lsl #1
    stlr x9, [x12]
    add x12, x19, #640
8:
    ldar x9, [x12]
    cmp x9, x21
    b.ne 8b
    ldr x10, [x19, #768]
    ldr x11, [x19, #896]
    cmp x10, x11
    b.ne .Lfailure
    add x9, x21, #1
    add x9, x21, x9, lsr #1
    cmp x10, x9
    b.ne .Lfailure
    cmp x21, #4096
    add x21, x21, #1
    b.ne round
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lfailure:
    wfe
    b .Lfailure
// Локальные x26 и x27 хранят номер и накопленный результат получателя.
.macro deliver target
    mov x0, x21
    mov x1, x26
    mov x2, x28
    mov x3, x27
    bl \target
    tbnz x0, #63, .Lfailure
    mov x27, x0
    mov x26, x21
    // Повтор той же команды не меняет счётчик.
    mov x0, x21
    mov x1, x26
    mov x2, x28
    mov x3, x27
    bl \target
    cmp x0, x27
    b.ne .Lfailure
.endm
child:
    mrs x20, mpidr_el1
    and x20, x20, #255
    cmp x0, x20
    b.ne .Lfailure
    adr x0, .LramTable
    bl .LactivateNormalRAM
    adr x19, slots
    add x23, x19, x20, lsl #7
    adr x9, stacks
    add x9, x9, x20, lsl #14
    add sp, x9, #4, lsl #12
    mov x26, #0
    mov x27, #0
    mov x21, #1
3:
    ldar x9, [x19]
    lsr x10, x9, #1
    cmp x10, x21
    b.ne 3b
    and x0, x9, #1
    cmp x20, #1
    b.ne 4f
#ifdef FUMA_BRANCH
    // Четыре локальных продолжения без ожидания второго листа.
    mov x24, #4
6:
    bl run_live
    cmp x0, #1
    b.hi .Lfailure
    subs x24, x24, #1
    b.ne 6b
    add x25, x19, #384
    stlr x21, [x25]
#else
    bl run_live
#endif
    b 5f
4:
#ifdef FUMA_BRANCH
    // Контроль задержки: второй лист не может ответить раньше четвёртого шага.
    add x25, x19, #384
7:
    ldar x9, [x25]
    cmp x9, x21
    b.ne 7b
#endif
    bl run_trial
    cmp x0, #1
    b.hi .Lfailure
    mov x28, x0
    deliver run_model
    str x27, [x19, #768]
    mov x0, x28
5:
    cmp x0, #1
    b.hi .Lfailure
    orr x9, x0, x21, lsl #1
    stlr x9, [x23]
    cmp x20, #1
    b.ne 10f
    add x12, x19, #512
9:
    ldar x9, [x12]
    lsr x10, x9, #1
    cmp x10, x21
    b.ne 9b
    and x28, x9, #1
#ifdef FUMA_SHARED_RECEIPT
    mov x26, x21
#endif
    deliver run_actual
    str x27, [x19, #896]
    add x12, x19, #640
    stlr x21, [x12]
10:
    add x21, x21, #1
    b 3b
#define FUMA_VZ_EVALUATOR
#include "ram-mmu.S.inc"
    .balign 128
slots: .space 1024, 0
stacks: .space 49152, 0
