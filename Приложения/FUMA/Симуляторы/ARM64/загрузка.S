// Образ ARM64 с заголовком Image. После заголовка исполняется только код FUMA.
.text
#ifdef FUMA_VZ_EVALUATOR
    .global _start
_start:
#endif
.Limage:
    b .Lstart
    .long 0
#ifdef FUMA_VZ
    .quad 0
#else
    .quad 0x80000
#endif
#ifdef FUMA_VZ_EVALUATOR
    .quad image_end - .Limage
#else
    .quad .Lend - .Limage
#endif
    .quad 0xA // 4 КиБ, размещение по выбору загрузчика
    .quad 0
    .quad 0
    .quad 0
    .long 0x644d5241
    .long 0

#if defined(FUMA_CASES_EL0) || defined(FUMA_VZ_GRAPH_RECORD)
.macro enter_fuma_el0 target
    mrs x11, CurrentEL
    cmp x11, #4
    b.ne .Lfailure
    adr x11, .Lvectors
    msr VBAR_EL1, x11
    adr x11, \target
    msr ELR_EL1, x11
    mov x11, #0x3c0 // EL0t с маскированными прерываниями.
    msr SPSR_EL1, x11
    isb
    eret
.endm

.macro check_fuma_svc resume
    mrs x11, ELR_EL1
    adr x12, \resume
    cmp x11, x12
    b.ne .Lfailure
    mrs x11, SPSR_EL1
    tst x11, #0x1f
    b.ne .Lfailure
    mrs x11, ESR_EL1
    lsr x12, x11, #26
    cmp x12, #0x15 // SVC из AArch64.
    b.ne .Lfailure
    uxth w11, w11
    mov w12, #0x4655
    cmp w11, w12
    b.ne .Lfailure
.endm
#endif

.Lstart:
#ifdef FUMA_A64_FIELD_CODE
    b .LcheckObjectField
#endif
#ifdef FUMA_A64_PREFIX_CODE
    b .LcheckPrefixes
#endif
#ifdef FUMA_VZ_EVALUATOR_SUITE
    b .LevaluateSuite
#endif
#ifdef FUMA_VZ_RAM_ATOMICS
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne .Lfailure
#ifdef FUMA_RAM_NO_MMU
    adr x0, .LramVectors
    msr VBAR_EL1, x0
    isb
#else
    bl .LmapNormalRAM
#endif
    adr x0, .LramCell
.LramLoad:
#ifdef FUMA_RAM_LDAXR_WORD
    .inst FUMA_RAM_LDAXR_WORD
#else
    ldaxr x1, [x0]
#endif
    cmp x1, #41
    b.ne .Lfailure
    add x1, x1, #1
#ifdef FUMA_RAM_STLXR_WORD
    .inst FUMA_RAM_STLXR_WORD
#else
    stlxr w2, x1, [x0]
#endif
    cbnz w2, .LramLoad
    ldr x1, [x0]
    cmp x1, #FUMA_EXPECTED
    b.ne .Lfailure
#ifdef FUMA_RAM_NO_MMU
    b .Lfailure // Контроль засчитывается только через обработчик исключения.
#else
    b .Lstop
#endif
    .balign 8
.LramCell:
    .quad 41
#endif
#ifdef FUMA_VZ_FDT
    mov x29, x0
#endif
#ifdef FUMA_CASES
#ifdef FUMA_CASES_EL0
    mov x24, #0
.LrunCases:
#endif
    adr x19, .Lcases
    adr x20, .LcasesEnd
.LnextCase:
    ldp x0, x1, [x19], #16
    ldr x2, [x19], #8
    bl .Lcompute
    ldp x21, x22, [x19], #16
    cmp x0, x21
    b.ne .Lfailure
    cmp x1, x22
    b.ne .Lfailure
    cmp x19, x20
    b.lo .LnextCase
#ifdef FUMA_CASES_EL0
    cbz x24, .LenterCasesEL0
    svc #FUMA_CASES_EL0
.LcasesAfterSvc:
    b .Lhalt
#else
#ifndef FUMA_VZ
    adr x21, .LcasesOK
    bl .LwriteString
#endif
    b .Lstop
#endif
#endif
// Ограниченный профиль VZ Generic ARM64: функция 0 каждого устройства на шине 0.
#ifdef FUMA_VZ_XHCI
    mov x9, #0x40000000
    mov w10, #32
    movz w11, #0x0330
    movk w11, #0x000c, lsl #16
