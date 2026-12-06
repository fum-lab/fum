    .p2align 2
.LevaluateRequest:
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
    mov x21, #2
    add x6, x20, #1024
.LfindStateSlot:
    ldr x0, [x6]
    cbz x0, .LstateSlotReady
    add x21, x21, #1
    cmp x21, #8
    b.hs .Lfailure
    add x6, x6, #512
    b .LfindStateSlot
.LstateSlotReady:
    mov x0, x6
    add x1, x20, #4096
.LverifyFreeTail:
    ldr x2, [x0], #8
    cbnz x2, .Lfailure
    cmp x0, x1
    b.lo .LverifyFreeTail
    sub x6, x6, #512
    adrp x0, .LstateProgram
    add x0, x0, :lo12:.LstateProgram
    mov x1, #(.LstateProgramEnd - .LstateProgram)
    mov x2, x20
    adrp x3, workspace
    add x3, x3, :lo12:workspace
    mov x4, #(1 << 20)
    adrp x5, eval_buffer
    add x5, x5, :lo12:eval_buffer
    bl fuma_guest_transition
    lsr x1, x0, #32
    cbnz x1, .Lfailure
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
    .text
#endif

.LprepareEvaluator:
    mov x25, x30 // Стек будет назначен после установки отображения RAM.
    // Образ PIE загружен VZ по адресу, который выбирает загрузчик.
    adr x9, .Limage
    adrp x10, rela_begin
    add x10, x10, :lo12:rela_begin
    adrp x11, rela_end
    add x11, x11, :lo12:rela_end
1:  cmp x10, x11
    b.hs 2f
    ldp x12, x13, [x10], #16
    ldr x14, [x10], #8
    cmp x13, #1027
    b.ne .Lfailure
    add x14, x9, x14
    str x14, [x9, x12]
    b 1b
2:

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
workspace: .space 1048576
eval_buffer:
#ifdef FUMA_VZ_EVALUATOR_SUITE
    .space 65536
#else
    .space 512
#endif
.space 131072
stack_end:

.text
