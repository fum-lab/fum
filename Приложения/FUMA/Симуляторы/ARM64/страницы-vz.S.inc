// Секторы 0–3: команда, два каталога и шаблон. В сеансе сектор 3 — третий каталог.
// Версии размещаются в секторах 8–15 и 16–23, общая страница в 24–31
// до переноса и в 32–39 после него.
    .set page_address, 0x0000123456789000
    .set page_bytes, 4096
    .set page_sectors, 8
#ifdef FUMA_SESSION_ARCHIVE
    .set page_first_sector, FUMA_ARCHIVE_HEADER + 8
    .set page_second_sector, page_first_sector + page_sectors
    .set page_cache_sector, page_second_sector + page_sectors
    .set page_cache_record, FUMA_ARCHIVE_HEADER + 4
#else
    .set page_first_sector, 8
    .set page_second_sector, 16
    .set page_cache_sector, 40
    .set page_cache_record, 48
#endif
    .set page_old_sector, 24
    .set page_new_sector, 32

// Адрес метки выравнивается до объявления символа для загрузки целым словом.
.macro pageTag64 symbol, tag
    .balign 8
\symbol:
    .ascii "\tag"
    .if (. - \symbol) != 8
    .error "pageTag64 requires eight bytes"
    .endif
.endm

.macro loadPageAddress reg
#ifdef FUMA_SESSION_PAGE
    ldr \reg, .LsessionAddress
#elif defined(FUMA_PAGE_TRUSTED_TABLE)
    ldr \reg, .LindexedVirtualAddress
#else
    ldr \reg, =page_address
#endif
.endm
#ifdef FUMA_SESSION_PAGE
    .balign 8
.LsessionAddress:
    .quad 0
// В прежних каталогах до 33 страниц карта находится по смещению 160.
// При 34 страницах это поле занимает последняя CRC.
.macro sessionMaskAddress dst, base, count
    add \dst, \base, #160
    cmp \count, #34
    b.ne 9f
    add \dst, \dst, #4
9:
.endm
#ifdef FUMA_SESSION_ARCHIVE
.set session_bank_start, page_cache_sector + 2 * page_sectors
#else
.set session_bank_start, 58
#endif
.set session_bank_count, 3
.macro sessionJournalStart dst, pages, stride, base
    mov \stride, #(session_bank_count * page_sectors)
    mov \base, #session_bank_start
    madd \dst, \pages, \stride, \base
.endm
.macro sessionFrameWrite pte, eviction, skip
    and x11, \pte, #3
    cmp x11, #3
    cset w11, eq
    ubfx x12, \pte, #7, #1
    orr w11, w11, w12, lsl #1
    cmp \pte, #0
    cset w12, ne
    orr w11, w11, w12, lsl #2
    .if \eviction
    orr w11, w11, #8
    .endif
    adr x12, .LsessionFrameWrite
    ldrb w11, [x12, w11, uxtw]
    cbz w11, \skip
    cmp w11, #1
    b.ne .LsessionFrameRejected
.endm
// Индекс страницы включает две головные страницы. Номер банка начинается с нуля.
.macro sessionBankSector index, bank, count
    sub \count, \count, #2
    madd \count, \count, \bank, \index
    mov w0, #(session_bank_start - 2 * page_sectors)
    add w0, w0, \count, lsl #3
.endm
.LsessionOwners: .space 34 * 8, 0
.LsessionFrames: .word 2
.LsessionReload: .word 0
.LsessionSpills: .word 0
.LsessionPages: .word 2
.LsessionAppendRange: .word 0, 0
.LsessionEditor: .word 0, 0
#include "очередь-ввода.S.inc"
.LsessionInherited:
    .word 0
    .balign 8
.LsessionNextCRC:
    .word 0, 0
.LsessionTableLimit:
    .quad 0
    pageTag64 .LsessionRAMError, FUMRAM01
    pageTag64 .LsessionQueueRequest, FUMQRE01
    pageTag64 .LsessionAddressError, FUMADR01
.LsessionFrameRejected:
    // Отказ возможен как в обработчике промаха, так и при публикации.
    dsb sy
    msr SCTLR_EL1, x24
    isb
.LsessionBadAddress:
    adr x10, .LsessionAddressError
    mov w23, #0
    mov w0, #0
    b .LsessionReject
#endif
    .p2align 2
.LpageProbe:
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x21, .Lsector
    ldr w20, [x21]
#ifdef FUMA_VZ_PAGE_PAGING
    cbnz w20, .Lfailure
    b .LpageRecover
#else
    cbz w20, .LpageRecover
    cmp w20, #7
    b.hi .Lfailure

    cmp w20, #6
    b.eq .LpageReuse
    add x1, x21, #(page_old_sector * 512)
    mov x0, #page_new_sector
    mov w2, #page_bytes
    cmp w20, #7
    b.ne 0f
    mov w2, #(3 * 512)
0:  bl .LpageWrite
    cmp w20, #7
    b.eq .Lstop // Записаны и синхронизированы лишь три сектора новой копии.
    cmp w20, #1
    b.eq .Lstop

    add x1, x21, #(3 * 512)
    cmp w20, #2
    b.ne 1f
    bl .LpagePartialCatalog
1:  mov x0, #2
    mov w2, #512
    bl .LpageWrite
    cmp w20, #3
    b.ls .Lstop

    add x1, x21, #(3 * 512)
    cmp w20, #4
    b.ne 2f
    bl .LpagePartialCatalog
2:  mov x0, #1
    mov w2, #512
    bl .LpageWrite
    cmp w20, #4
    b.eq .Lstop
.LpageReuse:
    adr x1, .LpageReplacement
    mov x0, #page_old_sector
    mov w2, #page_bytes
    bl .LpageWrite
    b .Lstop

// Сохраняем только начало нового каталога; остальной сектор не опубликован.
.LpagePartialCatalog:
    ldp x2, x3, [x1]
    adr x1, .LpagePartial
    stp x2, x3, [x1]
    ret

#endif

#if !defined(FUMA_VZ_PAGE_PAGING) || defined(FUMA_TEST_PAGE_PUBLISH) || defined(FUMA_PAGE_HISTORY_DISK) || defined(FUMA_SESSION_PAGE)
#include "запись-страницы-vz.S.inc"

#endif

#ifdef FUMA_SESSION_PAGE
    .balign 8
.LsessionBranchCandidate: .space 512, 0
.LsessionBranchCount: .word 0
.LsessionLogNext: .word 0
.LsessionLogReads: .word 0
.LsessionAnchorCRC: .word 0
.LsessionReceiptNext: .word 0
.LsessionCapacity: .word 0
.LsessionTicket: .word 0
    pageTag64 .LsessionReceiptTag, FUMGRT01