.LscanXHCI:
    ldr w12, [x9, #8]
    lsr w12, w12, #8
    cmp w12, w11
    b.eq .LprobeXHCI
    add x9, x9, #0x8000
    subs w10, w10, #1
    b.ne .LscanXHCI
    b .Lfailure
// В выделенной пробе нет других настроенных PCI BAR.
.LprobeXHCI:
    ldrh w10, [x9, #4]
    bic w10, w10, #6
    strh w10, [x9, #4]
    ldr w12, [x9, #0x10]
    and w12, w12, #7
    mov x13, #0x50000000
    cbz w12, .LwriteXHCIBAR
    cmp w12, #4
    b.ne .Lfailure
    mov x13, #0x100000000
    mov w12, #1
    str w12, [x9, #0x14]
    ldr w14, [x9, #0x14]
    cmp w14, w12
    b.ne .Lfailure
.LwriteXHCIBAR:
    str w13, [x9, #0x10]
    ldr w12, [x9, #0x10]
    and w12, w12, #0xfffffff0
    cmp w12, w13
    b.ne .Lfailure
    orr w10, w10, #2
    strh w10, [x9, #4]
    dsb sy
    // CAPLENGTH, HCIVERSION и HCSPARAMS1 по xHCI 1.2, раздел 5.3.
    ldrb w15, [x13]
    cmp w15, #0x20
    b.lo .Lfailure
    tst w15, #3
    b.ne .Lfailure
    ldrh w12, [x13, #2]
    lsr w12, w12, #8
    cmp w12, #1
    b.ne .Lfailure
    ldr w12, [x13, #4]
    tst w12, #0xff
    b.eq .Lfailure
    lsr w12, w12, #24
    cbz w12, .Lfailure
    add x14, x13, x15
    // Контроллер должен быть остановлен и готов перед HCRST.
    ldr w15, [x14, #4]
    tbz w15, #0, .Lfailure
    tbnz w15, #11, .Lfailure
    mov w15, #2
    str w15, [x14]
    dsb sy
    mrs x16, cntfrq_el0
    isb
    mrs x17, cntvct_el0
    add x16, x17, x16
.LwaitXHCIReset:
    ldr w15, [x14]
    ldr w17, [x14, #4]
    tbnz w15, #1, .LpollXHCIReset
    tbz w17, #11, .LxhciResetComplete
.LpollXHCIReset:
    isb
    mrs x17, cntvct_el0
    cmp x17, x16
    b.lo .LwaitXHCIReset
    b .Lfailure
.LxhciResetComplete:
    tbz w17, #0, .Lfailure
    // PORTSC начинается с 0x400 относительно оперативных регистров.
    add x18, x14, #0x400
.LscanXHCIPorts:
    ldr w15, [x18]
    tbnz w15, #0, .LxhciCommand
    add x18, x18, #0x10
    subs w12, w12, #1
    b.ne .LscanXHCIPorts
    b .Lfailure
// Не более одной незавершённой команды.
.LxhciCommand:
    ldr w15, [x13, #8]
    tst w15, #0xf8000000
    b.ne .Lfailure
    tst w15, #0x03e00000
    b.ne .Lfailure
    ldrh w15, [x9, #4]
    orr w15, w15, #4
    strh w15, [x9, #4]

    adr x19, .LxhciCommandRing
    adr x20, .LxhciEventRing
    adr x21, .LxhciEventTable
    adr x22, .LxhciDeviceContexts
    str x20, [x21]
    mov w15, #16
    str w15, [x21, #8]
    mov w4, #1 // Ожидаемый код завершения Success.
    mov w7, #1 // Producer Cycle State командного кольца.
    mov w8, #1 // Consumer Cycle State кольца событий.
    str x19, [x19, #240] // Link TRB указывает на начало сегмента.
    dsb sy
    orr x15, x19, #1
    str x15, [x14, #0x18]
#ifndef FUMA_XHCI_NO_DCBAAP
    str x22, [x14, #0x30]
#endif
    // Проверяем адрес массива контекстов до запуска контроллера.
    dsb sy
    ldr w15, [x14, #0x30]
    ldr w17, [x14, #0x34]
    orr x15, x15, x17, lsl #32
    cmp x15, x22
    b.ne .Lfailure
    mov w15, #1
    str w15, [x14, #0x38]

    ldr w15, [x13, #0x18]
    and w15, w15, #0xffffffe0
    add x21, x13, x15
    mov w15, #1
    str w15, [x21, #0x28] // ERSTSZ
    str x20, [x21, #0x38] // ERDP
    adr x15, .LxhciEventTable
    str x15, [x21, #0x30] // ERSTBA
    mov w15, #1
    str w15, [x14]
    dsb sy

    mrs x16, cntfrq_el0
    isb
    mrs x17, cntvct_el0
    add x16, x16, x17
.LwaitXHCIRunning:
    ldr w15, [x14, #4]
    tbz w15, #0, .LringXHCIDoorbell
    isb
    mrs x17, cntvct_el0
    cmp x17, x16
    b.lo .LwaitXHCIRunning
    b .Lfailure
.LringXHCIDoorbell:
    mov w6, #0x5c00 // No Op Command.
    bl .LxhciSubmitCommand
    cbnz w0, .Lfailure

    // Сброс выбранного USB-порта. Сохраняем питание, не пишем биты W1C.
    ldr w15, [x18]
    and w15, w15, #0x200
    orr w15, w15, #0x10
#ifndef FUMA_XHCI_NO_PORT_RESET
    str w15, [x18]
#endif
    dsb sy
    mrs x16, cntfrq_el0
    isb
    mrs x17, cntvct_el0
    add x16, x16, x17
.LwaitXHCIPort:
    ldr w15, [x18]
    tbz w15, #0, .Lfailure
    tbnz w15, #4, .LpollXHCIPort
    tbz w15, #1, .LpollXHCIPort
    tbnz w15, #21, .LxhciPortReady
.LpollXHCIPort:
    isb
    mrs x17, cntvct_el0
    cmp x17, x16
    b.lo .LwaitXHCIPort
    b .Lfailure

.LxhciPortReady:
    // Подтверждаем PRC по W1C, сохраняя питание и остальные флаги изменений.
    and w15, w15, #0x200
    orr w15, w15, #(1 << 21)
    str w15, [x18]
    dsb sy
    ldr w15, [x18]
    tbnz w15, #21, .Lfailure
    tbz w15, #0, .Lfailure
    tbz w15, #1, .Lfailure

    // Слот для устройства выделяется после завершения сброса его порта.
    mov w6, #0x2400 // Enable Slot Command.
    bl .LxhciSubmitCommand
    cmp w0, #1 // CONFIG разрешает только слот 1.
    b.ne .Lfailure

    // Освобождаем слот и проверяем, что он снова доступен.
    movz w6, #0x2800 // Disable Slot Command.
    movk w6, #0x0100, lsl #16 // Slot ID = 1.
    bl .LxhciSubmitCommand
    cmp w0, #1
    b.ne .Lfailure
#ifdef FUMA_XHCI_ADDRESS_PROBE
    bl .LxhciPrepareAddress
    mov w4, #11 // Slot Not Enabled Error.
    bl .LxhciSubmitCommand
    cmp w0, #1
    b.ne .Lfailure
    mov w4, #1
#endif
    mov w6, #0x2400 // Enable Slot Command.
    bl .LxhciSubmitCommand
    cmp w0, #1
    b.ne .Lfailure
#ifdef FUMA_XHCI_ADDRESS_ENABLED
    bl .LxhciPrepareAddress
#ifdef FUMA_XHCI_ADDRESS_NO_EP0
    mov w15, #1 // Add Context: только Slot. EP0 оставлен без Add.
    str w15, [x26, #4]
    mov w4, #5 // Проверенный ответ Apple VM: TRB Error.
#endif
    bl .LxhciSubmitCommand
    cmp w0, #1
    b.ne .Lfailure
    adr x15, .LxhciOutputContext
    ldr w17, [x15, #12]
#ifdef FUMA_XHCI_ADDRESS_NO_EP0
    cbnz w17, .Lfailure // Отказ не меняет состояние и адрес выходного слота.
    mov w4, #1
    mov w6, #0x5c00
    bl .LxhciSubmitCommand
    cbnz w0, .Lfailure
#else
    ubfx w17, w17, #27, #5
    cmp w17, #1 // Slot State = Default после Address Device с BSR.
    b.ne .Lfailure
#endif
#endif
#ifdef FUMA_XHCI_RING_WRAP
    mov w5, #34
.LxhciWrapNoOp:
    mov w6, #0x5c00
    bl .LxhciSubmitCommand
    cbnz w0, .Lfailure
    subs w5, w5, #1
    b.ne .LxhciWrapNoOp
    movz w6, #0x2800 // Слот остаётся управляемым после обоих оборотов.
    movk w6, #0x0100, lsl #16
    bl .LxhciSubmitCommand
    cmp w0, #1
    b.ne .Lfailure
#endif
    str wzr, [x14]
    dsb sy
    b .Lstop

#ifdef FUMA_XHCI_ADDRESS_PROBE
.LxhciPrepareAddress:
    ldr w15, [x13, #0x10]
    tbnz w15, #2, .Lfailure // Эта проба использует 32-байтовый контекст.
    ldr w15, [x18]
    ubfx w17, w15, #10, #4
    cmp w17, #1 // Подключённое Full Speed устройство.
    b.ne .Lfailure
    adr x26, .LxhciInputContext
    adr x27, .LxhciOutputContext
    str x27, [x22, #8]
    mov w15, #3
    str w15, [x26, #4]
    mov w15, #0x08100000 // Context Entries = 1, Speed = Full Speed.
    str w15, [x26, #32]
    sub x15, x18, x14
    sub x15, x15, #0x400
    lsr x15, x15, #4
    add w15, w15, #1
    lsl w15, w15, #16
    str w15, [x26, #36]
    movz w15, #0x26 // CErr = 3, EP Type = Control.
    movk w15, #64, lsl #16
    str w15, [x26, #68]
    adr x15, .LxhciControlRing
    str x15, [x15, #4080]
    mov w17, #0x1802
    str w17, [x15, #4092]
    orr x15, x15, #1
    str x15, [x26, #72]
    mov w15, #8
    str w15, [x26, #80]
    str x26, [x19]
    movz w6, #0x2e00 // Address Device, BSR.
    movk w6, #0x0100, lsl #16
    ret
#endif

.LxhciSubmitCommand:
    mov x24, x30
    adr x15, .LxhciCommandRing
    add x15, x15, #224 // Последняя команда перед Link TRB.
    cmp x19, x15
    b.ne .LpublishXHCICommand
    mov w15, #0x1802 // Link TRB, Toggle Cycle.
    orr w15, w15, w7
    str w15, [x19, #28]
    dmb sy
.LpublishXHCICommand:
    orr w15, w6, w7
    str w15, [x19, #12]
    dsb sy
    mrs x16, cntfrq_el0
    isb
    mrs x17, cntvct_el0
    add x16, x16, x17
    ldr w15, [x13, #0x14]
    and w15, w15, #0xfffffffc
    add x15, x13, x15
#ifndef FUMA_XHCI_NO_DOORBELL
    str wzr, [x15]
#endif
    dsb sy
.LwaitXHCIEvent:
    ldr w15, [x20, #12]
    and w17, w15, #1
    cmp w17, w8
    b.eq .LcheckXHCIEvent
    isb
    mrs x17, cntvct_el0
    cmp x17, x16
    b.lo .LwaitXHCIEvent
    b .Lfailure
.LcheckXHCIEvent:
    dmb sy
    lsr w0, w15, #24
    ubfx w15, w15, #10, #6
    cmp w15, #34 // Port Status Change Event.
    b.eq .LconsumeXHCIPortEvent
    cmp w15, #33 // Command Completion Event.
    b.ne .Lfailure
    ldr x15, [x20]
    cmp x15, x19
    b.ne .Lfailure
    ldr w15, [x20, #8]
    lsr w15, w15, #24
    cmp w15, w4
    b.ne .Lfailure
    bl .LconsumeXHCIEvent
    add x19, x19, #16
    adr x15, .LxhciCommandRing
    add x17, x15, #240
    cmp x19, x17
    b.ne .LxhciCommandDone
    mov x19, x15
    eor w7, w7, #1
.LxhciCommandDone:
    ret x24
.LconsumeXHCIPortEvent:
    bl .LconsumeXHCIEvent
    b .LwaitXHCIEvent
.LconsumeXHCIEvent:
    add x20, x20, #16
    adr x15, .LxhciEventRing
    add x15, x15, #256
    cmp x20, x15
    b.lo .LupdateXHCIEventDequeue
    adr x20, .LxhciEventRing
#ifndef FUMA_XHCI_NO_EVENT_WRAP_TOGGLE
    eor w8, w8, #1
#endif
.LupdateXHCIEventDequeue:
    orr x15, x20, #8
    str x15, [x21, #0x38]
    dsb sy
    ret

    .balign 64
.LxhciCommandRing:
    .zero 256
    .balign 64
.LxhciEventRing:
    .zero 256
    .balign 64
.LxhciEventTable:
    .zero 16
    .balign 64
.LxhciDeviceContexts:
    .zero 16

#ifdef FUMA_XHCI_ADDRESS_PROBE
    .balign 64
.LxhciInputContext:
    .zero 1056
    .balign 64
.LxhciOutputContext:
    .zero 1024
    .balign 4096
.LxhciControlRing:
    .zero 4096
#endif
#endif
#ifdef FUMA_VZ_PCI
#ifdef FUMA_A64_HID_JOURNAL
    mov x6, #2 // Сначала ищем Custom VirtIO input.
#elif defined(FUMA_A64_SHEET_DISPLAY)
    mov x6, #0 // Первый проход выбирает VirtIO Block.
#endif
.LselectVirtioPCI:
    mov x9, #0x40000000
    mov w10, #32
    movz w11, #0x1af4
    movk w11, #FUMA_EXPECTED_PCI, lsl #16
#ifdef FUMA_A64_SHEET_DISPLAY
    mov w7, w11
    movk w7, #0x1050, lsl #16
    cmp x6, #1
    csel w11, w7, w11, eq
#endif
#ifdef FUMA_A64_HID_JOURNAL
    mov w7, w11
    movk w7, #0x107f, lsl #16
    cmp x6, #2
    csel w11, w7, w11, eq
#endif
.LscanPCI:
    ldr w12, [x9]
    cmp w12, w11
    b.eq .LpciFound
    add x9, x9, #0x8000
    subs w10, w10, #1
    b.ne .LscanPCI
#ifdef FUMA_A64_HID_JOURNAL
    cmp x6, #2
    b.ne .Lfailure
    mov x6, #0 // Без Custom VirtIO повторяем отчёты с диска.
    b .LselectVirtioPCI
#endif
    b .Lfailure
.LpciFound:

#if defined(FUMA_EXPECTED_PCI_CAPS) || defined(FUMA_VZ_BLOCK)
    // Conventional PCI capabilities. A bounded walk rejects malformed links and cycles.
    ldrh w10, [x9, #6]
    tbz w10, #4, .Lfailure
    ldrb w10, [x9, #0x34]
    mov w11, #48
    mov w13, #0
    mov x15, #0
    mov x16, #0
    mov x8, #0
.LscanCaps:
    cbz w10, .LcheckCaps
    cmp w10, #0x40
    b.lo .Lfailure
    tst w10, #3
    b.ne .Lfailure
    add x12, x9, x10
    ldrb w10, [x12, #1]
    ldrb w14, [x12]
    cmp w14, #9
    b.ne .LnextCap
    ldrb w14, [x12, #3]
    cmp w14, #1
    b.eq .LcommonCap
#ifdef FUMA_VZ_GPU
    cmp w14, #4
    b.eq .LgpuDeviceCap
#endif
    cmp w14, #2
    b.ne .LnextCap
    ldrb w14, [x12, #2]
    cmp w14, #20
    b.lo .Lfailure
    mov x16, x12
    orr w13, w13, #2
    b .LnextCap
.LcommonCap:
    ldrb w14, [x12, #2]
    cmp w14, #16
    b.lo .Lfailure
    mov x15, x12
    orr w13, w13, #1
#ifdef FUMA_VZ_GPU
    b .LnextCap
.LgpuDeviceCap:
    ldrb w14, [x12, #2]
    cmp w14, #16
    b.lo .Lfailure
    mov x8, x12
    orr w13, w13, #4
#endif
.LnextCap:
    subs w11, w11, #1
    b.ne .LscanCaps
    cbnz w10, .Lfailure
.LcheckCaps:
#ifndef FUMA_EXPECTED_PCI_CAPS
#define FUMA_EXPECTED_PCI_CAPS 3
#endif
#ifdef FUMA_A64_SHEET_DISPLAY
    cmp x6, #1
    b.ne .LcheckBlockCaps
    cmp w13, #7
    b.ne .Lfailure
    bl .LreadOperand
    cbnz w0, .Lfailure
#ifdef FUMA_A64_HID_JOURNAL
    adr x10, .LinputCommon
    ldr x10, [x10]
    cbz x10, .Lstop // Повтор с диска работает без устройства ввода.
    ldrb w11, [x10, #0x14]
    cmp w11, #15
    b.ne .Lfailure
#ifdef FUMA_A64_MIXED_JOURNAL
    b .LcontinueWindowSession
#endif
#endif
    b .Lstop
.LcheckBlockCaps:
    and w13, w13, #3
#endif
    cmp w13, #FUMA_EXPECTED_PCI_CAPS
    b.ne .Lfailure
#endif
#endif
#ifdef FUMA_VZ_EVALUATOR
    b .LevaluateRequest
#elif defined(FUMA_A64_BENCHMARK)
    b .LmeasureFUMAGraph
#elif defined(FUMA_A64_CHORD_CASES)
    b .LcheckChord
#elif defined(FUMA_A64_VZ_LIVE_HID)
    b .LcheckLiveHID
#elif defined(FUMA_A64_SHEET_JOURNAL)
#ifdef FUMA_A64_HID_JOURNAL
    cmp x6, #2
    b.eq .LcaptureWindowHID
#endif
    b .LreplaySheetTransition
#elif defined(FUMA_A64_SHEET_CASES)
    b .LcheckSheetTransition
#elif defined(FUMA_VZ_GPU)
    bl .LreadOperand
    cbnz w0, .Lfailure
    mov x0, #2
#elif defined(FUMA_TIMER_REPLAY)
    bl .LreadOperand
    cbnz w0, .Lfailure
    bl .LreadTimerSector
#elif defined(FUMA_TIMER_IRQ)
#ifdef FUMA_TIMER_SAVE
    bl .LreadOperand
    cbnz w0, .Lfailure
    bl .LpreserveTimerSector
    cbnz w0, .Lfailure
#ifdef FUMA_TIMER_STOP_AFTER_BACKUP
#ifndef FUMA_VZ
    adr x21, .LbackupComplete
    bl .LwriteString
#endif
    b .Lstop
#endif
#endif
    bl .LreadTimerEvents
#ifdef FUMA_TIMER_SAVE
    mov x25, x0
    bl .LwriteTimerSector
    cbnz w0, .Lfailure
    mov x0, x25
#endif
#elif defined(FUMA_VZ_GRAPH_RECORD)
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x10, .Lsector
    adr x11, .LargumentMagic
    ldr x12, [x10]
    ldr x11, [x11]
    cmp x12, x11
    b.ne .Lfailure
    ldp x0, x1, [x10, #8]
    ldr x2, [x10, #24]
    enter_fuma_el0 .LrunRecordEL0
.LrunRecordEL0:
    bl .Lcompute
    svc #FUMA_VZ_GRAPH_RECORD
.LrecordAfterSvc:
    b .Lhalt
#elif defined(FUMA_BLOCK) || defined(FUMA_VZ_BLOCK)
    bl .LreadOperand
    tbnz w0, #31, .Lfailure
#else
    mov x0, #2
#endif
#ifdef FUMA_VZ_BLOCK_MMU
    // Переход через границу эффекта: до и после вычисления работает VirtIO.
    mov x21, x0
    mrs x24, SCTLR_EL1
    bl .LmapNormalRAM
    mov x0, x21
#endif
    mov x1, #3
    mov x2, #4
    bl .Lcompute
    cmp x1, #1
    b.ne .Lfailure
    mov x20, x0

    // Значение за границей профиля FUMA должно вернуть отказ с нулевым результатом.
    movz x0, #0x4241
    movk x0, #0xf, lsl #16
    mov x1, #0
    mov x2, #0
    bl .Lcompute
    orr x0, x0, x1
    cbnz x0, .Lfailure
#ifdef FUMA_VZ_BLOCK_MMU
    dsb sy
    msr SCTLR_EL1, x24
    isb
#endif

#ifdef FUMA_VZ
    cmp x20, #FUMA_EXPECTED
    b.ne .Lfailure
#ifdef FUMA_EL0_TRAP
    b .LcheckEL0
#endif
#ifdef FUMA_VZ_WRITE
    mov x0, x20
    bl .LwriteResult
    cbnz w0, .Lfailure
#endif
#else
    cmp x20, #999
    b.hi .Lfailure
    adr x21, .Lprefix
    bl .LwriteString
    mov x22, #100
    udiv x23, x20, x22
    cbz x23, .LwriteLastTwoDigits
    msub x20, x23, x22, x20
    add w0, w23, #48
    bl .LwriteByte
.LwriteLastTwoDigits:
    mov x22, #10
    udiv x23, x20, x22
    msub x24, x23, x22, x20
    add w0, w23, #48
    bl .LwriteByte
    add w0, w24, #48
    bl .LwriteByte
    mov w0, #10
    bl .LwriteByte
#endif
    b .Lstop

.Lfailure:
#ifdef FUMA_VZ
    b .Lhalt
#else
    adr x21, .Lerror
    bl .LwriteString
#endif
.Lstop:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lhalt:
    wfe
    b .Lhalt

#ifndef FUMA_VZ
.LwriteString:
    mov x25, x30
.Lnext:
    ldrb w0, [x21], #1
    cbz w0, .Lwritten
    bl .LwriteByte
    b .Lnext
.Lwritten:
    ret x25

.LwriteByte:
    // PL011 в профиле QEMU virt.
    mov x9, #0x09000000
.Lwait:
    ldr w10, [x9, #0x18]
    tbnz w10, #5, .Lwait
    str w0, [x9]
    ret

#ifdef FUMA_TIMER_STOP_AFTER_BACKUP
.LbackupComplete:
    .asciz "FUMA:BACKUP\n"
#endif
.Lprefix:
    .asciz "FUMA:"
.Lerror:
    .asciz "FUMA:ERROR\n"
#endif
#ifdef FUMA_VZ_GRAPH_RECORD
    .balign 8
.LargumentMagic:
    .ascii "FUMARG01"
.LresultMagic:
    .ascii "FUMRES01"
#endif
#ifdef FUMA_CASES
#ifndef FUMA_VZ
.LcasesOK:
    .asciz "FUMA:CASES:OK\n"
#endif
    .balign 8
.Lcases:
    .include FUMA_CASES
.LcasesEnd:
#endif
    .p2align 2
.Lcompute:
#ifdef FUMA_GRAPH_MACHINE
    .globl _fum_arithmetic
_fum_arithmetic:
    .incbin FUMA_GRAPH_MACHINE
#else
#ifndef FUMA_GRAPH
#define FUMA_GRAPH "перестановка.s"
#endif
    .include FUMA_GRAPH
#endif
    .size _fum_arithmetic, . - _fum_arithmetic
#ifdef FUMA_TIMER_IRQ
#include "timer-irq.S.inc"
#endif
#if defined(FUMA_BLOCK) || defined(FUMA_VZ_BLOCK)
#include "virtio-blk.S.inc"
#endif
#ifdef FUMA_VZ_GPU
#include "virtio-gpu.S.inc"
#endif
#ifdef FUMA_A64_FIELD_CODE
#include "проверка-поля-объекта.S.inc"
#endif
#ifdef FUMA_A64_PREFIX_CODE
#include "проверка-префиксов.S.inc"
#endif
#ifdef FUMA_A64_BENCHMARK
#include "benchmark-arm64.S.inc"
#endif
#ifdef FUMA_A64_CHORD_CASES
#include "аккорд-a64.S.inc"
#endif
#ifdef FUMA_A64_VZ_LIVE_HID
#include "вход-vz.S.inc"
#endif
#ifdef FUMA_A64_HID_JOURNAL
#include "журнал-ввода-vz.S.inc"
#endif
#ifdef FUMA_A64_SHEET_JOURNAL
#include "журнал-листов.S.inc"
#elif defined(FUMA_A64_SHEET_CASES)
#include "переход-листа.S.inc"
#endif
#ifdef FUMA_EL0_TRAP
    .p2align 2
.LcheckEL0:
#ifdef FUMA_CURRENTEL_WORD
    .inst FUMA_CURRENTEL_WORD
#else
    mrs x11, CurrentEL
#endif
    cmp x11, #4
    b.ne .Lfailure
#ifdef FUMA_SVE_ABSENT
    mrs x11, ID_AA64PFR0_EL1
    ubfx x11, x11, #32, #4
    cbnz x11, .Lfailure
    mrs x11, CPACR_EL1
    orr x11, x11, #(3 << 16) // Разрешить SVE через ZEN, если поле реализовано.
    msr CPACR_EL1, x11
#elif defined(FUMA_FP16_PROBE_WORD)
    mrs x11, CPACR_EL1
    orr x11, x11, #(3 << 20)
    msr CPACR_EL1, x11
    isb
    movi v0.16b, #0
    movi v1.16b, #0
    movi v2.16b, #0
#endif
    adr x11, .Lvectors
    msr VBAR_EL1, x11
    adr x11, .LprobeEL0
    msr ELR_EL1, x11
    mov x11, #0x3c0 // EL0t с маскированными прерываниями.
    msr SPSR_EL1, x11
    isb
    eret
.LprobeEL0:
#ifdef FUMA_FP16_PROBE_WORD
    .inst FUMA_FP16_PROBE_WORD
    svc #7
.Lfp16Resume:
#elif defined(FUMA_SVE_ABSENT)
#ifdef FUMA_PTRUE_WORD
    .inst FUMA_PTRUE_WORD
#else
    ptrue p0.b
#endif
#else
#ifdef FUMA_CURRENTEL_WORD
    .inst FUMA_CURRENTEL_WORD
#else
    mrs x11, CurrentEL
#endif
#endif
    b .Lhalt

.LfromEL0:
    mrs x11, SPSR_EL1
    tst x11, #0xf
    b.ne .Lfailure
    mrs x11, ESR_EL1
    lsr x12, x11, #26
#if defined(FUMA_FP16_PROBE_WORD) && FUMA_EL0_TRAP == 0
    cbz x12, .Lfp16Rejected
    cmp x12, #0x15
    b.ne .Lfailure
    uxth w11, w11
    cmp w11, #7
    b.ne .Lfailure
    adr x12, .Lfp16Resume
    mov w0, #0xa4
    b .LverifyProbeAddress
.Lfp16Rejected:
    mov w0, #0xa3
#elif defined(FUMA_SVE_ABSENT)
    mov w0, #0xa2
#else
    mov w0, #0xa1
#endif
    cmp x12, #FUMA_EL0_TRAP
    b.ne .Lfailure
    adr x12, .LprobeEL0
.LverifyProbeAddress:
    mrs x11, ELR_EL1
    cmp x11, x12
    b.ne .Lfailure
    bl .LwriteResult
    cbnz w0, .Lfailure
    b .Lstop

#endif
#ifdef FUMA_CASES_EL0
    .p2align 2
.LenterCasesEL0:
    mov x24, #1
    enter_fuma_el0 .LrunCases

.LfromEL0:
    check_fuma_svc .LcasesAfterSvc
    cmp x19, x20
    b.ne .Lfailure
    b .Lstop
#endif
#ifdef FUMA_VZ_GRAPH_RECORD
    .p2align 2
.LfromEL0:
    check_fuma_svc .LrecordAfterSvc
    cmp x1, #1
    b.hi .Lfailure
    cbnz x1, .LrecordWrite
    cbnz x0, .Lfailure
.LrecordWrite:
    bl .LwriteResult
    cbnz w0, .Lfailure
    b .Lstop
#endif
#if defined(FUMA_EL0_TRAP) || defined(FUMA_CASES_EL0) || defined(FUMA_VZ_GRAPH_RECORD)
    .balign 2048
.Lvectors:
    .rept 8
    b .Lfailure
    .balign 128
    .endr
    b .LfromEL0 // Синхронное исключение из нижнего EL в AArch64.
    .balign 128
    .rept 7
    b .Lfailure
    .balign 128
    .endr
#endif
#ifdef FUMA_VZ_RAM_ATOMICS
#ifdef FUMA_RAM_NO_MMU
.LramAbort:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #0x25 // Data Abort в текущем EL.
    b.ne .Lfailure
    mrs x0, ELR_EL1
    adr x1, .LramLoad
    cmp x0, x1
    b.ne .Lfailure
    b .Lstop

    .balign 2048
.LramVectors:
    .rept 2
    b .LramAbort
    .balign 128
    .rept 3
    b .Lfailure
    .balign 128
    .endr
    .endr
    .rept 8
    b .Lfailure
    .balign 128
    .endr
#endif
#endif
#ifdef FUMA_VZ_EVALUATOR
#include "интерпретатор-vz.S.inc"
#endif
#if (defined(FUMA_VZ_RAM_ATOMICS) && !defined(FUMA_RAM_NO_MMU)) || defined(FUMA_VZ_BLOCK_MMU) || defined(FUMA_VZ_EVALUATOR)
#include "ram-mmu.S.inc"
#endif
#ifdef FUMA_VZ_GPU
    .balign 4096
.LgpuPixels:
    .zero GPU_FRAME_BYTES
#endif
#ifdef FUMA_VZ
    .balign 4096, 0
#endif
.Lend:
