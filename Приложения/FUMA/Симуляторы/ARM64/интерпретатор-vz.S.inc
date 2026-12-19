    .p2align 2
.LevaluateRequest:
#ifdef FUMA_CYCLE_DISK
    b .LevaluateSuite
#endif
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x20, .Lsector
#ifndef FUMA_VZ_STATE_PROGRAM
    ldp w21, w22, [x20]
    cbz w21, .Lfailure
    add x0, x21, x22
    cmp x0, #1016
    b.hi .Lfailure
#endif
    mrs x24, SCTLR_EL1
    bl .LprepareEvaluator
#ifdef FUMA_VZ_STATE_PROGRAM
    // Сектор 0 — почтовый ящик событий, сектор 1 — исходный снимок.
    // Первый пустой сектор после снимка принимает новую версию.
    adr x23, .Ldesc
    ldr w23, [x23, #24]
    lsr x23, x23, #9
    mov x21, #2
    add x6, x20, #1024
.LfindStateSlot:
    ldr x0, [x6]
    cbz x0, .LstateSlotReady
    add x21, x21, #1
    cmp x21, x23
#ifdef FUMA_VZ_OPTIONAL_SNAPSHOT
    // При полном журнале x6 уже указывает на последний снимок.
    b.hs .LevaluateLastSnapshot
#else
    b.hs .Lfailure
#endif
    add x6, x6, #512
    b .LfindStateSlot
.LstateSlotReady:
    mov x0, x6
    add x1, x20, x23, lsl #9
.LverifyFreeTail:
    ldr x2, [x0], #8
    cbnz x2, .Lfailure
    cmp x0, x1
    b.lo .LverifyFreeTail
    sub x6, x6, #512
.LevaluateLastSnapshot:
    adrp x0, .LstateProgram
    add x0, x0, :lo12:.LstateProgram
    mov x1, #(.LstateProgramEnd - .LstateProgram)
    mov x2, x20
    adrp x3, workspace
    add x3, x3, :lo12:workspace
    mov x4, #(1 << 20)
    adrp x5, eval_buffer
    add x5, x5, :lo12:eval_buffer
#ifdef FUMA_VZ_OPTIONAL_SNAPSHOT
    bl fuma_guest_optional_transition
#else
    bl fuma_guest_transition
#endif
    lsr x1, x0, #32
#if defined(FUMA_VZ_LOAD_PROGRAM) || defined(FUMA_VZ_OPTIONAL_SNAPSHOT)
    // Отказ повтора завершает запрос без записи сектора.
    cmp x1, #3
    b.eq .Lstop
#endif
    cbnz x1, .Lfailure
#ifdef FUMA_VZ_OPTIONAL_SNAPSHOT
    cmp x21, x23
    b.lo .LencodeSnapshot
    // Ответ VirtIO в почтовом ящике. Событие остаётся доступным хосту.
    mov x21, #0
    mov w9, #1
    str w9, [x20, #4]
    b .LflushReplySector
.LencodeSnapshot:
#endif
#else
    add x0, x20, #8
    mov x1, x21
    add x2, x0, x21
    mov x3, x22
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    mov x7, #504
    bl fuma_guest_evaluate
#ifdef FUMA_VZ_REPLAY_PAIR
    // Пустой второй блок сохраняет протокол одного запроса.
    ldr w9, [x20, #2048]
    cbz w9, .LsingleReply
    cmp x0, #1
    b.ne .Lfailure
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    ldrb w23, [x6]
    sub w10, w23, #48
    cmp w10, #3
    b.hi .Lfailure
    cmp w9, #1007
    b.hi .Lfailure
    ldr w10, [x20, #2052]
    cmp w10, #9
    b.ne .Lfailure
    add x0, x20, #2056
    mov w1, w9
    add x2, x0, x1
    ldrb w10, [x2, #3]
    cmp w10, #48
    b.ne .Lfailure
    strb w23, [x2, #3]
    mov x3, #9
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    mov x7, #504
    bl fuma_guest_evaluate
    cmp x0, #1
    b.ne .Lfailure
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    ldrb w10, [x6]
    sub w9, w10, #48
    cmp w9, #1
    b.hi .Lfailure
    strb w10, [x6, #1]
    strb w23, [x6]
    mov x0, #2
.LsingleReply:
#endif
#endif
    mov x23, x0
    mov x0, x20
    mov x1, #0
    mov x2, #512
    bl memset
    str x23, [x20]
    add x0, x20, #8
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    mov w2, w23
    bl memcpy
.LflushReplySector:
    // Передачу сектора VirtIO выполняем после очистки его строк кэша до PoC.
    mrs x0, CTR_EL0
    ubfx x0, x0, #16, #4
    mov x1, #4
    lsl x1, x1, x0
    sub x2, x1, #1
    bic x0, x20, x2
    add x2, x20, #512
3:  dc cvac, x0
    add x0, x0, x1
    cmp x0, x2
    b.lo 3b
    dsb sy
    msr SCTLR_EL1, x24
    isb
    bl .LwriteResult
    cbnz w0, .Lfailure
    b .Lstop

#ifdef FUMA_VZ_STATE_PROGRAM
    .section .rodata.cases, "a"
.LstateProgram:
    .incbin FUMA_VZ_STATE_PROGRAM
.LstateProgramEnd:
    .text
#endif
#ifdef FUMA_VZ_EVALUATOR_SUITE
.LevaluateSuite:
#if defined(FUMA_CYCLE_GRAPH) || defined(FUMA_CYCLE_DISK)
#include "цикл-выпуска.S.inc"
#else
    bl .LprepareEvaluator
    adrp x19, .Lcases
    add x19, x19, :lo12:.Lcases
    mov x25, #FUMA_GUEST_COUNT
.LnextEvaluation:
    ldr x0, [x19]
    ldp w1, w3, [x19, #8]
    ldp w21, w22, [x19, #16]
    add x2, x19, #24
    add x23, x2, x3
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    mov x7, #(1 << 16)
    bl fuma_guest_evaluate
    orr x21, x22, x21, lsl #32
    cmp x0, x21
    b.ne .Lfailure
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    mov x1, x23
    mov x2, x22
    bl memcmp
    cbnz w0, .Lfailure
    add x19, x23, x22
    add x19, x19, #7
    and x19, x19, #-8
    subs x25, x25, #1
    b.ne .LnextEvaluation
    b .Lstop

    .section .rodata.cases, "a"
    .balign 8
.Lcases:
#include FUMA_GUEST_CASES
#endif
    .text
#endif

.LprepareEvaluator:
    mov x25, x30 // Стек будет назначен после установки отображения RAM.
    adr x9, .Limage
#include "относительные-адреса-vz.S.inc"
    bl .LmapNormalRAM
    mov x0, #(3 << 20)
    msr CPACR_EL1, x0
    isb
    adrp x0, permanent
    add x0, x0, :lo12:permanent
    mov x1, #(1 << 20)
    adrp x2, stack_end
    add x2, x2, :lo12:stack_end
    mov sp, x2
    bl fuma_guest_initialize
    cbz x0, .Lfailure
    ret x25

.section .bss.probe, "aw", %nobits
.balign 16
permanent: .space 1048576
#ifdef FUMA_VZ_LOAD_PROGRAM
.balign 4096
workspace: .space 1048576 - 16384
.LloadWindow: .space 16384
#else
workspace: .space 1048576
#endif
eval_buffer:
#ifdef FUMA_VZ_EVALUATOR_SUITE
    .space 65536
#else
    .space 512
#endif
.space 131072
stack_end:

.text
