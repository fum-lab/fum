// Одно тождественное отображение RAM для минимального гостя VZ.
// Автономный выпуск дополнительно отображает страницу уведомления диска.
    .p2align 2
.LmapNormalRAM:
#ifdef FUMA_VZ_EVALUATOR
    adrp x0, .LramTable
    add x0, x0, :lo12:.LramTable
#else
    // Сырой образ извлекается без линковки. ADR вычисляется ассемблером.
    adr x0, .LramTable
#endif
    adr x1, .Limage
#ifdef FUMA_VZ_EVALUATOR
    adrp x2, image_end
    add x2, x2, :lo12:image_end
#elif defined(FUMA_VZ_INITIAL_DATA)
    ldr x2, [x1, #16]
    add x2, x1, x2
#else
    adr x2, .Lend
#endif
    sub x2, x2, #1
    lsr x1, x1, #30
    cmp x1, x2, lsr #30
    b.ne .Lfailure
    cmp x1, #512
    b.hs .Lfailure
    lsl x2, x1, #30
    // Дескриптор блока уровня 1: AF, Inner Shareable, AttrIndx 0.
    orr x2, x2, #0x700
#ifdef FUMA_VZ_INITIAL_DATA
    orr x2, x2, #0x80
#endif
    orr x2, x2, #1
#ifdef FUMA_VZ_GRAPH_RECORD
    orr x2, x2, #0x40000000000000 // UXN для исходного блока RAM.
#endif
#if defined(FUMA_AUTO_ADVANCE) || defined(FUMA_VZ_LOAD_PROGRAM)
#ifdef FUMA_VZ_LOAD_PROGRAM
#define FUMA_CODE_START .LloadWindow
#define FUMA_CODE_PAGES 4
#else
#define FUMA_CODE_START image_end
#define FUMA_CODE_PAGES (3 * FUMA_CODE_BANKS)
#endif
    // Не восстанавливаем права старых страниц при повторном входе в MMU.
    ldr x3, [x0, x1, lsl #3]
    cbz x3, .LcreateMappings
    mrs x3, SCTLR_EL1
    tbz x3, #0, .LactivateNormalRAM
    ret
.LcreateMappings:
#ifdef FUMA_AUTO_ADVANCE
    // Общая таблица L2 и отдельная страница notify на каждую очередь.
    adr x3, .LcycleIO
    ldr x3, [x3, #8]
    cbz x3, .Lfailure
    tst x3, #1
    b.ne .Lfailure
    lsr x4, x3, #30
    cmp x4, #512
    b.hs .Lfailure
    cmp x4, x1
    b.eq .Lfailure
    adrp x5, .LnotifyL2
    add x5, x5, :lo12:.LnotifyL2
    orr x6, x5, #3
    str x6, [x0, x4, lsl #3]
    mov x8, #4096
.LmapNotify:
    ubfx x4, x3, #21, #9
    ldr x6, [x5, x4, lsl #3]
    cbnz x6, .Lfailure
    add x6, x5, x8
    orr x6, x6, #3
    str x6, [x5, x4, lsl #3]
    add x5, x5, x8
    ubfx x4, x3, #12, #9
    and x6, x3, #-4096
    mov x7, #0x407 // AF, AttrIndx 1 (Device-nGnRnE), EL1 RW.
    orr x6, x6, x7
    orr x6, x6, #0x60000000000000 // PXN и UXN.
    str x6, [x5, x4, lsl #3]
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cmp x8, #4096
    b.ne .LnotifyReady
    ldr x6, .LtxNotify
    cbz x6, .Lfailure
    tst x6, #1
    b.ne .Lfailure
    eor x4, x6, x3
    lsr x4, x4, #30
    cbnz x4, .Lfailure
    mov x3, x6
    sub x5, x5, x8
    add x8, x8, #4096
    b .LmapNotify
.LnotifyReady:
#endif
#endif
    adrp x3, .LcodeL2
    add x3, x3, :lo12:.LcodeL2
    orr x4, x3, #3
    str x4, [x0, x1, lsl #3]
    mov x4, xzr
1:  str x2, [x3, x4, lsl #3]
    add x2, x2, #512, lsl #12
    add x4, x4, #1
    cmp x4, #512
    b.lo 1b
    // Резерв может пересекать границу блока 2 МиБ.
    adrp x4, FUMA_CODE_START
    add x4, x4, :lo12:FUMA_CODE_START
#ifdef FUMA_AUTO_ADVANCE
    // Две таблицы L3 покрывают окно в 2 МиБ при любом смещении начала.
    add x5, x4, #512, lsl #12
#else
    add x5, x4, #FUMA_CODE_PAGES, lsl #12
#endif
    sub x5, x5, #1
    eor x6, x5, x4
    lsr x6, x6, #30
    cbnz x6, .Lfailure
    and x4, x4, #-2097152
    adrp x6, .LcodeL3
    add x6, x6, :lo12:.LcodeL3
2:  ubfx x7, x4, #21, #9
    orr x8, x6, #3
    str x8, [x3, x7, lsl #3]
    orr x7, x4, #0x700
    orr x7, x7, #3
    mov x8, #512
3:  str x7, [x6], #8
    add x7, x7, #4096
    subs x8, x8, #1
    b.ne 3b
    add x4, x4, #512, lsl #12
    cmp x4, x5
    b.ls 2b
    // Свободные страницы выпуска недоступны для исполнения EL1 и EL0.
    adrp x4, FUMA_CODE_START
    add x4, x4, :lo12:FUMA_CODE_START
    ubfx x5, x4, #12, #9
    adrp x6, .LcodeL3
    add x6, x6, :lo12:.LcodeL3
    add x6, x6, x5, lsl #3
    mov x5, #FUMA_CODE_PAGES
4:  ldr x7, [x6]
    orr x7, x7, #0x60000000000000
    str x7, [x6], #8
    subs x5, x5, #1
    b.ne 4b
#else
    str x2, [x0, x1, lsl #3]
#endif
#ifdef FUMA_VZ_GRAPH_RECORD
    mov x4, #(record_code_va >> 30)
    cmp x1, x4
    b.eq .Lfailure
    adr x5, .LrecordL2
    orr x2, x5, #3
    str x2, [x0, x4, lsl #3]
    adr x6, .LrecordL3
    orr x2, x6, #3
    str x2, [x5]
    adr x2, .LrunRecordEL0
    tst x2, #0xfff
    b.ne .Lfailure
    orr x2, x2, #0x700
    orr x2, x2, #0xc0 // AP=11: чтение, без записи.
    orr x2, x2, #0x20000000000000 // PXN для отображения EL0.
    orr x2, x2, #3
    str x2, [x6]
#endif
#ifdef FUMA_VZ_PAGE_PROBE
    // 48-битный TTBR0, тождественная RAM в L0[0], отдельная ветвь
    // таблиц для соседних виртуальных страниц.
#ifdef FUMA_SESSION_PAGE
    // За кадрами данных следует проверенный диапазон таблиц.
    ldr w8, .LsessionFrames
    add x3, x19, x8, lsl #12
    ldr x6, .LsessionTableLimit
    mov x5, x3
1:  stp xzr, xzr, [x5], #16
    cmp x5, x6
    b.lo 1b
#else
    adr x3, .LpageL0
#endif
    orr x2, x0, #3
    str x2, [x3]
#ifdef FUMA_SESSION_PAGE
    loadPageAddress x4
    add x5, x3, #4096
    adr x7, .LsessionSlots
    ldr w8, .LsessionPages
1:  mov x9, x3
    mov x10, #39
2:  lsr x11, x4, x10
    and x11, x11, #511
    add x11, x9, x11, lsl #3
    ldr x9, [x11]
    cbnz x9, 3f
    cmp x5, x6
    b.hs .Lfailure
    orr x9, x5, #3
    str x9, [x11]
    add x5, x5, #4096
3:  and x9, x9, #-4096
    sub x10, x10, #9
    cmp x10, #12
    b.hi 2b
    ubfx x11, x4, #12, #9
    add x11, x9, x11, lsl #3
    str xzr, [x11]
    str x11, [x7], #8
    add x4, x4, #4096
    subs x8, x8, #1
    b.ne 1b
    cmp x5, x6
    b.ne .Lfailure
#else
    ldr x4, =page_address
    adr x5, .LpageL1
    orr x2, x5, #3
    ubfx x6, x4, #39, #9
    str x2, [x3, x6, lsl #3]
    adr x7, .LpageL2
    orr x2, x7, #3
    ubfx x6, x4, #30, #9
    str x2, [x5, x6, lsl #3]
    adr x5, .LpageL3
    orr x2, x5, #3
    ubfx x6, x4, #21, #9
    str x2, [x7, x6, lsl #3]
    ubfx x6, x4, #12, #9
    add x5, x5, x6, lsl #3
#ifndef FUMA_PAGE_AUTO
    orr x2, x19, #0x700
    orr x2, x2, #3
    str x2, [x5]
#endif
#ifdef FUMA_VZ_PAGE_PAGING
    add x2, x19, #4096
#else
    adr x2, .LpageCommon
#endif
    orr x2, x2, #0x700
    orr x2, x2, #3
    str x2, [x5, #8]
#endif
    mov x0, x3
#endif
.LactivateNormalRAM:
    msr TTBR0_EL1, x0
#if defined(FUMA_VZ_BLOCK_MMU) || defined(FUMA_VZ_PAGE_PROBE) || defined(FUMA_VZ_GRAPH_RECORD)
    mov x0, #0x44 // Normal Non-cacheable при передаче буферов между режимами.
#else
    mov x0, #255 // Normal Write-Back, Read/Write Allocate.
#endif
    msr MAIR_EL1, x0
    mrs x0, ID_AA64MMFR0_EL1
    and x0, x0, #0xf
    lsl x0, x0, #32 // IPS соответствует PARange.
#ifdef FUMA_VZ_PAGE_PROBE
    mov x1, #0x3510 // TTBR0: 48 бит.
#else
    mov x1, #0x3519 // TTBR0: 39 бит, 4 КиБ, Inner Shareable, Write-Back.
#endif
    orr x0, x0, x1
    orr x0, x0, #0x800000 // TTBR1 отключён.
    msr TCR_EL1, x0
    dsb sy
    tlbi vmalle1
    dsb sy
    isb
    mrs x0, SCTLR_EL1
    orr x0, x0, #1
    orr x0, x0, #4
    orr x0, x0, #0x1000
    msr SCTLR_EL1, x0
    isb
    ret

    .balign 4096, 0
.LramTable:
    .space 4096, 0
#if defined(FUMA_AUTO_ADVANCE) || defined(FUMA_VZ_LOAD_PROGRAM)
    .pushsection .bss.probe, "aw", %nobits
    .balign 4096
.LcodeL2: .space 4096
.LcodeL3: .space 8192
#ifdef FUMA_AUTO_ADVANCE
.LnotifyL2: .space 8192
#ifdef FUMA_CYCLE_DIAGNOSTICS
    .space 4096
#endif
#endif
    .popsection
#endif

#ifdef FUMA_VZ_LOAD_PROGRAM
#include "смена-прав-кода.S.inc"
    .global fuma_seal_code
fuma_seal_code:
    adrp x10, .LloadWindow
    add x10, x10, :lo12:.LloadWindow
    sub x11, x0, x10
    cmp x11, #4, lsl #12
    b.hs .Lfailure
    and x10, x10, #-2097152
    sub x11, x0, x10
    lsr x11, x11, #12
    adrp x17, .LcodeL3
    add x17, x17, :lo12:.LcodeL3
    add x17, x17, x11, lsl #3
    and x14, x0, #-4096
    orr x14, x14, #0x700
    orr x14, x14, #3
    orr x14, x14, #0x60000000000000
    ldr x11, [x17]
    cmp x11, x14
    b.ne .Lfailure
    bic x14, x14, #0x20000000000000
    orr x14, x14, #0x80
    stp x20, x30, [sp, #-16]!
    mov x20, x0
    bl .LchangeCodeAccess
    ldp x20, x30, [sp], #16
    ret
#endif

#ifdef FUMA_VZ_PAGE_PROBE
    .ltorg
#ifdef FUMA_SESSION_PAGE
    .balign 8
.LsessionSlots: .space 34 * 8, 0
#else
    .balign 4096, 0
.LpageL0: .space 4096, 0
.LpageL1: .space 4096, 0
.LpageL2: .space 4096, 0
.LpageL3: .space 4096, 0
#endif
#endif

#ifdef FUMA_VZ_GRAPH_RECORD
    .balign 4096, 0
.LrecordL2: .space 4096, 0
.LrecordL3: .space 4096, 0
#endif
