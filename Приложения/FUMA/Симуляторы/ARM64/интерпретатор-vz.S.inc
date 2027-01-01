    .p2align 2
#ifdef FUMA_VZ_STATE_CAPACITY
// До включения MMU сохраняем последний снимок рядом с почтовым ящиком.
// Следующие страницы используют одно и то же окно за снимком и записями вызовов.
.LkeepSnapshot:
    add x1, x20, #FUMA_SNAPSHOT_OFFSET
    mov x2, #64
1:  ldr x3, [x6], #8
    str x3, [x1], #8
    subs x2, x2, #1
    b.ne 1b
    ret
.LnextJournalPage:
    adr x10, .Lrequest
    str x22, [x10, #8]
    add x22, x22, #8
    add x6, x20, #FUMA_JOURNAL_OFFSET
    add x7, x6, #4096
    adr x10, .Ldesc
    str x6, [x10, #16]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    uxth w12, w12
    mov w13, #4097
    mov x16, x28
    b .LsubmitBlock
#endif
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
#ifndef FUMA_VZ_STATE_CAPACITY
    bl .LprepareEvaluator
#endif
#ifdef FUMA_VZ_STATE_PROGRAM
    // Сектор 0 — почтовый ящик событий, перед журналом — исходный снимок.
    // Первый пустой сектор после снимка принимает новую версию.
#ifdef FUMA_VZ_STATE_CAPACITY
    mov x22, #8
    add x7, x20, #4096
#else
    // При загрузке программы за журналом в том же запросе идут страницы кода.
    mov x23, #FUMA_STATE_SECTORS
#endif
    // За запросом и необязательными записями следуют снимок и журнал.
    mov x21, #(FUMA_JOURNAL_OFFSET / 512)
    add x6, x20, #FUMA_JOURNAL_OFFSET
.LfindStateSlot:
    ldr x0, [x6]
    cbz x0, .LstateSlotReady
    add x21, x21, #1
    cmp x21, x23
#ifdef FUMA_VZ_OPTIONAL_SNAPSHOT
    // При полном журнале x6 уже указывает на последний снимок.
    b.hs .LevaluateLastSnapshot
#elif defined(FUMA_CALL_STORE)
    // Нет места для ответа. Хост отличает заполнение по отсутствию нового снимка.
    b.hs .Lstop
#else
    b.hs .Lfailure
#endif
#ifdef FUMA_VZ_STATE_CAPACITY
    cmp x21, x22
    b.ne 1f
    bl .LkeepSnapshot
    bl .LnextJournalPage
    cbnz w0, .Lfailure
    b .LfindStateSlot
1:
#endif
    add x6, x6, #512
    b .LfindStateSlot
.LstateSlotReady:
    mov x0, x6
#ifdef FUMA_VZ_STATE_CAPACITY
    sub x6, x6, #512
    bl .LkeepSnapshot
    mov x1, x7
#else
    add x1, x20, x23, lsl #9
#endif
.LverifyFreeTail:
    ldr x2, [x0], #8
    cbnz x2, .Lfailure
    cmp x0, x1
    b.lo .LverifyFreeTail
#ifdef FUMA_VZ_STATE_CAPACITY
    cmp x22, x23
    b.hs .LjournalReady
    bl .LnextJournalPage
    cbnz w0, .Lfailure
    mov x0, x6
    mov x1, x7
    b .LverifyFreeTail
.LevaluateLastSnapshot:
    bl .LkeepSnapshot
.LjournalReady:
    adr x10, .Ldesc
    str x20, [x10, #16]
    bl .LprepareEvaluator
    add x6, x20, #FUMA_SNAPSHOT_OFFSET
#else
    sub x6, x6, #512
.LevaluateLastSnapshot:
#endif
    adrp x0, .LstateProgram
    add x0, x0, :lo12:.LstateProgram
    mov x1, #(.LstateProgramEnd - .LstateProgram)
    mov x2, x20
    adrp x3, workspace
    add x3, x3, :lo12:workspace
    mov x4, #(1 << 20)
    adrp x5, eval_buffer
    add x5, x5, :lo12:eval_buffer
#ifdef fuma_guest_transition
    bl fuma_guest_transition
#else
    bl .LevaluateIsolated
    // При исчерпании арены снимок и событие остаются на диске без изменений.
    cbnz x8, .Lstop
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
    bl .LevaluateIsolated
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
    bl .LevaluateIsolated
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

#ifdef FUMA_CALL_STORE
    .global fuma_call_slots
fuma_call_slots:
    mov x0, #FUMA_CALL_SLOTS
    ret
#endif

#ifdef FUMA_VZ_STATE_PROGRAM
    .section .rodata.cases, "a"
.LstateProgram:
#ifdef FUMA_VZ_LOAD_PROGRAM
    .long .LreserveEnd - .LreserveStart
.LreserveStart:
    .incbin FUMA_VZ_RESERVE_PROGRAM
.LreserveEnd:
#endif
    .incbin FUMA_VZ_STATE_PROGRAM
.LstateProgramEnd:
    .text
#endif
#if defined(FUMA_SUITE_WORK_MIB)
#if !defined(FUMA_VZ_EVALUATOR_SUITE) || defined(FUMA_CYCLE_GRAPH) || defined(FUMA_CYCLE_DISK) || defined(FUMA_VZ_LOAD_PROGRAM) || FUMA_SUITE_WORK_MIB < 1
#error "FUMA_SUITE_WORK_MIB requires a positive size and an isolated evaluator suite"
#endif
#define WORK_MIB FUMA_SUITE_WORK_MIB
#elif defined(FUMA_CHAIN_SIZE)
#define WORK_MIB 8
#else
#define WORK_MIB 1
#endif
#ifdef FUMA_VZ_EVALUATOR_SUITE
.LevaluateSuite:
#if defined(FUMA_CYCLE_GRAPH) || defined(FUMA_CYCLE_DISK)
#include "цикл-выпуска.S.inc"
#else
    bl .LprepareEvaluator
#ifdef FUMA_GUEST_TRANSFER
    // Проверяем весь неизменный суффикс до первого вызова.
    sub sp, sp, #32
    adrp x0, .Lsuffix
    add x0, x0, :lo12:.Lsuffix
    adrp x1, .Lfinal
    add x1, x1, :lo12:.Lfinal
    sub x1, x1, x0
    lsr x3, x1, #32
    cbnz x3, .Lfailure
    mov x2, sp
    bl fuma_program_digest
    cbnz w0, .Lfailure
    mov x0, sp
    adrp x1, .LsuffixDigest
    add x1, x1, :lo12:.LsuffixDigest
    mov x2, #32
    bl memcmp
    add sp, sp, #32
#ifdef FUMA_PROBE_SUFFIX_MISMATCH
    cbnz w0, .Lstop
    b .Lfailure
#else
    cbnz w0, .Lfailure
#endif
#endif
    adrp x19, .Lcases
    add x19, x19, :lo12:.Lcases
    mov x25, #FUMA_GUEST_COUNT
#ifdef FUMA_CHAIN_SIZE
    adrp x26, .LchainResults
    add x26, x26, :lo12:.LchainResults
    adrp x27, .LchainResultsEnd
    add x27, x27, :lo12:.LchainResultsEnd
#endif
.LnextEvaluation:
    ldr x0, [x19]
    ldp w1, w3, [x19, #8]
    ldp w21, w22, [x19, #16]
    add x2, x19, #24
    add x23, x2, x3
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    sub x5, x6, x4
    mov x7, #(1 << 16)
    bl .LevaluateIsolated
    orr x21, x22, x21, lsl #32
    cmp x0, x21
    b.ne .Lfailure
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    mov x1, x23
    mov x2, x22
    bl memcmp
    cbnz w0, .LevaluationMismatch
#ifdef FUMA_GUEST_TRANSFER
    // Длина проверена по тому же эталону, которым задан размер окна.
    cmp x25, #1
    b.eq .LafterTransfer
    adrp x0, .Ltransfer
    add x0, x0, :lo12:.Ltransfer
#if FUMA_GUEST_COUNT == 3
    adrp x9, .LthirdInput
    add x9, x9, :lo12:.LthirdInput
    cmp x25, #2
    csel x0, x9, x0, eq
#endif
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    mov x2, x22
    bl memcpy
.LafterTransfer:
#endif
#ifdef FUMA_CHAIN_SIZE
    // Сохраняем граф из первого ответа до повторного использования буфера.
    cmp x25, #FUMA_GUEST_COUNT
    b.ne .LchainRun
    mov x9, #FUMA_CHAIN_SIZE
    cmp x21, x9
    b.ne .Lfailure
    adrp x0, .LbuiltGraph
    add x0, x0, :lo12:.LbuiltGraph
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    mov x2, x22
    bl memcpy
    b .LchainNext
.LchainRun:
    lsr x9, x21, #32
    cbnz x9, .LchainNext
    cmp x26, x27
    b.hs .Lfailure
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x2, x1, x22
#include "восемь-байтов-json.S.inc"
    // Допускаем только SUB W0,W0,#imm12 и RET.
    mov x8, x3
    bfc x8, #10, #12
    movz x9, #0x5100, lsl #16
    movk x9, #0x03c0, lsl #32
    movk x9, #0xd65f, lsl #48
    cmp x8, x9
    b.ne .Lfailure
    adrp x10, .LchainCode
    add x10, x10, :lo12:.LchainCode
    str x3, [x10]
    dc cvau, x10
    dsb ish
    ic ivau, x10
    dsb ish
    isb
    mov w0, #32768
    blr x10
    ldr w9, [x26], #4
    cmp w0, w9
    b.ne .LresultMismatch
.LchainNext:
#endif
    add x19, x23, x22
    add x19, x19, #7
    and x19, x19, #-8
    subs x25, x25, #1
    b.ne .LnextEvaluation
#if defined(FUMA_PROBE_graph) || defined(FUMA_PROBE_bytes) || defined(FUMA_PROBE_result)
    b .Lfailure
#endif
#ifdef FUMA_CHAIN_SIZE
    cmp x26, x27
    b.ne .Lfailure
#endif
    b .Lstop

    // Успех отрицательной пробы возможен только на выбранном сравнении.
.LevaluationMismatch:
#if defined(FUMA_PROBE_graph)
    cmp x25, #FUMA_GUEST_COUNT
    b.eq .Lstop
#elif defined(FUMA_PROBE_bytes)
    cmp x25, #(FUMA_GUEST_COUNT - 1)
    b.eq .Lstop
#endif
    b .Lfailure
#ifdef FUMA_CHAIN_SIZE
.LresultMismatch:
#ifdef FUMA_PROBE_result
    cmp x25, #(FUMA_GUEST_COUNT - 1)
    b.eq .Lstop
#endif
    b .Lfailure
#endif

#ifdef FUMA_GUEST_TRANSFER
    .section .data.cases, "aw"
#else
    .section .rodata.cases, "a"
#endif
    .balign 8
.Lcases:
#include FUMA_GUEST_CASES
#endif
    .text
#endif

#ifndef fuma_guest_transition
#include "граница-запроса.S.inc"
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
#ifdef FUMA_CHAIN_SIZE
.balign 4096
.LchainCode: .space 4096
#endif
.balign 16
permanent: .space 1048576
#ifdef FUMA_VZ_LOAD_PROGRAM
.balign 4096
workspace: .space 1048576 - 16384
.LloadWindow: .space 16384
#else
workspace: .space (WORK_MIB << 20)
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
