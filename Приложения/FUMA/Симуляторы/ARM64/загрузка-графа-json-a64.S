    .section .text.boot,"ax"
    .global _start
_start:
    b .Lentry
    .long 0
    .quad 0
    .quad image_end - _start
    .quad 0xA
    .quad 0
    .quad 0
    .quad 0
    .long 0x644d5241
    .long 0
.Lentry:
#ifdef FUMA_EDITOR_PIE
    adr x9, _start
#include "относительные-адреса-vz.S.inc"
#endif
    adrp x9, .LstackEnd
    add x9, x9, :lo12:.LstackEnd
    mov sp, x9
#if defined(FUMA_A64_UCD_JOURNAL) || defined(FUMA_A64_CLDR_JOURNAL)
    adr x19, .LinitialJournal
    ldp x0, x21, [x19]
    ldr x1, .LinitialMagic
    cmp x0, x1
    b.ne .Lfailure
    ldr x22, .LinitialSize
    add x23, x19, #16
    ldr x24, .LinitialQueryCount
    cmp x21, x24
    b.ne .Lfailure
#endif
#ifdef FUMA_A64_CLDR_JOURNAL
    mov x2, #5
    mov x3, #0x200
    movk x3, #0x30, lsl #16
    bl .LresolveInitialData
    mov x25, x0
    mov x26, x1
    mov x2, #6
    bl .LresolveInitialData
    mov x27, x0
    mov x28, x1
    mov x2, #7
    bl .LresolveInitialData
    mov x4, x0
    mov x5, x1
    mov x0, x25
    mov x1, x26
    mov x2, x27
    mov x3, x28
    bl fuma_check_cldr