// После трёх банков — записи по 17 секторов. Проверяем с конца выданного диапазона.
// x25 — начало, x20 — запись, w26 — последний занятый слот либо ноль при поиске границы, x19 — рабочий каталог.
.LsessionScanLog:
    adr x10, .LsessionBranchCount
    str wzr, [x10]
    cmp w22, #3
    b.ne .LsessionBadAddress
    ldr w11, [x19, #32]
    sub w11, w11, #2
    cmp w11, #32
    b.hi .LsessionBadAddress
    cbz w11, .LsessionBadAddress
    sessionJournalStart w25, w11, w25, w20
    ldr w17, [x21, #12]
    // Маска 15 сохраняет прежний сектор 6. Для маски 31 за областью
    // данных идут квитанции по одной на каждое возможное расширение.
    mov w26, #6
    mov w23, #7
    ldr w11, [x21, #4]
    tbz w11, #4, .LsessionSingleReceipt
    lsr w23, w17, #16
    uxth w17, w17
    // Включая чтение всех квитанций, удерживаем индекс очереди в 16 битах.
    cmp w23, #3500
    b.hi .LsessionBadAddress
    cmp w23, w17
    b.ls .LsessionBadAddress
    mov w11, #17
    madd w26, w23, w11, w25
    sub w23, w23, w17
    add w23, w26, w23
.LsessionSingleReceipt:
    cbz w17, .LsessionBadAddress
    cmp w17, #3800
    b.hi .LsessionBadAddress
    ldr w11, [x19, #508]
    adr x10, .LsessionAnchorCRC
    str w11, [x10]
.LsessionReadReceipt:
    mov w0, w26
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .LsessionBadAddress
    adr x10, .LsessionLogReads
    ldr w11, [x10]
    add w11, w11, #1
    str w11, [x10]
    adr x15, .LpageInput
    mov x10, #512
1:  subs x10, x10, #8
    ldr x11, [x15, x10]
    cbnz x11, .LsessionVerifyReceipt
    b.ne 1b
    adr x10, .LsessionReceiptNext
    ldr w11, [x10]
    cbnz w11, .LsessionNextReceipt
    str w26, [x10]
    b .LsessionNextReceipt
.LsessionVerifyReceipt:
    // Признаки для FUMA — нет разрыва, CRC, метка, рост номера, родитель.
    mov x0, x15
    mov w1, #508
    bl .Lcrc32Bytes
    ldr w11, .LsessionReceiptNext
    cmp w11, #0
    cset w14, eq
    ldr w11, [x15, #508]
    cmp w0, w11
    cset w13, eq
    orr w14, w14, w13, lsl #1
    ldr x10, [x15]
    ldr x11, .LsessionReceiptTag
    cmp x10, x11
    cset w13, eq
    orr w14, w14, w13, lsl #2
    ldp w10, w11, [x15, #8]
    ldr w13, .LsessionTicket
    cmp w10, w13
    cset w13, hi
    orr w14, w14, w13, lsl #3
    ldr w12, .LsessionAnchorCRC
    cmp w11, w12
    cset w13, eq
    orr w14, w14, w13, lsl #4
    adr x12, .LsessionReceiptLink
    ldrb w13, [x12, w14, uxtw]
    cbz w13, .LsessionBadAddress
    ldp w10, w11, [x15, #16]
    // Беззнаковый диапазон 1…3799 и совпадение сектора дают биты 3 и 4.
    sub w14, w10, #1
    cmp w14, #3799
    cset w14, lo
    mov w12, #17
    madd w12, w10, w12, w25
    cmp w11, w12
    cset w13, eq
    orr w14, w14, w13, lsl #1
    ldr w12, [x21, #4]
    // Биты входа FUMA — цепочка, исходная ёмкость, ёмкость после выдачи.
    ubfx w12, w12, #4, #1
    orr w12, w12, w14, lsl #3
    sub w13, w17, w10
    cmp w13, #0
    cset w11, eq
    orr w12, w12, w11, lsl #1
    cmp w13, #1
    cset w11, eq
    orr w12, w12, w11, lsl #2
    adr x13, .LsessionReceiptDecision
    ldrb w12, [x13, w12, uxtw]
    cbz w12, .LsessionBadAddress
    ldr w11, [x15, #8]
    adr x12, .LsessionTicket
    str w11, [x12]
    add w17, w10, #1
    adr x10, .LsessionAnchorCRC
    str w0, [x10]
.LsessionNextReceipt:
    add w26, w26, #1
    cmp w26, w23
    b.lo .LsessionReadReceipt
    adr x10, .LsessionCapacity
    str w17, [x10]
    mov w20, #17
    madd w20, w17, w20, w25
    mov w26, #0
.LsessionScanSlot:
    sub w20, w20, #17
    mov w23, #16
.LsessionScanSector:
    mov w0, w20
    bl .LsessionReadGroup
    b .LsessionGroupReady

    // w0 — начало слота, w23 — верхняя граница. Возвращаем нижнюю
    // границу в w23 и первое ненулевое слово либо ноль в x11.
.LsessionReadGroup:
    mov x17, x30
    // FUMA выбирает длину по последнему сектору ещё не проверенной области.
    cmp w23, #16
    b.hi .LsessionBadAddress
    adr x10, .LsessionJournalRead
    ldrb w13, [x10, w23, uxtw]
    sub w11, w13, #1
    cmp w11, #7
    b.hi .LsessionBadAddress
    subs w23, w23, w11
    b.lo .LsessionBadAddress
    add w0, w0, w23
    adr x1, .LpageFirst
    lsl w13, w13, #9
    bl .LpageReadHistoryRange
    cbnz w0, .LsessionBadAddress
    adr x10, .LsessionLogReads
    ldr w11, [x10]
    add w11, w11, #1
    str w11, [x10]
    adr x15, .LpageFirst
    adr x10, .Ldesc
    ldr w10, [x10, #24]
1:  subs x10, x10, #8
    ldr x11, [x15, x10]
    cbnz x11, 2f
    b.ne 1b
2:  ret x17
.LsessionGroupReady:
    // Вход FUMA — сектор 0, каталог, первый слот, данные, прямой обход.
    cmp w23, #0
    cset w12, eq
    cmp w23, #16
    cset w13, eq
    orr w12, w12, w13, lsl #1
    cmp w20, w25
    cset w13, eq
    orr w12, w12, w13, lsl #2
    cmp x11, #0
    cset w13, ne
    orr w12, w12, w13, lsl #3
    cmp w26, #0
    cset w13, ne
    orr w12, w12, w13, lsl #4
    adr x10, .LsessionJournalStep
    ldrb w11, [x10, w12, uxtw]
    cmp w11, #1
    b.ne 3f
    sub w23, w23, #1
    b .LsessionScanSector
3:  cmp w11, #2
    b.lo .LsessionBadAddress
    cmp w11, #3
    b.hi 4f
    adr x10, .LsessionLogNext
    str w20, [x10]
    b.eq .LsessionLogReady
    b .LsessionScanSlot
4:  cmp w11, #7
    b.eq .LsessionAdvancePublication
    b.hi .LsessionBadAddress
    cmp w11, #6
    b.eq .LsessionLogReady
    cmp w26, #0
    csel w26, w20, w26, eq
    cmp w11, #4
    b.eq .LsessionFirstPublication
.LsessionCheckPublication:
    // Выбор только среди реально просканированных мест журнала.
    ldr w9, [x21, #4]
    tbz w9, #6, 1f
    ldr w9, [x21, #36]
    cmp w9, w20
    b.ne .LsessionAdvancePublication
1:
    mov x0, x15
    mov w1, #508
    bl .Lcrc32Bytes
    ldr w11, [x15, #508]
    cmp w0, w11
    b.ne .LsessionAdvancePublication
    ldr w11, [x15, #180]
    cmp w11, w20
    b.ne .LsessionAdvancePublication
    // Биты таблицы FUMA: старый кандидат, старый родитель, совпадение пары.
    ldr w0, [x15, #500]
    ldr w1, [x15, #504]
    orr w2, w0, w1
    cmp w2, #0
    cset w2, eq
    ldr w3, [x19, #500]
    ldr w4, [x19, #504]
    orr w3, w3, w4
    cmp w3, #0
    cset w3, eq
    orr w2, w2, w3, lsl #1
    ldr w3, [x19, #508]
    cmp w0, w3
    mvn w3, w3
    ccmp w1, w3, #0, eq
    cset w3, eq
    orr w2, w2, w3, lsl #2
    adr x3, .LsessionParentTable
    ldrb w0, [x3, w2, uxtw]
    cbz w0, .LsessionAdvancePublication
    // Граф «равно» допускает только предыдущее принятое поколение плюс единица.
    mov w0, w22
    mov w1, #1
    ldr w2, [x15]
    bl .LsessionNextGeneration
    cbz x1, .LsessionAdvancePublication
    cbz x0, .LsessionAdvancePublication
    adr x15, .LpageFirst
    ldp w11, w12, [x15]
    cmp w12, #24
    b.ne .LsessionAdvancePublication
    ldr w12, [x15, #20]
    cmp w12, #3
    b.ne .LsessionAdvancePublication
    ldr w12, [x15, #32]
    ldr w13, [x19, #32]
    cmp w12, w13
    b.ne .LsessionAdvancePublication
    ldr x12, [x15, #24]
    ldr x13, [x19, #24]
    cmp x12, x13
    b.ne .LsessionAdvancePublication
    // Третий корень проверен на нулевые ссылки. Наследуем только тот же
    // адрес той же страницы, новую ссылку берём из текущей записи.
    add x12, x15, #192
    add x13, x19, #192
    adr x3, .LsessionPageLinkTable
    mov w14, #32
2:  ldr w0, [x12], #4
    ldr w1, [x13], #4
    cmp w0, w1
    cset w2, eq
    subs w0, w0, w20
    cset w1, eq
    orr w2, w2, w1, lsl #1
    cmp w0, #8
    cset w1, eq
    orr w2, w2, w1, lsl #2
    ldrb w1, [x3, w2, uxtw]
    cbz w1, .LsessionAdvancePublication
    subs w14, w14, #1
    b.ne 2b
    // Маска 143. Номер проверяется до индексации обеих таблиц.
    ldr w9, [x21, #4]
    tbz w9, #7, 1f
    cmp w22, #3
    b.ne .LsessionAdvancePublication
    ldr w9, [x21, #56]
    sub w10, w9, #2
    cmp w10, #32
    b.hs .LsessionAdvancePublication
    add x12, x15, #192
    ldr w12, [x12, w10, uxtw #2]
    cmp w12, w20
    cset w10, eq
    add x12, x15, #28
    ldr w12, [x12, w9, uxtw #2]
    ldr w13, [x21, #36]
    cmp w12, w13
    cset w12, eq
    orr w10, w10, w12, lsl #1
    ldr w12, [x15, #500]
    ldr w13, [x21, #60]
    cmp w12, w13
    cset w12, eq
    orr w10, w10, w12, lsl #2
    adr x12, .LsessionBranchPage
    ldrb w10, [x12, w10, uxtw]
    cbz w10, .LsessionAdvancePublication
    // Сохраняем исходного родителя для проверки всех остальных кандидатов.
    adr x12, .LsessionBranchCount
    ldr w10, [x12]
    cmp w10, #7
    b.hs .LsessionAdvancePublication
    add w10, w10, #1
    str w10, [x12]
    cmp w10, #1
    b.ne .LsessionAdvancePublication
    mov x0, x15
    adr x1, .LsessionBranchCandidate
    mov x2, #32
    bl .LpageCopyChunks
    b .LsessionAdvancePublication
1:  mov w22, w11
    mov x0, x15
    mov x1, x19
    mov x2, #32
    bl .LpageCopyChunks
.LsessionAdvancePublication:
    cmp w20, w26
    b.hs .LsessionLogReady
    add w20, w20, #17
    b .LsessionReadPublication
.LsessionFirstPublication:
    mov w20, w25
.LsessionReadPublication:
    mov w23, #16
    b .LsessionScanSector
.LsessionFrameWrite:
#include "выгрузка-кадра.S.inc"
.if (. - .LsessionFrameWrite) != 16
.error "Нужны все сочетания признаков дескриптора и причины выгрузки"
.endif
.LsessionPageSource:
#include "источник-страницы-сеанса.S.inc"
.if (. - .LsessionPageSource) != 8
.error "Нужны все сочетания двух масок банков и наличия записи журнала"
.endif
.LsessionJournalRead:
#include "размер-чтения-журнала.S.inc"
.if (. - .LsessionJournalRead) != 32
.error "Нужны все сочетания пяти битов номера сектора"
.endif
.LsessionJournalStep:
#include "шаг-обхода-журнала.S.inc"
.if (. - .LsessionJournalStep) != 32
.error "Нужны все сочетания пяти признаков обхода"
.endif
.LsessionReceiptReadback:
#include "подтверждение-квитанции.S.inc"
.if (. - .LsessionReceiptReadback) != 8
.error "Нужны все сочетания трёх признаков подтверждения"
.endif
.LsessionGrantReply:
#include "ответ-журнала.S.inc"
.if (. - .LsessionGrantReply) != 8
.error "Нужны все сочетания трёх признаков ответа"
.endif
.LsessionGrantRequest:
#include "запрос-места-журнала.S.inc"
.if (. - .LsessionGrantRequest) != 64
.error "Нужны все сочетания шести признаков запроса места"
.endif
.LsessionReceiptLink:
#include "звено-журнала.S.inc"
.if (. - .LsessionReceiptLink) != 32
.error "Нужны все сочетания пяти признаков звена журнала"
.endif
.LsessionReceiptDecision:
#include "расширение-журнала.S.inc"
.if (. - .LsessionReceiptDecision) != 32
.error "Нужны 32 сочетания признаков квитанции"
.endif
.LsessionParentTable:
#include "предшественник.S.inc"
.if (. - .LsessionParentTable) != 8
.error "Нужны восемь сочетаний признаков предшественника"
.endif
.LsessionBranchPage:
#include "ветвь-страницы.S.inc"
.if (. - .LsessionBranchPage) != 8
.error "Нужны восемь вариантов выбора ветви"
.endif
.LsessionPageLinkTable:
#include "ссылка-страницы.S.inc"
.if (. - .LsessionPageLinkTable) != 8
.error "Нужны восемь сочетаний источников ссылки"
.endif
    // Локальные имена позволяют подключить неизменённый выпуск вместе с основным графом.
#define _fum_arithmetic fum_session_next_generation
#define Lrange .LsessionGenerationRange
.LsessionNextGeneration:
#include "равно.s"
#undef Lrange
#undef _fum_arithmetic
#endif

.LpageRecover:
    // Команда чтения задаёт допустимые слоты и независимо ожидаемое поколение.
    ldr w20, [x21, #4]
    ldr w24, [x21, #8]
    cbz w20, .Lfailure
    cmp w20, #3
#ifdef FUMA_SESSION_PAGE
    ccmp w20, #7, #4, hi
    ccmp w20, #15, #4, ne
    ccmp w20, #31, #4, ne
    mov w9, #47
    ccmp w20, w9, #4, ne
    mov w9, #79
    ccmp w20, w9, #4, ne
    mov w9, #143
    ccmp w20, w9, #4, ne
    b.ne .Lfailure
#else
    b.hi .Lfailure
#endif
    mov w22, #0
    mov x19, #0
    tbz w20, #0, 3f
    add x0, x21, #512
    bl .LpageCatalog
    mov w22, w0
    mov x19, x1
3:  tbz w20, #1, 4f
    add x0, x21, #1024
    bl .LpageCatalog
#ifdef FUMA_SESSION_PAGE
    // Каталог возвращает номер своего слота или ноль. Слоты 1 и 2 уже дают биты маски.
    orr w22, w22, w0
4:  tbz w20, #2, 6f
    add x0, x21, #1536
    bl .LpageCatalog
    cbz w0, 6f
    orr w22, w22, #4
6:  adr x9, .LsessionRootTable
    ldrb w10, [x9, x22]
    cbz w10, .LsessionNoRoot
    // До обращения к памяти проверяем, что выбран именно проверенный слот.
    cmp w10, #3
    b.hi .LsessionNoRoot
    sub w11, w10, #1
    lsrv w11, w22, w11
    tbz w11, #0, .LsessionNoRoot
    mov w22, w10
    add x19, x21, x22, lsl #9
    b 5f
.LsessionRootTable:
#include "выбор-корня.S.inc"
.if (. - .LsessionRootTable) != 8
.error "Нужны восемь вариантов выбора корня"
.endif
.LsessionNoRoot:
    adr x10, .LsessionCatalogError
    mov w23, #0
    mov w0, #0
    b .LsessionReject
    pageTag64 .LsessionCatalogError, FUMCAT01
5:  // Старый каталог не может выдавать ссылки в новый журнал.
    ldr w11, [x19, #180]
    cbnz w11, .LsessionBadAddress
    add x10, x19, #192
    mov w12, #32
.LsessionCheckLegacyPointers:
    ldr w11, [x10], #4
    cbnz w11, .LsessionBadAddress
    subs w12, w12, #1
    b.ne .LsessionCheckLegacyPointers
    tst w20, #0xc0
    b.eq 1f
    cmp w24, #4
    b.ne .LsessionBadAddress
    cmp w22, #3
    b.ne .LsessionBadAddress
    ldr w9, [x21, #32]
    cbnz w9, .LsessionBadAddress
    ldr w9, [x21, #44]
    cbnz w9, .LsessionBadAddress
1:  tbnz w20, #3, .LsessionScanLog
.LsessionLogReady:
    ldr w9, [x21, #4]
    tbz w9, #7, .LsessionBySector
    ldr w10, .LsessionBranchCount
    adr x11, .LsessionUniqueBranch
    ldrb w10, [x11, w10, uxtw]
    cbz w10, .LsessionLookupMiss
    cmp w10, #1
    b.ne .LsessionAmbiguous
    adr x0, .LsessionBranchCandidate
    mov x1, x19
    mov x2, #32
    bl .LpageCopyChunks
    ldr w22, [x19]
    b .LpagePaging
.LsessionAmbiguous:
    mov w23, w22
    ldr w0, [x19, #508]
    adr x10, .LsessionAmbiguousTag
    b .LsessionReject
.LsessionUniqueBranch:
#include "однозначность-ветви.S.inc"
.if (. - .LsessionUniqueBranch) != 8
.error "Нужны восемь вариантов числа совпадений"
.endif
.LsessionBySector:
    tbz w9, #6, 1f
    cmp w22, w24
    b.eq .LpagePaging
.LsessionLookupMiss:
    mov w23, w22
    ldr w0, [x19, #508]
    adr x10, .LsessionMissing
    b .LsessionReject
    pageTag64 .LsessionAmbiguousTag, FUMAMB01
    pageTag64 .LsessionMissing, FUMMISS1
1:  tbz w9, #5, .LsessionUnconditional
    // Маска 47. Только дописывание в уже выданный журнал.
    ldr w9, [x21, #44]
    cmp w9, #6
    b.ne .LsessionBadAddress
    ldr w9, [x21, #32]
    cmp w9, #3
    b.ne .LsessionBadAddress
    cmp w22, w24
    cset w9, eq
    ldr w0, [x19, #508]
    ldr w10, [x21, #36]
    cmp w0, w10
    cset w10, eq
    orr w9, w9, w10, lsl #1
    ldr w10, .LsessionLogNext
    cmp w10, #0
    cset w10, ne
    orr w9, w9, w10, lsl #2
    adr x10, .LsessionWriterRoot
    ldrb w9, [x10, w9, uxtw]
    cmp w9, #1
    b.eq .LpagePaging
    mov w23, w22
    adr x10, .LsessionRootConflict
    adr x11, .LsessionRootFull
    cmp w9, #2
    csel x10, x11, x10, eq
    b .LsessionReject
    pageTag64 .LsessionRootConflict, FUMOLD01
    pageTag64 .LsessionRootFull, FUMFULL1
.LsessionWriterRoot:
#include "допуск-корня.S.inc"
.if (. - .LsessionWriterRoot) != 8
.error "Нужны восемь вариантов допуска записи"
.endif
.LsessionUnconditional:
    cbz w24, .LpagePaging // Ноль разрешает выбрать последнее целое поколение.
#else
    cmp w0, w22
    csel x19, x1, x19, hi
    csel w22, w0, w22, hi
4:
    cbz w22, .Lfailure
#endif
    cmp w22, w24
    b.ne .Lfailure

#ifdef FUMA_VZ_PAGE_PAGING
    b .LpagePaging
#else
    // В RAM каждая версия занимает собственный физический кадр.
    // Обе по очереди видны по одному адресу, общая страница — по следующему.
    add x0, x21, #(page_first_sector * 512)
    adr x1, .LpageFirst
    bl .LpageCopy
    add x0, x21, #(page_second_sector * 512)
    adr x1, .LpageSecond
    bl .LpageCopy
    mov x0, x19
    adr x1, .LpageCommon
    bl .LpageCopy
    mrs x24, SCTLR_EL1
    adr x19, .LpageFirst
    mov x20, #2
    bl .LpageReadVersion
    adr x19, .LpageSecond
    mov x20, #3
    bl .LpageReadVersion
    b .Lstop

#endif

#include "каталог-страниц.S.inc"
// CRC-32 IEEE: каталог без поля CRC, страницы целиком.
#include "crc32-байты.S.inc"

#ifdef FUMA_VZ_PAGE_PAGING
.LpagePaging:
    mov x18, x19 // Выбранный каталог остаётся в буфере метаданных.
    mrs x24, SCTLR_EL1
#ifdef FUMA_SESSION_PAGE
    adr x10, .Lsector
    ldr x11, [x10, #16]
    // Адрес из проверенного каталога. Нулевое поле сохраняет старый формат.
    ldr x12, [x18, #24]
    cbnz x12, 1f
    ldr x12, =page_address
    b 2f
1:  tst x12, #4095
    b.ne .LsessionBadAddress
    lsr x13, x12, #39
    cbz x13, .LsessionBadAddress // L0[0] занят тождественной RAM.
    cmp x13, #512
    b.hs .LsessionBadAddress
    cbz x11, 3f
2:  cmp x11, x12
    b.ne .LsessionBadAddress
3:  adr x13, .LsessionAddress
    str x12, [x13]
    // Ноль обозначает старый каталог пары. Биты карты выбирают второй банк.
    ldr w15, [x18, #32]
    cbz w15, 5f
    cmp w15, #2
    b.lo .LsessionBadAddress
    cmp w15, #34
    b.hi .LsessionBadAddress
    sessionMaskAddress x13, x18, w15
    ldr w14, [x13]
    cbz w14, 6f
    ldr w13, [x18]
    cmp w13, #2
    b.lo .LsessionBadAddress
    sub w13, w15, #2
    lsr x14, x14, x13
    cbnz x14, .LsessionBadAddress
6:
    adr x13, .LsessionPages
    str w15, [x13]
5:  ldr w15, .LsessionPages
    ldr w11, [x18, #176]
    ldr w13, [x18]
    cmp w13, #3
    b.lo .LsessionNoThird
    cbz w11, .LsessionBadAddress
    sub w13, w15, #2
    lsr x11, x11, x13
    cbnz x11, .LsessionBadAddress
    b .LsessionBanksChecked
.LsessionNoThird:
    cbnz w11, .LsessionBadAddress
.LsessionBanksChecked:
    // Длина занятого префикса текущей страницы плюс один. Ноль — старый формат.
    ldr w13, [x18, #168]
    sub w14, w13, #1
    ldr w9, [x18, #172] // Число зарезервированных страниц за концом записи.
    cbnz w13, .LsessionCheckTail
    cbnz w9, .LsessionBadAddress
    b .LsessionCheckAppend
.LsessionCheckTail:
    cmp w14, #page_bytes
    b.hi .LsessionBadAddress
    sub w11, w15, #2
    cmp w9, w11
    b.hs .LsessionBadAddress
.LsessionCheckAppend:
    adr x10, .Lsector
    ldr w11, [x10, #44]
    cmp w11, #6
    b.eq .LsessionAppendRequest
    cbz w13, .LsessionAppendChecked
    // Каталог с границей допускает только чтение или дописывание.
    cbnz w11, .LsessionBadAddress
    ldr w11, [x10, #32]
    cbnz w11, .LsessionBadAddress
    b .LsessionAppendChecked
.LsessionAppendRequest:
    cbz w13, .LsessionBadAddress
    // x12 хранит базу диапазона до .LsessionSlotChecked.
    // Из физического резерва w9 последние [188] страниц ещё не выданы.
    ldr w0, [x18, #188]
    cmp w0, w9
    b.hi .LsessionBadAddress
    ldr w11, [x10, #52]
    movz w1, #0x5546
    movk w1, #0x514d, lsl #16 // FUMQ
    cmp w11, w1
    cset w2, eq
    cbz w0, .LqueueNotExhausted
    cmp w0, w9
    b.ne .LqueueNotExhausted
    cmp w14, #page_bytes
    b.ne .LqueueNotExhausted
    // При исчерпании выдачи обычный пакет сам инициирует запрос.
    cbnz w2, .LqueueRequest
    cbz w11, .LsessionBadAddress
    tst w11, #15
    b.ne .LsessionBadAddress
    adr x1, .LeditorCapacity
    ldrb w1, [x1]
    cmp w11, w1, lsl #4
    b.hi .LsessionBadAddress
    ldr w1, [x10, #40]
    cmp w1, #2
    b.eq .LqueueCheckOffer
    cmp w1, #1
    b.ne .LsessionBadAddress
    ldr w1, [x10, #32]
    cmp w1, #3
    b.ne .LsessionBadAddress
.LqueueRequest:
    sub w23, w15, w9
    ldr w0, [x18, #508]
    adr x10, .LsessionQueueRequest
    b .LsessionReject
.LqueueNotExhausted:
    cbnz w2, .LsessionBadAddress
    b .LqueueOfferDone
.LqueueCheckOffer:
    // Одну соседнюю страницу можно выдать только вместе с её первым пакетом.
    ldr w1, [x10, #508]
    ldr w2, [x18, #508]
    cmp w1, w2
    b.ne .LsessionBadAddress
    sub w0, w0, #1
    str w0, [x18, #188]
    mov w1, #1
    str w1, [x10, #40]
.LqueueOfferDone:
    // FUME — пакет событий на последней странице и столько же результатов.
    ldr w11, [x10, #52]
    movz w0, #0x5546
    movk w0, #0x454d, lsl #16
    cmp w11, w0
    b.ne 1f
    // На каждое принятое событие приходится 16 байт входа и 16 байт результата.
    // Курсор входит в CRC каталога и публикуется вместе с новой страницей.
    ldr w11, [x18, #184]
    // Целые страницы очереди должны помещаться перед текущей страницей хвоста.
    sub w0, w15, w9
    sub w0, w0, #3
    cmp w0, w11, lsr #7
    b.lo .LsessionBadAddress
    ldr w0, [x18]
    cmp w0, #2
    b.lo .LsessionBadAddress
    b.eq .LeditorFirstBatch
    cbz w11, .LsessionBadAddress
    b .LeditorPending
.LeditorFirstBatch:
    cbnz w11, .LsessionBadAddress
.LeditorPending:
    and w0, w11, #127
    subs w0, w14, w0, lsl #5
    b.ls .LsessionBadAddress
    tst w0, #15
    b.ne .LsessionBadAddress
    // Таблица FUMA ограничивает пакет вместимостью команды и страницы пар.
    adr x10, .LeditorCapacity
    and w1, w11, #127
    ldrb w10, [x10, w1, uxtw]
    cmp w0, w10, lsl #4
    b.hi .LsessionBadAddress
    adr x10, .LsessionEditor
    stp w0, w11, [x10]
    add w11, w11, w0, lsr #4
    str w11, [x18, #184]
    adr x10, .Lsector
1:
    ldr w11, [x18]
    cmp w11, #1
    b.eq .LsessionAppendSlot
    cmp w11, #2
    b.eq .LsessionSecondAppend
    b .LsessionAppendSlot
.LsessionSecondAppend:
    ldr w11, [x10, #4]
    cmp w11, #7
    b.ne .LsessionBadAddress
    ldr w11, [x18, #20]
    cmp w11, #3
    b.ne .LsessionBadAddress
.LsessionAppendSlot:
    ldr w11, [x10, #32]
    sub w11, w11, #3
    cmp w11, #1
    b.hi .LsessionBadAddress
    ldr w11, [x10, #40]
    cmp w11, #1
    b.ne .LsessionBadAddress
    ldr w11, [x10, #52]
    ldr w0, .LsessionEditor
    cbz w0, 1f
    mov w11, w0
1:  cbz w11, .LsessionBadAddress
    cmp w11, #(512 - 56)
    b.hi .LsessionBadAddress
    // [начало, конец) относительно базы сеанса. Число страниц уже ограничено.
    sub w13, w15, w9
    sub w13, w13, #1
    add w14, w14, w13, lsl #12
    add w11, w11, w14
    cmp w11, w15, lsl #12
    b.hi .LsessionBadAddress
    adr x10, .LsessionAppendRange
    stp w14, w11, [x10]
    // Непустую полную страницу обозначаем длиной 4096.
    sub w11, w11, #1
    and w14, w11, #4095
    add w14, w14, #2
    sub w9, w15, #1
    sub w9, w9, w11, lsr #12
    ldr w0, [x18, #188]
    cmp w9, w0
    b.lo .LsessionBadAddress
    stp w14, w9, [x18, #168]
.LsessionAppendChecked:
    adr x10, .Lsector
    // Проверяем слот до включения MMU. Даже повреждённый каталог остаётся занят.
    ldr w11, [x10, #32]
    cbz w11, .LsessionSlotChecked
    cmp w11, #5
    b.hi .LsessionBadAddress
    ldr w11, [x18]
    cmp w11, #1
    b.eq .LsessionNextSlot
    ldr w13, [x10, #44]
    cmp w13, #6
    b.ne .LsessionBadAddress
.LsessionNextSlot:
    cmp w11, #3
    b.hs .LsessionSlotChecked
    add w11, w11, #1
    add x11, x10, x11, lsl #9
    mov x13, #512
1:  subs x13, x13, #8
    ldr x14, [x11, x13]
    cbnz x14, .LsessionBadAddress
    b.ne 1b
.LsessionSlotChecked:
    sub w15, w15, #1
    // Один путь L0–L3 и дополнительная таблица на каждый изменившийся префикс.
    add x13, x12, x15, lsl #12
    lsr x14, x13, #48
    cbnz x14, .LsessionBadAddress
    eor x13, x13, x12
    mov w23, #4
    .irp shift, 21, 30, 39
    lsr x14, x13, #\shift
    cmp x14, #0
    cinc w23, w23, ne
    .endr
    adr x10, .Lsector
    ldr w0, [x10, #48]
    cbz w0, 4f
    cmp w0, w23
    b.hs 4f
    adr x10, .LsessionRAMError
    b .LsessionReject
4:
    // При полном журнале среда может выдать ещё одну запись в резерве диска.
    // Старшие биты — команда, версия и заполнение. Младшие — ресурсы и номер.
    ldr w11, .LsessionCapacity
    cmp w11, #3800
    cset w12, lo
    ldr w13, [x10, #36]
    ldr w11, .LsessionTicket
    cmp w13, w11
    cset w11, hi
    orr w12, w12, w11, lsl #1
    ldr w11, .LsessionReceiptNext
    cmp w11, #0
    cset w11, ne
    orr w12, w12, w11, lsl #2
    ldr w11, .LsessionLogNext
    cmp w11, #0
    cset w11, eq
    orr w12, w12, w11, lsl #3
    ldr w11, [x18]
    cmp w11, #3
    cset w11, hs
    orr w12, w12, w11, lsl #4
    ldr w11, [x10, #44]
    cmp w11, #6
    cset w11, eq
    orr w12, w12, w11, lsl #5
    adr x11, .LsessionGrantRequest
    ldrb w12, [x11, w12, uxtw]
    cbz w12, .LsessionGrantDone
    cmp w12, #1
    b.ne .LsessionBadAddress
    mov w20, w13
    ldr w22, .LsessionCapacity
    mov x26, x23
    adr x1, .LpageInput
    ldr x11, .LsessionRequestTag
    str x11, [x1]
    ldr w14, .LsessionPages
    stp w20, w14, [x1, #8]
    str w22, [x1, #16]
    mov x11, #20
1:  str wzr, [x1, x11]
    add x11, x11, #4
    cmp x11, #512
    b.lo 1b
    mov w0, #4
    mov w2, #512
    bl .LpageWrite
    // Адрес соседнего слота вычисляется один раз до опроса среды.
    ldr w11, .LsessionPages
    sub w11, w11, #2
    sessionJournalStart w11, w11, w12, w13
    mov w12, #17
    madd w22, w22, w12, w11
    // Два дескриптора очереди за запись с FLUSH. До 512 чтений ответа.
    .equ session_reply_limit, 512
    mov w19, #session_reply_limit
.LsessionAwaitGrant:
    mov w0, #5
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .LsessionBadAddress
    adr x1, .LpageInput
    ldp w11, w14, [x1]
    cmp w11, w20
    cset w12, eq
    cmp w14, w22
    cset w13, eq
    subs w19, w19, #1
    cset w11, ne
    orr w11, w11, w13, lsl #1
    orr w11, w11, w12, lsl #2
    adr x12, .LsessionGrantReply
    ldrb w11, [x12, w11, uxtw]
    cmp w11, #2
    b.eq .LsessionCheckGrant
    cmp w11, #1
    b.ne .LsessionBadAddress
    mrs x11, cntfrq_el0
    mrs x12, cntvct_el0
    add x12, x12, x11, lsr #10
1:  mrs x11, cntvct_el0
    cmp x11, x12
    b.lo 1b
    b .LsessionAwaitGrant
    pageTag64 .LsessionRequestTag, FUMREQ01
.LsessionCheckGrant:
#if defined(FUMA_TEST_RECEIPT_FAULT) || defined(FUMA_TEST_RECEIPT_REFERENCE)
    adr x10, .Lused
    ldrh w25, [x10, #2]
#endif
    mov w23, #17
.LsessionCheckReserve:
    sub w23, w23, #1
    mov w0, w22
    bl .LsessionReadGroup
    cbnz x11, .LsessionBadAddress
    cbnz w23, .LsessionCheckReserve
#if defined(FUMA_TEST_RECEIPT_FAULT) || defined(FUMA_TEST_RECEIPT_REFERENCE)
    // От ответа среды до квитанции ожидаем каталог и две страницы данных.
    adr x10, .Lused
    ldrh w11, [x10, #2]
    sub w11, w11, w25
    cmp w11, #3
    b.ne .LsessionBadAddress
#endif
    // После проверки последний прочитанный сектор резерва полностью нулевой.
    // Подтверждаем полномочие до записи данных, отдельно от публикации.
    adr x15, .LpageFirst
    ldr x11, .LsessionReceiptTag
    str x11, [x15]
    ldr w11, .LsessionAnchorCRC
    stp w20, w11, [x15, #8]
    ldr w11, .LsessionCapacity
    stp w11, w22, [x15, #16]
    mov x0, x15
    mov w1, #508
    bl .Lcrc32Bytes
    str w0, [x15, #508]
    mov w20, w0
    ldr w0, .LsessionReceiptNext
    mov x1, x15
    mov w2, #512
    bl .LpageWrite
#if defined(FUMA_TEST_RECEIPT_FAULT) || defined(FUMA_TEST_RECEIPT_REFERENCE)
    // Только в испытательных образах. REFERENCE меняет эталон в памяти,
    // FAULT переносит изменение на диск и возвращает эталон к исходному виду.
    adr x1, .LpageFirst
    mov w11, #1
    strb w11, [x1, #507]
#ifdef FUMA_TEST_RECEIPT_FAULT
    ldr w0, .LsessionReceiptNext
    mov w2, #512
    bl .LpageWrite
    adr x1, .LpageFirst
    strb wzr, [x1, #507]
#endif
#endif
    // Восстанавливаем цепочку чтения после FLUSH и сверяем квитанцию.
    ldr w0, .LsessionReceiptNext
    // Выбор ветви завершён. Её буфер свободен, оригинал остаётся в .LpageFirst.
    adr x1, .LsessionBranchCandidate
    bl .LpageReadHistorySector
    cbnz w0, .LsessionBadAddress
    adr x0, .LsessionBranchCandidate
    adr x1, .LpageFirst
    mov x10, #512
    mov x11, #0
1:  sub x10, x10, #8
    ldr x12, [x0, x10]
    ldr x13, [x1, x10]
    eor x12, x12, x13
    orr x11, x11, x12
    cbnz x10, 1b
    cmp x11, #0
    cset w14, eq
    ldr w11, [x0, #508]
    cmp w11, w20
    cset w11, eq
    orr w14, w14, w11, lsl #1
    mov w1, #508
    bl .Lcrc32Bytes
    cmp w0, w20
    cset w11, eq
    orr w14, w14, w11, lsl #2
    adr x11, .LsessionReceiptReadback
    ldrb w11, [x11, w14, uxtw]
    cbz w11, .LsessionBadAddress
    adr x10, .LsessionLogNext
    str w22, [x10]
    adr x10, .LsessionLogReads
    ldr w11, [x10]
    // Счётчик уменьшается и при совпадении номера ответа.
    add w11, w11, #(session_reply_limit + 2 + 3)
    sub w11, w11, w19
    str w11, [x10]
    mov x23, x26
.LsessionGrantDone:
#endif
#ifdef FUMA_PAGE_FRAMES
    ldr x19, =FUMA_PAGE_FRAMES
    tst x19, #(page_bytes - 1)
    b.ne .Lfailure
#ifdef FUMA_PAGE_TRUSTED_TABLE
    // Два отображаемых кадра и 16 пар рабочих страниц для обхода.
    ldr x9, =(34 * page_bytes)
    adds x9, x19, x9
#elif defined(FUMA_SESSION_PAGE)
    ldr w9, .LsessionPages
    add x9, x23, x9
    cmp x9, #34
    b.ls 5f
    adr x10, .Lsector
    ldr w11, [x10, #32]
    ldr w12, [x10, #44]
    cbz w11, 8f
    cmp w11, #3
    b.lo 6f
    cbz w12, 6f
    b 9f
8:  cbnz w12, 6f
9:
    mov w9, #34
5:  sub w11, w9, w23
    adr x10, .LsessionFrames
    str w11, [x10]
    b 7f
6:  mov w23, w9
    mov w0, #34
    adr x10, .LsessionRAMError
    b .LsessionReject
7:  adds x9, x19, x9, lsl #12
    adr x10, .LsessionTableLimit
    str x9, [x10]
#else
    adds x9, x19, #(2 * page_bytes)
#endif
    b.cs .Lfailure
    adr x10, .Limage
    adr x11, .Lend
    cmp x19, x11
    b.lo .Lfailure
    lsr x10, x10, #30
    cmp x10, x19, lsr #30
    b.ne .Lfailure
    sub x11, x9, #1
    cmp x10, x11, lsr #30
    b.ne .Lfailure
    cbz x29, .Lfailure
    ldr w11, [x29]
    rev w11, w11
    ldr w12, =0xd00dfeed
    cmp w11, w12
    b.ne .Lfailure
    ldr w11, [x29, #4]
    rev w11, w11
    cmp w11, #40
    b.lo .Lfailure
    cmp x9, x29
    b.ls .LpageFramesReady
    adds x11, x29, x11
    b.cs .Lfailure
    cmp x19, x11
    b.lo .Lfailure
.LpageFramesReady:
    mov x0, x29
    mov x1, x19
#ifdef FUMA_TEST_PAGE_BANK
    mov x2, #-1
#else
    mov x2, x9
#endif
    mov x25, sp
    adr x10, .LpageBankStackEnd
    mov sp, x10
    bl .LpageBankAllows
    mov sp, x25
    cbz w0, .Lfailure
#else
    adr x19, .LpageFirst
#endif
    mov x29, #0
#ifdef FUMA_TEST_LAZY_PAGE
    b .LpageLazyProof
#endif
    ldr w0, [x18, #4]
    ldr w2, [x18, #16]
    add x1, x19, #page_bytes
    bl .LpageFetch

    // Возврат из чтения версии отключает виртуальное отображение.
    // Перед следующим отображением тот же кадр отравляется и заполняется DMA.
    mov x20, #2
    bl .LpageFetchVersion
    mov x20, #3
    bl .LpageFetchVersion
    mov x20, #2
    bl .LpageFetchVersion
    adr x9, .Lused
    ldrh w10, [x9, #2]
    cmp w10, #(1 + 4 * page_sectors) // Метаданные и четыре полные страницы.
    b.ne .Lfailure
    b .Lstop

#ifdef FUMA_TEST_LAZY_PAGE
// Запись запроса сохраняет адрес, версию и входы графа. Признак 0
// явно означает, что производная страница не размещена на носителе.
.LpageLazyProof:
    adr x10, .Lsector
#ifdef FUMA_SESSION_PAGE
    ldr w11, [x10, #4]
    tbnz w11, #3, 5f
#endif
    ldr w11, [x10, #12]
    cbnz w11, .Lfailure
5:
#ifndef FUMA_SESSION_PAGE
    ldr x11, [x10, #16]
    ldr x12, =page_address
    cmp x11, x12
    b.ne .Lfailure
#endif
#ifdef FUMA_PAGE_HISTORY
    ldr x11, [x10, #24]
    cbnz x11, .Lfailure // Версию и вход выбирает адрес записи результата.
#else
    ldr w11, [x10, #24]
    cmp w11, #2
    b.ne .Lfailure
    ldr w23, [x10, #28]
    cbz w23, .Lfailure
    cmp w23, #15
    b.hi .Lfailure
#endif

#ifndef FUMA_SESSION_PAGE
    ldr w0, [x18, #4]
    ldr w2, [x18, #16]
    add x1, x19, #page_bytes
    bl .LpageFetch
#endif

#ifdef FUMA_PAGE_HISTORY_DISK
    cbnz w0, .Lfailure
#ifdef FUMA_PAGE_SEGMENT_INDEX
    adr x10, .Lused
    ldrh w11, [x10, #2]
    adr x10, .LpageHistoryReads
    strh w11, [x10]
#else
#ifdef FUMA_CHAIN_RECIPE
    ldr w10, .Lsector + 92
    cbnz w10, .LextensionCompact
#endif
    mov x0, #83
    bl .LpageReadHistoryPublication
    mov x21, #88
    cbz w0, .LpageHistorySelected
.LpageHistoryPrevious:
    mov x0, #82
    bl .LpageReadHistoryPublication
    cbnz w0, .Lfailure
    mov x21, #56
.LpageHistorySelected:
#ifdef FUMA_PAGE_ARCHIVE
    adr x10, .LpageHistoryHeader
    ldr x10, [x10]
    ldr x11, .LpageArchiveMagic
    cmp x10, x11
    b.ne .LpageHistoryRaw
    bl .LpageLoadArchive
    cbnz w0, .LpageHistoryBadData
    b .LpageHistoryLoaded
.LpageHistoryRaw:
#endif
    mov x20, #0
.LpageReadHistory:
    adr x10, .LpageHistoryHeader
    add x10, x10, #16
    ldr w2, [x10, x20, lsl #2]
    add x0, x21, x20, lsl #3
    adr x1, .LpageJournal
    add x1, x1, x20, lsl #12
    bl .LpageFetch
    cbnz w0, .LpageHistoryBadData
    add x20, x20, #1
    cmp x20, #3
    b.lo .LpageReadHistory
#ifdef FUMA_PAGE_ARCHIVE
.LpageHistoryLoaded:
#endif
.LpageHistoryCountReads:
    adr x10, .Lused
    ldrh w11, [x10, #2]
    adr x10, .LpageHistoryReads
    strh w11, [x10]
    adr x10, .Lsector
    ldr x11, [x10, #40]
    cbnz x11, .LpagePublishHistory
    b .LpageHistoryReady
.LpageHistoryBadData:
    // Не используем частично загруженные байты. Перечитываем весь старый банк.
    cmp x21, #88
    b.eq .LpageHistoryPrevious
    b .Lfailure
.LpageHistoryReady:
#endif
#endif

#ifdef FUMA_PAGE_TRUSTED_TABLE
.LpageIndexedFaultAgain:
    // У записей стенда шаг 40 байт. Соседняя страница занята общими данными.
    adr x10, .Lsector
    ldr x11, [x10, #32]
    mov x12, #4120
    subs x11, x11, x12
    b.lo .Lfailure
    mov x12, #4160
    cmp x11, x12
    b.hi .Lfailure
    mov x12, #40
    udiv x13, x11, x12
    msub x14, x13, x12, x11
    cbnz x14, .Lfailure
    cmp x13, #0
    cinc x13, x13, ne
    ldr x11, =page_address
    add x11, x11, x13, lsl #12
    adr x10, .LindexedVirtualAddress
    str x11, [x10]
#endif
#if defined(FUMA_TEST_PAGE_CACHED) && !defined(FUMA_SESSION_PAGE)
    bl .LpageReadPublished
    bl .LmapNormalRAM
#else
    adr x10, .LpageFaultVectors
    msr VBAR_EL1, x10
    isb
    bl .LmapNormalRAM
    loadPageAddress x0
#ifdef FUMA_SESSION_PAGE
    adr x10, .Lsector
    ldr w11, [x10, #40]
    cmp w11, #2
    b.hi .Lfailure
    b.ne .LpageFaultLoad
    add x0, x0, #page_bytes
.LsessionTouchCommon:
    ldr x9, [x0, #128]
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    ldr w1, [x18, #16]
    cmp w0, w1
    b.ne .Lfailure
    adr x10, .Lsector
    ldr w11, [x10, #40]
    cmp w11, #2
    b.eq .LsessionFirst
    b .LsessionChecked
.LsessionFirst:
    loadPageAddress x0
    b .LpageFaultLoad
#else
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    add x10, x10, x11, lsl #3
    // Сохраняем дескриптор кадра, чтобы опубликовать его только после сверки.
#ifdef FUMA_PAGE_AUTO
    orr x25, x19, #0x700
    orr x25, x25, #3
#else
    ldr x25, [x10]
#endif
    str xzr, [x10]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
#ifdef FUMA_PAGE_CACHE_TIMING
    adr x10, .LpageCacheTiming
    mrs x11, CNTFRQ_EL0
    isb
    mrs x12, CNTVCT_EL0
    stp x11, x12, [x10, #8]
#endif
#endif
.LpageFaultLoad:
    ldr x9, [x0]
#ifdef FUMA_TEST_IMMUTABLE_PAGE
    mvn x12, x9
.LimmutableStore:
    str x12, [x0]
    b .Lfailure
.LimmutableRejected:
    ldr x12, [x0]
    cmp x12, x9
    b.ne .Lfailure
#ifdef FUMA_EXTEND_PAGE
    ldr x10, .LextensionRule + 16
    cmp x0, x10
    b.eq .LextensionCompare
#endif
#ifdef FUMA_PAGE_TRUSTED_TABLE
    // Проверяем фактический адрес загрузки на всех трёх шагах A → B → A.
    adr x10, .Lsector
    ldr x11, [x10, #96]
    cbz x11, 3f
    ldr x10, .LpageSequenceState
    cmp x10, #1
    b.ne 2f
    mov x10, #4400
    cmp x11, x10
    b.ne 1f
    ldr x10, =(page_address + 8 * 4096)
    b 4f
1:  mov x10, #4440
    cmp x11, x10
    b.ne .Lfailure
    ldr x10, =(page_address + 9 * 4096)
    b 4f
2:  ldr x10, =page_address
4:  cmp x0, x10
    b.ne .Lfailure
3:
#endif
#endif
#ifdef FUMA_PAGE_CACHE_TIMING
    isb
    mrs x12, CNTVCT_EL0
    adr x10, .LpageCacheTiming
    str x12, [x10, #24]
    isb
    mrs x11, CNTVCT_EL0
    ldr x13, [x0]
    isb
    mrs x12, CNTVCT_EL0
    cmp x9, x13
    b.ne .Lfailure
    stp x11, x12, [x10, #32]
#endif

#ifdef FUMA_SESSION_PAGE
    adr x10, .Lsector
    ldr w11, [x10, #40]
    cmp w11, #1
    b.ne .LsessionChecked
    add x0, x0, #page_bytes
    b .LsessionTouchCommon
.LsessionChecked:
    // Контрольный обход с конца. Каждую страницу открывает только промах MMU.
    ldr w11, .LsessionPages
    cmp w11, #2
    b.eq .LsessionTailReady
    loadPageAddress x0
    add x0, x0, x11, lsl #12
.LsessionTailNext:
    sub x0, x0, #page_bytes
.LsessionTailLoad:
    ldr x9, [x0, #128]
    mov x16, x0
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    loadPageAddress x11
    sub x11, x16, x11
    lsr x11, x11, #12
    add x12, x18, #28
    ldr w12, [x12, x11, lsl #2]
    cmp w0, w12
    b.ne .Lfailure
    ldr w12, .LsessionReload
    cbnz w12, .LsessionTailReady
    adr x12, .Lsector
    ldr w13, [x12, #44]
    cmp w13, #1
    b.eq 7f
    cmp w13, #6
    b.eq .LsessionAppendPage
    cmp w13, #5
    b.ne 8f
    ldr w12, .LsessionPages
    sub w12, w12, #1
    cmp w11, w12
    b.eq 7f
    b 8f
.LsessionAppendPage:
    // После проверки CRC читаем событие непосредственно по виртуальному адресу.
    ldr w1, .LsessionEditor
    cbz w1, .LsessionAppendBounds
    // Пропускаем резерв, который обход с конца встречает раньше событий.
    ldr w4, .LsessionAppendRange
    cmp w11, w4, lsr #12
    b.ne .LsessionAppendBounds
    // До первой записи в страницу проверяем весь пакет в буфере команды.
    mov x0, #0
.LsessionEditorNext:
    ldr w4, .LsessionEditor+4
    and w4, w4, #127
    add x4, x16, x4, lsl #5
    add x4, x4, x0
    ldp x3, x2, [x4]
    cmp x3, #2
    b.ne .LsessionEditorReject
    sub x3, x2, #32
    cmp x3, #94
    b.hi .LsessionEditorUnicode
    adr x2, .LeditorInsert
    ldrb w2, [x2, x3]
    b .LsessionEditorStore
.LsessionEditorUnicode:
    // Исключаем C0, DEL, C1, суррогаты и значения за пределами Unicode.
    cmp x2, #160
    b.lo .LsessionEditorReject
    cmp x2, #0x110, lsl #12
    b.hs .LsessionEditorReject
    mov x3, #0xd800
    sub x3, x2, x3
    cmp x3, #0x800
    b.lo .LsessionEditorReject
.LsessionEditorStore:
    adr x3, .LeditorPosition
    lsr x4, x0, #4
    ldrb w3, [x3, x4]
    ldr w4, .LsessionEditor+4
    add w3, w3, w4
    add x4, x12, x0
    stp x3, x2, [x4, #56]
    add x0, x0, #16
    cmp x0, x1
    b.lo .LsessionEditorNext
    adr x1, .LsessionEditor
    str wzr, [x1]
    b .LsessionAppendBounds
.LsessionEditorReject:
    // Возвращаем физическую адресацию перед записью квитанции VirtIO.
    dsb sy
    msr SCTLR_EL1, x24
    isb
    b .LsessionBadAddress
.LsessionAppendBounds:
    // Обход идёт с конца. Пересекаем диапазон команды с текущей страницей.
    adr x10, .LsessionAppendRange
    ldp w1, w2, [x10]
    lsl w4, w11, #12
    cmp w4, w2
    b.hs 8f
    add w10, w4, #page_bytes
    cmp w10, w1
    b.ls 8f
    cmp w10, w2
    csel w2, w10, w2, lo
    cmp w4, w1
    csel w10, w4, w1, hi
    sub w2, w2, w10
    sub w3, w10, w1
    add x3, x12, x3
    add x3, x3, #56
    sub w1, w10, w4
.LsessionAppendNext:
    ldrb w14, [x3], #1
.LsessionAppendStore:
    strb w14, [x16, x1]
    add w1, w1, #1
    subs w2, w2, #1
    b.ne .LsessionAppendNext
    b .LsessionTailChanged
7:  ldrb w14, [x16, #128]
    eor w14, w14, #255
.LsessionTailStore:
    strb w14, [x16, #128]
.LsessionTailChanged:
    loadPageAddress x11
    sub x11, x16, x11
    lsr x11, x11, #12
8:  mov x0, x16
    cmp x11, #2
    b.hi .LsessionTailNext
    // При переполнении банка последняя страница уже вытеснена. Читаем снова.
    ldr w11, .LsessionPages
    ldr w12, .LsessionFrames
    cmp w11, w12
    b.ls .LsessionTailReady
    adr x12, .LsessionReload
    mov w13, #1
    str w13, [x12]
    loadPageAddress x0
    add x0, x0, x11, lsl #12
    b .LsessionTailNext
.LsessionTailReady:
    adr x10, .Lsector
    ldr w11, [x10, #40]
    cmp w11, #0
    cinc w12, wzr, ne
    ldr w11, .LsessionPages
    sub w11, w11, #1
    add w12, w12, w11
    ldr w11, .LsessionReload
    add w12, w12, w11
    ldr w11, .LpageFaultCount
    cmp w11, w12
#else
    adr x10, .LpageFaultCount
    ldr w11, [x10]
    cmp w11, #1
#endif
    b.ne .Lfailure
#endif
    loadPageAddress x0
    mov w1, #page_bytes
    bl .Lcrc32Bytes
#ifdef FUMA_PAGE_HISTORY
    ldr w1, .LpageReplayCRC
#else
    ldr w1, [x18, #8]
#endif
    cmp w0, w1
    b.ne .Lfailure

#ifndef FUMA_TEST_PAGE_CACHED
    bl .LpageLazyGet
#endif
    loadPageAddress x0
    mov w1, #page_bytes
    bl .Lcrc32Bytes
#ifdef FUMA_PAGE_HISTORY
    ldr w1, .LpageReplayCRC
#else
    ldr w1, [x18, #8]
#endif
    cmp w0, w1
    b.ne .Lfailure
#ifdef FUMA_SESSION_PAGE
    // Контрольное изменение через виртуальные адреса до снятия MMU.
    adr x10, .Lsector
    ldr w11, [x10, #44]
    cbz w11, 1f
    cmp w11, #6
    b.hi .Lfailure
    mov w3, w11
    ldr w11, [x10, #32]
    cbz w11, .Lfailure
    ldr w11, [x10, #40]
    cbz w11, .Lfailure
    loadPageAddress x12
    mov w13, #2
2:  cmp w3, #1
    b.eq 4f
    cmp w3, #4
    b.hs 3f
    mov w2, #2
    sub w2, w2, w13
    add w2, w2, #2
    cmp w3, w2
    b.ne 3f
4:  ldrb w14, [x12, #128]
    eor w14, w14, #255
.LsessionStore:
    strb w14, [x12, #128]
3:  add x12, x12, #page_bytes
    subs w13, w13, #1
    b.ne 2b
    // Только фактические разрешения MMU определяют набор унаследованных страниц.
    adr x10, .LsessionSlots
    ldp x11, x12, [x10]
    ldr x11, [x11]
    ldr x12, [x12]
    ubfx x11, x11, #7, #1
    ubfx x12, x12, #7, #1
    orr x11, x11, x12, lsl #1
    adr x10, .LsessionInherited
    str w11, [x10]
1:
#endif
#ifdef FUMA_PAGE_REUSE
    bl .LpageReplayNext
#endif
#ifdef FUMA_PAGE_TIMING
    bl .LpageTimingRetire
#endif
#if (defined(FUMA_TEST_PAGE_PUBLISH) && !defined(FUMA_TEST_PAGE_INTERRUPT)) || defined(FUMA_EXTEND_PAGE)
    mrs x20, SCTLR_EL1
#endif
    dsb sy
    msr SCTLR_EL1, x24
    isb
    adr x10, .LpageLazyState
    ldr w11, [x10]
#ifdef FUMA_TEST_PAGE_CACHED
    cbnz w11, .Lfailure // Подтверждённая страница не вычисляется.
#else
    cmp w11, #8 // Восемь вычислений при промахе, ни одного при попадании.
    b.ne .Lfailure
#endif
    adr x9, .Lused
    ldrh w10, [x9, #2]
#ifdef FUMA_TEST_PAGE_CACHED
#ifdef FUMA_SESSION_PAGE
    ldr w11, .LpageFaultCount
    lsl w11, w11, #3
    add w11, w11, #2
    ldr w12, .LsessionLogReads
    add w11, w11, w12
    ldr w12, .LsessionSpills
    add w11, w11, w12, lsl #1
    cmp w10, w11
#else
    cmp w10, #(2 + 2 * page_sectors)
#endif
#else
#ifdef FUMA_PAGE_HISTORY_DISK
    // Промах и повтор страницы работают по уже проверенной истории в RAM.
    adr x11, .LpageHistoryReads
    ldrh w11, [x11]
#ifdef FUMA_PAGE_AUTO
    ldr w12, .LpageCacheReads
    add w11, w11, w12
#endif
    cmp w10, w11
#else
    cmp w10, #(1 + page_sectors)
#endif
#endif
    b.ne .Lfailure
#ifdef FUMA_SESSION_PAGE
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cbnz w11, .LsessionPublish
    ldr w11, [x10, #40]
    ldr w12, .LsessionPages
    sub w12, w12, #1
    cmp w12, #1
    b.hi 2f
    cbz w11, 1f
2:  mov x0, #page_second_sector
    adr x1, .LsessionSlots
    ldr x1, [x1, x12, lsl #3]
    ldr x1, [x1]
    and x1, x1, #-4096
    mov w2, #page_bytes
    bl .LpageWrite
1:
    // Контрольный образ возвращает проверенные байты для сравнения с сеансом.
    mov x0, #page_first_sector
    mov x1, x19
    mov w2, #page_bytes
    bl .LpageWrite
#endif
#ifdef FUMA_TEST_PAGE_PUBLISH
    bl .LpagePublish
#ifndef FUMA_TEST_PAGE_INTERRUPT
    adr x10, .Lused
    ldrh w29, [x10, #2]
    // Сбросить отображение и стереть кадр после обоих FLUSH.
    loadPageAddress x0
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    add x10, x10, x11, lsl #3
    ldr x25, [x10]
    str xzr, [x10]
    dsb sy
    tlbi vmalle1is
    dsb sy
    isb
    mov x11, #page_bytes
1:  subs x11, x11, #8
    str xzr, [x19, x11]
    b.ne 1b
    adr x10, .LpageLazyState
    str wzr, [x10]
    dsb sy
    msr SCTLR_EL1, x20
    isb
.LpageReload:
    ldr x9, [x0]
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    ldr w1, [x18, #8]
    cmp w0, w1
    b.ne .Lfailure
    dsb sy
    msr SCTLR_EL1, x24
    isb
    // Второй промах должен получить подтверждение и восемь секторов.
    ldr w11, .LpageFaultCount
    cmp w11, #2
    b.ne .Lfailure
    adr x10, .Lused
    ldrh w11, [x10, #2]
    sub w11, w11, w29
    cmp w11, #(1 + page_sectors)
    b.ne .Lfailure
    ldr w11, .LpageLazyState
    cbnz w11, .Lfailure
#endif
#endif
#ifdef FUMA_PAGE_TIMING
    bl .LpageTimingPersist
#endif
#ifdef FUMA_PAGE_AUTO
    adr x10, .Lsector
    ldr w11, [x10, #72]
    ldr w12, .LpageComputeCount
    cmp w11, w12
    b.ne .Lfailure
#ifdef FUMA_PAGE_TRUSTED_TABLE
    ldr x11, [x10, #96]
    cbnz x11, .LpageIndexedSequence
#endif
    ldr w11, [x10, #76]
    cbz w11, .LpageAutoDone
    cmp w11, #2
    b.hi .Lfailure
#ifdef FUMA_PAGE_TRUSTED_TABLE
    cbnz w12, .LpageCacheWriteAllowed
    ldr w11, .LpageGraphChoice
    cmp w11, #2
    b.ne .Lfailure
.LpageCacheWriteAllowed:
#else
    cbz w12, .Lfailure
#endif
    bl .LpagePublishAutoCache
.LpageAutoDone:
#ifdef FUMA_EXTEND_PAGE
    adr x10, .Lsector
    ldr w11, [x10, #80]
    cbnz w11, .LextensionStart
#endif
#ifdef FUMA_PAGE_CACHE_TIMING
#ifdef FUMA_PAGE_HISTORY_CHOICE
    // Возвращаем восстановленный кадр после обоих замеров.
    mov x0, #88
    mov x1, x19
    mov w2, #page_bytes
    bl .LpageWrite
    adr x0, .LpageCacheTiming
    ldr w11, .LpageCacheReads
    str w11, [x0, #56]
#endif
    adr x0, .LpageCacheTiming
    ldr w11, .LpageComputeCount
    str x11, [x0, #48]
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .LpageCacheTiming
    str w0, [x1, #508]
    mov x0, #84
    mov w2, #512
    bl .LpageWrite
#endif
#ifdef FUMA_PAGE_TRUSTED_TABLE
    bl .LpagePersistIndexedReceipt
#endif
#endif
    b .Lstop

#if defined(FUMA_TEST_PAGE_PUBLISH) || defined(FUMA_TEST_PAGE_CACHED)
// Запись подтверждения связывает версию, логический адрес и CRC.
    pageTag64 .LpageCacheRecord, FUMPGC01
    .quad page_address
    .word 2
#endif

#if defined(FUMA_TEST_PAGE_PUBLISH) || defined(FUMA_SESSION_PAGE)
#ifdef FUMA_SESSION_PAGE
// Публикация в следующий свободный слот без перезаписи прежних каталогов.
.LsessionPublish:
    cmp w11, #5
    b.eq .Lfailure
    ldr w11, [x10, #44]
    cbnz w11, 2f
    ldr w2, [x10, #36]
    mov x0, #page_first_sector
    mov x1, x19
    bl .LpageFetch
2:  mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LsessionNextCRC
    str w0, [x10]
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cmp w11, #3
    b.lo 1f
    // Если соседняя страница ещё не востребована, проверяем её перед переносом.
    ldr w11, [x10, #40]
    cbnz w11, 1f
    ldr w0, [x18, #4]
    ldr w2, [x18, #16]
    add x1, x19, #page_bytes
    bl .LpageFetch
1:  ldr w11, .LsessionInherited
    tbz w11, #0, 2f
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cmp w11, #3
    b.lo .Lstop
    b .LsessionSkipFirst
2:  mov x0, #(page_cache_record + 1)
#else
.LpagePublish:
    mov x26, x30
    mov x0, #page_cache_sector
#endif
    mov x1, x19
    mov w2, #page_bytes
    bl .LpageWrite
#ifndef FUMA_TEST_PAGE_INTERRUPT
#ifdef FUMA_SESSION_PAGE
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cmp w11, #1
    b.eq .Lstop
    ldr w14, .LsessionNextCRC
    mov x0, #(page_cache_record + page_sectors + 1)
#else
    ldr w14, [x18, #8]
    mov x0, #page_cache_record
#endif
    adr x10, .LpageInput
    mov x11, #512
1:  subs x11, x11, #8
    str xzr, [x10, x11]
    b.ne 1b
    adr x11, .LpageCacheRecord
    ldp x12, x13, [x11]
#ifdef FUMA_SESSION_PAGE
    loadPageAddress x13
#endif
    stp x12, x13, [x10]
    ldr w12, [x11, #16]
    stp w12, w14, [x10, #16]
    mov x1, x10
    mov w2, #512
    bl .LpageWrite
#ifdef FUMA_SESSION_PAGE
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cmp w11, #2
    b.eq .Lstop
.LsessionSkipFirst:
    add x0, x19, #page_bytes
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LsessionNextCRC
    str w0, [x10, #4]
    ldr w11, .LsessionInherited
    tbnz w11, #1, .LsessionSkipCommon
    mov x0, #page_new_sector
    add x1, x19, #page_bytes
    mov w2, #page_bytes
    bl .LpageWrite
.LsessionSkipCommon:
    // Бит защиты PTE снят обработчиком только при фактической записи.
    mov x22, #2
.LsessionSaveTail:
    ldr w11, .LsessionPages
    cmp x22, x11
    b.hs .LsessionFlushDone
    adr x10, .LsessionSlots
    ldr x10, [x10, x22, lsl #3]
    ldr x10, [x10]
    sessionFrameWrite x10, 0, 1f
    bl .LsessionWriteFrame
1:  add x22, x22, #1
    b .LsessionSaveTail
// x22 — номер страницы, x10 — действительная запись таблицы.
// До публикации меняется только рабочая копия каталога в RAM.
.LsessionWriteFrame:
    mov x15, x30
    and x0, x10, #-4096
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    mov x30, x15
    and x1, x10, #-4096
    mov x10, x18
    add x11, x10, #28
    str w0, [x11, x22, lsl #2]
    sub w12, w22, #2
    ldr w13, .LsessionLogNext
    cbz w13, .LsessionFixedBank
    ldr w14, .LsessionAppendRange
    sub w14, w22, w14, lsr #12
    cmp w14, #1
    b.hi .Lfailure
    add w0, w13, w14, lsl #3
    add x11, x10, #192
    str w0, [x11, x12, lsl #2]
    mov w2, #page_bytes
    b .LpageWrite
.LsessionFixedBank:
    mov w13, #1
    lsl w13, w13, w12
    ldr w11, .LsessionPages
    sessionMaskAddress x12, x10, w11
    ldr w15, [x10]
    cmp w15, #2
    cset w15, eq
    add w15, w15, #1
    b.ne 6f
    add x12, x10, #176
6:  ldr w14, [x12]
    orr w14, w14, w13
    str w14, [x12]
    sessionBankSector w22, w15, w11
    mov w2, #page_bytes
    b .LpageWrite
.LsessionFlushDone:
    mov x0, x18
    adr x1, .LpageInput
    mov x2, #32
    bl .LpageCopyChunks
    // Публикуем каталог только после FLUSH всех изменённых страниц.
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cmp w11, #4
    b.eq .Lstop
    adr x0, .LpageInput
    ldr w10, [x18]
    add w10, w10, #1
    mov w11, #32
    mov w12, #page_old_sector
    cmp w10, #3
    csel w11, w12, w11, hs
    stp w10, w11, [x0]
    ldr w11, .LsessionLogNext
    str w11, [x0, #180]
    cbz w11, .LsessionParentStored
    ldr w11, [x18, #508]
    mvn w12, w11
    str w11, [x0, #500]
    str w12, [x0, #504]
.LsessionParentStored:
    adr x10, .LsessionNextCRC
    ldp w11, w12, [x10]
    str w11, [x0, #8]
    str w12, [x0, #16]
    ldr w11, .LsessionInherited
    str w11, [x0, #20]
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .LpageInput
    str w0, [x1, #508]
    ldr w0, [x1, #180]
    cbz w0, 1f
    add w0, w0, #16
    b 2f
1:  ldr w0, [x1]
2:  mov w2, #512
    bl .LpageWrite
    b .Lstop
#endif
#endif
    ret x26
#endif

#if defined(FUMA_TEST_PAGE_CACHED) || (defined(FUMA_TEST_PAGE_PUBLISH) && !defined(FUMA_TEST_PAGE_INTERRUPT))
// Каждое поколение сеанса занимает восемь секторов и одно подтверждение.
.macro pageCacheLocation dest, base
    mov \dest, #\base
#ifdef FUMA_SESSION_PAGE
    ldr w12, [x18, #20]
    tbnz w12, #0, 1f
    ldr w12, [x18]
    cmp w12, #2
    b.ne 1f
    add \dest, \dest, #(page_sectors + 1)
1:
#endif
.endm
.LpageReadPublished:
    mov x26, x30
    adr x10, .Lrequest
    str wzr, [x10]
    pageCacheLocation x11, page_cache_record
    str x11, [x10, #8]
    adr x10, .Ldesc
    mov w11, #512
    str w11, [x10, #24]
    adr x11, .LpageInput
    str x11, [x10, #16]
    mov x9, x27
    mov x16, x28
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    mov w13, #513
    bl .LsubmitBlock
    cbnz w0, .Lfailure
    adr x10, .LpageInput
    adr x11, .LpageCacheRecord
    ldp x12, x13, [x10]
    ldp x14, x15, [x11]
    cmp x12, x14
    b.ne .Lfailure
#ifdef FUMA_SESSION_PAGE
    loadPageAddress x15
    cmp x13, x15
    b.ne .LsessionBadAddress
#else
    cmp x13, x15
    b.ne .Lfailure
#endif
    ldp w12, w13, [x10, #16]
    ldr w14, [x11, #16]
    cmp w12, w14
    b.ne .Lfailure
    ldr w2, [x18, #8]
    cmp w13, w2
    b.ne .Lfailure
    pageCacheLocation x0, page_cache_sector
    mov x1, x19
    bl .LpageFetch
    ret x26
#endif

#if !defined(FUMA_TEST_PAGE_CACHED) || defined(FUMA_SESSION_PAGE)
.LpageDataAbort:
    mrs x11, ESR_EL1
    lsr x10, x11, #26
    cmp x10, #0x25
    b.ne .Lfailure
    and x11, x11, #0x7f
#ifdef FUMA_TEST_IMMUTABLE_PAGE
    cmp x11, #0x4f
    b.ne 1f
    mrs x10, ELR_EL1
    adr x11, .LimmutableStore
    cmp x10, x11
    b.ne .Lfailure
    mrs x10, FAR_EL1
    cmp x10, x0
    b.ne .Lfailure
    adr x10, .LimmutableRejected
    msr ELR_EL1, x10
    eret
1:
#endif
#ifdef FUMA_SESSION_PAGE
    cmp x11, #0x4f // Запись в защищённую страницу уровня 3.
    b.ne 1f
    mrs x10, ELR_EL1
    adr x11, .LsessionStore
    cmp x10, x11
    b.eq 2f
    adr x11, .LsessionTailStore
    cmp x10, x11
    b.eq 2f
    adr x11, .LsessionAppendStore
    cmp x10, x11
    b.ne .Lfailure
2:
    mrs x10, FAR_EL1
    loadPageAddress x11
    sub x11, x10, x11
    lsr x11, x11, #12
    ldr w10, .LsessionPages
    cmp x11, x10
    b.hs .Lfailure
    adr x10, .LsessionSlots
    ldr x11, [x10, x11, lsl #3]
    ldr x10, [x11]
    tbz x10, #7, .Lfailure
    bic x10, x10, #0x80
    str x10, [x11]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    eret
1:
#endif
    cmp x11, #7
    b.ne .Lfailure
#ifdef FUMA_EXTEND_PAGE
    mrs x10, ELR_EL1
    adr x11, .LextensionDemand
    cmp x10, x11
    b.eq .LextensionDemandFault
#endif
    mrs x10, FAR_EL1
    loadPageAddress x11
#ifdef FUMA_SESSION_PAGE
    sub x10, x10, x11
    lsr x10, x10, #12
    ldr w15, .LsessionPages
    cmp x10, x15
    b.hs .Lfailure
    mrs x12, ELR_EL1
    adr x13, .LsessionTouchCommon
    adr x14, .LpageFaultLoad
    cmp x10, #0
    csel x13, x13, x14, ne
    adr x14, .LsessionTailLoad
    cmp x10, #2
    csel x13, x14, x13, hs
    cmp x12, x13
    b.ne .Lfailure
    adr x12, .LpageFaultCount
    ldr w13, [x12]
    add w13, w13, #1
    ldr w14, .LsessionReload
    add w15, w15, w14
    cmp w13, w15
    b.hi .Lfailure
    str w13, [x12]
    // Пара сеанса закреплена. Остальные страницы делят свободные кадры.
    mov x14, x10
    cmp x10, #2
    b.lo .LsessionFrameReady
    ldr w15, .LsessionFrames
    sub x15, x15, #2
    sub x14, x10, #2
    udiv x13, x14, x15
    msub x14, x13, x15, x14
    add x14, x14, #2
    adr x12, .LsessionOwners
    ldr x13, [x12, x14, lsl #3]
    cbz x13, .LsessionClaim
    mov x22, x13
    adr x13, .LsessionSlots
    ldr x13, [x13, x22, lsl #3]
#if defined(FUMA_TEST_FRAME_MISSING) || defined(FUMA_TEST_FRAME_AFTER_FLUSH)
#ifdef FUMA_TEST_FRAME_AFTER_FLUSH
    ldr w11, .LsessionSpills
    cbz w11, .LsessionKeepMapping
#endif
    // Только испытательный образ. Владелец остался, отображение утрачено.
    str xzr, [x13]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
.LsessionKeepMapping:
#endif
    ldr x15, [x13]
    sessionFrameWrite x15, 1, .LsessionUnmap
    // Выгрузка с FLUSH до повторного использования кадра.
    mov x17, x30
    mrs x20, SCTLR_EL1
    dsb sy
    msr SCTLR_EL1, x24
    isb
    mov x10, x15
    bl .LsessionWriteFrame
    adr x10, .Lsector
    ldr w11, [x10, #32]
    cmp w11, #5
    b.eq .Lstop
    adr x10, .Ldesc
    mov w11, #1
    strh w11, [x10, #14]
    mov w11, #3
    strh w11, [x10, #28]
    adr x10, .LsessionSpills
    ldr w11, [x10]
    add w11, w11, #1
    str w11, [x10]
    dsb sy
    msr SCTLR_EL1, x20
    isb
    mov x30, x17
    mrs x10, FAR_EL1
    loadPageAddress x11
    sub x10, x10, x11
    lsr x10, x10, #12
    adr x13, .LsessionSlots
    ldr x13, [x13, x22, lsl #3]
    ldr x14, [x13]
    and x14, x14, #-4096
    sub x14, x14, x19
    lsr x14, x14, #12
.LsessionUnmap:
    str xzr, [x13]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
.LsessionClaim:
    adr x12, .LsessionOwners
    str x10, [x12, x14, lsl #3]
.LsessionFrameReady:
    add x21, x19, x14, lsl #12
    orr x21, x21, #0x700
    orr x21, x21, #3
    orr x21, x21, #0x80 // До первой записи допускается только чтение.
    mov x17, x30
    mrs x20, SCTLR_EL1
    dsb sy
    msr SCTLR_EL1, x24
    isb
    cmp x10, #2
    b.lo 4f
    and x1, x21, #-4096
    add x2, x18, #28
    ldr w2, [x2, x10, lsl #2]
    ldr w12, [x18, #180]
    ldr w13, .LsessionLogNext
    orr w12, w12, w13
    mov w0, #0
    cbz w12, .LsessionReadBank
    add x12, x18, #192
    sub w13, w10, #2
    ldr w0, [x12, x13, lsl #2]
.LsessionReadBank:
    ldr w13, .LsessionPages
    sessionMaskAddress x12, x18, w13
    ldr w12, [x12]
    sub w13, w10, #2
    lsr w12, w12, w13
    ldr w14, [x18, #176]
    lsr w14, w14, w13
    and w12, w12, #1
    bfi w12, w14, #1, #1
    cmp w0, #0
    cset w14, ne
    orr w12, w12, w14, lsl #2
    adr x14, .LsessionPageSource
    ldrb w14, [x14, w12, uxtw]
    cmp w14, #3
    b.eq 5f
    b.hi .Lfailure
    ldr w12, .LsessionPages
    sessionBankSector w10, w14, w12
5:  bl .LpageFetch
    b 2f
4:  cbnz x10, 1f
    bl .LpageReadPublished
    b 2f
1:
#ifdef FUMA_SESSION_ARCHIVE
    mov w0, #(page_cache_sector + page_sectors)
#else
    ldr w0, [x18, #4]
    ldr w11, [x18, #20]
    tbz w11, #1, 3f
    mov w0, #page_old_sector
#endif
3:  ldr w2, [x18, #16]
    add x1, x19, #page_bytes
    bl .LpageFetch
2:  mov x25, x21
    dsb sy
    msr SCTLR_EL1, x20
    isb
    b .LpageInstallVerified
#else
    cmp x10, x11
    b.ne .Lfailure
    mrs x10, ELR_EL1
#if defined(FUMA_TEST_PAGE_PUBLISH) && !defined(FUMA_TEST_PAGE_INTERRUPT)
    adr x11, .LpageReload
    cmp x10, x11
    b.ne .LpageInitialFault
    ldr w11, .LpageFaultCount
    cmp w11, #1
    b.ne .Lfailure
    dsb sy
    msr SCTLR_EL1, x24
    isb
    // После FLUSH вновь связать заголовок, буфер чтения и статус.
    adr x10, .Ldesc
    mov w11, #1
    strh w11, [x10, #14]
    mov w11, #3
    strh w11, [x10, #28]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    mov x17, x30
    mov x21, x25
    bl .LpageReadPublished
    mov x25, x21
    dsb sy
    msr SCTLR_EL1, x20
    isb
    adr x10, .LpageFaultCount
    mov w11, #2
    str w11, [x10]
    b .LpageInstallVerified
.LpageInitialFault:
#endif
    adr x11, .LpageFaultLoad
    cmp x10, x11
    b.ne .Lfailure
    adr x10, .LpageFaultCount
    ldr w11, [x10]
    cbnz w11, .Lfailure
    mov w11, #1
    str w11, [x10]
#endif
#ifdef FUMA_PAGE_TRUSTED_TABLE
    adr x10, .LpageIndexedReceipt
    mrs x11, CNTVCT_EL0
    str x11, [x10, #24]
#endif
#ifdef FUMA_PAGE_SEGMENT_INDEX
    // Дескриптор ещё не опубликован. Для MMIO нужен прежний режим SCTLR.
    adr x10, .LpageFaultIO
    mrs x11, SCTLR_EL1
    stp x25, x11, [x10]
    dsb sy
    msr SCTLR_EL1, x24
    isb
    bl .LpageSelectHistorySegment
    cbnz w0, .Lfailure
    adr x10, .LpageHistoryHeader
    ldr x10, [x10]
#ifdef FUMA_PAGE_TRUSTED_TABLE
    ldr x11, .LpageObservationMagic
    cmp x10, x11
    b.eq .LpageReadObservation
    ldr x11, .LpageRangesMagic
    cmp x10, x11
    b.eq .LpageReadExternalRanges
#endif
    ldr x11, .LpageArchiveMagic
    cmp x10, x11
    b.ne .Lfailure
    bl .LpageLoadArchive
    cbnz w0, .Lfailure
#ifdef FUMA_PAGE_TRUSTED_TABLE
    b .LpageIndexedDataReady
.LpageReadObservation:
    bl .LpageLoadObservation
    b .LpageIndexedDataReady
.LpageReadExternalRanges:
    bl .LpageLoadExternalRanges
.LpageIndexedDataReady:
#endif
    adr x10, .LpageFaultIO
    ldp x25, x11, [x10]
    dsb sy
    msr SCTLR_EL1, x11
    isb
    adr x10, .Lused
    ldrh w11, [x10, #2]
    adr x10, .LpageHistoryReads
    ldrh w12, [x10]
    sub w12, w11, w12
    ldr w13, .LpageIndexReads
#ifdef FUMA_PAGE_TRUSTED_TABLE
    ldr w14, .LpageIndexedDataSectors
    add w13, w13, w14
#else
    add w13, w13, #(1 + page_sectors)
#endif
    cmp w12, w13
    b.ne .Lfailure
    strh w11, [x10]
#ifdef FUMA_PAGE_TRUSTED_TABLE
    adr x10, .LpageIndexedReceipt
    str x12, [x10, #40]
#endif
#endif
    mov x17, x30
    bl .LpageLazyGet
#ifdef FUMA_PAGE_HISTORY
    adr x10, .LpageJournalReference
    ldr x10, [x10]
#ifdef FUMA_PAGE_HISTORY_DISK
    cbz x10, .LpageBytesChecked
#endif
    mov x11, #0
.LpageValidateByte:
    ldrb w12, [x19, x11]
    ldrb w13, [x10, x11]
    cmp w12, w13
#ifdef FUMA_PAGE_HISTORY_DISK
    b.ne .LpagePersistMismatch
#else
    b.ne .Lfailure
#endif
    add x11, x11, #1
    cmp x11, #page_bytes
    b.lo .LpageValidateByte
#ifdef FUMA_PAGE_HISTORY_DISK
.LpageBytesChecked:
#endif
#endif
    mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
#ifdef FUMA_PAGE_HISTORY_DISK
    adr x10, .LpageJournalReference
    ldr x10, [x10]
    cbnz x10, .LpageReplayResult
    ldr w11, .LpageViewChecksum
    cmp w0, w11
    b.ne .Lfailure
.LpageReplayResult:
#endif
#ifdef FUMA_PAGE_HISTORY
    adr x10, .LpageReplayCRC
    str w0, [x10]
#else
    ldr w1, [x18, #8]
    cmp w0, w1
    b.ne .Lfailure
#endif
.LpageInstallVerified:
    mov x30, x17
#ifdef FUMA_SESSION_PAGE
    mrs x0, FAR_EL1
    and x0, x0, #-4096
    loadPageAddress x11
    sub x11, x0, x11
    lsr x11, x11, #12
    adr x10, .LsessionSlots
    ldr x10, [x10, x11, lsl #3]
#else
    loadPageAddress x0
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    add x10, x10, x11, lsl #3
#endif
#ifdef FUMA_PAGE_AUTO
    // Опубликованный результат доступен через виртуальный адрес только для чтения.
    orr x25, x25, #0x80
#endif
    str x25, [x10]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
#ifdef FUMA_PAGE_TIMING
    adr x10, .LpageTimingReceipt
    mrs x11, CNTVCT_EL0
    str x11, [x10, #24]
#endif
#ifdef FUMA_PAGE_TRUSTED_TABLE
    adr x10, .LpageIndexedReceipt
    mrs x11, CNTVCT_EL0
    str x11, [x10, #32]
#endif
    eret

#if defined(FUMA_PAGE_HISTORY_DISK) || defined(FUMA_SESSION_PAGE)
// x0 — сектор, x1 — адрес буфера размером 512 байт.
.LpageReadHistorySector:
    mov w13, #512
.LpageReadHistoryRange: // w13 — число байтов, не больше размера буфера.
    adr x10, .Lrequest
    str wzr, [x10]
    str x0, [x10, #8]
    adr x10, .Ldesc
    str x1, [x10, #16]
    // Предыдущая запись с FLUSH могла оставить короткую цепочку.
    mov w11, #1
    strh w11, [x10, #14]
    mov w11, #3
    strh w11, [x10, #28]

    mov w11, w13
    str w11, [x10, #24]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    mov x9, x27
    mov x16, x28
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    add w13, w13, #1
    b .LsubmitBlock
#endif

#ifdef FUMA_PAGE_HISTORY_DISK
#ifdef FUMA_PAGE_TRUSTED_TABLE
// x12 — точный логический адрес; x10 получает запись доверенной таблицы.
.LpageFindTrustedRecipe:
    adr x10, .LpageTrustedTable
    adr x9, .LpageTrustedTableEnd
.LpageTrustedTableNext:
    cmp x10, x9
    b.hs .Lfailure
    ldr x11, [x10]
    cmp x11, x12
    b.eq .LpageTrustedTableFound
    add x10, x10, #80
    b .LpageTrustedTableNext
.LpageTrustedTableFound:
    ret

// x12 — адрес, x21 — банк, x1 — буфер. Заголовок уже считан.
.LpageFetchObservation:
    mov x17, x30
    bl .LpageFindTrustedRecipe
    ldr w11, [x10, #40]
    cmp w11, #2
    b.ne .Lfailure
    ldr w2, [x10, #32]
    adr x10, .LpageHistoryHeader
    ldr x11, [x10]
    ldr x13, .LpageObservationMagic
    cmp x11, x13
    b.ne .Lfailure
    ldr x11, [x10, #8]
    cmp x11, #page_bytes
    b.ne .Lfailure
    ldr x11, [x10, #24]
    cmp x11, x12
    b.ne .Lfailure
    ldr x11, [x10, #16]
    cmp x11, x2
    b.ne .Lfailure
    mov x0, x21
    bl .LpageFetch
    cbnz w0, .Lfailure
    ret x17

.LpageLoadObservation:
    mov x26, x30
    adr x10, .Lsector
    ldr x12, [x10, #32]
    bl .LpageFindTrustedRecipe
    ldr w11, [x10, #32]
    adr x9, .LpageViewChecksum
    str w11, [x9]
    mov x1, x19
    bl .LpageFetchObservation
    b .LpageStoredDataReady

// Рабочая память вне кадров отображения: запись и буфер на активное ребро.
.macro page_range_state
    ldr w15, .LpageRangeDepth
    ldr x10, =(FUMA_PAGE_FRAMES + 2 * page_bytes)
    add x10, x10, x15, lsl #13
.endm

// x1 — число следующих чтений. x0, x12 и x21 сохраняются.
.LpageChargeRangeReads:
    adr x10, .LpageIndexedDataSectors
    ldr w11, [x10]
    add w11, w11, w1
    ldr w13, .LpageIndexReads
    add x13, x13, x11
    adr x14, .Lsector
    ldr x14, [x14, #88]
    cmp x13, x14
    b.hi .LpageRangeBudgetRejected
    str w11, [x10]
    ret

// x12 — логический адрес, x13 — событие (1 — запрос, 2 — завершение).
// После 26 событий запись обрезается, обход продолжает работу.
.LpageTraceRange:
    adr x14, .LpageIndexedReceipt
    ldr x15, [x14, #64]
    cmp x15, #26
    b.hs .LpageTraceRangeFull
    add x9, x14, x15, lsl #4
    stp x12, x13, [x9, #80]
    add x15, x15, #1
    str x15, [x14, #64]
    ret
.LpageTraceRangeFull:
    mov x15, #1
    str x15, [x14, #72]
    ret

// Представление хранит ссылки. Буфер источника переиспользуется.
.LpageLoadExternalRanges:
    adr x10, .Lsector
    ldr x12, [x10, #32]
    adr x10, .LpageRangeRootAddress
    str x12, [x10]
    mov x16, x30
    mov x13, #1
    bl .LpageTraceRange
    mov x30, x16
    adr x10, .LpageIndexedDataSectors
    mov w11, #1
    str w11, [x10]
    b .LpageBeginExternalRanges
.LpageBeginExternalRanges:
    page_range_state
    stp x30, x19, [x10, #32]
    bl .LpageFindTrustedRecipe
    ldr w11, [x10, #40]
    cmp w11, #3
    b.ne .Lfailure
    ldr w11, [x10, #32]
    page_range_state
    stp x12, x11, [x10, #56]
    adr x0, .LpageHistoryHeader
    ldp x11, x13, [x0, #8]
    cmp x11, #page_bytes
    b.ne .Lfailure
    cmp x13, x12
    b.ne .Lfailure
    ldr x20, [x0, #24]
    cbz x20, .Lfailure
    cmp x20, #16
    b.hi .Lfailure
    page_range_state
    add x1, x10, #80
    mov x2, #32
    bl .LpageCopyChunks
    page_range_state
    add x11, x10, #(80 + 32)
    stp x11, x20, [x10]
    str xzr, [x10, #16]
.LpageExternalRange:
    ldr x9, [x10]
    ldp x12, x13, [x9], #16
    ldr x21, [x9], #8
    str x9, [x10]
    str x13, [x10, #24]
    ldr x11, [x10, #56]
    cmp x12, x11
    b.hs .LpageRangeOrderRejected
    cmp x21, #17
    b.hi .Lfailure
    cmp x21, #2
    b.hs .LpageRangeExtraBank
    add x0, x21, #82
    lsl x21, x21, #5
    add x21, x21, #56
    b .LpageRangeReadHeader
.LpageRangeExtraBank:
    sub x21, x21, #2
    add x21, x21, x21, lsl #3
    add x21, x21, #128
    add x0, x21, #8
.LpageRangeReadHeader:
    page_range_state
    str x12, [x10, #48]
    mov x13, #1
    bl .LpageTraceRange
    mov w1, #1
    bl .LpageChargeRangeReads
    bl .LpageReadHistoryPublication
    cbnz w0, .LpageRangeHeaderRejected
    page_range_state
    ldr x12, [x10, #48]
    adr x10, .LpageHistoryHeader
    ldr x10, [x10]
    ldr x11, .LpageArchiveMagic
    cmp x10, x11
    b.eq .LpageComputeRangeSource
    ldr x11, .LpageRangesMagic
    cmp x10, x11
    b.eq .LpageNestedRangeSource
    mov w1, #page_sectors
    bl .LpageChargeRangeReads
    page_range_state
    add x1, x10, #page_bytes
    bl .LpageFetchObservation
    b .LpageRangeSourceReady
.LpageComputeRangeSource:
    mov w1, #page_sectors
    bl .LpageChargeRangeReads
    bl .LpageLoadArchive
    cbnz w0, .Lfailure
    page_range_state
    ldr x12, [x10, #48]
    adr x10, .LpageHistoryHeader
    ldr x11, [x10, #8]
    adds x13, x12, #40
    b.cs .Lfailure
    cmp x13, x11
    b.hi .Lfailure
    adr x10, .LpageJournal
    ldr x11, [x10, x12]
    ldr x13, .LpageHistoryMagic
    cmp x11, x13
    b.ne .Lfailure
    adr x10, .Lsector
    str x12, [x10, #32]
    page_range_state
    add x19, x10, #page_bytes
    adr x10, .LpageLazyState
    str wzr, [x10]
    bl .LpageLazyGet
    mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    ldr w11, .LpageViewChecksum
    cmp w0, w11
    b.ne .Lfailure
    page_range_state
    ldr x19, [x10, #40]
    adr x10, .LpageRangeRootAddress
    ldr x12, [x10]
    adr x10, .Lsector
    str x12, [x10, #32]
    b .LpageRangeSourceReady
.LpageNestedRangeSource:
    page_range_state
    add x19, x10, #page_bytes
    adr x10, .LpageRangeDepth
    ldr w11, [x10]
    add w11, w11, #1
    cmp w11, #16
    b.hs .Lfailure
    str w11, [x10]
    bl .LpageBeginExternalRanges
    adr x10, .LpageRangeDepth
    ldr w11, [x10]
    sub w11, w11, #1
    str w11, [x10]
    page_range_state
    ldr x19, [x10, #40]
.LpageRangeSourceReady:
    page_range_state
    ldr x12, [x10, #48]
    mov x13, #2
    bl .LpageTraceRange
    page_range_state
    ldr x13, [x10, #24]
    lsr x6, x13, #32
    mov w5, w13
    cbz x6, .Lfailure
    add x11, x5, x6
    cmp x11, #page_bytes
    b.hi .Lfailure
    ldr x22, [x10, #16]
    add x11, x22, x6
    cmp x11, #page_bytes
    b.hi .Lfailure
    str x11, [x10, #16]
    add x7, x10, #page_bytes
    add x7, x7, x5
    add x9, x19, x22
.LpageExternalRangeCopy:
    ldrb w11, [x7], #1
    strb w11, [x9], #1
    subs x6, x6, #1
    b.ne .LpageExternalRangeCopy
    ldr x20, [x10, #8]
    subs x20, x20, #1
    str x20, [x10, #8]
    b.ne .LpageExternalRange
    ldr x11, [x10, #16]
    cmp x11, #page_bytes
    b.ne .Lfailure
    ldr w11, .LpageRangeDepth
    cbz w11, .LpageRootRangesReady
    mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    page_range_state
    ldr w11, [x10, #64]
    cmp w0, w11
    b.ne .Lfailure
    ldr x26, [x10, #32]
    ret x26
.LpageRootRangesReady:
    ldr x12, [x10, #56]
    mov x13, #2
    bl .LpageTraceRange
    page_range_state
    ldr x26, [x10, #32]
    ldr w11, [x10, #64]
    adr x9, .LpageViewChecksum
    str w11, [x9]
.LpageStoredDataReady:
    adr x10, .LpageGraphChoice
    mov w11, #2
    str w11, [x10]
    adr x10, .LpageLazyState
    mov w11, #page_sectors
    str w11, [x10]
    ret x26

// Квитанция отказа разрешается отдельно и не публикует кадр или кэш.
.LpageRangeHeaderRejected:
    page_range_state
    ldr x12, [x10, #48]
    mov x13, #1
    b .LpageRejectRange
.LpageRangeOrderRejected:
    mov x13, #2
    b .LpageRejectRange
.LpageRangeBudgetRejected:
    mov x13, #3
.LpageRejectRange:
    adr x10, .Lsector
    ldr x11, [x10, #120]
    cmp x11, #1
    b.ne .Lfailure
    ldr x10, .LpageRangeRootAddress
    adr x14, .LpageIndexedReceipt
    ldr x11, .LpageRangeRejectionMagic
    stp x11, x10, [x14]
    stp x12, x13, [x14, #16]
    ldr w11, .LpageRangeDepth
    str x11, [x14, #32]
    loadPageAddress x0
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    ldr x12, [x10, x11, lsl #3]
    cbnz x12, .Lfailure
    bl .LpageWriteIndexedReceipt
    b .Lstop

    pageTag64 .LpageRangeRejectionMagic, FUMREJ01
    pageTag64 .LpageObservationMagic, FUMOBS01
    pageTag64 .LpageRangesMagic, FUMVIE02
.LpageRangeRootAddress:
    .quad 0
.LpageRangeDepth:
    .word 0
.LpageIndexedDataSectors:
    .word 1 + page_sectors

// Один кадр, три промаха: исходный адрес, адрес команды, исходный адрес.
.LpageIndexedSequence:
    adr x10, .LpageSequenceState
    ldr x11, [x10]
    cmp x11, #2
    b.hi .Lfailure
    add x0, x11, #34
    lsl x0, x0, #3
    mov x1, x19
    mov w2, #page_bytes
    bl .LpageWrite
    adr x10, .LpageSequenceState
    ldr x11, [x10]
    cmp x11, #2
    b.eq .Lstop
    add x11, x11, #1
    str x11, [x10]
    adr x12, .Lsector
    cmp x11, #1
    b.ne .LpageSequenceReturn
    ldp x13, x14, [x12, #88] // Бюджет исходного адреса и средний адрес.
    ldr x15, [x12, #32]
    stp x15, x13, [x10, #8]
    ldr x15, [x12, #104]
    b .LpageSequenceSelect
.LpageSequenceReturn:
    ldp x14, x15, [x10, #8]
.LpageSequenceSelect:
    // До заполнения единственного кадра снимаем старый адрес при выключенной MMU.
    loadPageAddress x10
    ubfx x10, x10, #12, #9
    adr x11, .LpageL3
    str xzr, [x11, x10, lsl #3]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    str x14, [x12, #32]
    str x15, [x12, #88]
    adr x10, .LpageFaultCount
    str wzr, [x10]
    adr x10, .LpageLazyState
    str wzr, [x10]
    adr x10, .LpageComputeCount
    str wzr, [x10]
    adr x10, .LpageIndexedDataSectors
    mov w11, #(1 + page_sectors)
    str w11, [x10]
    adr x10, .Lused
    ldrh w11, [x10, #2]
    adr x10, .LpageHistoryReads
    strh w11, [x10]
    b .LpageIndexedFaultAgain

    .balign 8
.LpageSequenceState:
    .zero 24
.LindexedVirtualAddress:
    .quad page_address

// Квитанция записывается только после успешной сверки и возврата из промаха.
.LpagePersistIndexedReceipt:
    mov x26, x30
    adr x10, .LpageIndexedReceipt
    adr x11, .Lsector
    ldr x12, [x11, #32]
    mrs x13, CNTFRQ_EL0
    cbz x13, .Lfailure
    stp x12, x13, [x10, #8]
    ldp x11, x12, [x10, #24]
    cmp x12, x11
    b.ls .Lfailure
    ldr w11, .LpageComputeCount
    str x11, [x10, #48]
    mov x11, #1
    str x11, [x10, #56] // Один целевой кадр; общая страница отображена отдельно.
    mov x30, x26
.LpageWriteIndexedReceipt:
    mov x26, x30
    mov x0, #87
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LpageInput
    mov x11, #512
.LpageIndexedReceiptEmpty:
    subs x11, x11, #8
    ldr x12, [x10, x11]
    cbnz x12, .Lfailure
    b.ne .LpageIndexedReceiptEmpty
    adr x0, .LpageIndexedReceipt
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .LpageIndexedReceipt
    str w0, [x1, #508]
    mov x0, #87
    mov w2, #512
    bl .LpageWrite
    ret x26

    .balign 16
    pageTag64 .LpageIndexedReceipt, FUMMET03
    .space 504, 0
#endif

#ifdef FUMA_PAGE_AUTO
#include "кэш-страницы.S.inc"
#ifdef FUMA_EXTEND_PAGE
#include "продолжить-страницу.S.inc"
#endif
#endif
#include "представление-страницы.S.inc"
#ifdef FUMA_PAGE_ARCHIVE
#include "архив-истории-страницы.S.inc"
#endif
#ifdef FUMA_PAGE_REUSE
#include "переиспользование-кадра.S.inc"
#endif
#include "публикация-истории-страницы.S.inc"
#include "квитанция-расхождения-страницы.S.inc"
#ifdef FUMA_PAGE_TIMING
#include "время-жизни-кадра.S.inc"
#endif
#endif

    // Только синхронное исключение в текущем EL может восстановить эту страницу.
    .balign 2048
.LpageFaultVectors:
    .rept 2
    b .LpageDataAbort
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
#ifdef FUMA_PAGE_CACHE_TIMING
    .balign 16
    pageTag64 .LpageCacheTiming, FUMPTM01
    .space 504, 0
#endif
.LpageFaultCount:
    .word 0
#ifdef FUMA_PAGE_SEGMENT_INDEX
    .balign 8
.LpageFaultIO:
    .quad 0, 0
#endif
#ifdef FUMA_PAGE_HISTORY
.LpageReplayCRC:
    .word 0
    .balign 8
.LpageRecipeParameters:
    .quad 0, 0
#ifdef FUMA_PAGE_TRUSTED_RECIPE
.LpageTrustedRecipe:
#include FUMA_PAGE_TRUSTED_RECIPE
#endif
#ifdef FUMA_PAGE_TRUSTED_TABLE
    .balign 8
.LpageTrustedTable:
#include FUMA_PAGE_TRUSTED_TABLE
.LpageTrustedTableEnd:
.LpageGraphChoice:
    .word 0
    .balign 8
#endif
.LpageJournalReference:
    .quad 0
    pageTag64 .LpageHistoryMagic, FUMRES01
#ifdef FUMA_PAGE_HISTORY_DISK
    .balign 16
    pageTag64 .LpageHistoryHeaderMagic, FUMHIS01
.LpageHistoryHeader:
    .space 512, 0
.LpageHistoryReads:
    .hword 0
    .balign 16
.LpageJournal:
    .space (3 * page_bytes), 0
#else
.LpageJournal:
    .incbin FUMA_PAGE_HISTORY
.LpageJournalEnd:
#endif
    .balign 4
#endif

#endif

.LpageLazyGet:
    adr x10, .LpageLazyState
    ldr w11, [x10]
    cbnz w11, .LpageLazyHit
    mov x26, x30
#ifdef FUMA_PAGE_HISTORY
    adr x8, .LpageJournal
    adr x12, .Lsector
#ifdef FUMA_PAGE_HISTORY_DISK
    adr x11, .LpageHistoryHeader
    ldr x11, [x11, #8]
#else
    adr x11, .LpageJournalEnd
    sub x11, x11, x8
#endif
    ldr x12, [x12, #32] // Адрес неизменяемой записи результата.
    tst x12, #7
    b.ne .Lfailure
    adds x13, x12, #40
    b.cs .Lfailure
    cmp x13, x11
    b.hi .Lfailure
    add x9, x8, x12
    ldp x10, x14, [x9]
#ifdef FUMA_PAGE_HISTORY_DISK
    ldr x11, .LpageViewMagic
    cmp x10, x11
    b.eq .LpageView
#endif
    ldr x11, .LpageHistoryMagic
    cmp x10, x11
    b.ne .Lfailure
#ifdef FUMA_PAGE_TRUSTED_TABLE
    // Исторический заголовок кодирует базу окна, а не адрес отображения.
    ldr x11, =page_address
#else
    loadPageAddress x11
#endif
    cmp x14, x11
    b.ne .Lfailure
    ldp x4, x5, [x9, #16] // Рецепт и вход.
    ldr x6, [x9, #32] // Байты исходного результата.
    orr x7, x4, x5
    tst x7, #7
    b.ne .Lfailure
    adds x7, x4, #16
    b.cs .Lfailure
    cmp x7, x12
    b.hi .Lfailure
    adds x7, x5, #8
    b.cs .Lfailure
    cmp x7, x12
    b.hi .Lfailure
#ifdef FUMA_CHAIN_RECIPE
    // Только у цепочки с закреплённым рецептом допускается отсутствие результата.
    cmn x6, #1
    b.eq .LpageRecipeInput
#endif
    adds x7, x6, #page_bytes
    b.cs .Lfailure
    cmp x7, x12
    b.hi .Lfailure
.LpageRecipeInput:
    ldr x23, [x8, x5]
    cbz x23, .Lfailure
    cmp x23, #15
    b.hi .Lfailure
    add x4, x8, x4
    ldp x4, x5, [x4]
    cmp x4, #15
    b.hi .Lfailure
    cmp x5, #15
    b.hi .Lfailure
#ifdef FUMA_PAGE_TRUSTED_TABLE
    bl .LpageFindTrustedRecipe
    ldp x9, x11, [x10, #8]
    cmp x4, x9
    b.ne .Lfailure
    cmp x5, x11
    b.ne .Lfailure
    ldr x11, [x10, #24]
    cmp x23, x11
    b.ne .Lfailure
    adr x9, .LpageHistoryHeader
    mov x0, #48
.LpageCheckGraphDigest:
    ldr x1, [x10, x0]
    ldr x11, [x9, x0]
    cmp x1, x11
    b.ne .Lfailure
    add x0, x0, #8
    cmp x0, #80
    b.lo .LpageCheckGraphDigest
    ldr w11, [x10, #40]
    cmp w11, #1
    b.hi .Lfailure
    adr x9, .LpageGraphChoice
    str w11, [x9]
    ldr w11, [x10, #32]
    adr x9, .LpageViewChecksum
    str w11, [x9]
#endif
#ifdef FUMA_PAGE_TRUSTED_RECIPE
    adr x10, .LpageTrustedRecipe
    ldp x9, x11, [x10]
    cmp x12, x9
    b.ne .Lfailure
    cmp x4, x11
    b.ne .Lfailure
    ldp x9, x11, [x10, #16]
    cmp x5, x9
    b.ne .Lfailure
    cmp x23, x11
    b.ne .Lfailure
#endif
    adr x10, .LpageRecipeParameters
    stp x4, x5, [x10]
#ifdef FUMA_CHAIN_RECIPE
    cmn x6, #1
    b.ne .LpageChainHasReference
    adr x10, .LpageJournalReference
    str xzr, [x10]
    ldr w11, .LpageTrustedRecipe + 32
    adr x10, .LpageViewChecksum
    str w11, [x10]
    b .LpageCacheMiss
.LpageChainHasReference:
#endif
#ifdef FUMA_PAGE_RECIPE_ONLY
    adr x10, .LpageJournalReference
    str xzr, [x10]
#ifndef FUMA_PAGE_TRUSTED_TABLE
    adr x10, .LpageTrustedRecipe
    ldr w11, [x10, #32]
    adr x10, .LpageViewChecksum
    str w11, [x10]
#endif
#else
    add x7, x8, x6
    adr x10, .LpageJournalReference
    str x7, [x10]
#ifdef FUMA_PAGE_AUTO
    bl .LpageTryCache
    cbnz w0, .LpageCacheMiss
    adr x10, .LpageLazyState
    mov w11, #page_sectors
    str w11, [x10]
    ret x26
.LpageCacheMiss:
#endif
#endif
#else
    adr x10, .Lsector
    ldr w23, [x10, #28]
#endif
    mov x21, #0
.LpageLazySector:
#ifdef FUMA_PAGE_AUTO
    adr x10, .LpageComputeCount
    ldr w11, [x10]
    add w11, w11, #1
    str w11, [x10]
#endif
    mov x0, x23
#ifdef FUMA_PAGE_HISTORY
    adr x10, .LpageRecipeParameters
    ldp x1, x2, [x10]
    add x2, x2, x21
#else
    mov x1, #3
    add x2, x21, #4
#endif
#ifdef FUMA_PAGE_TRUSTED_TABLE
    ldr w10, .LpageGraphChoice
    cbnz w10, .LpageComputeAlternate
#endif
    bl .Lcompute
#ifdef FUMA_PAGE_TRUSTED_TABLE
    b .LpageComputeChecked
.LpageComputeAlternate:
    bl .LcomputeAlternate
.LpageComputeChecked:
#endif
    cmp x1, #1
    b.ne .Lfailure
    add x22, x19, x21, lsl #9
    str x0, [x22], #8
    add w10, w21, #0x20
    mov w11, #504
.LpageLazyFill:
    strb w10, [x22], #1
    subs w11, w11, #1
    b.ne .LpageLazyFill
    add x21, x21, #1
    adr x10, .LpageLazyState
    str w21, [x10]
    cmp x21, #page_sectors
    b.lo .LpageLazySector
    ret x26
.LpageLazyHit:
    cmp w11, #page_sectors
    b.ne .Lfailure
    ret
    .balign 4
.LpageLazyState:
    .word 0
#endif

.LpageFetchVersion:
    mov x17, x30
    sub x0, x20, #1
    lsl x0, x0, #3
    ldr w2, [x18, x20, lsl #2]
    mov x1, x19
    bl .LpageFetch
    mov x30, x17
    b .LpageReadVersion

#include "чтение-страницы-vz.S.inc"
#endif

#ifndef FUMA_VZ_PAGE_PAGING
.LpageCopy:
    mov x2, #(page_bytes / 16)
#endif

#include "копирование-страницы-vz.S.inc"
.LpageReadVersion:
    mov x26, x30
    mov x0, x19
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    mov w23, w0
#ifdef FUMA_VZ_PAGE_PAGING
    add x0, x19, #page_bytes
#else
    adr x0, .LpageCommon
#endif
    bl .Lcrc32Bytes
    mov w22, w0
#ifdef FUMA_VZ_PAGE_PAGING
    cbnz x29, .LpageEnableTranslation
    bl .LmapNormalRAM
    mrs x29, SCTLR_EL1
    b .LpageCheckValues
.LpageEnableTranslation:
    dsb sy
    tlbi vmalle1
    dsb sy
    isb
    msr SCTLR_EL1, x29
    isb
.LpageCheckValues:
#else
    bl .LmapNormalRAM
#endif
    loadPageAddress x25
    mov x0, x25
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    cmp w0, w23
    b.ne .Lfailure
    add x0, x25, #page_bytes
    bl .Lcrc32Bytes
    cmp w0, w22
    b.ne .Lfailure

    mov x0, x20
    mov x1, x25
    bl .LpageCheckResults
    mov x0, #4
    add x1, x25, #page_bytes
    bl .LpageCheckResults
    dsb sy
    msr SCTLR_EL1, x24
    isb
    ret x26

// Первый результат каждого сектора — отдельный вход графа FUMA.
.LpageCheckResults:
    mov x17, x30
    mov x23, x0
    mov x22, x1
    mov x21, #0
.LpageResultSector:
    mov x0, x23
    mov x1, #3
    add x2, x21, #4
    bl .Lcompute
    cmp x1, #1
    b.ne .Lfailure
    add x1, x22, x21, lsl #9
    ldr x1, [x1]
    cmp x0, x1
    b.ne .Lfailure
    add x21, x21, #1
    cmp x21, #page_sectors
    b.lo .LpageResultSector
    ret x17

#ifndef FUMA_VZ_PAGE_PAGING
    .balign 8
.LpagePartial:
    .space 512, 0
.LpageReplacement:
    .fill page_bytes, 1, 0x44
#endif
#ifdef FUMA_VZ_PAGE_PAGING
    .balign 8
.LpageInput:
    .space 512, 0
#endif
    .ltorg
#ifdef FUMA_PAGE_FRAMES
    .p2align 2
.LpageBankAllows:
    .incbin FUMA_PAGE_BANK_CODE
    .balign 16
    .space 256, 0
.LpageBankStackEnd:
#endif
    .balign 4096, 0
.LpageFirst:
    .space 4096, 0
#ifndef FUMA_VZ_PAGE_PAGING
.LpageSecond:
    .space 4096, 0
#endif
.LpageCommon:
    .space 4096, 0
