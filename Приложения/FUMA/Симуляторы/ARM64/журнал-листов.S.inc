// Восьмисекторный диск: событие, исходный снимок, шесть новых снимков.
// Снимок: три u64 (индекс, число листов, видимость), затем восемь
// записей по 61 байту (длина u8 и 60 байт строки). Пустые записи нулевые.
#ifdef FUMA_A64_CANVAS_JOURNAL
#include "разметка-холста.h"
#endif
#ifdef FUMA_A64_SHEET_CHORD
#include "аккорд-журнала.S.inc"
#elif defined(FUMA_A64_CANVAS_JOURNAL)
.set SHEET_LIMIT, CANVAS_SHEET_LIMIT
#else
.set SHEET_LIMIT, 8
#endif
#ifdef FUMA_A64_CANVAS_JOURNAL
#include "выбор-журнала-холста.S.inc"
#endif
    .p2align 2
.LreplaySheetTransition:
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x19, .Lsector
#ifdef FUMA_A64_HID_JOURNAL
    bl .LloadHIDJournal
#else
#ifdef FUMA_A64_CANVAS_MACHINE
    ldr x26, [x19, #16] // 0 — клавиша, 1 — нажатие по координатам.
    cmp x26, #1
    b.hi .Lfailure
    cbnz x26, .LsheetPointerInput
#endif
#ifdef FUMA_A64_SHEET_CHORD
    ldr w23, [x19] // Клавиша, модификаторы, фаза и код символа раскладки.
    ubfx w24, w23, #16, #8
    sub w24, w24, #1
    cmp w24, #3
    b.hi .Lfailure
#ifdef FUMA_A64_CANVAS_MACHINE
    b .LsheetFindSnapshot
#endif
#endif
#ifdef FUMA_A64_CANVAS_JOURNAL
.LsheetPointerInput:
    ldp x23, x24, [x19] // Координаты нажатия в гостевом кадре.
#endif
#if !defined(FUMA_A64_CANVAS_JOURNAL) && !defined(FUMA_A64_SHEET_CHORD)
    ldp x23, x24, [x19] // Клавиша и признак нажатия.
    cmp x23, #255
    b.hi .Lfailure
    cmp x24, #1
    b.hi .Lfailure
#endif
#endif
.LsheetFindSnapshot:
    add x20, x19, #1024
    add x25, x19, #4096
    mov x21, #2
#ifdef FUMA_MEDIA_EDITOR
    // VIRTIO_BLK_T_GET_ID: FUM1 и 16 цифр верхней границы в секторах.
    adr x10, .Lrequest
    mov w11, #8
    str w11, [x10]
    str xzr, [x10, #8]
    mov w13, #20
    bl .LmediaReadBuffer
    cbnz w0, .Lstop
    adr x10, .LmediaPage
    ldr w11, [x10], #4
    movz w12, #0x5546
    movk w12, #0x314d, lsl #16
    cmp w11, w12
    b.ne .Lstop
    mov x11, #0
    mov w12, #16
1:  ldrb w13, [x10], #1
    sub w13, w13, #48
    cmp w13, #9
    b.ls 2f
    sub w13, w13, #49
    cmp w13, #5
    b.hi .Lstop
    add w13, w13, #10
2:  orr x11, x13, x11, lsl #4
    subs w12, w12, #1
    b.ne 1b
    cbz x11, .Lstop
    tst x11, #7
    b.ne .Lstop
    lsr x12, x11, #54
    cbnz x12, .Lstop
    adr x10, .LmediaNext
    str x21, [x10]
    mov x21, x11
    // Снимки полные. Идём от исключающей границы к последнему пригодному.
.LmediaPreviousPage:
    sub x21, x21, #8
    mov x20, x19
    cbz x21, .LmediaPageLoaded
    bl .LmediaReadPage
    cbnz w0, .Lfailure
    adr x20, .LmediaPage
.LmediaPageLoaded:
    add x20, x20, #3584
    add x21, x21, #7
.LsheetInspectSlot:
    cmp x21, #1
    b.eq .LmediaRemember
    // Свободен только полностью нулевой сектор. Сохраняем даже обрывки.
    mov x10, #512
1:  subs x10, x10, #8
    ldr x11, [x20, x10]
    cbnz x11, .LmediaOccupied
    b.ne 1b
    b .LmediaSkip
.LmediaOccupied:
    // Повреждённая запись тоже занимает место. Нулевые разрывы не заполняем.
    adr x10, .LmediaNext
    ldr x12, [x10]
    add x11, x21, #1
    cmp x11, x12
    csel x11, x11, x12, hi
    str x11, [x10]
    ldr w10, [x20, #4]
    cbz w10, .LmediaLegacy
    lsr x11, x21, #32
    lsl x11, x11, #8
    and w15, w10, #255
    orr x11, x11, x15
    cmp x10, x11
    ldr w10, [x20, #12]
    ccmp w10, w21, #0, eq
    cset w12, eq
    // Неизвестный тег, включая нулевой байт при ненулевом старшем адресе.
    sub w11, w15, #1
    cmp w11, #1
    mov w11, #3
    csel w15, w15, w11, ls
    ldr w14, [x20, #20]
    str wzr, [x20, #20]
    mov x0, x20
    bl .LmediaSectorCRC
    cmp w0, w14
    cset w13, eq
    b .LmediaDecision
.LmediaLegacy:
    // В формате без CRC байт 471 не определён. Меняем только буфер чтения.
    strb wzr, [x20, #471]
    // В старом формате проверяем свободные слова и наличие листов.
    ldr w10, [x20, #12]
    ldr w11, [x20, #20]
    orr w10, w10, w11
    cmp w10, #0
    cset w12, eq
    ldr x10, [x20, #8]
    cmp x10, #0
    cset w13, ne
    mov w15, #0
.LmediaDecision:
    orr w15, w15, w12, lsl #2
    orr w15, w15, w13, lsl #3
    adr x10, .LmediaAdmission
    ldrb w15, [x10, x15]
    cbz w15, .LmediaSkip
    cmp w15, #3
    b.hs .Lstop
    ldrb w10, [x20, #4]
    cmp w10, #1
    b.ne .LmediaPairDone
    // Вторая копия пригодна. Проверяем первую, включая стык страниц.
    cmp x21, #2
    b.ls .LmediaSingle
    sub x11, x20, #512
    tst x21, #7
    b.ne .LmediaPairHeader
    adr x10, .Lrequest
    str wzr, [x10]
    sub x12, x21, #1
    str x12, [x10, #8]
    mov w13, #512
    adr x11, .LmediaPrevious
    bl .LmediaReadTarget
    cbnz w0, .Lfailure
    adr x11, .LmediaPrevious
.LmediaPairHeader:
    sub x12, x21, #1
    ldr w10, [x11, #12]
    cmp w10, w12
    b.ne .LmediaSingle
    lsr x12, x12, #32
    lsl x12, x12, #8
    orr x12, x12, #2
    ldr w10, [x11, #4]
    cmp x10, x12
    b.ne .LmediaSingle
    ldr w14, [x11, #20]
    str wzr, [x11, #20]
    mov x0, x11
    bl .LmediaSectorCRC
    str w14, [x11, #20]
    cmp w0, w14
    b.ne .LmediaSingle
    // Сравниваем лист и каретку. Идентификатор ролика и кадр проверяются отдельно.
    mov w12, #1
    mov x10, #0
1:  ldr w13, [x11, x10]
    ldr w14, [x20, x10]
    cmp w13, w14
    b.ne .LmediaMirrorDecision
    add x10, x10, #8
    cmp x10, #24
    b.lo 1b
2:  ldrb w13, [x11, x10]
    ldrb w14, [x20, x10]
    cmp w13, w14
    b.ne .LmediaMirrorDecision
    add x10, x10, #1
    cmp x10, #471
    b.lo 2b
    mov w12, #3
    b .LmediaMirrorDecision
.LmediaSingle:
    mov w12, #0
.LmediaMirrorDecision:
    adr x10, .LmediaMirror
    ldrb w10, [x10, x12]
    cbz w10, .Lstop
    mov w15, #1
.LmediaPairDone:
    adr x10, .LmediaNext
    ldr x12, [x10]
    add x11, x21, x15
    adr x13, .LmediaAccepted
    str x11, [x13]
    cmp x11, x12
    csel x11, x11, x12, hi
    str x11, [x10]
    str wzr, [x20, #4]
    str wzr, [x20, #12]
    b .LmediaRemember
.LmediaSkip:
    tst x21, #7
    b.eq .LmediaPreviousPage
    sub x21, x21, #1
    sub x20, x20, #512
    b .LsheetInspectSlot
.LmediaRemember:
    // Байт 471 в медиаснимке — продолжение видеоперехода FUMA.
    // Для исходного сектора 1 начальная позиция всегда нулевая.
    cmp x21, #1
    b.eq 1f
    ldrb w11, [x20, #471]
    // Другая запись видео не отменяет лист. Вторую половину таблицы
    // продолжения FUMA выбираем только при полном совпадении SHA-256.
    adr x10, .LmediaMovieDigest
    add x12, x20, #472
    mov x13, #32
2:  sub x13, x13, #8
    ldr x14, [x10, x13]
    ldr x15, [x12, x13]
    cmp x14, x15
    b.ne 3f
    cbnz x13, 2b
    add w11, w11, #256
3:  adr x10, .LmediaResumeFrame
    ldrb w11, [x10, x11]
    adr x10, .LmediaFrameAdmission
    ldrb w10, [x10, x11]
    strb w11, [x20, #471]
    cbz w10, .LmediaSkip
1:
    // До проверки структуры x21 остаётся номером кандидата.
#else
.LsheetFindFree:
    cmp x20, x25
    b.hs .Lfailure
    ldr x10, [x20, #8]
    cbz x10, .LsheetCheckTail
    add x20, x20, #512
    add x21, x21, #1
    b .LsheetFindFree
.LsheetCheckTail:
    mov x10, x20
.LsheetTailWord:
    ldr x11, [x10], #8
    cbnz x11, .Lfailure
    cmp x10, x25
    b.lo .LsheetTailWord

    sub x20, x20, #512
#endif
    ldp x0, x1, [x20]
    ldr x2, [x20, #16]
    cmp x1, #SHEET_LIMIT
    b.hi .LsheetInvalid
    cmp x0, x1 // Также отклоняет снимок с нулевым числом листов.
    b.hs .LsheetInvalid
    cmp x2, #1
    b.hi .LsheetInvalid
    add x10, x20, #24
#ifdef FUMA_A64_MIXED_JOURNAL
    ldrb w11, [x20, #SHEET_EXTENDED_OFFSET]
    cbz w11, .LsheetCheckShortRecords
    cmp w11, #1
    b.ne .LsheetInvalid
    cmp x1, #1
    b.ne .LsheetInvalid
    ldrb w11, [x10], #1
    cmp w11, #SHEET_EXTENDED_LIMIT
    b.hi .LsheetInvalid
    add x10, x10, x11
    add x11, x20, #CHORD_OFFSET
    b .LsheetCheckFreeRecord
.LsheetCheckShortRecords:
#endif
    mov x11, x1
.LsheetCheckRecord:
    ldrb w12, [x10]
    cmp w12, #60
    b.hi .LsheetInvalid
    add x10, x10, #61
    subs x11, x11, #1
    b.ne .LsheetCheckRecord
    // Свободные записи должны быть пустыми, включая добавляемый лист.
#ifdef FUMA_A64_SHEET_CHORD
    add x11, x20, #CHORD_OFFSET
#elif defined(FUMA_A64_CANVAS_JOURNAL)
    add x11, x20, #CANVAS_SELECTION_OFFSET
#else
    add x11, x20, #512
#endif
.LsheetCheckFreeRecord:
    cmp x10, x11
    b.hs .LsheetRestored
    ldrb w12, [x10], #1
    cbnz w12, .LsheetInvalid
    b .LsheetCheckFreeRecord
.LsheetInvalid:
#ifdef FUMA_MEDIA_EDITOR
    mov w13, #0
    b .LmediaStructure
#else
    b .Lfailure
#endif
.LsheetRestored:
#ifdef FUMA_MEDIA_EDITOR
    mov w13, #2
.LmediaStructure:
    // Индекс таблицы FUMA: младший бит — основа, следующий — структура верна.
    cmp x21, #1
    cinc w13, w13, eq
    adr x10, .LmediaRecovery
    ldrb w13, [x10, x13]
    cbz w13, .LmediaSkip
    cmp w13, #1
    b.ne .Lstop
    // При откате до основы не подтверждаем забракованные кандидаты.
    cmp x21, #1
    b.ne 1f
    adr x10, .LmediaAccepted
    mov x11, #2
    str x11, [x10]
1:  ldrb w11, [x20, #471]
    cmp x21, #1
    csel w11, wzr, w11, eq
    adr x10, .LinputRequest
    strb w11, [x10, #9]
    adr x10, .LmediaNext
    ldr x21, [x10]
#endif
#if defined(FUMA_A64_HID_JOURNAL) && !defined(FUMA_A64_HID_CHORD_JOURNAL) && !defined(FUMA_A64_POINTER_JOURNAL)
    bl .LapplyHIDJournal
    cmp x1, #SHEET_LIMIT
    b.hi .Lfailure
#elif !defined(FUMA_A64_SHEET_CHORD) && !defined(FUMA_A64_CANVAS_JOURNAL)
    mov x3, x23
    mov x4, x24
    bl .LsheetTransition
    cmp x1, #SHEET_LIMIT
    b.hi .Lfailure
#endif
    stp x0, x1, [x19]
    str x2, [x19, #16]
    add x10, x20, #24
    add x11, x19, #24
    add x12, x19, #512
.LsheetCopyRecord:
    ldr x13, [x10], #8
    str x13, [x11], #8
    cmp x11, x12
    b.lo .LsheetCopyRecord
#if defined(FUMA_A64_CANVAS_MACHINE) && !defined(FUMA_A64_MIXED_JOURNAL)
    cbnz x26, .LsheetApplyPointer
#endif
#ifdef FUMA_A64_SHEET_CHORD
#ifdef FUMA_A64_HID_CHORD_JOURNAL
    bl .LapplyWindowChordJournal
#else
    bl .LapplySheetChord
#endif
#ifdef FUMA_A64_CANVAS_MACHINE
    b .LsheetCommitSnapshot
#endif
#endif
#ifdef FUMA_A64_CANVAS_JOURNAL
.LsheetApplyPointer:
#ifdef FUMA_A64_POINTER_JOURNAL
    bl .LapplyWindowPointerJournal
#else
    bl .LapplyCanvasSelection
#endif
#endif
.LsheetCommitSnapshot:
#ifdef FUMA_A64_MIXED_JOURNAL
    adr x10, .LinputCommon
    ldr x10, [x10]
    cbz x10, .LsheetSaveSnapshot
    adr x10, .LinputDiskContext
    stp x27, x28, [x10]
    str x21, [x10, #16]
    adr x10, .LhidJournal
    ldr x11, [x10, #8]
    adr x10, .LinputAppliedCount
    str x11, [x10]
    b .LsheetSelectDisplay
.LsheetSaveSnapshot:
    bl .LsaveSessionSnapshot
    b .LsheetSelectDisplay

.LsaveSessionSnapshot:
    adr x10, .LinputDiskContext
    str x30, [x10, #24]
#endif
#ifdef FUMA_A64_HID_JOURNAL
    bl .LwriteHIDJournal
#endif
    mov x0, x21
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
#ifdef FUMA_A64_MIXED_JOURNAL
    adr x10, .LinputDiskContext
    ldr x30, [x10, #24]
    ret
.LsheetSelectDisplay:
#endif
#ifdef FUMA_A64_SHEET_DISPLAY
    mov x6, #1
    b .LselectVirtioPCI
#else
    b .Lstop
#endif

#ifdef FUMA_A64_MIXED_JOURNAL
.LcontinueWindowSession:
    adr x10, .LinputGraphicsContext
    stp x16, x21, [x10]
#ifdef FUMA_MEDIA_EDITOR
    adr x10, .LinputDesc
    adr x11, .LgpuPixels
    add x11, x11, #300, lsl #12
    str x11, [x10]
    mov w11, #0xcd71
    movk w11, #8, lsl #16
    str w11, [x10, #8]
    bl .LreadWindowInput
    cbnz w0, .Lfailure
    adr x10, .LinputResponse
    ldrb w11, [x10]
    cmp w11, #49
    b.ne .Lfailure
    ldrb w11, [x10, #1]
    cmp w11, #12
    b.ne .Lfailure
    adr x10, .LinputDesc
    adr x11, .LinputRequest
    str x11, [x10]
    mov w12, #272
    str w12, [x10, #8]
    mov w12, #3
    strh w12, [x10, #14]
.LmediaEditorMask:
    adr x11, .LgpuPixels
    add x11, x11, #441, lsl #12
    str x11, [x10, #48]
    mov w11, #375
    lsl w11, w11, #10
    str w11, [x10, #56]
    mov w11, #1
    strh w11, [x10, #60]
    strh w11, [x10, #62]
    b .LmediaEditorPoll
.LmediaEditorTable:
#include FUMA_MEDIA_TABLE
.LmediaEditorPoll:
    // Запрашиваем страницу только при исчерпании предыдущей.
    adr x10, .LinputRemaining
    ldrh w11, [x10]
    cmp w11, #0
    mov w11, #512
    mov w12, #4608
    csel w11, w12, w11, eq
    adr x10, .LinputDesc
    str w11, [x10, #24]
    // Следующий сектор меняется только после записи пары и успешного FLUSH.
    adr x11, .LinputDiskContext
    ldr x12, [x11, #16]
    lsr x11, x12, #48
    cbnz x11, .Lfailure
    adr x10, .LinputRequest
    // Свободное место после обрыва может быть дальше принятого снимка.
    ldr x11, .LmediaAccepted
    // Два старших байта — позиция в странице ввода и версия протокола.
    adr x13, .LmediaInputSlot
    ldrb w13, [x13]
    bfi x11, x13, #48, #8
    mov w13, #0x52
    bfi x11, x13, #56, #8
    str x11, [x10]
    strh w12, [x10, #10]
    lsr x12, x12, #16
    strh w12, [x10, #12]
    lsr x12, x12, #16
    strh w12, [x10, #14]
    mov w11, #4
    strb w11, [x10, #8]
    // Только активный лист принятого снимка. Не раскрываем остаток после удаления.
    add x11, x10, #16
    mov w12, #16
1:  stp xzr, xzr, [x11], #16
    subs w12, w12, #1
    b.ne 1b
    adr x11, .Lsector
    ldrb w12, [x11]
    cmp w12, #7
    b.hs .Lfailure
    strb w12, [x10, #16]
    add x11, x11, #24
    mov x13, #61
    madd x11, x12, x13, x11
    ldrb w13, [x11], #1
    cmp w13, #254
    b.hi .Lfailure
    strb w13, [x10, #17]
    add x10, x10, #18
    cbz w13, 2f
1:  ldrb w12, [x11], #1
    strb w12, [x10], #1
    subs w13, w13, #1
    b.ne 1b
2:
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    ldrb w11, [x10, #504]
    cmp w11, #0xa7
    b.ne 3f
    strb wzr, [x10, #504]
    adr x12, .LinputRequest
    ldrb w11, [x12, #17]
    cmp w11, #198
    b.hi 3f
    // Свободный хвост короткого листа перед метками времени.
    cmp w11, #182
    b.hi 5f
    adr x13, .LmediaPrepared
    add x14, x12, #200
    mov x15, #0
6:  ldrb w11, [x13, x15]
    strb w11, [x14, x15]
    add x15, x15, #1
    cmp x15, #16
    b.lo 6b
5:  isb
    mrs x11, cntvct_el0
    str x11, [x10, #488]
    mrs x11, cntfrq_el0
    str x11, [x10, #496]
    mov x13, #0
    add x10, x10, #448
    add x12, x12, #216
4:  ldr x11, [x10, x13]
    str x11, [x12, x13]
    add x13, x13, #8
    cmp x13, #56
    b.lo 4b
3:
#endif
#endif
.LmediaReadDecision:
    bl .LreadWindowInput
    cbnz w0, .Lfailure
    adr x10, .LinputResponse
    ldrb w10, [x10]
#ifdef FUMA_MEDIA_EDITOR
    cmp w10, #6
    b.ne 7f
    // Ответ в байте вида запроса. Лист, такт и позиция ввода неизменны.
    adr x11, .LinputResponse
    ldrb w12, [x11, #1]
    cmp w12, #16
    b.hs .Lfailure
    adr x13, .LmediaPrepared
    ldrb w14, [x13, x12]
    orr w14, w14, w12, lsl #1
    orr w14, w14, #0x80
    adr x11, .LinputRequest
    strb w14, [x11, #8]
    // Для решения цепочка идёт от заголовка сразу к буферу ответа.
    adr x11, .LinputDesc
    mov w12, #1
    strh w12, [x11, #14]
    b .LmediaReadDecision
7:  // Вернуть маску перед следующим кадром или передачей холста.
    adr x11, .LinputDesc
    mov w12, #3
    strh w12, [x11, #14]
    cmp w10, #2
    b.ne .LmediaOrdinaryInput
    // Отдельная страница ответа только между страницами клавиш.
    adr x10, .LinputRemaining
    ldrh w11, [x10]
    cbnz w11, .Lfailure
    adr x10, .LinputResponse
    ldrh w12, [x10, #2]
    cbz w12, .Lfailure
    cmp w12, #4096
    b.hi .Lfailure
    adr x10, .LinputRequest
    mov w11, #5
    strb w11, [x10, #8]
    // 19 строк по 40 пикселей помещаются в кадровом буфере гостя.
    adr x10, .LgpuPixels
    mov w11, #38000
1:  stp xzr, xzr, [x10], #16
    stp xzr, xzr, [x10], #16
    subs w11, w11, #1
    b.ne 1b
    adr x3, .LinputPage
    adr x10, .LinputResponse
    ldrb w10, [x10, #1]
    cbz w10, .LcanvasText
    cmp w10, #1
    b.ne .Lfailure
    // FUMA1. Команды по 10 байт, за ними рабочая строка пересечений.
    cmp w12, #2560
    b.hi .Lfailure
    add x1, x3, x12
    add x2, x3, #2560
    mov w11, #45
1:  stp xzr, xzr, [x2], #16
    subs w11, w11, #1
    b.ne 1b
    sub x2, x2, #720
    adr x3, .LgpuPixels
    mov w11, #1600
    mov w4, #140
    madd x3, x4, x11, x3
    add x3, x3, #440
    mov w4, #0
.LvectorRow:
    adr x0, .LinputPage
    mov w18, #0
.LvectorOp:
    add x11, x0, #10
    cmp x11, x1
    b.hi .Lfailure
    ldrh w11, [x0]
    cmp w11, #3
    b.hi .Lfailure
    add w12, w11, w18, lsl #2
    adr x13, .LmediaContour
    ldrb w18, [x13, x12]
    cbz w18, .Lfailure
    ldrh w9, [x0, #2]
    ldrh w10, [x0, #4]
    cmp w9, #720
    b.hi .Lfailure
    cmp w10, #480
    b.hi .Lfailure
    cbnz w11, .LvectorContinue
    mov w5, w9
    mov w6, w10
    mov w7, w9
    mov w8, w10
    b .LvectorNext
.LvectorContinue:
    mov w15, #0
    cmp w11, #1
    b.eq .LvectorEdge
    cmp w11, #3
    b.eq .LvectorClose
    cmp w11, #2
    b.ne .Lfailure
    ldrh w11, [x0, #6]
    ldrh w12, [x0, #8]
    cmp w11, #720
    b.hi .Lfailure
    cmp w12, #480
    b.hi .Lfailure
    mov w16, w7
    mov w17, w8
    mov w15, #1
.LvectorQuad:
    // Квадратичная кривая, 32 хорды. Веса в сумме дают 1024.
    mov w11, #32
    sub w11, w11, w15
    mul w12, w11, w15
    lsl w12, w12, #1
    mul w11, w11, w11
    mul w13, w15, w15
    ldrh w9, [x0, #2]
    ldrh w10, [x0, #4]
    mul w9, w9, w12
    mul w10, w10, w12
    madd w9, w16, w11, w9
    madd w10, w17, w11, w10
    ldrh w11, [x0, #6]
    ldrh w12, [x0, #8]
    madd w9, w11, w13, w9
    madd w10, w12, w13, w10
    add w9, w9, #512
    add w10, w10, #512
    lsr w9, w9, #10
    lsr w10, w10, #10
    b .LvectorEdge
.LvectorClose:
    mov w9, w5
    mov w10, w6
.LvectorEdge:
    // Полуоткрытый интервал Y учитывает общую вершину один раз.
    cmp w4, w8
    cset w11, lo
    cmp w4, w10
    cset w12, lo
    cmp w11, w12
    b.eq .LvectorAdvance
    sub w11, w9, w7
    sub w12, w4, w8
    mul w11, w11, w12
    sub w12, w10, w8
    sdiv w11, w11, w12
    add w11, w11, w7
    cmp w11, #720
    b.hs .LvectorAdvance
    ldrb w12, [x2, x11]
    eor w12, w12, #1
    strb w12, [x2, x11]
.LvectorAdvance:
    mov w7, w9
    mov w8, w10
    cbz w15, .LvectorEndEdge
    add w15, w15, #1
    cmp w15, #32
    b.ls .LvectorQuad
.LvectorEndEdge:
    cmp w18, #3
    b.ne .LvectorNext
    mov w18, #0
    mov w11, #0
    mov w12, #0
    mov w14, #255
.LvectorFill:
    ldrb w13, [x2, x11]
    strb wzr, [x2, x11]
    eor w12, w12, w13
    cbz w12, 1f
    strb w14, [x3, x11]
1:  add w11, w11, #1
    cmp w11, #720
    b.lo .LvectorFill
.LvectorNext:
    add x0, x0, #10
    cmp x0, x1
    b.lo .LvectorOp
    cbnz w18, .Lfailure
    add x3, x3, #1600
    add w4, w4, #1
    cmp w4, #480
    b.lo .LvectorRow
    b .LcanvasReady
.LcanvasText:
    mov w10, #SHEET_TEXT_X
    mov w11, #0
    mov w23, #19
    bl .LdrawSheetBytes
.LcanvasReady:
    adr x10, .LinputDesc
    adr x11, .LgpuPixels
    str x11, [x10, #48]
    mov w11, #19000
    lsl w11, w11, #6
    str w11, [x10, #56]
    mov w11, #512
    str w11, [x10, #24]
    bl .LreadWindowInput
    cbnz w0, .Lfailure
    adr x10, .LinputResponse
    ldrb w11, [x10]
    cmp w11, #3
    b.ne .Lfailure
    adr x10, .LinputDesc
    b .LmediaEditorMask
.LmediaOrdinaryInput:
    // Событие ввода до срока нового кадра оставляет позицию ролика прежней.
    cmp w10, #1
    b.ne 1f
    adr x11, .LinputResponse
    ldrb w12, [x11, #3]
    // Таблица FUMA: 0 — отказ, 1 — удержание, 2 — переход.
    adr x13, .LmediaTick
    ldrb w12, [x13, x12]
    cbz w12, .Lstop
    cmp w12, #1
    b.eq .LmediaInputEvent
1:  adr x11, .LinputRequest
    ldrb w12, [x11, #9]
    adr x13, .LmediaEditorTable
    ldrb w12, [x13, x12]
    cmp w12, #12
    b.hs .Lfailure
    strb w12, [x11, #9]
    cmp w10, #255
    b.eq .LmediaEditorPoll
    cbz w10, .LfinishWindowSession
    cmp w10, #1
    b.ne .Lfailure
.LmediaInputEvent:
    adr x10, .LmediaGroupIndex
    strb wzr, [x10]
.LmediaGroupEvent:
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    isb
    mrs x11, cntvct_el0
    str x11, [x10, #448]
#endif
    adr x11, .LinputResponse
    adr x12, .LinputRemaining
    ldrh w13, [x12]
    adr x14, .LmediaInputSlot
    ldrb w14, [x14]
    cbnz w13, .LmediaInputReady
    ldrb w15, [x11, #1]
    cmp w15, w14
    b.ne .Lfailure
    ldrb w13, [x11, #2]
    add w13, w13, #1
    add w15, w14, w13
    cmp w15, #256
    b.hi .Lfailure
.LmediaInputReady:
    ldrb w15, [x11, #4]
    cmp w15, #3
    b.hi .Lfailure
    adr x14, .LmediaGroupIndex
    ldrb w14, [x14]
    sub w15, w15, w14
    cmp w15, w13
    b.hs .Lfailure
    sub w13, w13, #1
    strh w13, [x12]
#endif
    cbz w10, .LfinishWindowSession
    bl .LappendWindowInput
    adr x19, .Lsector
#ifdef FUMA_A64_EDITOR_GRAPHEMES
    adr x9, .LfreshGraphemeInput
    mov w10, #1
    strb w10, [x9]
#endif
    bl .LapplyWindowChordJournal
#ifdef FUMA_A64_EDITOR_GRAPHEMES
    adr x9, .LfreshGraphemeInput
    strb wzr, [x9]
#endif
    adr x10, .LhidJournal
    ldr x11, [x10, #8]
    adr x10, .LinputAppliedCount
    str x11, [x10]
#ifdef FUMA_MEDIA_EDITOR
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    isb
    mrs x11, cntvct_el0
    str x11, [x10, #456]
#endif
    // Публикуем результат перехода до выдачи новой маски текста.
    adr x10, .LinputDiskContext
    ldp x27, x28, [x10]
    ldr x21, [x10, #16]
    // Сначала версия 2 с резервом, затем самостоятельная копия версии 1.
    // Проверяем новую страницу и при переходе границы внутри пары.
    adr x10, .LmediaGroupIndex
    ldrb w10, [x10]
    add x21, x21, x10, lsl #1
    cbnz x10, .LmediaAppend
    and x10, x21, #7
    adr x11, .LinputResponse
    ldrb w11, [x11, #4]
    cbz w11, 2f
    add x11, x10, x11, lsl #1
    cmp x11, #6
    b.hi .Lfailure
2:  cbz x10, .LmediaCheckPage
    cmp x10, #7
    b.ne .LmediaAppend
    add x21, x21, #1
.LmediaCheckPage:
    bl .LmediaReadPage
    cbnz w0, .Lfailure
    adr x10, .LinputDiskContext
    ldr x21, [x10, #16]
    adr x10, .LmediaPage
    mov x11, #4096
1:  subs x11, x11, #8
    ldr x12, [x10, x11]
    cbnz x12, .Lfailure
    b.ne 1b
.LmediaAppend:
    // Следующий кадр входит в обе копии под CRC до подтверждения ввода.
    adr x10, .LinputRequest
    ldrb w12, [x10, #9]
    adr x10, .Lsector
    strb w12, [x10, #471]
    adr x11, .LmediaMovieDigest
    add x10, x10, #472
    mov x12, #32
1:  subs x12, x12, #8
    ldr x13, [x11, x12]
    str x13, [x10, x12]
    b.ne 1b
    mov x15, #2
    adr x11, .LmediaPrevious
    adr x10, .LmediaGroupIndex
    ldrb w10, [x10]
    add x11, x11, x10, lsl #10
.LmediaWriteCopy:
    adr x10, .Lsector
    mov x12, #512
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    str x13, [x11, x12]
    b.ne 1b
    lsr x12, x21, #32
    lsl x12, x12, #8
    orr x12, x12, x15
    str w12, [x11, #4]
    str w21, [x11, #12]
    str wzr, [x11, #20]
    mov x0, x11
    bl .LmediaSectorCRC
    str w0, [x11, #20]
    add x11, x11, #512
    add x21, x21, #1
    subs x15, x15, #1
    b.ne .LmediaWriteCopy
    adr x10, .LmediaGroupIndex
    ldrb w11, [x10]
    adr x12, .LinputResponse
    ldrb w12, [x12, #4]
    cmp w11, w12
    b.eq .LmediaGroupWrite
    add w11, w11, #1
    strb w11, [x10]
    // Внутренний курсор до FLUSH хосту не виден.
    adr x10, .LmediaInputSlot
    ldrb w11, [x10]
    adr x12, .LmediaInputNext
    ldrb w11, [x12, x11]
    strb w11, [x10]
    mov w10, #1
    b .LmediaGroupEvent // Вся выдача относится к одному такту видео.
.LmediaGroupWrite:
    // Маска группы готова до обращения к диску. Позиция остаётся прежней до FLUSH.
    bl .LdrawSheetSnapshot
#ifdef FUMA_GUEST_TIMING
    // Отдельный ответ занимает только байт запроса пробы. Страница ввода остаётся на месте.
    adr x10, .LinputResponse
    ldrb w11, [x10, #505]
    cmp w11, #7
    b.ne 8f
    strb wzr, [x10, #505]
    adr x12, .LinputRequest
    strb w11, [x12, #8]
    adr x12, .LinputDesc
    mov w11, #9
    str w11, [x12, #8]
    add x10, x10, #505
    str x10, [x12, #16]
    ldr w7, [x12, #24]
    mov w11, #1
    str w11, [x12, #24]
    bl .LreadWindowInput
    cbnz w0, .Lfailure
    adr x10, .LinputResponse
    ldrb w11, [x10, #505]
    cmp w11, #7
    b.ne .Lfailure
    strb wzr, [x10, #505]
    adr x12, .LinputDesc
    str x10, [x12, #16]
    str w7, [x12, #24]
    mov w11, #272
    str w11, [x12, #8]
8:
#endif
    adr x10, .Ldesc
    adr x11, .LmediaPrevious
    str x11, [x10, #16]
    adr x11, .LinputDiskContext
    ldr x0, [x11, #16]
    sub x11, x21, x0
    lsl w11, w11, #9
    str w11, [x10, #24]
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    isb
    mrs x11, cntvct_el0
    str x11, [x10, #464]
    // Только измеритель запрашивает запись за границей отдельного диска стенда.
    ldrb w11, [x10, #506]
    cmp w11, #0xe6 // Стенд оставляет гостя без ответа после выдачи черновика.
    b.eq .Lhalt
    cmp w11, #0xe1
    b.ne 9f
    mov x0, #0x10000000000
9:
#endif
    bl .LwriteSnapshotRequest
    cbnz w0, .LmediaWriteFailed
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    isb
    mrs x11, cntvct_el0
    str x11, [x10, #480]
#endif
    adr x10, .LinputDiskContext
    str x21, [x10, #16]
    adr x10, .LmediaAccepted
    str x21, [x10]
    adr x10, .LmediaGroupIndex
    strb wzr, [x10]
    // Публикация позиции только после записи всей группы и FLUSH.
    adr x10, .LmediaInputSlot
    ldrb w11, [x10]
    adr x12, .LmediaInputNext
    ldrb w11, [x12, x11]
    strb w11, [x10]
#else
    bl .LdrawSheetSnapshot
#endif
    adr x10, .LinputGraphicsContext
    ldp x16, x21, [x10]
    bl .LgpuPresent
#ifdef FUMA_MEDIA_EDITOR
    adr x10, .LinputGraphicsContext
    stp x16, x21, [x10]
    b .LmediaEditorPoll
#else
    b .LcontinueWindowSession
#endif
#ifdef FUMA_MEDIA_EDITOR
.LmediaWriteFailed:
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    ldrb w11, [x10, #506]
    cmp w11, #0xe3
    b.eq .Lstop
    cmp w11, #0xe5
    b.ne 8f
    cmp w0, #1
    b.eq .Lstop
    b .Lfailure
8:  cmp w11, #0xe1
    b.ne .Lfailure
    adr x10, .LrequestStatus
    ldrb w11, [x10]
    cmp w11, #1 // VIRTIO_BLK_S_IOERR
    b.eq .Lstop
#endif
    b .Lfailure
#endif

.LfinishWindowSession:
#ifdef FUMA_MEDIA_EDITOR
    b .Lstop
#else
    adr x10, .LhidJournal
    ldr x10, [x10, #8]
    cbz x10, .Lstop
    adr x10, .LinputDiskContext
    ldp x27, x28, [x10]
    ldr x21, [x10, #16]
    bl .LsaveSessionSnapshot
    b .Lstop
#endif

    .balign 8
#ifdef FUMA_MEDIA_EDITOR
.LmediaSectorCRC:
#ifndef FUMA_MEDIA_CRC_SOFTWARE
    mrs x4, ID_AA64ISAR0_EL1
    ubfx x4, x4, #16, #4
    cmp x4, #1
    b.eq .Lcrc32SectorHardware
#ifdef FUMA_MEDIA_CRC_REQUIRED
    b .Lstop
#endif
#endif
    mov w1, #512
    b .Lcrc32Bytes
#ifndef FUMA_MEDIA_CRC_SOFTWARE
#include "crc32-сектор.S.inc"
#endif
#include "crc32-байты.S.inc"
.LmediaReadPage:
    adr x10, .Lrequest
    str wzr, [x10]
    str x21, [x10, #8]
    mov w13, #4096
.LmediaReadBuffer:
    adr x11, .LmediaPage
.LmediaReadTarget:
    adr x10, .Ldesc
    str x11, [x10, #16]
    str w13, [x10, #24]
    mov w11, #1
    strh w11, [x10, #14]
    mov w11, #3
    strh w11, [x10, #28]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    mov x9, x27
    mov x16, x28
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    uxth w12, w12
    add w13, w13, #1
    b .LsubmitBlock
    .balign 8
.LmediaAdmission:
#include FUMA_MEDIA_ADMISSION
.LmediaGroupIndex:
    .byte 0
.LmediaInputSlot:
    .byte 0
    .balign 8
.LmediaNext:
    .quad 0
.LmediaAccepted:
    .quad 0
.LmediaPrevious:
    .zero 4096
.LmediaPage:
    .zero 4096
#endif
.LinputDiskContext:
    .zero 32
.LinputGraphicsContext:
    .zero 16
.LinputAppliedCount:
    .quad 0
#ifdef FUMA_A64_EDITOR_GRAPHEMES
.LfreshGraphemeInput:
    .long 0
#endif
#endif

    .include FUMA_A64_SHEET_CODE