#elif defined(FUMA_A64_UCD_JOURNAL)
    sub sp, sp, #80
    mov x2, #1
    bl .LucdResolveChecked
    stp x0, x1, [sp, #48]
    mov x2, #12
    bl .LucdResolveChecked
    stp x0, x1, [sp, #64]
    ldp x0, x1, [sp, #48]
    adrp x2, .LucdRows
    add x2, x2, :lo12:.LucdRows
    adrp x3, .LucdRowsEnd
    add x3, x3, :lo12:.LucdRowsEnd
    adrp x4, .LucdIntervals
    add x4, x4, :lo12:.LucdIntervals
    adrp x5, .LucdIntervalsEnd
    add x5, x5, :lo12:.LucdIntervalsEnd
    adrp x6, .LucdErrors
    add x6, x6, :lo12:.LucdErrors
    adrp x7, .LucdErrorsEnd
    add x7, x7, :lo12:.LucdErrorsEnd
    bl fuma_check_ucd
    cbnz w0, .Lwait
    mov x29, sp
    mov x28, #9
.LresolveGraphemeSource:
    mov x2, x28
    bl .LucdResolveChecked
    stp x0, x1, [x29], #16
    add x28, x28, #1
    cmp x28, #12
    b.ne .LresolveGraphemeSource
    bl .LucdEnablePaging
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #16]
    ldp x4, x5, [sp, #32]
    bl fuma_check_graphemes
    cbnz w0, .Lwait
#ifdef FUMA_A64_UCD_DISK
#ifdef FUMA_A64_UCD_DISK_WRITE
    bl fuma_property_measurements
    mov x1, #8
    mov w2, #512
    bl .LucdWriteDisk
    cbnz w0, .Lwait
#endif
    adr x9, .Lavail
    ldrh w10, [x9, #2]
    cmp w10, #FUMA_UCD_DISK_REQUESTS
    b.ne .Lwait
    bl fuma_property_disk_hits
    cmp w0, #FUMA_UCD_DISK_HITS
    b.ne .Lwait
#endif
    mov x0, sp
#ifdef FUMA_UCD_NORMALIZATION_MODE
    mov w1, #FUMA_UCD_NORMALIZATION_MODE
    adr x2, .LinitialQueries
    adr x3, .LinitialQueryCount
    ldr x3, [x3]
#else
    mov w1, #0
#endif
    bl fuma_check_normalization_journal
    add sp, sp, #80
#ifdef FUMA_UCD_REQUEST_IO
    cbnz w0, .Lwait
    adr x9, .Lavail
    ldrh w10, [x9, #2]
    cmp w10, #(FUMA_UCD_DISK_REQUESTS + FUMA_UCD_REQUEST_IO)
    b.ne .Lwait
#endif
#else
#ifdef FUMA_VZ_STREAM
#define FUMA_VZ_STATE_CAPACITY
#if defined(FUMA_VZ_SITE_PAGES) && (!defined(FUMA_VZ_WRITE) || defined(FUMA_VZ_WRITE_PAGE) || defined(FUMA_VZ_SELECT_PAGE) || defined(FUMA_VZ_INPUT_PAGE) || defined(FUMA_VZ_REPORT_REJECTION) || defined(FUMA_VZ_INBOX) || defined(FUMA_GRAPH_REJECTION))
#error "Site pages require a dedicated writable stream"
#endif
#ifndef FUMA_VZ_STREAM_PAGES
#define FUMA_VZ_STREAM_PAGES 1
#endif
#ifdef FUMA_OBS_INPUT
#if FUMA_VZ_STREAM_PAGES < 1 || FUMA_VZ_STREAM_PAGES > 256 || defined(FUMA_VZ_WRITE) || defined(FUMA_HTTP_INPUT) || defined(FUMA_VZ_SELECT_PAGE)
#error "Expected a read-only observation segment of 1 to 256 pages"
#endif
#elif defined(FUMA_HTTP_INPUT)
#if FUMA_VZ_STREAM_PAGES != 34 || !defined(FUMA_VZ_WRITE) || FUMA_VZ_WRITE_PAGE != 17
#error "HTTP needs 17 input pages and 17 output pages"
#endif
#elif FUMA_VZ_STREAM_PAGES < 1 || FUMA_VZ_STREAM_PAGES > 15
#error "Stream must fit the 16-bit transfer size including status"
#endif
#define FUMA_VZ_BLOCK
#define FUMA_EXPECTED_PCI 0x1042
#include "virtio-pci.S.inc"
    bl .LreadOperand
    cmp w0, #4
    b.eq .LgraphStatus
    cbnz w0, .Lfailure
#if defined(FUMA_VZ_TRANSLATOR_LOOP) && (!defined(FUMA_VZ_TRANSLATOR_LIVE) || FUMA_VZ_STREAM_PAGES != 2)
#error "Reusable translator requires one live pair of pages"
#endif
#if defined(FUMA_TRANSLATOR_TEST_STOP) && (!defined(FUMA_VZ_TRANSLATOR_LIVE) || (FUMA_TRANSLATOR_TEST_STOP != 1 && FUMA_TRANSLATOR_TEST_STOP != 2))
#error "Invalid translator interruption point"
#endif
#ifdef FUMA_VZ_TRANSLATOR_LIVE
#if !defined(FUMA_VZ_WRITE) || defined(FUMA_VZ_SELECT_PAGE) || defined(FUMA_VZ_WRITE_PAGE) || FUMA_VZ_STREAM_PAGES % 2
#error "Live translation requires writable pairs of pages"
#endif
#ifdef FUMA_TRANSLATOR_TEST_IOERR
#if !defined(FUMA_VZ_TRANSLATOR_LIVE) || defined(FUMA_TRANSLATOR_TEST_STOP) || FUMA_TRANSLATOR_TEST_IOERR < 1 || FUMA_TRANSLATOR_TEST_IOERR > 3
#error "Invalid translator FLUSH failure point"
#endif
    mov w20, #FUMA_TRANSLATOR_TEST_IOERR
#endif
    // x24 — номер сектора. Каждый запрос занимает 16 секторов по 512 байт.
    mov x24, #0
.LtranslatorStartWait:
    // Секунда без нового запроса. Время вычисления и FLUSH в ожидание не входит.
    mrs x21, cntvct_el0
    mrs x22, cntfrq_el0
.LtranslatorPoll:
    adr x0, .Lsector
    mov w1, #512
    mov x2, x24
    bl .LreadPages
    cbnz w0, .Lfailure
    adr x0, .Lsector
#ifdef FUMA_VZ_TRANSLATOR_LOOP
    bl fuma_translator_command
    mov w25, w0
    adr x0, .Lsector
    cbnz w25, .LtranslatorReady
#else
    ldr w10, [x0]
    cbnz w10, .LtranslatorReady
#endif
.LtranslatorWait:
    mrs x10, cntvct_el0
    sub x10, x10, x21
    cmp x10, x22
    b.hs .LtranslatorDone
    bl .LpollDelay
    b .LtranslatorPoll
.LtranslatorReady:
    // После публикации метки перечитать весь конверт, включая первый сектор.
    mov w1, #8192
    mov x2, x24
    bl .LreadPages
    cbnz w0, .Lfailure
    adr x0, .Lsector
    // Сохраняем первый сектор до замены запроса результатом в памяти.
    adr x10, .LtranslatorHeader
    mov x11, #0
.LtranslatorCopy:
    ldr x12, [x0, x11]
    str x12, [x10, x11]
    add x11, x11, #8
    cmp x11, #512
    b.lo .LtranslatorCopy
    str wzr, [x10]
#ifdef FUMA_VZ_TRANSLATOR_LOOP
    mov w1, w25
    bl fuma_translator_exchange
    cbz w0, .LtranslatorWait
    tbnz w0, #31, .LtranslatorDone
#else
    // Уже опубликованный ответ при повторной загрузке не трогаем.
    ldrb w10, [x0, #2]
    cmp w10, #'Q'
    b.ne .LtranslatorAdvance
    mov w1, #8192
    bl fuma_check_graph_write
    cbnz w0, .Lfailure
    // Повреждённый конверт оставляем нетронутым.
    adr x10, .Lsector
    ldrb w11, [x10, #2]
    cmp w11, #'R'
    b.ne .LtranslatorAdvance
#endif
    // Сначала снять метку, сохранив остальные байты исходного запроса.
    adr x0, .LtranslatorHeader
    mov w1, #512
    bl .LtranslatorWrite
    cbnz w0, .LtranslatorWriteError
#if FUMA_TRANSLATOR_TEST_STOP == 1
    b .LtranslatorDone
#endif
    // Записать весь ответ без метки. Каждый вызов включает FLUSH.
    adr x0, .Lsector
    ldr w25, [x0]
    str wzr, [x0]
    mov w1, #8192
    bl .LtranslatorWrite
    cbnz w0, .LtranslatorWriteError
#if FUMA_TRANSLATOR_TEST_STOP == 2
    b .LtranslatorDone
#endif
    // Только после подтверждения тела опубликовать FJR1.
    adr x0, .Lsector
    str w25, [x0]
    mov w1, #512
    bl .LtranslatorWrite
    cbnz w0, .LtranslatorWriteError
#ifdef FUMA_VZ_TRANSLATOR_LOOP
    b .LtranslatorStartWait
#else
.LtranslatorAdvance:
    add x24, x24, #16
    cmp x24, #(8 * FUMA_VZ_STREAM_PAGES)
    b.lo .LtranslatorStartWait
    b .LtranslatorDone
#endif
.LtranslatorWrite:
    adr x10, .Ldesc
    str x0, [x10, #16]
    str w1, [x10, #24]
    mov x0, x24
    b .LwriteSnapshotSector
    .balign 512
.LtranslatorHeader:
    .zero 512
#endif
#ifdef FUMA_VZ_INBOX
#ifdef FUMA_VZ_RECEIPTS
#define FUMA_INBOX_PAGES 4
#else
#define FUMA_INBOX_PAGES 3
#endif
#if !defined(FUMA_VZ_SELECT_PAGE) || defined(FUMA_VZ_SINGLE_STEP) || FUMA_VZ_STREAM_PAGES != FUMA_INBOX_PAGES
#error "Command stream requires two state pages and one input page"
#endif
    // В третьей странице 170 неизменяемых после публикации записей по 24 байта.
    adr x24, .Lsector
    add x24, x24, #8192
#ifdef FUMA_VZ_RECEIPTS
    mov x0, x24
    bl fuma_command_position
    cmp w0, #169
    b.ls .LpositionReady
    mov w0, #5
    b .LgraphStatus
.LpositionReady:
    mov x10, #24
    madd x24, x0, x10, x24
#endif
.LinboxNext:
    adr x10, .Lsector
    add x10, x10, #12288
    add x11, x24, #24
    cmp x11, x10
    b.hi .Lfailure
    ldr x10, [x24, #16]
#ifdef FUMA_VZ_RECEIPTS
    // Последняя позиция зарезервирована для конца потока.
    cmp x10, #1
    b.ne 1f
    add x11, x11, #24
    adr x12, .Lsector
    add x12, x12, #12288
    cmp x11, x12
    b.hi .Lfailure
1:
#endif
#ifdef FUMA_GRAPH_REJECTION
    // Проверка отказа предъявляет первую команду сразу.
    cmp x10, #1
    b.ne .Lfailure
#else
    cmp x10, #2
    b.eq .LinboxDone
    cmp x10, #1
    b.eq .LinboxReady
    cbnz x10, .Lfailure
    // Ожидается публикация. Повторно читается только область отправителя.
    bl .LpollDelay
    adr x0, .Lsector
    add x0, x0, #8192
    mov w1, #4096
    mov x2, #16
    bl .LreadPages
    cbnz w0, .Lfailure
    b .LinboxNext
.LinboxReady:
#endif
#endif
#if defined(FUMA_VZ_SELECT_PAGE) && !defined(FUMA_VZ_SINGLE_STEP)
    // Каждую страницу разрешено изменить только один раз на команду.
    mov w25, #0
.LnextPage:
#endif
    adr x0, .Lsector
#ifdef FUMA_VZ_INBOX
    mov w1, #8192
    mov x2, x24
#elif defined(FUMA_VZ_INPUT_PAGE)
#if !defined(FUMA_VZ_WRITE_PAGE) || FUMA_VZ_INPUT_PAGE != FUMA_VZ_WRITE_PAGE
#error "Single page update must write its input page"
#endif
    add x0, x0, #(4096 * FUMA_VZ_INPUT_PAGE)
    mov w1, #4096
#elif defined(FUMA_HTTP_INPUT) || defined(FUMA_OBS_INPUT)
    mov w1, #FUMA_VZ_STREAM_PAGES
    lsl w1, w1, #12
#else
    mov w1, #(4096 * FUMA_VZ_STREAM_PAGES)
#endif
#endif
#ifdef FUMA_VZ_INBOX
    bl fuma_check_graph_message
#elif defined(FUMA_REPLAY_OUTPUT)
#if !defined(FUMA_VZ_WRITE) || !defined(FUMA_VZ_WRITE_PAGE) || FUMA_VZ_WRITE_PAGE != FUMA_VZ_STREAM_PAGES - 1 || defined(FUMA_VZ_SELECT_PAGE) || defined(FUMA_VZ_INPUT_PAGE) || defined(FUMA_VZ_REPORT_REJECTION)
#error "Replay output requires the last page"
#endif
    bl fuma_replay_output
#elif defined(FUMA_VZ_SITE_PAGES)
    // Внутри графа x27 и x28 могут быть заняты вызывающей функцией.
    adr x10, .LsiteNotify
    stp x27, x28, [x10]
    bl fuma_check_graph_pages
    cbnz w0, .Lfailure
    b .LsiteOutputDone
#elif defined(FUMA_VZ_STREAM) && defined(FUMA_VZ_WRITE)
    bl fuma_check_graph_write
#else
    bl fuma_check_graph
#endif
#endif
.LgraphStatus:
#ifdef FUMA_VZ_REPORT_REJECTION
#if !defined(FUMA_VZ_STREAM) || FUMA_VZ_STREAM_PAGES != 2 || !defined(FUMA_VZ_WRITE) || !defined(FUMA_VZ_WRITE_PAGE) || FUMA_VZ_WRITE_PAGE != 0 || defined(FUMA_GRAPH_REJECTION) || defined(FUMA_VZ_SELECT_PAGE)
#error "Rejection reporting requires state page 0 and scratch event page 1"
#endif
    // Код 1 возвращаем в первом слове временной страницы события.
    // На входе там беззнаковый вид события. Состояние на диске не трогаем.
    cmp w0, #1
    b.ne 1f
    adr x10, .Lsector
    mov x11, #-1
    str x11, [x10, #4096]
    mov x0, #1
    b .LwriteSelected
1:
#endif
#ifdef FUMA_GRAPH_REJECTION
    cmp w0, #FUMA_GRAPH_REJECTION
    b.ne .Lwait
#elif defined(FUMA_A64_CLDR_EXPECT_REJECTION)
    cmp w0, #FUMA_A64_CLDR_REJECTION
    b.ne .Lwait
#else
#ifdef FUMA_VZ_SELECT_PAGE
#if (!defined(FUMA_VZ_INBOX) && FUMA_VZ_STREAM_PAGES != 2) || !defined(FUMA_VZ_WRITE) || defined(FUMA_VZ_WRITE_PAGE) || defined(FUMA_VZ_INPUT_PAGE)
#error "Page selection requires two pages without a fixed destination"
#endif
    cmp w0, #10
    b.eq .LpageUnchanged
    sub w0, w0, #8
    cmp w0, #1
    b.hi .Lwait
#ifndef FUMA_VZ_SINGLE_STEP
    mov w10, #1
    lsl w10, w10, w0
    tst w25, w10
    b.ne .Lfailure
    orr w25, w25, w10
#endif
#else
    cbnz w0, .Lwait
#endif
#if defined(FUMA_VZ_STREAM) && defined(FUMA_VZ_WRITE)
#ifdef FUMA_VZ_WRITE_PAGE
#if FUMA_VZ_WRITE_PAGE < 0 || FUMA_VZ_WRITE_PAGE >= FUMA_VZ_STREAM_PAGES
#error "Invalid stream write page"
#endif
    mov x0, #FUMA_VZ_WRITE_PAGE
#endif
#if defined(FUMA_VZ_WRITE_PAGE) || defined(FUMA_VZ_SELECT_PAGE)
.LwriteSelected:
    adr x10, .Ldesc
    adr x11, .Lsector
    add x11, x11, x0, lsl #12
    str x11, [x10, #16]
#ifdef FUMA_HTTP_INPUT
    mov w11, #(FUMA_VZ_STREAM_PAGES - FUMA_VZ_WRITE_PAGE)
    lsl w11, w11, #12
#else
    mov w11, #4096
#endif
    str w11, [x10, #24]
    lsl x0, x0, #3
#else
    mov x0, #0
#endif
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
#if defined(FUMA_VZ_SELECT_PAGE) && !defined(FUMA_VZ_SINGLE_STEP)
    // После завершения FLUSH прочитать обе страницы в отдельный буфер.
    adr x0, .Lreadback
    mov w1, #8192
    mov x2, #0
#ifdef FUMA_VZ_RECEIPTS
    tbz w25, #3, 1f
    mov w1, #4096
    mov x2, #24
1:
#endif
    bl .LreadPages
    cbnz w0, .Lfailure
    b .LverifyPages
#endif
#if defined(FUMA_VZ_INBOX) || defined(FUMA_VZ_TRANSLATOR_LIVE)
.LpollDelay:
    mrs x10, cntfrq_el0
    mrs x11, cntvct_el0
    add x11, x11, x10, lsr #10
1:
    mrs x10, cntvct_el0
    cmp x10, x11
    b.lo 1b
    ret
#endif
#if (defined(FUMA_VZ_SELECT_PAGE) && !defined(FUMA_VZ_SINGLE_STEP)) || defined(FUMA_VZ_TRANSLATOR_LIVE)
.LreadPages:
    adr x10, .Lrequest
    str wzr, [x10]
    str x2, [x10, #8]
    adr x10, .Ldesc
    mov w11, #1
    strh w11, [x10, #14]
    str x0, [x10, #16]
    str w1, [x10, #24]
    mov w11, #3
    strh w11, [x10, #28]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    uxth w12, w12
    add w13, w1, #1
    mov x9, x27
    mov x16, x28
    b .LsubmitBlock
#endif
#ifdef FUMA_VZ_TRANSLATOR_LIVE
.LtranslatorDone:
#ifdef FUMA_TRANSLATOR_TEST_IOERR
    // В испытании штатный выход без ожидаемой ошибки означает провал.
    b .Lfailure
.LtranslatorWriteError:
    cmn w20, #1
    b.ne .Lfailure
    cmp w0, #1
    b.ne .Lfailure
#else
    .set .LtranslatorWriteError, .Lfailure
#endif
#endif
#if defined(FUMA_VZ_SELECT_PAGE) && !defined(FUMA_VZ_SINGLE_STEP)
.LverifyPages:
    adr x10, .Lsector
    adr x11, .Lreadback
#ifdef FUMA_VZ_TEST_READBACK_MISMATCH
    // Только для стенда. Искажаем последний байт после настоящего чтения.
    add x15, x11, #4096
    ldrb w14, [x15, #4095]
    eor w14, w14, #1
    strb w14, [x15, #4095]
#endif
    mov w12, #1024
#ifdef FUMA_VZ_RECEIPTS
    tbz w25, #3, .LcomparePages
    add x10, x10, #12288
    mov w12, #512
#endif
.LcomparePages:
    ldr x13, [x10], #8
    ldr x14, [x11], #8
    cmp x13, x14
#ifdef FUMA_VZ_TEST_READBACK_MISMATCH
    b.ne .LpageUnchanged
#else
    b.ne .Lfailure
#endif
    subs w12, w12, #1
    b.ne .LcomparePages
#ifdef FUMA_VZ_RECEIPTS
    tbnz w25, #3, .LadvanceMessage
#endif
#ifdef FUMA_VZ_TEST_READBACK_MISMATCH
    b .Lfailure
#else
    b .LnextPage
#endif
#endif
.LpageUnchanged:
#ifdef FUMA_VZ_INBOX
#ifdef FUMA_VZ_RECEIPTS
    // Подтверждение публикуется только после согласования обеих страниц.
    add x10, x24, #4096
    ldp x11, x12, [x24]
    stp x11, x12, [x10]
    ldr x11, [x24, #16]
    str x11, [x10, #16]
    mov w25, #8
    mov x0, #3
    b .LwriteSelected
.LadvanceMessage:
#endif
    add x24, x24, #24
    b .LinboxNext
.LinboxDone:
#endif
#ifdef FUMA_VZ_SITE_PAGES
.LsiteOutputDone:
#endif
#ifdef FUMA_VZ_EXPECT_REQUESTS
    adr x10, .Lused
    ldrh w11, [x10, #2]
    cmp w11, #FUMA_VZ_EXPECT_REQUESTS
    b.ne .Lfailure
#endif
#endif
#endif
#if defined(FUMA_OBS_INPUT) && !defined(FUMA_GRAPH_REJECTION)
    adr x10, .Lused
    ldrh w11, [x10, #2]
    cmp w11, #FUMA_VZ_STREAM_PAGES
    b.ne .Lfailure
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
.Lfailure:
.Lwait:
    wfe
    b .Lwait
#ifdef FUMA_VZ_QUOTA_TIMER
#define FUMA_VZ 1
#define FUMA_GIC_VERSION 3
#define FUMA_TIMER_IRQ 1
#define FUMA_TIMER_EVENTS 1
#ifdef FUMA_VZ_CONTEXT
    .global fuma_quota_context_tick
fuma_quota_context_tick:
    mov x6, x2
    ldp x2, x7, [x6]
    ldr x8, [x6, #16]
    stp x2, x7, [x1, #40]
    str x8, [x1, #56]
#else
#ifdef FUMA_VZ_SHARED_TICK
    .global fuma_quota_shared_tick
fuma_quota_shared_tick:
    mov x6, x2
    mov x7, #0
#else
    .global fuma_quota_tick
fuma_quota_tick:
#endif
    mov x2, #0
#endif
    mrs x3, DAIF
    mrs x4, VBAR_EL1
    mov x5, x0
#include "timer-irq.S.inc"
#endif
#ifdef FUMA_VZ_SITE_PAGES
    .balign 8
.LsiteNotify:
    .quad 0, 0
    .global fuma_site_write
// w0 — номер страницы. w1 — 1 для тела, 0 для сектора подтверждения.
fuma_site_write:
    cmp w0, #FUMA_VZ_STREAM_PAGES
    b.hs .LblockError
    cmp w1, #1
    b.hi .LblockError
    stp x23, x30, [sp, #-32]!
    stp x27, x28, [sp, #16]
    adr x10, .LsiteNotify
    ldp x27, x28, [x10]
    lsl w0, w0, #3
    add w0, w0, w1
    adr x10, .Ldesc
    adr x11, .Lsector
    add x11, x11, x0, lsl #9
    str x11, [x10, #16]
    mov w11, #512
    mov w12, #3584
    cmp w1, #0
    csel w11, w11, w12, eq
    str w11, [x10, #24]
    bl .LwriteSnapshotSector
    ldp x27, x28, [sp, #16]
    ldp x23, x30, [sp], #32
#ifdef FUMA_VZ_SITE_STOP
    // Стенд прерывания. Дождаться остановки машины хостом после заданного FLUSH.
    cbnz w0, .Lfailure
    adr x10, .Lused
    ldrh w11, [x10, #2]
    cmp w11, #(1 + 2 * FUMA_VZ_SITE_STOP)
    b.eq .Lwait
#endif
    ret
#endif
#ifdef FUMA_VZ_STREAM
#ifdef FUMA_OBS_INPUT
    .balign 8
.LobsNotify:
    .quad 0
    .global fuma_obs_read_page
fuma_obs_read_page:
    cmp w0, #FUMA_VZ_STREAM_PAGES
    b.hs .LblockError
    adr x10, .Lrequest
    ubfiz x11, x0, #3, #32
    str x11, [x10, #8]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    mov w13, #4097
    adr x10, .LobsNotify
    ldr x16, [x10]
    b .LsubmitBlock
#endif
#include "virtio-blk.S.inc"
#if defined(FUMA_VZ_SELECT_PAGE) && !defined(FUMA_VZ_SINGLE_STEP)
    .balign 4096
.Lreadback:
    .zero 8192
#endif
#endif
#ifdef FUMA_A64_UCD_JOURNAL
.LucdResolveChecked:
    str x30, [sp, #-16]!
    mov x3, #0x110000
    bl .LresolveInitialData
    mov x13, x0
    mov x14, x1
    mov x15, x21
    adr x9, .LinitialQueries
.LucdFindQuery:
    cbz x15, .Lfailure
    ldp x10, x11, [x9], #16
    ldp x12, x16, [x9], #16
    sub x15, x15, #1
    cmp x10, x2
    b.ne .LucdFindQuery
    cmp x11, x3
    b.ne .LucdFindQuery
    cmp x12, x14
    b.ne .Lfailure
    bl .Lcrc32Bytes
    cmp x0, x16
    b.ne .Lfailure
    mov x0, x13
    mov x1, x14
    ldr x30, [sp], #16
    ret
#include "промах-ucd-a64.S.inc"
#ifdef FUMA_A64_UCD_DISK
#define FUMA_VZ_BLOCK
#define FUMA_EXPECTED_PCI 0x1042
#ifdef FUMA_A64_UCD_DISK_WRITE
#define FUMA_VZ_WRITE
#endif
    .global fuma_try_property_disk_page
fuma_try_property_disk_page:
    mov w2, w0
    mov w3, w1
    adr x0, .LucdDiskCatalog
    mov w1, #(.LucdDiskCatalogEnd - .LucdDiskCatalog) / 16
    str x30, [sp, #-16]!
    bl fuma_select_property_disk_slot
    ldr x30, [sp], #16
    cbz w0, .LucdDiskMiss
    sub w0, w0, #1
    adr x9, .LucdDiskCatalog
    add x9, x9, w0, uxtw #4
    mov w11, #1
    lsl w11, w11, w0
    adr x10, .LucdDiskAttempted
    ldr w12, [x10]
    tst w12, w11
    b.ne .LucdDiskMiss
    orr w12, w12, w11
    str w12, [x10]
    stp x19, x30, [sp, #-64]!
    mrs x10, SCTLR_EL1
    stp x26, x10, [sp, #16]
    stp x27, x28, [sp, #32]
    str x9, [sp, #48]
    // Тождественная RAM остаётся доступной при обращении к MMIO.
    bic x10, x10, #1
    dsb sy
    msr SCTLR_EL1, x10
    isb
    ldr w11, [x9, #8]
    adr x10, .Lrequest
    str x11, [x10, #8]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    cbnz w12, .LucdDiskReadAgain
#include "virtio-pci.S.inc"
    bl .LreadOperand
    adr x9, .LucdDiskDevice
    stp x27, x28, [x9]
    b .LucdDiskCheck
.LucdDiskReadAgain:
    // Предыдущая запись могла заменить буфер дескриптора и оставить запрос FLUSH.
    adr x10, .Lrequest
    str wzr, [x10]
    adr x10, .Ldesc
    mov w11, #1
    strh w11, [x10, #14]
    adr x11, .Lsector
    str x11, [x10, #16]
    mov w11, #4096
    str w11, [x10, #24]
    mov w11, #3
    strh w11, [x10, #28]
    adr x10, .LucdDiskDevice
    ldp x9, x16, [x10]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    add w12, w12, #1
    mov w13, #4097
    bl .LsubmitBlock
.LucdDiskCheck:
    cbnz w0, .Lfailure
    adr x0, .Lsector
    mov w1, #4096
    bl .Lcrc32Bytes
    ldr x9, [sp, #48]
    ldr w1, [x9, #12]
    cmp w0, w1
    adr x0, .Lsector
    csel x0, x0, xzr, eq
    ldp x26, x10, [sp, #16]
    dsb sy
    msr SCTLR_EL1, x10
    isb
    ldp x27, x28, [sp, #32]
    ldp x19, x30, [sp], #64
    ret
.LucdDiskMiss:
    mov x0, xzr
    ret
.LucdDiskAttempted:
    .word 0
.LucdDiskCatalog:
    // Вид свойства, блок, сектор и CRC32 полного кадра.
    .word 0, 3, 0, FUMA_UCD_DISK_CRC
#ifdef FUMA_UCD_DISK_SECOND_CRC
    .word 1, 3, 8, FUMA_UCD_DISK_SECOND_CRC
#endif
#ifdef FUMA_UCD_COMPOSITION_CRC
    .word 4, 0, 16, FUMA_UCD_COMPOSITION_CRC
#endif
#ifdef FUMA_UCD_EXPANSION_CRC
    .word 5, 1, 24, FUMA_UCD_EXPANSION_CRC
#endif
#ifdef FUMA_UCD_REQUEST_GCB_CRC
    .word 0, 1, 32, FUMA_UCD_REQUEST_GCB_CRC
    .word 1, 1, 40, FUMA_UCD_REQUEST_INCB_CRC
    .word 2, 1, 48, FUMA_UCD_REQUEST_EMOJI_CRC
#endif
.LucdDiskCatalogEnd:
    .balign 8
.LucdDiskDevice:
    .zero 16
    .global fuma_publish_property_disk_page
fuma_publish_property_disk_page:
#ifdef FUMA_A64_UCD_DISK_WRITE
    mov x1, #0
    mov w2, #4096
#ifdef FUMA_UCD_COMPOSITION_CRC
    ldr w9, [x0, #8]
    cmp w9, #4
    mov x9, #16
    csel x1, x9, x1, eq
#endif
#ifdef FUMA_UCD_EXPANSION_CRC
    ldr w9, [x0, #8]
    cmp w9, #5
    mov x9, #24
    csel x1, x9, x1, eq
#endif
#ifdef FUMA_UCD_REQUEST_GCB_CRC
    ldr w9, [x0, #8]
    cmp w9, #2
    b.hi .LucdWriteDisk
    ldr w10, [x0, #4]
    cmp w10, #1
    b.ne .LucdWriteDisk
    mov x10, #32
    add x1, x10, x9, lsl #3
#endif
.LucdWriteDisk:
    stp x23, x30, [sp, #-48]!
    mrs x10, SCTLR_EL1
    str x10, [sp, #16]
    stp x27, x28, [sp, #32]
    bic x10, x10, #1
    dsb sy
    msr SCTLR_EL1, x10
    isb
    adr x9, .LucdDiskDevice
    ldp x27, x28, [x9]
    adr x9, .Ldesc
    str x0, [x9, #16]
    str w2, [x9, #24]
    mov x0, x1
    bl .LwriteSnapshotSector
    ldr x10, [sp, #16]
    dsb sy
    msr SCTLR_EL1, x10
    isb
    ldp x27, x28, [sp, #32]
    ldp x23, x30, [sp], #48
#else
    mov w0, #0
#endif
    ret
#include "virtio-blk.S.inc"
#undef FUMA_VZ_WRITE
    .p2align 2
#undef FUMA_EXPECTED_PCI
#undef FUMA_VZ_BLOCK
#else
    .global fuma_try_property_disk_page
fuma_try_property_disk_page:
    mov x0, xzr
    ret
    .global fuma_publish_property_disk_page
fuma_publish_property_disk_page:
    mov w0, #0
    ret
#endif
#endif
#if defined(FUMA_A64_UCD_JOURNAL) || defined(FUMA_A64_CLDR_JOURNAL)
#include "начальный-журнал.S.inc"
#endif
#ifdef FUMA_A64_UCD_JOURNAL
#include "crc32-байты.S.inc"
    .section .rodata.ucd, "a"
.LucdRows:
    .incbin FUMA_UCD_ROWS
.LucdRowsEnd:
.LucdIntervals:
    .incbin FUMA_UCD_INTERVALS
.LucdIntervalsEnd:
.LucdErrors:
    .incbin FUMA_UCD_ERRORS
.LucdErrorsEnd:
#endif
    .section .bss.stack,"aw",@nobits
    .balign 16
    .zero 65536
.LstackEnd:
