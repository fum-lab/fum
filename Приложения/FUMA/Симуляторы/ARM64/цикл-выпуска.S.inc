.macro FUMA_READ_EXTENSION reg
#ifdef FUMA_AUTO_ADVANCE
    ldr \reg, .LextensionBytes
#else
    ldr \reg, =(.LgroupSize + 1 - .LprogramFrame - 8192)
#endif
.endm
#ifdef FUMA_AUTO_ADVANCE
.macro FUMA_CODE_PTE page
    adrp x9, image_end
    add x9, x9, :lo12:image_end
    and x9, x9, #-2097152
    sub x9, \page, x9
    adrp x17, .LcodeL3
    add x17, x17, :lo12:.LcodeL3
    add x17, x17, x9, lsr #9
.endm
#endif
#if defined(FUMA_SUB_EVOLVE) || defined(FUMA_SUB_INHERIT)
#define FUMA_SUB_CHILD
#endif
#ifndef FUMA_AUTO_ADVANCE
#define FUMA_VERSION_BYTES (.LversionsEnd - .LversionA)
#else
#define FUMA_VERSION_BYTES 12288
#endif
#ifdef FUMA_CYCLE_DISK
    bl .LreadOperand
    cbnz w0, .Lfailure
#ifdef FUMA_AUTO_ADVANCE
#if !defined(FUMA_RESULT_RULE) || !defined(FUMA_SUB_DIRECT) || defined(FUMA_SEED_PROGRAM)
#error "Для продолжения нужны готовый диск, прямой выпуск и выбор правила"
#endif
#ifndef FUMA_CODE_BANKS
#define FUMA_CODE_BANKS 6
#endif
#if FUMA_CODE_BANKS < 1 || FUMA_CODE_BANKS > 6
#error "Недопустимое число областей кода"
#endif
.LresumeCycle:
    adr x9, .LcycleIO
    stp x27, x28, [x9]
    adrp x9, stack_end
    add x9, x9, :lo12:stack_end
    mov sp, x9
#if defined(FUMA_AUTO_ADVANCE) && defined(FUMA_CYCLE_DIAGNOSTICS)
    ldr x9, .LtxNotify
    cbnz x9, .LtxReady
    adr x9, .LtxPreparing
    mov w6, #1
    str w6, [x9]
    stp x19, x30, [sp, #-16]!
    adr x30, .Lfailure
    b .LselectVirtioPCI
.LtxConfigured:
    ldp x19, x30, [sp], #16
.LtxReady:
#endif
    bl .LprepareEvaluator
    bl .LrestoreIO
#endif
    // Секторы 8–15 и 24–31 уже пришли в составе первого запроса VirtIO.
#ifdef FUMA_SEED_PROGRAM
    adr x9, .Lsector + 112 * 512
    mov x10, #64
    bl .LrequireBlank
    adr x9, .Lsector
    mov x10, #512
    bl .LrequireBlank
    adr x9, .Lsector + 16 * 512
#ifdef FUMA_AUTO_SEED
    mov x10, #320
    bl .LrequireBlank
    adr x9, .Lsector + 32 * 512
    mov x10, #64
    bl .LrequireBlank
    adr x9, .Lsector + 34 * 512
    mov x10, #4992
    mov w14, #16
    bl .LseedBlank
    // У сохранённого каталога проверим также нулевое дополнение.
    adr x9, .Lsector + 33 * 512
    ldr w10, [x9, #20]
    cbnz w10, .Lfailure
    add x9, x9, #24
    mov x10, #60
    bl .LrequireBlank
    ldr w10, [x9]
    cbnz w10, .Lfailure
#else
    mov x10, #1024
    bl .LrequireBlank
#endif
    adrp x0, .Lseed
    add x0, x0, :lo12:.Lseed
#elif !defined(FUMA_AUTO_ADVANCE)
    adr x0, .Lsector
    add x0, x0, #4096
#endif
    // Отделяем обе страницы от рабочего буфера устройства.
    adrp x22, .LprogramFrame
    add x22, x22, :lo12:.LprogramFrame
#ifdef FUMA_AUTO_ADVANCE
    // Среда резервирует кадр. Размер запроса к диску определяет граф FUMA.
    ldr w9, .LbankCount
    cbnz w9, .LquotaReady
    // Одно чтение на загрузку. Последующие поколения используют ту же выдачу.
    mov x0, #2047
    adr x1, .LgrantSector
    mov w2, #512
    bl .LreadWindow
    adr x9, .LexpectedRead
    ldr w10, [x9]
    add w10, w10, #1
    str w10, [x9]
.LquotaReady:
    ldr w12, =(.LgroupSize + 1 - .LprogramFrame)
    lsr w12, w12, #12
    adr x9, .LgrantSector
    ldr w10, [x9]
    ldr w11, =0x354b4e42 // BNK5, квота всего кадра в страницах.
    cmp w10, w11
    b.ne .LquotaChosen
    ldrh w10, [x9, #6]
    cbnz w10, .LbadBankGrant
    ldr w12, [x9, #8]
.LquotaChosen:
    // Ограничиваем предложение среды окном двух таблиц L3.
    mov w9, #(512 - 3 * FUMA_CODE_BANKS)
    cmp w12, w9
    csel w12, w12, w9, ls
    // FDT может лежать внутри окна. Передаём графу только свободный префикс.
    ldr x9, .LbootFDT
    subs x9, x9, x22
    b.lo .LframeLimitReady
    lsr x9, x9, #12
    cmp x12, x9
    csel x12, x12, x9, ls
.LframeLimitReady:
    mov x1, x22
    add x2, x1, x12, lsl #12
#ifdef FUMA_TEST_PROGRAM_BANK
    mov x2, x1
#endif
    stp x12, x30, [sp, #-16]!
    bl .LcheckFrameBank
    ldp x12, x30, [sp], #16
    cmp w0, #0
    b.eq .LbadBankGrant
    str x12, [sp, #-16]!
    ldr w8, =(.LprogramPayloadEnd - .LprogramFrame)
    adrp x0, .LextensionPlan
    add x0, x0, :lo12:.LextensionPlan
    ldr w1, =(.LextensionPlanEnd - .LextensionPlan)
    bl .LnumericPair
    ldr x12, [sp], #16
    cbz w0, .LbadBankGrant
    // Проверяем ширину до сдвига. Граф задаёт объём DMA и отображения.
    cmp w0, #510
    b.hi .LbadBankGrant
    lsl w10, w0, #12
    ldr w9, =(.LgroupSize + 1 - .LprogramFrame - 8192)
    cmp w10, w9
    b.ne .LbadBankGrant
    adr x9, .LextensionBytes
    str w10, [x9]
#ifdef FUMA_FETCH_SECTOR
    // Передаём результат плана до чтения расширения. Сохраняем квоту кадра.
    str x12, [sp, #-16]!
    mov w8, w0
    mov w12, #2048
    adrp x0, .LrecipeSectorRule
    add x0, x0, :lo12:.LrecipeSectorRule
    ldr w1, =(.LrecipeSectorRuleEnd - .LrecipeSectorRule)
    bl .LnumericPair
    ldr x12, [sp], #16
    // Адаптер допускает только окно сразу за кадром.
    ldr w9, .LextensionBytes
    lsr w9, w9, #9
    add w9, w9, #2048
    cmp w0, w9
    b.ne .LbadBankGrant
    adrp x9, .LrecipeSector
    str x0, [x9, :lo12:.LrecipeSector]
#endif
    ldr x9, .LprogramPA
    cbnz x9, .LprogramMapped
    // Граф FUMA выбирает начало кадра. Проверяем соответствие квоте.
    ldr w8, .LextensionBytes
    lsr w8, w8, #12
    add w8, w8, #2
    adrp x0, .LframeSplit
    add x0, x0, :lo12:.LframeSplit
    ldr w1, =(.LframeSplitEnd - .LframeSplit)
    str x12, [sp, #-16]!
    bl .LnumericPair
    ldr x12, [sp], #16
    ldr w8, .LextensionBytes
    lsr w8, w8, #12
    add w8, w8, #2
    add x9, x8, w0, uxtw
    cmp x9, x12
    b.ne .LbadBankGrant
    uxtw x0, w0
    add x9, x22, x0, lsl #12
    adr x10, .LprogramPA
    str x9, [x10]
    // Удаляем тождественные отображения до установки новых, включая пересечения.
    adrp x10, image_end
    add x10, x10, :lo12:image_end
    and x10, x10, #-2097152
    sub x11, x22, x10
    adrp x10, .LcodeL3
    add x10, x10, :lo12:.LcodeL3
    add x10, x10, x11, lsr #9
    add x11, x10, x0, lsl #3
    mov x12, x8
1:  sub x12, x12, #1
    str xzr, [x10, x12, lsl #3]
    str xzr, [x11, x12, lsl #3]
    cbnz x12, 1b
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    orr x9, x9, #0x60000000000000
    orr x9, x9, #0x700
    orr x9, x9, #3
2:  str x9, [x10], #8
    add x9, x9, #4096
    subs x8, x8, #1
    b.ne 2b
    dsb ishst
    isb
.LprogramMapped:
    FUMA_READ_EXTENSION w13
#ifdef FUMA_TEST_PROGRAM_MAPPING
    // При запасе в одну страницу ожидаем сдвиг всего кадра на 4096 байт.
    mov x10, x22
    lsr x11, x13, #12
    add x11, x11, #2
1:  at s1e1r, x10
    isb
    mrs x12, par_el1
    tbnz x12, #0, .LbadBankGrant
    and x12, x12, #0xfffffffff000
    add x10, x10, #4096
    cmp x12, x10
    b.ne .LbadBankGrant
    subs x11, x11, #1
    b.ne 1b
    at s1e1r, x10
    isb
    mrs x12, par_el1
    tbz x12, #0, .LbadBankGrant
#endif
    adr x0, .Lsector
    add x0, x0, #4096
#else
    FUMA_READ_EXTENSION w13
#endif
    mov x1, x22
    mov x2, #256
    bl .LpageCopyChunks
#ifndef FUMA_SEED_PROGRAM
    // Пропускаем резервные секторы кода и зазор до следующей страницы.
    add x0, x0, #4096
#endif
    mov x2, #256
    bl .LpageCopyChunks
    // Сектора 0…2047 принадлежат прежним журналам и каталогам.
    adr x10, .Lrequest
    mov x11, #2048
    str x11, [x10, #8]
    adr x10, .Ldesc
#ifdef FUMA_AUTO_ADVANCE
    ldr x11, .LprogramPA
    add x11, x11, #8192
#else
    add x11, x22, #8192
#endif
    str x11, [x10, #16]
    str w13, [x10, #24]
    add w13, w13, #1
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    mov x9, x27
    mov x16, x28
    bl .LsubmitBlock
    cbnz w0, .Lfailure
    dsb sy
#ifdef FUMA_SEED_PROGRAM
    mov w24, wzr
    add x9, x22, #8192
    FUMA_READ_EXTENSION w10
    lsr x10, x10, #3
    adrp x11, .LseedExtension
    add x11, x11, :lo12:.LseedExtension
    mov w14, #32
    bl .LseedPart
    adrp x0, .LseedExtension
    add x0, x0, :lo12:.LseedExtension
    add x1, x22, #8192
    FUMA_READ_EXTENSION w2
    lsr x2, x2, #4
    bl .LpageCopyChunks
    mov w23, w24
#endif
    mov x0, x22
    FUMA_READ_EXTENSION w1
    add w1, w1, #8192
    bl .Lcrc32Bytes
    adrp x10, .LgroupSize
    ldrb w10, [x10, :lo12:.LgroupSize]
    cmp w10, #16
    b.eq 1f
    cmp w10, #32
    b.ne .Lfailure
    ldr w9, =FUMA_PROGRAM_CRC
    b 2f
1:  ldr w9, =FUMA_DEEP_CRC
2:  cmp w0, w9
#if defined(FUMA_FETCH_SECTOR) && defined(FUMA_CYCLE_DIAGNOSTICS)
    b.eq 3f
    mov w0, #34 // Контрольная сумма кадра программы не совпала.
    b .LchoiceFault
3:
#else
    b.ne .Lfailure
#endif
    adr x9, .LverifiedCRC
    stp w0, w0, [x9]
    // Снимок памяти начинается с сектора 32. Принимаем первый каталог.
    mov x16, x21 // До .LprepareEvaluator стек ещё не назначен.
    adr x21, .Lsector + 32 * 512
    add x0, x21, #512
    ldr w9, [x0]
    cbnz w9, 3f
    mov x9, x0
    mov x10, #128
    bl .LrequireBlank
#ifdef FUMA_AUTO_SEED
    // Пустой диск. Все три исходные страницы нулевые и имеют одну CRC.
    mov x9, x21
    mov x10, #2048
    bl .LrequireBlank
    add x0, x21, #4096
    mov w1, #4096
    bl .Lcrc32Bytes
    add x15, x21, #512
    mov w9, #1
    mov w10, #24
    stp w9, w10, [x15]
    stp w0, w0, [x15, #8]
    str w0, [x15, #16]
    mov x0, x15
    mov w1, #508
    bl .Lcrc32Bytes
    str w0, [x15, #508]
    adr x9, .LpublishFirst
    mov w10, #1
    str w10, [x9]
    mov x0, x15
    mov w9, #1
#else
    b 4f
#endif
3:  cmp w9, #1
    b.ne .LinvalidFirstCatalog
    bl .LpageCatalog
    cmp w0, #1
    b.ne .LinvalidFirstCatalog
    // Не включаем собственную CRC каталога в продолжение CRC программы.
    add x0, x21, #512
    mov w1, #508
    ldr w4, .LverifiedCRC
    mvn w4, w4
    bl .Lcrc32Continue
    adr x9, .LverifiedCRC
    stp w0, w0, [x9]
    add x0, x21, #1024
    ldr w9, [x0]
    cbnz w9, 6f
    mov x9, x0
    mov x10, #64
    bl .LrequireBlank
    b 4f
6:  cmp w9, #2
    b.ne .Lfailure
    bl .LpageCatalog
    cmp w0, #2
    b.ne .Lfailure
4:  mov x21, x16
    adr x9, .Lavail
    ldrh w9, [x9, #2]
#ifdef FUMA_AUTO_ADVANCE
    ldr w10, .LexpectedRead
    add w10, w10, #1
    cmp w9, w10
#else
    cmp w9, #2
#endif
    b.ne .Lfailure
#ifdef FUMA_SEED_PROGRAM
    // До первой записи проверяем весь префикс и пустоту хвоста.
    mov w24, wzr
    adr x9, .Lsector + 8 * 512
    mov x10, #512
    mov x11, x22
    mov w14, #1
    bl .LseedPart
#ifdef FUMA_AUTO_SEED
    adr x9, .Lsector + 24 * 512
    mov x10, #512
    add x11, x22, #4096
    mov w14, #2
    bl .LseedPart
    ldr w9, .LpublishFirst
    cbnz w9, 1f
    orr w24, w24, #4
1:  adr x9, .Lsector + 21 * 512
    mov x10, #192
    adr x11, .LcopySeed
    mov w14, #8
    bl .LseedPart
    // Биты присутствия в порядке чтения: страницы, каталог, программы копий.
    add w9, w24, #1
    tst w24, w9
    mov w14, #32
    b.ne .LseedRejected
#ifdef FUMA_EXPECT_SEED_REJECTION
    // Контроль отказа никогда не начинает установку.
    b .Lfailure
#endif
#endif
    orr w24, w24, w23
    mov w26, #2
    tbnz w24, #0, 1f
    mov x0, #8
    mov x1, x22
    mov w2, #4096
    bl .LpageWrite
    add w26, w26, #2
1:  tbnz w24, #1, 2f
    mov x0, #24
    add x1, x22, #4096
    mov w2, #4096
    bl .LpageWrite
    add w26, w26, #2
2:  tbnz w24, #5, 5f
    mov x0, #2048
    add x1, x22, #8192
    FUMA_READ_EXTENSION w2
    bl .LpageWrite
    add w26, w26, #2
5:
#ifdef FUMA_AUTO_SEED
    tbnz w24, #2, 3f
    mov x0, #33
    adr x1, .Lsector + 33 * 512
    mov w2, #512
    bl .LpageWrite
    add w26, w26, #2
3:  tbnz w24, #3, 4f
    adr x0, .LcopySeed
    adr x1, .Lsector + 21 * 512
    mov x2, #96
    bl .LpageCopyChunks
    mov x0, #21
    adr x1, .Lsector + 21 * 512
    mov w2, #1536
    bl .LpageWrite
    add w26, w26, #2
4:
#endif
    adr x9, .Lavail
    ldrh w9, [x9, #2]
    cmp w9, w26
    b.ne .Lfailure
#endif
#ifndef FUMA_AUTO_ADVANCE
    adr x9, .LcycleIO
    stp x27, x28, [x9]
    mrs x10, SCTLR_EL1
    str x10, [x9, #16]
#endif
#endif
#ifdef FUMA_AUTO_ADVANCE
    // Проверяем очередную тройку кадров до первого доступа.
    adrp x1, image_end
    add x1, x1, :lo12:image_end
    ldr w9, .LcodeBank
    adds x1, x1, x9
    b.cs .Lfailure
    adds x2, x1, #FUMA_VERSION_BYTES
    b.cs .Lfailure
    sub x9, x2, #1
    adr x10, .Limage
    lsr x10, x10, #30
    cmp x10, x9, lsr #30
    b.ne .Lfailure
    adrp x9, stack_end
    add x9, x9, :lo12:stack_end
    mov sp, x9
    bl .LcheckFrameBank
    cbz w0, .LbadBankGrant
#endif
#ifndef FUMA_AUTO_ADVANCE
    bl .LprepareEvaluator
#endif
#ifdef FUMA_AUTO_ADVANCE
    // Среда задаёт начальную выдачу и предел делегирования на загрузку.
    ldr w9, .LbankCount
    cbnz w9, .LgrantReady
    adr x9, .LgrantSector
    ldr w10, [x9]
    ldr w11, =0x314b4e42 // BNK1
    cmp w10, w11
    b.eq .LfixedBankGrant
    mov x11, #6
    ldr w12, =0x324b4e42 // BNK2
    cmp w10, w12
    b.eq .LvariableBankGrant
#ifdef FUMA_CYCLE_DIAGNOSTICS
    ldr w12, =0x344b4e42 // BNK4 разрешает запрос второго окна у VZ.
    cmp w10, w12
    b.ne 1f
    adr x12, .LaskHistory
    mov w13, #1
    str w13, [x12]
    b .LvariableBankGrant
1:
#endif
    ldr w12, =0x354b4e42
    cmp w10, w12
    b.ne 2f
    mov x11, #12
    b .LvariableBankGrant
2:  ldr w12, =0x334b4e42 // BNK3 добавляет число окон истории (u8).
    cmp w10, w12
    b.ne .LbadBankGrant
    ldrb w12, [x9, #6]
    cbz w12, .LbadBankGrant
    // Ниже 1120 находятся программы TRF. Окно содержит семь секторов.
    cmp w12, #((2047 - 1120) / 7)
    b.hi .LbadBankGrant
    lsl w11, w12, #3
    sub w12, w11, w12
    adr x11, .LdecisionLimit
    str w12, [x11]
    mov x11, #7
.LvariableBankGrant:
    ldrb w13, [x9, #5]
    sub w13, w13, #'1'
    cmp w13, #FUMA_CODE_BANKS
    b.hs .LbadBankGrant
    b .LinitialBankGrant
.LfixedBankGrant:
    ldrb w13, [x9, #4]
    sub w13, w13, #'1'
    mov x11, #5
.LinitialBankGrant:
    ldrb w10, [x9, #4]
    sub w10, w10, #'1'
    cmp w10, #FUMA_CODE_BANKS
    b.hs .LbadBankGrant
    cmp w10, w13
    b.hi .LbadBankGrant
.LgrantPadding:
    ldrb w12, [x9, x11]
    cbnz w12, .LbadBankGrant
    add x11, x11, #1
    cmp x11, #512
    b.lo .LgrantPadding
    add w10, w10, #1
    add w13, w13, #1
    adr x9, .LbankLimit
    str w13, [x9]
    adr x9, .LbankCount
    str w10, [x9]
#ifdef FUMA_DISK_POLICIES
    // Две записи после TRF4 и до области истории. Читаем один раз за загрузку.
    mov x0, #1114
    adrp x1, .LbankRule
    add x1, x1, :lo12:.LbankRule
    mov w2, #2048
    bl .LreadWindow
    adrp x3, .LbankRule
    add x3, x3, :lo12:.LbankRule
    ldr w2, =0x314b4e42 // BNK1
    bl .LvalidatePolicy
    adrp x3, .LretryRule
    add x3, x3, :lo12:.LretryRule
    ldr w2, =0x31595452 // RTY1
    bl .LvalidatePolicy
#endif
    b .LgrantReady
.LbadBankGrant:
    mov w0, #31
    b .LchoiceFault
.LgrantReady:
    // После включения MMU тройка кадров получает одного владельца до выключения.
    bl .LownerSlot
#ifdef FUMA_TEST_BANK_OWNER
    cbz w10, 1f
    mov w12, #2
    bl .LclaimBank
    cbnz w0, .Lfailure
1:
#endif
    mov w12, #1
    bl .LclaimBank
#ifdef FUMA_TEST_BANK_OWNER
    cbz w10, 2f
    cmp w0, #2
    b.ne .Lfailure
    ldar w13, [x9]
    cmp w13, #2
    b.ne .Lfailure
2:
#endif
    cbnz w0, .LbadBankGrant
#endif
#if defined(FUMA_CYCLE_DISK) && !defined(FUMA_SEED_PROGRAM)
    .if FUMA_SLOT_SIZE > 256 || FUMA_CHOICE_SIZE > 256
    .error "Граф выбора не помещается в сектор"
    .endif
    // Граф получает число оборванных префиксов. Проверяем границы
    // независимо по разметке диска до обращения к выбранному сектору.
    mov w21, wzr
.LreserveNext:
    adrp x0, .Lreserve
    add x0, x0, :lo12:.Lreserve
    mov x1, #FUMA_RESERVE_SIZE
    bl .LreserveDecision
    cmp w21, #3
#if defined(FUMA_PROBE_RESERVE) || defined(FUMA_CYCLE_DIAGNOSTICS)
    b.lo 1f
    b.ne .Lfailure
    cmp w0, #99
    b.ne .Lfailure
    bl .LemptySecond
#ifdef FUMA_PROBE_RESERVE
    b .Lstop
#else
    bl .LrestoreConsoleIO
    mov x6, #1
    b .LdispatchTx
#endif
1:
#else
    b.hs .Lfailure
#endif
    add w9, w21, #18
    mov w10, #112
    cmp w21, #2
    csel w9, w10, w9, eq
    cmp w0, w9
    b.ne .Lfailure
    adr x10, .LpolicyBank
    str w0, [x10]
    adr x9, .Lsector
    add x9, x9, x0, lsl #9
    ldrb w10, [x9, #(255 + FUMA_CHOICE_SIZE)]
    cbnz w10, 4f
    ldrb w10, [x9]
    cbz w10, 7f
    add w21, w21, #1
    b .LreserveNext
7:
#ifdef FUMA_PROBE_RESERVE
    b .Lfailure
#endif
    mov x10, #64
    bl .LrequireBlank
    cbnz w21, 8f
    mov x10, #64
    bl .LrequireBlank
    b 5f
8:
    // До первой публикации программы второго поколения его журнал пуст.
    bl .LemptySecond
    b 5f
4:
#ifdef FUMA_PROBE_RESERVE
    b .Lfailure
#endif
    bl .LtestPolicy
5:  adr x9, .Lsector + 34 * 512
    ldr w9, [x9]
    cbz w9, 6f
    bl .LbindCatalog
6:  // Каталоги 3–7 переносят ту же страницу кода. Ссылка на CRC
    // предыдущего каталога хранится по смещению 20.
    adr x21, .Lsector + 32 * 512
    ldr w16, [x21, #1024]
    mov w9, #3
.LnextCatalog:
    add x0, x21, x9, lsl #9
    ldr w10, [x0]
    cbz w10, .LcatalogTail
    add w11, w16, #1
    cmp w11, w9
    b.ne .Lfailure
    ldur w11, [x0, #-4]
    ldr w10, [x0, #20]
    cmp w10, w11
    b.ne .Lfailure
    ldr w10, [x0, #16]
    ldr w11, [x21, #1040]
    cmp w10, w11
    b.ne .Lfailure
    bl .LpageCatalog
    cbz w0, .Lfailure
    mov w16, w0
    add w9, w0, #1
    cmp w9, #8
    b.lo .LnextCatalog
    b .LchooseCatalog
.LcatalogTail:
    mov x10, #8
    sub x10, x10, x9
    lsl x10, x10, #6
    mov x9, x0
    bl .LrequireBlank
.LchooseCatalog:
    mov w21, w16
    mov w12, w16
    adr x9, .Lsector + 7 * 512
    ldr w8, [x9, #8]
    cmp w8, #64
    cset w8, eq
    adrp x0, .Lselector
    add x0, x0, :lo12:.Lselector
    mov x1, #FUMA_SELECTOR_SIZE
    bl .LnumericPair
    cbz w0, 7f
    cmp w21, #2
    b.lo .Lfailure
    adr x9, .Lsector + 32 * 512
    add x9, x9, x21, lsl #9
    ldr w10, [x9, #4]
    cmp w0, w10
    b.ne .Lfailure
    add w0, w0, #32
    adr x9, .LcodeSector
    str w0, [x9]
7:
#ifdef FUMA_TEST_LAST_CATALOG
    ldr w9, .LcodeSector
    cmp w9, #104
    b.ne .Lfailure
    // Портим только старые копии в RAM после проверки цепочки.
    adr x9, .Lsector + 64 * 512
    mov w10, #5
1:  str xzr, [x9]
    add x9, x9, #4096
    subs w10, w10, #1
    b.ne 1b
#endif
    // Два сектора данных и два корня. До исполнения проверяем весь префикс.
    mov x24, #32
1:  adr x14, .Lsector
    sub x15, x24, #32
    add x14, x14, x15, lsl #4
    add x15, x14, #8192
    mov x16, #512
5:  subs x16, x16, #8
    ldr x10, [x15, x16]
    cbnz x10, 6f
    b.ne 5b
    b 7f
6:  bl .LmatchPrefix
    mov x0, x15
    mov x1, x14
    mov x2, #32
    bl .LpageCopyChunks
    bl .LcycleRoot
    b .LdataPresent
7:  ldr w9, .LcodeSector
    cbz w9, 9f
    // Восполняем только полностью пустую копию в RAM до сверки корней.
    mov x10, #512
8:  subs x10, x10, #8
    ldr x11, [x14, x10]
    cbnz x11, 9f
    b.ne 8b
    add x0, x14, x9, lsl #9
    mov x1, x14
    mov x2, #32
    bl .LpageCopyChunks
9:  bl .LcycleRoot
    sub x9, x1, #1024
    ldr x10, [x9]
    cbz x10, 8f
    ldr x10, [x1, #1024]
    cmp x10, x2
    b.eq .LdataPresent
    // Отложить фрагмент в свободном буфере RAM до сверки пересчёта.
    adr x10, .Lfragment
    str x24, [x10]
    mov x0, x9
    add x1, x9, #8192
    mov x2, #32
    bl .LpageCopyChunks
    mov x10, #512
5:  subs x10, x10, #8
    str xzr, [x9, x10]
    b.ne 5b
    bl .LcycleRoot
8:  sub x9, x1, #1024
    ldr x10, [x9]
    cbnz x10, .LdataPresent
    // Пустой сектор допустим только без корня и квитанции.
    mov x19, #-1024
    bl .LcheckRecord
    cbnz x10, .Lfailure
    mov x19, #0
    bl .LcheckRecord
    cbnz x10, .Lfailure
    mov x19, #2048
    bl .LcheckRecord
    cbnz x10, .Lfailure
    ldr x10, [x1, #1024]
    cbnz x10, .LintentOnly
    cmp x24, #32
    b.ne 9f
    // Обе страницы уже проверены. До первого намерения журнал должен быть пуст.
    // Отложенный фрагмент мог скрыть занятые байты основного сектора.
    ldr x10, .Lfragment
    cbnz x10, .Lfailure
    adr x9, .Lsector
    mov x10, #512
    bl .LrequireBlank
9:  bl .LemptySecond
    b 3f
.LintentOnly:
    cmp x24, #32
    b.ne 8f
    bl .LemptySecond
8:  mov w21, #4
    b .LdecideRecovery
.LdataPresent:
    // Сначала проверяем намерение, затем корень и квитанцию.
    mov x19, #1024
    bl .LcheckRecord
    cbz x10, .Lfailure
    mov x19, #0
    bl .LcheckRecord
    mov x20, x10
    mov x19, #2048
    bl .LcheckRecord
    ldr w9, .LcodeSector
    cbz w9, 9f
    cbz w20, .Lfailure
    cbz x10, .Lfailure
9:  // Бит 0 — корень, бит 1 — квитанция. Граф выбирает число записей.
    orr w21, w20, w10, lsl #1
.LdecideRecovery:
    adrp x0, .Lrecovery
    add x0, x0, :lo12:.Lrecovery
    mov x1, #FUMA_RECOVERY_SIZE
    bl .Ldecision
    mov w20, w0
    cmp w21, #4
    b.ne 8f
    cmp w20, #3
    b.ne .Lfailure
    adr x9, .LpendingCount
    str w24, [x9]
    b 3f
8:  cmp w20, #2
    b.hi .Lfailure
    // Защита опубликованных секторов от неверного решения графа.
    cbz w20, 7f
    add w9, w20, w21
    cmp w9, #2
    b.ne .Lfailure
    b .LresumePublication
7:  cmp w21, #3
    b.ne .Lfailure
    cmp x24, #64
    b.eq 3f
    mov x24, #64
    b 1b
3:
#endif
#if defined(FUMA_OPTIMIZER) || defined(FUMA_TRANSLATOR_RECORD)
#ifdef FUMA_TRANSLATOR_RECORD
    adr x9, .Lsector + 116 * 512
    mov x10, #512
    bl .LchoiceNonzero
    // Два входа строят программу, третий включает проверку сохранённой.
    mov x20, #0
    cbnz w11, .LreadCandidate
    // При пустой странице признак отказа ведёт только к проверке записи.
    // Исходную программу выбираем после проверки корня, CRC и зеркала.
    adr x9, .Lsector + 113 * 512
    ldr w9, [x9, #20]
    cmp w9, #1
    b.eq .LcheckPublication
#ifdef FUMA_NO_REOPTIMIZE
    b .Lfailure
#else
    b .LprepareRule
#endif
.LreadCandidate:
    adr x19, .Lsector + 116 * 512
1:  ldrb w9, [x19, x20]
    cbz w9, 2f
    add x20, x20, #1
    cmp x20, #FUMA_TRANSLATOR_SIZE
    b.lo 1b
    b .LcheckPublication
2:  cbz x20, .LcheckPublication
.LprepareRule:
    adrp x21, eval_buffer
    add x21, x21, :lo12:eval_buffer
    // FUMA выводит правило из проверенного исходного транслятора.
    adr x0, .LderiveRule
    mov x1, #(.LderiveRuleEnd - .LderiveRule)
    adrp x2, .Ltranslator
    add x2, x2, :lo12:.Ltranslator
    mov x3, #FUMA_TRANSLATOR_SIZE
    add x6, x21, #1
    mov x7, #4096
    bl .LevaluateSized
    cmp x0, #1
    b.ls .Lfailure
    cmp x0, #4096
    b.hi .Lfailure
    mov w9, #'['
    strb w9, [x21]
    add x22, x0, #2
    add x0, x21, x22
    mov w9, #','
    strb w9, [x0, #-1]
    adrp x1, .Ltranslator
    add x1, x1, :lo12:.Ltranslator
    mov x2, #FUMA_TRANSLATOR_SIZE
    bl memcpy
    add x0, x21, #FUMA_TRANSLATOR_SIZE
    add x0, x0, x22
    sub x3, x0, x21
    cbz x20, .LcloseRule
    mov w9, #','
    strb w9, [x0], #1
    mov x1, x19
    mov x2, x20
    bl memcpy
    add x3, x20, #FUMA_TRANSLATOR_SIZE
    add x3, x3, x22
    add x3, x3, #1
.LcloseRule:
    mov w9, #']'
    strb w9, [x21, x3]
    add x3, x3, #1
    mov x2, x21
    adr x0, .LpageCheck
    mov x1, #(.LpageCheckEnd - .LpageCheck)
    adrp x6, .Lcompact
    add x6, x6, :lo12:.Lcompact
    mov x7, #FUMA_TRANSLATOR_SIZE
    bl .LevaluateSized
    cbz x20, .LcheckGenerated
    cmp x0, x20
    b.ne .LcheckPublication
    cmp x0, #1
    b.ls .LcheckPublication
    b .LrememberSize
#else
#ifdef FUMA_SUB_DISK
    // Последний байт записи отличает публикацию от оборванного префикса.
    mov x24, #1
    mov w8, w24
    bl .LsubSector
    mov x19, x0
#ifdef FUMA_NO_REOPTIMIZE
    mov w23, #2
#else
    mov w23, #0
#endif
    bl .LselectSub
    cmp w0, #1
    b.eq .LbuildSub
    tst w23, #1
    b.eq .Lfailure
    adrp x0, .Lcompact
    add x0, x0, :lo12:.Lcompact
    add x1, x19, #512
    mov x2, #4096
    bl memcpy
    ldr w0, [x19, #4]
    b .LcheckGenerated
.LbuildSub:
    cbnz w23, .Lfailure
#ifdef FUMA_NO_REOPTIMIZE
    b .Lfailure
#endif
#endif
#ifndef FUMA_NO_REOPTIMIZE
    // Отдельный буфер сохраняет исходную программу и кандидата до конца опыта.
    adrp x0, .Loptimizer
    add x0, x0, :lo12:.Loptimizer
    mov x1, #(.LoptimizerEnd - .Loptimizer)
    adrp x2, .Ltranslator
    add x2, x2, :lo12:.Ltranslator
    mov x3, #(.LtranslatorEnd - .Ltranslator)
    adrp x6, .Lcompact
    add x6, x6, :lo12:.Lcompact
    mov x7, #(.LtranslatorEnd - .Ltranslator)
    bl .LevaluateSized
#endif
#endif
.LcheckGenerated:
#ifdef FUMA_SUB_DISK
    cmp x0, #1
    b.ls .LsubLengthFault
    cmp x0, #(.LtranslatorEnd - .Ltranslator)
    b.lo .LrememberSize
.LsubLengthFault:
    orr w23, w23, #8
    bl .LsubDecision
    b .Lfailure
#else
    cmp x0, #1
    b.ls .Lfailure
    cmp x0, #(.LtranslatorEnd - .Ltranslator)
    b.hs .Lfailure
#endif
.LrememberSize:
#ifdef FUMA_SUB_DISK
    mov x21, x0
    adrp x20, .Lcompact
    add x20, x20, :lo12:.Lcompact
.LvalidateSub:
    // JSON не содержит нулевых байтов. Проверяем длину и дополнение.
    mov x9, #0
1:  ldrb w10, [x20, x9]
    cmp x9, x21
    cset w11, lo
    cmp w10, #0
    cset w10, ne
    cmp w10, w11
    b.eq 6f
    mov w12, #8
    cmp x9, x21
    csel w10, wzr, w10, eq
    lsl w12, w12, w10
    orr w23, w23, w12
6:  add x9, x9, #1
    cmp x9, #4096
    b.lo 1b
    mov x0, x20
    mov w1, #4096
    bl .Lcrc32Bytes
    adr x22, .LsubRecord
    str w21, [x22, #4]
    str w0, [x22, #8]
    adr x9, .Lsector + 3 * 512
    ldp x10, x11, [x9]
    stp x10, x11, [x22, #16]
    ldrb w9, [x19, #511]
    cbz w9, 2f
    ldr w9, [x19, #8]
    ldr w10, [x22, #8]
    cmp w9, w10
    cset w9, ne
    orr w23, w23, w9, lsl #5
    mov x0, x19
    mov x1, x22
    mov x2, #512
    bl memcmp
    cmp w0, #0
    cset w9, ne
    orr w23, w23, w9, lsl #6
    b 5f
2:  // До любой записи сравниваем и страницу, и запись публикации.
    add x14, x19, #512
    mov x15, x20
    mov x16, #4096
    bl .LsubPrefix
    adrp x9, .LsubOffset
    str x17, [x9, :lo12:.LsubOffset]
    // Публикуем ровно ту страницу, чей префикс проверили.
    adr x9, .LsubPending
    adr x10, .Lsector
    sub x10, x19, x10
    lsr x10, x10, #9
#ifdef FUMA_SUB_CHILD
    // При потоковом чтении адрес окна отличается от сектора публикации.
    cmp x24, #3
    csel x10, x26, x10, hs
#endif
    stp x10, x20, [x9]
    mov x14, x19
    mov x15, x22
    mov x16, #512
    bl .LsubPrefix
    b 5f
.LsubPrefix:
    mov x17, #0
3:  ldrb w9, [x14, x17]
    ldrb w10, [x15, x17]
    cmp w9, w10
    b.ne 4f
    add x17, x17, #1
    cmp x17, x16
    b.lo 3b
    ret
4:  sub x16, x16, #1
    ldrb w9, [x14, x16]
    cmp w9, #0
    cset w9, ne
    orr w23, w23, w9, lsl #7
    cmp x16, x17
    b.hi 4b
    ret
.LsubSector:
    sub sp, sp, #32
    stp x8, x30, [sp, #16]
    bl .Lformat
    adr x0, .LsectorPolicy
    mov x1, #(.LsectorPolicyEnd - .LsectorPolicy)
    bl .LrunGraph
    mov x13, #3
    bl .LparseDecision
    ldp x8, x30, [sp, #16]
    add sp, sp, #32
    // Заголовок и восемь секторов данных должны целиком попасть в окно.
    cmp w0, #127
    b.lo .LbadSubSector
    add w9, w0, #1
    tst w9, #7
    b.ne .LbadSubSector
#ifdef FUMA_SUB_CHILD
#ifdef FUMA_SUB_STEP
    // Из окон, пересекающих 152–186, разрешены только два промежутка между частями правила.
    cmp w0, #143
    b.ls 8f
    cmp w0, #186
    b.hi 8f
    cmp w0, #159
    b.eq 8f
    cmp w0, #175
    b.ne .LbadSubSector
8:
#endif
    cmp w8, #2
    b.hi .LstreamSector
#endif
    cmp w0, #(FUMA_CYCLE_READ_BYTES / 512 - 9)
    b.hi .LbadSubSector
    adr x9, .Lsector
    add x0, x9, x0, lsl #9
    ret
.LbadSubSector:
    mov w23, #8
    bl .LsubDecision
    b .Lfailure
.LselectSub:
    // Бит 1 сообщает графу FUMA об отсутствии построителя поколения.
    ldrb w9, [x19, #511]
    cmp w9, #0xa5
    cset w10, eq
    orr w23, w23, w10
    ccmp w9, #0, #4, ne
    cset w10, ne
    orr w23, w23, w10, lsl #2
.LsubDecision:
    sub sp, sp, #32
    stp x23, x30, [sp, #16]
    mov w8, w23
    bl .Lformat
    adr x0, .LsubPolicy
    mov x1, #(.LsubPolicyEnd - .LsubPolicy)
    bl .LrunGraph
    mov x13, #1
    bl .LparseDecision
    ldp x23, x30, [sp, #16]
    add sp, sp, #32
    cmp w0, #21
    b.hs .LchoiceFault
    tst w23, #0xfc
    b.ne .Lfailure
    and w9, w23, #1
    add w9, w9, #1
    cmp w0, w9
    b.ne .Lfailure
    ret
5:  bl .LsubDecision
#ifdef FUMA_SUB_CHILD
    adrp x9, .LsubCandidate
    add x9, x9, :lo12:.LsubCandidate
    cmp x20, x9
    b.eq .LchildReady
    // Новое поколение строим только от опубликованного родителя.
    cmp w0, #1
    b.eq .LrememberParent
    mov x24, #2
    mov w8, w24
    bl .LsubSector
    add x9, x19, #4096
    cmp x0, x9
    b.ls .LbadSubSector
    mov x19, x0
    adr x9, .Lsector
    sub x26, x19, x9
    lsr x26, x26, #9
    // Заголовок потомка хранит длину и CRC проверенного родителя.
    ldr x10, [x22, #4]
    str x10, [x22, #32]
    mov w10, #50
    strb w10, [x22, #3]
#endif
.LrememberParent:
    mov x0, x21
#endif
    adrp x9, .LcompactSize
    str x0, [x9, :lo12:.LcompactSize]
#ifdef FUMA_SUB_CHILD
    adr x9, .LsubPending
    ldr x9, [x9]
    cbnz x9, .LnewChoice
#ifdef FUMA_SUB_EVOLVE
    mov w23, #0
#else
    mov w23, #2
#endif
    bl .LselectSub
    cmp w0, #2
    b.eq .LloadChild
#if defined(FUMA_SUB_EVOLVE) && !defined(FUMA_SUB_DISK_ONLY)
    // Исходная страница остаётся доступной для отката.
    adr x0, .LsubOptimizer
    mov x1, #(.LsubOptimizerEnd - .LsubOptimizer)
    adrp x2, .Lcompact
    add x2, x2, :lo12:.Lcompact
    mov x3, x21
    adrp x6, .LsubCandidate
    add x6, x6, :lo12:.LsubCandidate
    mov x7, x21
    bl .LevaluateSized
    b .LcheckChild
#else
    b .Lfailure
#endif
.LloadChild:
#ifdef FUMA_AUTO_ADVANCE
    // До первой публикации кэш свободен. Удерживаем проверенного родителя.
    ldr x9, .LlastPublished
    cbnz x9, .LcopyChild
    cmp x24, #3
    b.lo .LcopyChild
    adr x9, .LparentLength
    str x21, [x9]
    adrp x0, .LverifiedPage
    add x0, x0, :lo12:.LverifiedPage
    mov x1, x20
    mov x2, #4096
    bl memcpy
.LcopyChild:
#endif
    adrp x0, .LsubCandidate
    add x0, x0, :lo12:.LsubCandidate
    add x1, x19, #512
    mov x2, #4096
    bl memcpy
    ldr w0, [x19, #4]
.LcheckChild:
    cmp x0, #1
    b.ls .Lfailure
    cmp x0, x21
    b.hs .Lfailure
    mov x21, x0
    adrp x20, .LsubCandidate
    add x20, x20, :lo12:.LsubCandidate
    b .LvalidateSub
.LchildReady:
#ifdef FUMA_AUTO_ADVANCE
    // Следующее окно затрёт заголовок. Сохраняем идентификаторы обеих версий.
    cmp w0, #2
    b.ne .LchildSize
    adr x0, .LdecisionHeader
    mov x1, x19
    mov x2, #512
    bl memcpy
    mov w0, #2
.LchildSize:
#endif
    adrp x9, .LsubCandidateSize
    str x21, [x9, :lo12:.LsubCandidateSize]
    cmp w0, #1
    b.eq .LnewChoice
    cmp x24, #120
    b.hs .LnewChoice
    add x24, x24, #1
    mov w8, w24
    bl .LsubSector
#ifdef FUMA_SUB_STEP
    cmp x24, #3
    b.ne 6f
    bl .LreadStep
#ifdef FUMA_RULE_BRANCH
    // Общий префикс заканчивается на SUB2 и STP1.
    ldrb w9, [x19, #511]
    cmp w9, #0xa5
    cset w12, eq
    adr x9, .LstepHeader
    ldrb w8, [x9, #3]
    cmp w8, #50
    cset w8, eq
    adr x0, .LbranchPolicy
    mov x1, #(.LbranchPolicyEnd - .LbranchPolicy)
    bl .LnumericPair
    cbz w0, 6f
    cmp w0, #512
    b.ne .LbadSubSector
    adr x9, .LbranchOffset
    str x0, [x9]
    add x26, x26, x0
    mov x0, x26
    mov x1, x19
    mov w2, #4608
    bl .LreadWindow
    // Повторно проверяем STP1 с заголовком шага этой ветки.
    adr x9, .LstepHeader
    mov w10, #49
    strb w10, [x9, #3]
    str wzr, [x9, #20]
    bl .LreadStep
#endif
6:  // Граф шага может восстановить неопубликованную страницу от родителя.
    mov w23, #0
    b 3f
.LcheckStableSlot:
#endif
    // Без следующего шага только пустая запись завершает цепочку.
    mov x9, #4608
1:  sub x9, x9, #8
    ldr x10, [x19, x9]
    cbnz x10, 2f
    cbnz x9, 1b
    b .LnewChoice
2:  mov w23, #2
3:  bl .LselectSub
    ldr x10, [x22, #4]
    str x10, [x22, #32]
    mov w10, #78
    strb w10, [x22, #3]
    str w24, [x22, #12]
#ifdef FUMA_SUB_STEP
    cmp w0, #2
    b.eq .LloadChild
    adr x9, .LstepHeader
    ldr w1, [x9, #4]
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #8192
#ifdef FUMA_SUB_DISK_ONLY
    cbz w1, .LbadStep
#if defined(FUMA_SUB_TRIAL) || defined(FUMA_SUB_TRANSFORM)
    // Проверяем замену только до публикации SUB3. STP1 остаётся доступен.
    ldrb w10, [x9, #3]
    cmp w10, #50
    b.eq .LapplyStep
    cmp x24, #3
    b.ne .LapplyStep
#ifdef FUMA_SUB_TRANSFORM
    // STP1 остаётся доступен для повтора. Окно чтения STP2 уже свободно.
#ifdef FUMA_TRANSFORM_PAGE
    // За парой продолжений размещается страница правила и сектор метаданных.
    adrp x25, eval_buffer
    add x25, x25, :lo12:eval_buffer
    add x25, x25, #40960
#ifdef FUMA_SELF_TRANSFORM
    // Пустая страница разрешает самоприменение. Занятую не перезаписываем.
    mov x0, #1040
    add x1, x25, #8192
    mov w2, #3584
    bl .LreadWindow
    mov x0, #1048
    add x1, x25, #8192
    add x1, x1, #3584
    mov w2, #1024
    bl .LreadWindow
    add x6, x25, #8192
    mov x9, #4608
1:  sub x9, x9, #8
    ldr x10, [x6, x9]
    cbnz x10, .LuseSecondRule
    cbnz x9, 1b
#ifdef FUMA_RULE_BRANCH
    adr x9, .LbranchOffset
    ldr x9, [x9]
    cbnz x9, .LrejectReduction
#endif
    adr x9, .LruleVersion
    mov w10, #1
    str w10, [x9]
#endif
    mov x0, #1024
    mov x1, x25
    mov w2, #3584
    bl .LreadWindow
    mov x0, #1032
    add x1, x25, #3584
    mov w2, #1024
    bl .LreadWindow
#ifdef FUMA_SELF_TRANSFORM
    b .LverifyRule
.LuseSecondRule:
    add x25, x25, #8192
    adr x9, .LruleVersion
    mov w10, #2
    str w10, [x9]
.LverifyRule:
#endif
    mov x0, x25
    mov w1, #4104
    bl .Lcrc32Bytes
    ldr w9, [x25, #4104]
    cmp w9, w0
    b.ne .LrejectReduction
    ldr w9, [x25, #4096]
    movz w10, #0x5254
    movk w10, #0x3146, lsl #16
#ifdef FUMA_SELF_TRANSFORM
    adr x11, .LruleVersion
    ldr w11, [x11]
    sub w11, w11, #1
    add w10, w10, w11, lsl #24
#endif
    cmp w9, w10
    b.ne .LrejectReduction
    ldr w1, [x25, #4100]
    sub w9, w1, #2
    cmp w9, #4094
    b.hi .LrejectReduction
    mov x0, x25
#ifdef FUMA_RESULT_RULE
    adr x9, .LresultSector
    ldr x9, [x9]
    cbz x9, .LtransformStep
#ifdef FUMA_DISK_POLICIES
    cmp x9, #1034
    b.eq .LstepSelected
#endif
    cmp x9, #1088
    b.ne .LselfRule
    cmp w11, #3
    b.eq .LstepSelected
    // Для исходника TRF4 загружаем принятый построитель TRF3 в свободное окно.
    cmp w11, #2
    b.eq .LapplyPreviousRule
.LloadPreviousRule:
    sub x25, x25, #20480
    mov x0, #1056
    bl .LreadRulePage
    adr x9, .LruleVersion
    mov w10, #3
    str w10, [x9]
    b .LverifyRule
.LapplyPreviousRule:
    add x25, x25, #20480
    mov x2, x25
    ldr w3, [x25, #4100]
    adr x9, .LruleVersion
    mov w10, #1
    str w10, [x9]
    b .LbuildResultRule
.LselfRule:
    cmp w11, #2
    b.eq .LstepSelected
    mov x2, x0
    mov x3, x1
.LbuildResultRule:
    // Сохраняем прочитанный префикс до сверки с независимым вычислением.
    add x6, x25, #8192
    mov x9, #4608
1:  sub x9, x9, #8
    str xzr, [x6, x9]
    cbnz x9, 1b
    mov x7, #4096
    bl .LevaluateSized
    ldr w9, [x25, #4100]
    cmp x0, x9
    b.hs .LrejectReduction
    cmp x0, #2
    b.lo .LrejectReduction
    sub x14, x25, #8192
    add x25, x25, #8192
    mov x15, x25
    mov x16, #4096
    mov w23, #0
    bl .LsubPrefix
    cbnz w23, .LrejectReduction
    // Не дописываем сектор, если он уже содержит часть несовпавшего блока.
    and x10, x17, #-512
    adr x9, .LresultOffset
    str x10, [x9]
1:  cmp x10, x17
    b.hs 2f
    ldrb w9, [x14, x10]
    cbnz w9, .LrejectReduction
    add x10, x10, #1
    b 1b
2:  str w0, [x25, #4100]
    movz w9, #0x5254
    movk w9, #0x3346, lsl #16
    adr x10, .LresultSector
    ldr x10, [x10]
    cmp x10, #1088
    mov w10, #0x1000000
    csel w10, w10, wzr, eq
    add w9, w9, w10
    str w9, [x25, #4096]
    mov x1, x0
    mov x0, x25
    b .LstepSelected
.LtransformStep:
#endif
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #8192
    adr x9, .LstepHeader
    ldr w3, [x9, #4]
#else
    mov x2, x0
    mov x3, x1
    adr x0, .Ltransform
    ldr x1, =(.LtransformEnd - .Ltransform)
#endif
    add x6, x2, #12288
    mov x7, #8192
    bl .LevaluateSized
    adr x9, .LstepHeader
    ldr w9, [x9, #4]
    cmp x0, x9
    b.hs .LrejectReduction
    cmp x0, #2
    b.lo .LrejectReduction
    adr x9, .LtrialSize
    str x0, [x9]
#ifdef FUMA_SELF_TRANSFORM
    // TRF1(TRF1) должен сократить правило. Не занимаем чужую страницу.
    adr x9, .LruleVersion
    ldr w9, [x9]
    cmp w9, #2
    b.eq .LruleReady
    add x6, x25, #8192
    mov x0, x25
    ldr w1, [x25, #4100]
    mov x2, x0
    mov x3, x1
    mov x7, #4096
    bl .LevaluateSized
    ldr w9, [x25, #4100]
    cmp x0, x9
    b.hs .LrejectReduction
    cmp x0, #2
    b.lo .LrejectReduction
    add x10, x25, #12288
    str w0, [x10, #4]
    movz w9, #0x5254
    movk w9, #0x3246, lsl #16
    str w9, [x10]
    mov x1, x0
    add x0, x25, #8192
    sub x2, x25, #32768
    adr x9, .LstepHeader
    ldr w3, [x9, #4]
    add x6, x25, #16384
    mov x7, #8192
    bl .LevaluateSized
    adr x9, .LtrialSize
    ldr x2, [x9]
    cmp x0, x2
    b.ne .LrejectReduction
    add x0, x25, #16384
    sub x1, x25, #20480
    bl memcmp
    cbnz w0, .LrejectReduction
    adr x9, .LtrialSize
    ldr x0, [x9]
.LruleReady:
#ifdef FUMA_BRANCH_FOLD
    // Дочерняя ветка пробует вторую подстановку после TRF2.
    adr x9, .LbranchOffset
    ldr x9, [x9]
    cbz x9, .LfoldReady
    mov x3, x0
    adr x0, .LfoldRule
    mov x1, #(.LfoldRuleEnd - .LfoldRule)
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #20480
    add x6, x2, #36864
    mov x7, #8192
    bl .LevaluateSized
    adr x9, .LtrialSize
    ldr x10, [x9]
    cmp x0, #2
    b.lo .LkeepTrial
    cmp x0, #8192
    b.hi .LkeepTrial
    stp x26, x27, [sp, #-32]!
    str x28, [sp, #16]
    mov x26, x0
    adrp x27, eval_buffer
    add x27, x27, :lo12:eval_buffer
    add x0, x27, #20480
    mov x1, x10
    add x6, x27, #28672
    bl .LmeasureTrial
    cbz x0, .LskipFold
    mov x28, x0
    add x0, x27, #57344
    mov x1, x26
    add x6, x27, #32768
    bl .LmeasureTrial
    cbz x0, .LskipFold
    cmp w0, w28
    b.ne .LskipFold
    str x0, [sp, #24]
    mov w2, w0
    add x0, x27, #28672
    add x1, x27, #32768
    bl memcmp
    cbnz w0, .LskipFold
    ldr x8, [sp, #24]
    lsr x8, x8, #32
    lsr x12, x28, #32
    adr x0, .LcostPolicy
    mov x1, #(.LcostPolicyEnd - .LcostPolicy)
    bl .LnumericPair
    cmp w0, #1
    b.ne .LskipFold
    // Согласованный результат становится входом следующей пробы.
    stp x20, x21, [sp, #-16]!
    add x20, x27, #28672
    mov w21, w28
    add x0, x27, #20480
    adr x9, .LtrialSize
    ldr x1, [x9]
    add x6, x27, #36864
    bl .LmeasureTrial
    mov x28, x0
    add x0, x27, #57344
    mov x1, x26
    add x6, x27, #32768
    bl .LmeasureTrial
    ldp x20, x21, [sp], #16
    cbz x28, .LskipFold
    cbz x0, .LskipFold
    cmp w0, w28
    b.ne .LskipFold
    mov w2, w0
    add x0, x27, #36864
    add x1, x27, #32768
    bl memcmp
    cbnz w0, .LskipFold
    adr x9, .LtrialSize
    str x26, [x9]
    mov x2, x26
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #20480
    add x1, x0, #36864
    bl memcpy
.LskipFold:
    ldr x28, [sp, #16]
    ldp x26, x27, [sp], #32
    adr x9, .LtrialSize
    ldr x10, [x9]
.LkeepTrial:
    mov x0, x10
.LfoldReady:
#endif
#endif
    mov x1, x0
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #20480
#else
    adr x0, .LtrialStep
    ldr x1, =(.LtrialStepEnd - .LtrialStep)
#endif
#endif
#else
    cbnz w1, 7f
    adr x0, .LsubStep
    ldr x1, =(.LsubStepEnd - .LsubStep)
#ifdef FUMA_SUB_FALLBACK
    adr x9, .Lattempt
    str xzr, [x9]
#endif
7:
#endif
.LapplyStep:
#ifdef FUMA_RESULT_RULE
    // FUMA выбирает страницу по ветке и принятому родителю. Ноль оставляет STP2.
    stp x0, x1, [sp, #-16]!
    adr x9, .LbranchOffset
    ldr w12, [x9]
    sub w8, w24, #1
    adr x0, .LresultRoute
    mov x1, #(.LresultRouteEnd - .LresultRoute)
    bl .LnumericPair
    mov w10, w0
    ldp x0, x1, [sp], #16
    adr x9, .LresultSector
    str xzr, [x9]
#ifdef FUMA_DISK_POLICIES
    // После перезапуска допускаем следующий шаг для восстановленного SUB6.
    cmp w10, #1034
    b.ne .LregularRoute
    cmp x24, #7
    b.ne .LstepSelected
    ldr x11, .LbranchOffset
    cmp x11, #512
    b.ne .LstepSelected
    ldr x11, .LlastPublished
    cbnz x11, .LstepSelected
    stp x0, x1, [sp, #-16]!
    adrp x25, eval_buffer
    add x25, x25, :lo12:eval_buffer
    add x25, x25, #40960
    mov x0, #1034
    mov x1, x25
    mov w2, #3072
    bl .LreadWindow
    mov x0, #1050
    add x1, x25, #3072
    mov w2, #1536
    bl .LreadWindow
    ldp x0, x1, [sp], #16
    ldr w11, [x25, #4096]
    cbz w11, .LstepSelected
    adr x9, .LresultSector
    mov x10, #1034
    str x10, [x9]
    adr x9, .LruleVersion
    mov w10, #5
    str w10, [x9]
    b .LverifyRule
.LregularRoute:
#endif
    cbz w10, .LstepSelected
    // Для TRF3 и TRF4 разрешены только окна правил, без страницы исходника.
    adr x11, .LbranchOffset
    ldr x11, [x11]
    cmp x11, #512
    b.ne .LstepSelected
    cmp w10, #1056
    b.eq 1f
    cmp w10, #1088
    b.ne .LstepSelected
1:  str x10, [x9]
    adrp x25, eval_buffer
    add x25, x25, :lo12:eval_buffer
    add x25, x25, #40960
    mov x0, x10
    bl .LreadRulePage
    // Любой непустой заголовок требует проверки опубликованной версии.
    mov x9, #4608
1:  sub x9, x9, #8
    ldr x10, [x25, x9]
    cbnz x10, .LexistingResultRule
    cmp x9, #4096
    b.hi 1b
    add x25, x25, #8192
    adr x9, .LresultSector
    ldr x0, [x9]
    add x0, x0, #16
    bl .LreadRulePage
    adr x9, .LruleVersion
    mov w10, #1
    str w10, [x9]
    b .LverifyRule
.LexistingResultRule:
    adr x9, .LruleVersion
    adr x10, .LresultSector
    ldr x10, [x10]
    cmp x10, #1088
    mov w10, #3
    cinc w10, w10, eq
    str w10, [x9]
    b .LverifyRule
.LreadRulePage:
    stp x0, x30, [sp, #-16]!
    mov x1, x25
    mov w2, #3584
    bl .LreadWindow
    ldp x0, x30, [sp], #16
    add x0, x0, #8
    add x1, x25, #3584
    mov w2, #1024
    b .LreadWindow
.LstepSelected:
#endif
    mov x2, x20
    mov x3, x21
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #4096
    mov x7, #4096
    bl .LevaluateSized
    bl .LadmitReduction
    cmp w0, #1
    b.eq 4f
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #4096
    // Равная длина ещё не доказывает неподвижную точку.
    mov x0, x20
    mov x2, x21
    bl memcmp
    cbnz w0, .LrejectReduction
    b .LcheckStableSlot
4:  // Пробный выпуск для 65 задействует оба поля аргумента.
    mov w8, #65
    bl .LbuildSum
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #4096
    mov x1, x25
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #512
    bl .Levaluate
    cmp x0, #512
    b.hi .Lfailure
    mov x3, x0
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #512
    adr x0, .LsubRepair
    mov x1, #(.LsubRepairEnd - .LsubRepair)
    bl .LrunGraph
    mov x13, #1
    bl .LparseDecision
    cbz w0, .LkeepSub
    cmp w0, #1
    b.ne .Lfailure
#ifndef FUMA_SUB_DISK_ONLY
    adr x9, .LstepHeader
    ldr w10, [x9, #4]
    cbnz w10, .LkeepSub
    // Исправляем программу шага и заново применяем её к принятому родителю.
    bl .LprepareStep
    mov x1, x0
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #8192
    mov x2, x20
    mov x3, x21
    sub x6, x0, #4096
    mov x7, #4096
    bl .LevaluateSized
    bl .LadmitReduction
    cmp w0, #1
    b.ne .LrejectReduction
#endif
.LkeepSub:
#ifdef FUMA_SUB_RETRY
    // Проверяем временный граф до изменения родителя и заголовка.
    stp x20, x21, [sp, #-32]!
    stp x23, x28, [sp, #16]
    mov x20, xzr
    mov w21, wzr
6:  bl .LpublishVersion
    add w21, w21, #1
    cmp w21, #4096
    b.lo 6b
    ldp x23, x28, [sp, #16]
    ldp x20, x21, [sp], #32
    // STP1 принадлежит переходу от SUB2 к SUB3.
    cmp x24, #3
    b.ne 7f
    adr x9, .Lattempt
    ldr w9, [x9]
#if defined(FUMA_SUB_TRIAL) || defined(FUMA_SUB_TRANSFORM)
    cbnz w9, 7f
    adr x9, .LstepHeader
    ldrb w10, [x9, #3]
    cmp w10, #50
    b.eq 7f
    // До записи STP2 обе версии должны одинаково продолжить новый SUB3.
    // Сразу за пробным шагом собираем пару JSON без копирования.
    ldr w1, [x9, #4]
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #4096
    add x0, x2, #4096
    mov x3, x25
    add x6, x2, #24576
    mov w10, #91
    strb w10, [x6], #1
    mov x7, #4096
    bl .LevaluateSized
    cmp x0, #4096
    b.hi .LrejectReduction
    cmp x0, #2
    b.lo .LrejectReduction
    stp x26, x27, [sp, #-16]!
    mov x26, x0
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #4096
    add x27, x2, #24576
#ifdef FUMA_SUB_TRANSFORM
    add x0, x2, #16384
    adr x1, .LtrialSize
    ldr x1, [x1]
#else
    adr x0, .LtrialStep
    ldr x1, =(.LtrialStepEnd - .LtrialStep)
#endif
    mov x3, x25
    add x26, x26, #2
    add x6, x27, x26
    mov w10, #44
    strb w10, [x6, #-1]
    mov x7, #4096
    bl .LevaluateSized
    mov x2, x27
    add x3, x26, x0
    ldp x26, x27, [sp], #16
    cmp x0, #4096
    b.hi .LrejectReduction
    cmp x0, #2
    b.lo .LrejectReduction
    mov w10, #93
    strb w10, [x2, x3]
    add x3, x3, #1
    adr x0, .Lcontinuation
    mov x1, #(.LcontinuationEnd - .Lcontinuation)
    bl .LrunGraph
    cmp x0, #1
    b.ne .LrejectReduction
    mov x13, #1
    bl .LparseDecision
    cmp w0, #1
    b.ne .LrejectReduction
    stp x25, x30, [sp, #-16]!
    bl .LnextStepHeader
#ifdef FUMA_SUB_TRANSFORM
    adr x10, .LtrialSize
    ldr x2, [x10]
#else
    ldr x2, =(.LtrialStepEnd - .LtrialStep)
#endif
    sub x10, x2, #2
    mov x11, #8190
    cmp x10, x11
    b.hi .Lfailure
    str w2, [x9, #4]
    mov w10, #1
    str w10, [x9, #512]
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #8192
    mov x10, #8192
1:  sub x10, x10, #8
    str xzr, [x0, x10]
    cbnz x10, 1b
#ifdef FUMA_SUB_TRANSFORM
    add x1, x0, #12288
#else
    adr x1, .LtrialStep
#endif
    bl memcpy
#ifdef FUMA_SUB_TRANSFORM
    adr x9, .LstepOffset
    ldr x10, [x9]
    cbz x10, 6f
    // Вычислитель занял буфер пробы. Снова читаем незавершённую запись.
    adrp x25, eval_buffer
    add x25, x25, :lo12:eval_buffer
    add x25, x25, #20480
    bl .LreadSecondStep
    sub x25, x25, #12288
    str x23, [sp, #-16]!
    bl .LcompareStepPrefix
    cbnz w23, .LbadStep
    ldr x23, [sp], #16
    adr x9, .LstepOffset
    str x17, [x9]
6:
#endif
    ldp x25, x30, [sp], #16
#else
    cbz w9, 7f
#endif
#ifdef FUMA_SUB_FALLBACK
    bl .LprepareFallback
#endif
7:
#ifdef FUMA_EXPECT_ROLLBACK
    cmp x24, #3
    b.ne 8f
    adr x9, .Lattempt
    ldr w9, [x9, #4]
    cmp w9, #FUMA_EXPECT_ROLLBACK
    b.ne .Lfailure
8:
#endif
#endif
    mov x0, x25
    // До замены сохраняем последнего принятого родителя в буфере SUB1.
    adrp x9, .LcompactSize
    str x21, [x9, :lo12:.LcompactSize]
    mov x2, x21
    mov x21, x0
    adrp x0, .Lcompact
    add x0, x0, :lo12:.Lcompact
    mov x1, x20
    bl memcpy
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #4096
    mov x2, x21
    mov x0, x20
    bl memcpy
    mov x9, x21
5:  strb wzr, [x20, x9]
    add x9, x9, #1
    cmp x9, #4096
    b.lo 5b
    b .LvalidateSub
#else
    b .LloadChild
#endif

#ifdef FUMA_SUB_STEP
// Промежутки между SUB2–SUB5. Заголовок в последнем секторе.
#ifdef FUMA_SUB_FALLBACK
.LprepareFallback:
    str x30, [sp, #-16]!
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #8192
    adr x1, .Lfallback
    ldr x2, =(.LfallbackEnd - .Lfallback)
    sub x9, x2, #2
    mov x10, #8190
    cmp x9, x10
    b.hi .Lfailure
    bl memcpy
    ldr x0, =(.LfallbackEnd - .Lfallback)
    b .LmarkStep
#endif
#ifndef FUMA_SUB_DISK_ONLY
.LprepareStep:
    str x30, [sp, #-16]!
    adr x0, .LsubFix
    ldr x1, =(.LsubFixEnd - .LsubFix)
    adr x2, .LsubStep
    ldr x3, =(.LsubStepEnd - .LsubStep)
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #8192
    mov x7, #8192
    bl .LevaluateSized
    cmp x0, #1
    b.ls .Lfailure
    cmp x0, #8192
    b.hi .Lfailure
.LmarkStep:
    adr x9, .LstepHeader
    str w0, [x9, #4]
    mov w10, #1
    str w10, [x9, #512]
    ldr x30, [sp], #16
    ret
.LresumeStep:
    // STP1 записывается до SUB3. Занятое окно исключает такой обрыв.
    mov x9, #4608
1:  sub x9, x9, #8
    ldr x10, [x19, x9]
    cbnz x10, .LbadStep
    cbnz x9, 1b
    // Сохраняем исходные байты, включая заголовок, до повторного вычисления.
    add x0, x25, #12288
    mov x9, #8704
2:  sub x9, x9, #8
    ldr x10, [x25, x9]
    str x10, [x0, x9]
    str xzr, [x25, x9]
    cbnz x9, 2b
#ifdef FUMA_SUB_FALLBACK
    bl .LprepareFallback
#else
    bl .LprepareStep
    ldr x9, =(.LsubStepEnd - .LsubStep)
    cmp x0, x9
    b.hs .LbadStep
#endif
    bl .LcompareStepPrefix
    cbnz w23, .LstepFault
    adr x9, .LstepOffset
    str x17, [x9]
    b .LstepReady
#else
.LresumeStep:
    b .LbadStep
#endif
#if !defined(FUMA_SUB_DISK_ONLY) || defined(FUMA_SUB_TRANSFORM)
.LcompareStepPrefix:
    str x30, [sp, #-16]!
    mov x0, x25
    mov w1, #8192
    bl .Lcrc32Bytes
    adr x1, .LstepHeader
    str w0, [x1, #8]
    add x0, x25, #8192
    mov x2, #512
    bl memcpy
    add x14, x25, #12288
    mov x15, x25
    mov x16, #8704
    mov w23, #0
    bl .LsubPrefix
    ldr x30, [sp], #16
    ret
#endif
.LreadStep:
    stp x25, x30, [sp, #-16]!
    adrp x25, eval_buffer
    add x25, x25, :lo12:eval_buffer
    add x25, x25, #8192
    mov x0, #152
    mov x1, x25
    mov w2, #3584
    bl .LreadWindow
    mov x0, #168
    add x1, x25, #3584
    mov w2, #3584
    bl .LreadWindow
    mov x0, #184
    add x1, x25, #4096
    add x1, x1, #3072
    mov w2, #1536
    bl .LreadWindow
    adr x9, .LstepHeader
    ldr x10, [x22, #4]
    str x10, [x9, #12]
    add x10, x25, #8192
    ldrb w11, [x10, #511]
    cbnz w11, 2f
    mov w9, #8704
1:  sub w9, w9, #8
    ldr x10, [x25, x9]
    cbnz x10, .LresumeStep
    cbnz w9, 1b
#ifdef FUMA_SUB_DISK_ONLY
    b .LbadStep
#else
    b 3f
#endif
2:
.LverifyStepHeader:
    ldr w11, [x10, #4]
    sub w12, w11, #2
    mov w13, #8190
    cmp w12, w13
    b.hi .LbadStep
    str w11, [x9, #4]
    mov x0, x25
    mov w1, #8192
    bl .Lcrc32Bytes
    add x1, x25, #8192
    ldr w10, [x1, #8]
    cmp w10, w0
    b.ne .LbadStepCRC
    // JSON не содержит нулевого байта, после объявленной длины только нули.
    ldr w11, [x1, #4]
    mov x12, #0
4:  ldrb w13, [x25, x12]
    cmp x12, x11
    cset w10, lo
    cmp w13, #0
    cset w13, ne
    cmp w10, w13
    b.ne .LbadStep
    add x12, x12, #1
    cmp x12, #8192
    b.lo 4b
    adr x9, .LstepHeader
    str w0, [x9, #8]
    mov x0, x9
    mov x2, #512
    bl memcmp
    cbnz w0, .LbadStep
#ifdef FUMA_SUB_DISK_ONLY
    adr x9, .LstepHeader
    ldrb w10, [x9, #3]
    cmp w10, #50
    b.eq .LstepReady
    // Следующие три промежутка между страницами SUB. Не затираем STP1.
    add x25, x25, #12288
    bl .LreadSecondStep
    add x10, x25, #8192
    ldrb w11, [x10, #511]
    cbnz w11, 5f
    mov w9, #8704
4:  sub w9, w9, #8
    ldr x10, [x25, x9]
    cbnz x10, .LpartialSecondStep
    cbnz w9, 4b
    b .LstepReady
.LpartialSecondStep:
#ifdef FUMA_SUB_TRANSFORM
    // Данные STP2 предшествуют SUB3. При занятой странице восстановление запрещено.
    mov x9, #4608
6:  sub x9, x9, #8
    ldr x10, [x19, x9]
    cbnz x10, .LbadStep
    cbnz x9, 6b
    adr x9, .LstepOffset
    mov x10, #-1
    str x10, [x9]
    b .LstepReady
#else
    b .LbadStep
#endif
.LreadSecondStep:
    str x30, [sp, #-16]!
    mov x0, #200
    mov x1, x25
    mov w2, #3584
    bl .LreadStepWindow
    mov x0, #216
    add x1, x25, #3584
    mov w2, #3584
    bl .LreadStepWindow
    mov x0, #232
    add x1, x25, #4096
    add x1, x1, #3072
    mov w2, #1536
    bl .LreadStepWindow
    ldr x30, [sp], #16
    ret
.LreadStepWindow:
#ifdef FUMA_RULE_BRANCH
    adr x9, .LbranchOffset
    ldr x9, [x9]
    add x0, x0, x9
#endif
    b .LreadWindow
5:  bl .LnextStepHeader
    sub x0, x25, #12288
    mov x1, x25
    mov x2, #8704
    bl memcpy
    sub x25, x25, #12288
    add x10, x25, #8192
    adr x9, .LstepHeader
    b .LverifyStepHeader
.LnextStepHeader:
    adr x9, .LstepHeader
    mov w10, #50
    strb w10, [x9, #3]
    ldr w10, [x9, #8]
    str w10, [x9, #20]
    ret
#endif
3:
.LstepReady:
    ldp x25, x30, [sp], #16
    ret
// x0 — длина результата или ошибка исполнителя, x21 — длина родителя.
.LadmitReduction:
    // Только успешный ответ содержит длину кандидата в младшем слове.
    lsr x9, x0, #32
    cbz x9, 1f
    cmp x9, #2
    b.hi .Lfailure
    add w0, w9, #29
    b .LretryStep
1:  cmp x0, #4096
    b.hi .Lfailure
    stp x0, x30, [sp, #-16]!
    mov w12, w0
    mov w8, w21
    adr x0, .Ladmission
    mov x1, #(.LadmissionEnd - .Ladmission)
    bl .LnumericPair
    ldp x25, x30, [sp], #16
    cmp w0, #29
    b.eq .LrejectReduction
    cmp x25, #2
    b.lo .Lfailure
    cmp x25, x21
    b.hi .Lfailure
    cinc w9, wzr, eq
    add w9, w9, #1
    cmp w0, w9
    b.ne .Lfailure
    ret
#ifdef FUMA_SUB_RETRY
.LchooseRetry:
    adrp x0, .LretryRule
    add x0, x0, :lo12:.LretryRule
#ifdef FUMA_DISK_POLICIES
    ldr w1, [x0, #1016]
#else
    mov x1, #(.LretryRuleEnd - .LretryRule)
#endif
    b .LnumericPair
#endif
.LrejectReduction:
    mov w0, #29
.LretryStep:
#ifdef FUMA_RESULT_RULE
    // До приёмки следующего выпуска сохраняем текущий транслятор.
    adr x9, .LresultSector
    ldr x9, [x9]
    cbz x9, .LretryEarlier
    adr x9, .LstepHeader
    ldrb w10, [x9, #3]
    cmp w10, #50
    b.eq .LretryDecision
.LretryEarlier:
#endif
#ifdef FUMA_SUB_TRANSFORM
    adr x9, .LstepOffset
    ldr x9, [x9]
    cbnz x9, .LbadStep
#endif
#ifdef FUMA_SUB_RETRY
    adr x9, .LstepHeader
    ldr w10, [x9, #4]
#if defined(FUMA_SUB_TRIAL) || defined(FUMA_SUB_TRANSFORM)
    cbz w10, 8f
    ldrb w10, [x9, #3]
    cmp w10, #50
    b.eq 8f
    cmp x24, #3
    b.ne 8f
#else
    cbnz w10, 8f
#endif
.LretryDecision:
    adr x9, .Lattempt
    ldr w8, [x9]
    stp x0, x8, [sp, #-16]!
    mov w12, w0
    bl .LchooseRetry
    mov w9, w0
    ldp x0, x8, [sp], #16
    cbz w9, 8f
#ifdef FUMA_DISK_POLICIES
    cmp w9, #2
    b.ne 7f
    // Повтор возможен только до публикации TRF4 и только один раз.
    mov w9, #1
    cmp w0, #28
    b.ne 7f
    ldr x10, .LresultSector
    cmp x10, #1088
    b.ne 7f
    ldr w10, .LruleVersion
    cmp w10, #1
    b.ne 7f
    cbnz w8, 7f
    adr x10, .LalternateUsed
    ldr w11, [x10]
    cbnz w11, 7f
    str w9, [x10]
    adrp x25, eval_buffer
    add x25, x25, :lo12:eval_buffer
    add x25, x25, #49152
    // До загрузки резерва сохраняем проверенный TRF1 в окне построителя.
    sub x0, x25, #20480
    mov x1, x25
    mov x2, #4608
    bl memcpy
    mov x0, #1098
    mov x1, x25
    mov w2, #3072
    bl .LreadWindow
    mov x0, #1118
    add x1, x25, #3072
    mov w2, #1536
    bl .LreadWindow
    ldr w9, [x25, #4096]
    ldr w10, =0x31584946 // FIX1
    cmp w9, w10
    b.ne .LverifyRule
    mov x0, x25
    mov w1, #4104
    bl .Lcrc32Bytes
    ldr w9, [x25, #4104]
    cmp w9, w0
    b.ne .LrejectReduction
    ldr w1, [x25, #4100]
    sub w9, w1, #2
    cmp w9, #4094
    b.hi .LrejectReduction
    mov x0, x25
    sub x2, x25, #20480
    ldr w3, [x2, #4100]
    add x6, x25, #8192
    mov x7, #4096
    bl .LevaluateSized
    sub x9, x0, #2
    cmp x9, #4094
    b.hi .LrejectReduction
    // Построенный исходник проходит тот же путь TRF3 и проверки кандидата.
    str w0, [x25, #4100]
    mov x2, x0
    mov x0, x25
    add x1, x25, #8192
    bl memcpy
    b .LloadPreviousRule
7:
#endif
    cmp w9, #1
    b.ne .Lfailure
    cbnz w8, .Lfailure
    adr x10, .Lattempt
    str w9, [x10]
#if defined(FUMA_SUB_TRIAL) || defined(FUMA_SUB_TRANSFORM)
    str w0, [x10, #4]
    adr x9, .LstepHeader
    ldr w1, [x9, #4]
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #8192
#else
    adr x0, .Lfallback
    ldr x1, =(.LfallbackEnd - .Lfallback)
#endif
#ifdef FUMA_RESULT_RULE
    // Повторяем сохранённый STP2 без повторного выбора отвергнутого правила.
    adr x9, .LresultSector
    ldr x9, [x9]
    cbnz x9, .LstepSelected
#endif
    b .LapplyStep
8:
#endif
#ifdef FUMA_CYCLE_DIAGNOSTICS
    b .LchoiceFault
#else
    b .Lstop
#endif
.LbadStepCRC:
    mov w23, #32
    b .LstepFault
.LbadStep:
    mov w23, #64
.LstepFault:
    bl .LsubDecision
    b .Lfailure
#endif
.LstreamSector:
#ifdef FUMA_RULE_BRANCH
    // Не пересекаем соседнюю ветку или страницы TRF.
    cmp w0, #503
    b.hi .LbadSubSector
    adr x9, .LbranchOffset
    ldr x9, [x9]
    add x0, x0, x9
#endif
    cmp w0, #(2048 - 9)
    b.hi .LbadSubSector
    add x9, x26, #8
    cmp x0, x9
    b.ls .LbadSubSector
    mov x26, x0
    mov x1, x19
    mov w2, #4608
.LreadWindow:
    // Повторно используем окно SUB2.
    mov x14, x30
#ifndef FUMA_AUTO_ADVANCE
    mrs x15, SCTLR_EL1
#endif
    bl .LrestoreIO
    adr x10, .Lrequest
    str x0, [x10, #8]
    adr x10, .Ldesc
    str x1, [x10, #16]
    str w2, [x10, #24]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    add w13, w2, #1
    mov x9, x27
    mov x16, x28
    bl .LsubmitBlock
    dsb sy
#ifndef FUMA_AUTO_ADVANCE
    msr SCTLR_EL1, x15
    isb
#endif
    cbnz w0, .Lfailure
    ret x14
#endif
#ifdef FUMA_TRANSLATOR_RECORD
.LcheckPublication:
    // Корень 64 версий уже проверен вместе с программой и каталогом.
    adr x19, .Lsector + 3 * 512
    ldr w9, [x19, #8]
    cmp w9, #64
    b.ne .Lfailure
    adr x20, .Lsector + 113 * 512
    // Сектор 114 завершает публикацию. Проверяем всю область, включая хвост.
    add x9, x20, #512
    mov x10, #64
    bl .LchoiceNonzero
    mov w23, w11
    add x9, x20, #32
    mov x10, #60
    bl .LchoiceNonzero
    mov w22, w11
    // Пустое зеркало допустимо до первого FLUSH сектора 115.
    add x9, x20, #1024
    mov x10, #64
    bl .LchoiceNonzero
    cbz w11, .LmirrorChecked
    add x0, x20, #512
    add x1, x20, #1024
    mov x2, #512
    bl memcmp
    cmp w0, #0
    cset w9, ne
    orr w22, w22, w9, lsl #5
.LmirrorChecked:
    // Сверяем канонические байты и весь нулевой хвост.
    adr x9, .Lsector + 116 * 512
    mov x10, #512
    bl .LchoiceNonzero
    cbz w11, .LprogramChecked
    adrp x9, .LcompactSize
    ldr x9, [x9, :lo12:.LcompactSize]
    cbz x9, .LwrongProgram
    ldr w9, [x20, #8]
    cbz w9, .LwrongProgram
    ldr w9, [x20, #20]
    cbnz w9, .LwrongProgram
    adr x0, .Lsector + 116 * 512
    adrp x1, .Lcompact
    add x1, x1, :lo12:.Lcompact
    mov x2, #4096
    bl memcmp
    cbz w0, .LprogramChecked
.LwrongProgram:
    orr w22, w22, #32
.LprogramChecked:
    adr x0, .Loptimizer
    ldr w1, =(.LoptimizerEnd - .Loptimizer)
    bl .Lcrc32Bytes
    mov w21, w0
    ldp x9, x10, [x20]
    orr x11, x9, x10
    ldp x12, x13, [x20, #16]
    orr x11, x11, x12
    orr x11, x11, x13
    tbnz w22, #0, .LcheckChoiceBody
    cbnz x11, .LcheckChoiceBody
    cbnz w22, .LchoiceReason
    cbz w23, .LnewChoice
    mov w22, #32
    b .LchoiceReason
.LcheckChoiceBody:
    ldp x11, x12, [x19]
    cmp x9, x11
    ccmp x10, x12, #0, eq
    cset w11, ne
    orr w22, w22, w11, lsl #1
    ldp w9, w10, [x20, #16]
    // Старые страницы хранят CRC специализированного оптимизатора.
    ldr w12, =FUMA_LEGACY_OPTIMIZER_CRC
    ldr w13, =FUMA_LEGACY_RULE_CRC
    // CRC графа вывода v1 с проверкой v3 из 12dd39784.
#ifdef FUMA_EXPECT_REJECTION
    ldr w14, =4178934513
#else
    ldr w14, =3091475736
#endif
    cmp w9, w21
    ccmp w9, w13, #4, ne
    ccmp w9, w14, #4, ne
    ccmp w9, w12, #4, ne
    cset w11, ne
    orr w22, w22, w11, lsl #2
    cmp w10, #1
    cset w11, hi
    orr w22, w22, w11, lsl #3
    mov x0, x20
    mov w1, #24
    bl .Lcrc32Bytes
    ldp w9, w10, [x20, #24]
    cmp w0, w9
    mvn w9, w9
    ccmp w9, w10, #0, eq
    cset w11, ne
    orr w22, w22, w11, lsl #4
    cbz w23, .LchoiceReason
    add x9, x20, #552
    mov x10, #59
    bl .LchoiceNonzero
    ldr x12, [x20, #512]
    ldr x13, .LchoiceHeader
    cmp x12, x13
    csinc w23, w11, wzr, eq
    mov x0, x20
    add x1, x20, #520
    mov x2, #32
    bl memcmp
    cmp w0, #0
    csinc w23, w23, wzr, eq
    orr w22, w22, w23, lsl #5
.LchoiceReason:
    sub sp, sp, #16
    mov w8, w22
    bl .Lformat
    adr x0, .LchoiceCheck
    mov x1, #(.LchoiceCheckEnd - .LchoiceCheck)
    bl .LrunGraph
    add sp, sp, #16
    mov x13, #1
    bl .LparseDecision
    cbnz w0, .LchoiceFault
    cbnz w22, .Lfailure
    ldr w9, [x20, #20]
    cbz w9, .LnewChoice
    mov x10, #1
    adrp x9, .Lrejected
    str x10, [x9, :lo12:.Lrejected]
    b .LnewChoice
.LchoiceNonzero:
    mov x11, #0
1:  ldr x12, [x9], #8
    orr x11, x11, x12
    subs x10, x10, #1
    b.ne 1b
    cmp x11, #0
    cset w11, ne
    ret
.balign 8
.LchoiceHeader: .ascii "FMR1"
    .word 113
#endif
#if defined(FUMA_TRANSLATOR_RECORD) || defined(FUMA_SUB_DISK)
    b .LnewChoice
.LchoiceFault:
#ifdef FUMA_CYCLE_DIAGNOSTICS
#ifdef FUMA_SUB_DISK
    sub w9, w0, #21
#ifdef FUMA_FETCH_SECTOR
    cmp w0, #34
    b.eq .LchoiceAccepted
#endif
#ifdef FUMA_FETCH_LOAD
    cmp w9, #12
#else
    cmp w9, #10
#endif
#else
    sub w9, w0, #11
    cmp w9, #5
#endif
    b.hi .Lfailure
.LchoiceAccepted:
    mov w19, w0
    bl .LrestoreConsoleIO
    adr x9, .LchoiceMessage
.LsendChoiceStatus:
    ldp x10, x11, [x9]
    adr x9, .LtxMessage
    stp x10, x11, [x9]
    mov w12, #10
    udiv w10, w19, w12
    msub w11, w10, w12, w19
    add w10, w10, #48
    add w11, w11, #48
    strb w10, [x9, #13]
    strb w11, [x9, #14]
    mov x6, #1
    b .LdispatchTx
#else
    b .Lfailure
#endif
.LnewChoice:
#ifdef FUMA_EXPECT_RESULT_ROLLBACK
    adr x9, .Lattempt
    ldr w10, [x9, #4]
    cmp w10, #FUMA_EXPECT_RESULT_ROLLBACK
    b.ne .Lfailure
    adrp x9, .LsubCandidateSize
    ldr x9, [x9, :lo12:.LsubCandidateSize]
    cmp x9, x21
    b.ne .Lfailure
#endif
#endif
#endif
#ifdef FUMA_AUTO_ADVANCE
    // BNK1 и BNK2 сохраняют одно окно. BNK3 расширяет его вниз в веточном профиле.
    ldr x9, .LlastPublished
    cbnz x9, .LdecisionDone
    ldr x9, .LparentLength
    cbz x9, .LdecisionDone
    ldr w9, .Lattempt
    cbnz w9, .LdecisionDone
    ldr x9, .LsubPending
    cbnz x9, .LdecisionDone
    mov w20, #0
    mov w21, #0
.LreadDecisionWindow:
    mov w0, #2040
    sub w0, w0, w21
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #40960
    mov w2, #3584
    bl .LreadWindow
    mov w19, #0
.LscanDecisions:
    add w19, w19, #1
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #40960
    add x1, x1, #3584
    sub x1, x1, x19, lsl #9
    mov x9, #512
1:  sub x9, x9, #8
    ldr x10, [x1, x9]
    cbnz x10, .LcheckDecision
    cbnz x9, 1b
    b .LnextDecision
.LcheckDecision:
    // Повреждённые записи занимают место. Пропуски не заполняем.
    add w20, w21, w19
    adr x0, .LdecisionHeader
    mov x2, #512
    bl memcmp
    cbnz w0, .LnextDecision
    mov x20, xzr
    b .LretryRestored
.LnextDecision:
    cmp w19, #7
    b.lo .LscanDecisions
    add w21, w21, #7
    ldr w8, .LdecisionLimit
    cmp w21, w8
    b.lo .LreadDecisionWindow
    // Индекс 0 означает пустую историю или отказ в выдаче.
    mov w12, w20
    add w8, w8, #1
    bl .LchooseBank
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cbnz w0, .LdecisionPosition
    ldr w9, .LaskHistory
    cbz w9, .LdecisionDone
    adr x9, .LaskHistory
    mov w10, #2
    str w10, [x9]
    adr x9, .LhistoryMessage
    ldp x10, x11, [x9]
    adr x9, .LtxMessage
    stp x10, x11, [x9]
    mov x6, #1
    adr x30, .Lfailure
    b .LdispatchTx
.balign 8
.LhistoryMessage: .ascii "FUMA:HISTORY:02\n"
.LaskHistory: .word 0
.LhistoryReply:
    adr x9, .LaskHistory
    str wzr, [x9]
    cbz w12, .LdecisionDone
    cmp w12, #2
    b.ne .Lfailure
    adr x9, .LdecisionLimit
    mov w10, #14
    str w10, [x9]
    b .LreadDecisionWindow
.LdecisionPosition:
#else
    cbz w0, .LdecisionDone
#endif
    add w20, w20, #1
    cmp x0, x20
    b.ne .Lfailure
    cmp x0, x21
    b.hi .Lfailure
    mov w10, #2047
    sub w10, w10, w0
    adr x9, .LsaveDecision
    str w10, [x9]
.LdecisionDone:
#endif
    // До выдачи адреса отвергаем недопустимую константу.
    mov w8, #4096
    bl .LbuildSum
    bl .Ltranslate
    mov x2, #(.LerrorEnd - .LrangeError)
    orr x1, x2, #0x100000000
    cmp x0, x1
    b.ne .Lfailure
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #512
    adr x1, .LrangeError
    bl memcmp
    cbnz w0, .Lfailure
#ifdef FUMA_SUB_STEP
    // До выдачи адреса сверяем обе инструкции на всей области imm12.
    adr x9, .LsubPending
    ldr x9, [x9]
#ifdef FUMA_AUTO_ADVANCE
    // При загрузке с диска предыдущая проверка в RAM не наследуется.
    cbnz x9, .LverifyPendingTranslator
    ldr x10, .LlastPublished
    cbz x10, .LverifyLoadedTranslator
    // В этой загрузке повторно доверяем только тем же проверенным байтам.
    adrp x0, .LverifiedPage
    add x0, x0, :lo12:.LverifiedPage
    adrp x1, .LsubCandidate
    add x1, x1, :lo12:.LsubCandidate
    mov x2, #4096
    bl memcmp
    cbz w0, 1f
    b .LverifyLoadedTranslator
.LverifyPendingTranslator:
#else
    cbz x9, 1f
#endif
#ifdef FUMA_SUB_RETRY
    // SUB3 и далее уже проверены до копирования.
    adr x9, .LsubRecord
    ldr w9, [x9, #12]
    cmp w9, #3
    b.hs 1f
.LverifyLoadedTranslator:
    // Для сохранённого выпуска и SUB1–2 временного графа нет.
    mov x25, xzr
#endif
    mov x20, xzr
    mov w21, #0
2:  bl .LpublishVersion
    add w21, w21, #1
    cmp w21, #4096
    b.lo 2b
1:
#endif
    adrp x19, .LversionA
    add x19, x19, :lo12:.LversionA
#ifdef FUMA_AUTO_ADVANCE
    ldr w9, .LcodeBank
    add x19, x19, x9
#endif
    mov x20, x19
    adr x25, .LrootGrant
    adrp x26, .LinitialGrant
    add x26, x26, :lo12:.LinitialGrant
    mov w24, wzr
#ifdef FUMA_SUB_DIRECT
    // Две начальные страницы и одна страница для всей цепочки.
    mov w8, #1
    bl .Ldelegate
    cmp w0, #2
    b.ne .Lfailure
    mov x25, x26
#else
.LplanGrant:
    adrp x8, .LgroupSize
    ldrb w8, [x8, :lo12:.LgroupSize]
    adrp x0, .Lpolicy
    add x0, x0, :lo12:.Lpolicy
    mov x1, #(.LpolicyEnd - .Lpolicy)
    bl .LpairDecision
    cbz w0, .LgrantsReady
    cmp w24, #65
    b.hs .Lfailure
    mov w8, w0
#ifdef FUMA_SKIP_PAGE
    // Отдельная проба неравных областей и отказа до записи.
    cbnz w24, 1f
    mov w8, #67
    bl .Ldelegate
    cbnz w0, .Lfailure
    mov w8, #63
    b 2f
1:  mov w8, #64
    bl .Ldelegate
    cbnz w0, .Lfailure
    ldp x9, x10, [x26]
    orr x9, x9, x10
    cbnz x9, .Lfailure
    mov w8, #32
2:
#endif
    bl .Ldelegate
    cbz w0, .Lfailure
    cbnz w24, 3f
    cmp w0, #2
#ifdef FUMA_SKIP_PAGE
    b.lo .Lfailure
#else
    b.ne .Lfailure
#endif
3:  add x25, x26, #8
    add x26, x26, #16
    add w24, w24, #1
    b .LplanGrant
.LgrantsReady:
    cbz w24, .Lfailure
    adrp x9, .LgroupSize
    ldrb w9, [x9, :lo12:.LgroupSize]
    mul w10, w24, w9
    cmp w10, #64
    b.ne .Lfailure
    adrp x26, .LgenerationGrants
    add x26, x26, :lo12:.LgenerationGrants
#ifdef FUMA_SKIP_PAGE
    cmp w24, #2
    b.ne .Lfailure
    ldr w9, [x26, #4]
    cmp w9, #34, lsl #12
    b.ne .Lfailure
    // Вложенные области [3,34) и [34,66) в страницах.
    mov x25, x26
    add x20, x19, #34, lsl #12
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
    add x25, x26, #8
    add x20, x19, #33, lsl #12
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
#endif
    sub x25, x26, #16
#endif
#ifdef FUMA_SKIP_PAGE
    // Один контрольный образ проверяет обе границы и внутреннее смещение.
    sub x20, x19, #4096
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
    add x20, x19, #66, lsl #12
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
    // При усечении до 32 бит это смещение выглядело бы как ноль.
    mov x20, #0x100000000
    add x20, x19, x20
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
    add x20, x19, #8
    bl .LvalidateDestination
    cmp w0, #2
    b.ne .Lfailure
    // Соседние страницы внутри родителя запрещены в обоих направлениях.
    add x20, x19, #12288
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
    adrp x25, .LchainGrant
    add x25, x25, :lo12:.LchainGrant
    add x20, x19, #8192
    bl .LvalidateDestination
    cmp w0, #1
    b.ne .Lfailure
    adrp x25, .LinitialGrant
    add x25, x25, :lo12:.LinitialGrant
    add x20, x19, #4096
#endif
    mov w21, #2
    bl .LpublishVersion
#if defined(FUMA_SKIP_PAGE) || defined(FUMA_EXPECT_VETO)
    b .Lfailure
#endif
    ldr x22, [x19]
    // Даже корректный адрес занят после первой публикации.
    bl .LvalidateDestination
    cmp w0, #4
    b.ne .Lfailure
#ifdef FUMA_SUBTRACT
    mov w0, #7
#else
    mov w0, #3
#endif
    blr x19
    cmp w0, #5
    b.ne .Lfailure
    mov w21, w0
    add x20, x19, #4096
#ifdef FUMA_FETCH_SECTOR
#if !defined(FUMA_TEST_FETCH_NEXT) || (defined(FUMA_FETCH_SAVE) == defined(FUMA_FETCH_LOAD))
#error Invalid fetch recipe profile
#endif
    // 10 секторов. Ссылка 0, длина и CRC графа 8/12, граф 16.
    // Исходник 4112, его длина 4624, CRC страницы 4628.
    // Смещение точки входа 4632, база банков 4640 (0 для старых записей), CRC 5116.
    // Отдельное окно за кадром программы. Вторая ВМ читает только рецепт.
    adrp x9, .LrecipeSector
    ldr x0, [x9, :lo12:.LrecipeSector]
    adrp x1, .LfetchRecipe
    add x1, x1, :lo12:.LfetchRecipe
    mov w2, #5120
    bl .LreadWindow
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
#ifdef FUMA_FETCH_SAVE
    mov x10, #640
1:  ldr x11, [x9], #8
    cbnz x11, .LbadBankGrant
    subs x10, x10, #1
    b.ne 1b
    // Целые восьмибайтовые места внутри выданного диапазона.
    ldp w12, w13, [x25]
#ifdef FUMA_TEST_FETCH_LIMIT
    mov w10, #FUMA_TEST_FETCH_LIMIT
    cmp w13, w10
    csel w13, w13, w10, lo
#endif
    sub x8, x20, x19
    sub x10, x13, x8
    stp x10, x8, [sp, #-16]!
    add x12, x12, #7
    lsr x12, x12, #3
    lsr x13, x13, #3
    lsr x8, x8, #3
    adrp x0, .LfetchSlot
    add x0, x0, :lo12:.LfetchSlot
    ldr w1, =(.LfetchSlotEnd - .LfetchSlot)
    bl .LnumericTriple
    subs w12, w0, #1
    b.lo .LbadBankGrant
    mov w8, #1
    bl .LpackedEnd
    ldp x10, x8, [sp], #16
    ldr w11, [x25]
    cmp x8, x11
    b.lo .LbadBankGrant
    cmp x0, x10
    b.gt .LbadBankGrant
    subs x12, x0, #8
    b.lo .LbadBankGrant
#else
    mov x0, x9
    ldr w1, =5116
    bl .Lcrc32Bytes
    ldr w10, [x9, #5116]
    cmp w0, w10
    b.ne .LbadBankGrant
    // CRC кадра с первым каталогом и версия привязки.
    ldr w12, [x9, #4652]
    ldr w13, [x9, #4648]
    ldr w8, .LverifiedCRC
    adrp x0, .LrecipeRoot
    add x0, x0, :lo12:.LrecipeRoot
    ldr w1, =(.LrecipeRootEnd - .LrecipeRoot)
    str x9, [sp, #-16]!
    bl .LnumericTriple
    ldr x9, [sp], #16
    cmp w0, #1
    b.ne .LbadBankGrant
    ldr x12, [x9]
    ldr x13, [x9, #4640]
    // Номер страницы сохраняет все 52 бита. Отбрасывать ненулевое смещение нельзя.
    orr x10, x12, x13
    tst x10, #4095
    b.ne .LbadBankGrant
    lsr x12, x12, #12
    lsr x13, x13, #12
    lsr x14, x20, #12
    adrp x8, image_end
    lsr x8, x8, #12
    adrp x0, .LfetchBinding
    add x0, x0, :lo12:.LfetchBinding
    ldr w1, =(.LfetchBindingEnd - .LfetchBinding)
    str x9, [sp, #-16]!
    bl .LpageNumbers
    ldr x9, [sp], #16
    cmp w0, #1
    b.ne .LbadBankGrant
    // В оперативной копии используем только адрес из проверенного назначения.
    str x20, [x9]
    ldr w12, [x9, #4632]
#endif
    // Аппаратный адаптер ограничивает доступ страницей даже при ошибке графа.
    cmp x12, #4088
    b.hi .LbadBankGrant
    tst x12, #7
    b.ne .LbadBankGrant
#ifdef FUMA_FETCH_LOAD
    mov x10, x20
    bl .LplacePacked
    sub x0, x0, #8
    cmp x0, x12
    b.ne .LbadBankGrant
#else
    ldr x10, [x20, x12]
    cbnz x10, .LbadBankGrant
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
    str w12, [x9, #4632]
#endif
#endif
#ifndef FUMA_FETCH_LOAD
    bl .LpublishVersion
#endif
#ifdef FUMA_TEST_FETCH_REBUILD
#include "восстановление-при-выборке.S.inc"
#endif
#ifdef FUMA_SUBTRACT
    mov w0, #15
#else
    mov w0, w21
#endif
    blr x20
    cmp w0, #FUMA_CYCLE_EXPECTED
    b.ne .Lfailure
    ldr x9, [x19]
    cmp x9, x22
    b.ne .Lfailure
#ifdef FUMA_SUBTRACT
    mov w0, #11
#else
    mov w0, #7
#endif
    blr x19
    cmp w0, #9
    b.ne .Lfailure
#ifndef FUMA_SUB_DIRECT
    adrp x9, .LgroupSize
    ldrb w9, [x9, :lo12:.LgroupSize]
    cmp w9, #16
    b.ne 1f
    adrp x9, .LgenerationGrants
    add x9, x9, :lo12:.LgenerationGrants
    ldr w10, [x9, #44]
    cmp w10, #66, lsl #12
    b.ne .Lfailure
    ldr w10, [x9, #40]
    cmp w10, #50, lsl #12
    b.ne .Lfailure
1:
#endif
    // Предыдущая функция на единице определяет программу следующей страницы.
    adrp x25, .LchainGrant
    add x25, x25, :lo12:.LchainGrant
    ldr w9, [x25]
    add x20, x19, x9
    mov w21, wzr
    mov w24, wzr
#if defined(FUMA_CYCLE_DISK) && !defined(FUMA_TRANSLATOR_RECORD) && !defined(FUMA_SUB_DISK)
    // Секторы заняты подряд. Проверяем весь свободный хвост.
    adr x10, .Lsector
    ldr x11, [x10]
    cmp x11, #0
    cset w26, ne
    ldr x11, [x10, #512]
    cbz x11, 2f
    cbz w26, .Lfailure
    mov w26, #64
    b .LrestoreCode
2:  add x12, x10, x26, lsl #9
    add x13, x10, #1024
1:  ldr x14, [x12], #8
    cbnz x14, .Lfailure
    cmp x12, x13
    b.lo 1b
    cbz w26, .LnextVersion
    mov w26, #32
.LrestoreCode:
    bl .LselectGrant
    adr x10, .Lsector
    add x10, x10, x24, lsl #4
    ldr w9, .LcodeSector
    add x12, x10, x9, lsl #9
    ldp x3, x11, [x12]
    ldp x13, x14, [x10]
    cmp x3, x13
    ccmp x11, x14, #0, eq
    b.ne .Lfailure
    mvn x11, x11
    cmp x3, x11
    b.ne .Lfailure
    ubfx w11, w3, #10, #12
    cmp w11, w24
    b.ne .Lfailure
    bl .LinstallCode
    mov w0, #1
    blr x20
    mov w21, w0
    add w24, w24, #1
    add x20, x20, #4096
    cmp w21, w24
    b.ne .Lfailure
    cmp w24, w26
    b.lo .LrestoreCode
    cmp w24, #64
    b.eq .LreplayVersion
#endif
.LnextVersion:
#ifdef FUMA_SUB_DIRECT
    cmp w24, #64
    b.hs .Lfailure
    add x10, x19, #8192
    lsl x12, x24, #3
    bl .LplacePacked
    sub x0, x0, #8
    cmp x0, x12
    b.ne .Lfailure
    add x20, x10, x0
#else
    bl .LselectGrant
#endif
#ifdef FUMA_WIDE_SUM
    add w9, w24, w24, lsl #6
    cmp w21, w9
#else
    cmp w21, w24
#endif
    b.ne .Lfailure
    bl .LpublishVersion
#ifdef FUMA_TRANSLATOR_RECORD
    adr x9, .Lsector
    add x9, x9, x24, lsl #4
    ldp x10, x11, [x9]
    ldr x12, [x20]
    cmp x10, x12
    mvn x12, x12
    ccmp x11, x12, #0, eq
    b.ne .Lfailure
#endif
    str x25, [sp, #-16]!
#ifdef FUMA_SUBTRACT
    mov w25, #4096
    bl .Lcompare
    mov w25, #8192
#else
    mov w25, #17
    bl .Lcompare
    mov w25, #256
#endif
    bl .Lcompare
    ldr x25, [sp], #16
#ifdef FUMA_WIDE_SUM
    mov w0, #65
#ifdef FUMA_SUBTRACT
    // (2k + 65) − k задаёт следующий операнд без переполнения.
    add w0, w0, w21, lsl #1
#endif
#else
    mov w0, #1
#endif
    blr x20
    mov w21, w0
    add w24, w24, #1
#ifdef FUMA_SUB_DIRECT
    add x20, x20, #8
#else
    add x20, x20, #4096
#endif
#if defined(FUMA_CYCLE_DISK) && !defined(FUMA_TRANSLATOR_RECORD) && !defined(FUMA_SUB_DISK)
    cmp w24, #32
    b.eq .LsaveCode
#endif
    cmp w24, #64
    b.lo .LnextVersion
#ifdef FUMA_WIDE_SUM
    mov w9, #4160
    cmp w21, w9
#else
    cmp w21, #64
#endif
    b.ne .Lfailure
    // Обратный обход проверяет доступность старых версий.
#ifdef FUMA_SUB_DIRECT
    add x10, x19, #8192
    mov x12, #504
    bl .LplacePacked
    cbnz x0, .Lfailure
#endif
#ifdef FUMA_AUTO_ADVANCE
    // Обратный обход допускается только после закрытия записи во все три страницы.
    adrp x9, image_end
    add x9, x9, :lo12:image_end
    add x10, x19, #FUMA_VERSION_BYTES
.LverifySealed:
    at s1e1r, x9
    isb
    mrs x11, PAR_EL1
    tbnz x11, #0, .LbadBankGrant
    at s1e1w, x9
    isb
    mrs x11, PAR_EL1
    and w11, w11, #127
    cmp w11, #31 // F=1, FST=0b001111 (permission fault, L3).
    b.ne .LbadBankGrant
    add x9, x9, #4096
    cmp x9, x10
    b.lo .LverifySealed
#ifdef FUMA_TEST_SEALED_STORE
    // Отдельный образ проверяет настоящую запись в первую страницу
    // и на следующем поколении при действующей MMU.
    mrs x12, VBAR_EL1
    adr x13, .LsealVectors
    msr VBAR_EL1, x13
    isb
    adrp x13, image_end
    add x13, x13, :lo12:image_end
    ldr x14, [x13]
.LforbiddenStore:
    str xzr, [x13]
    b .Lfailure
    .balign 2048
.LsealVectors:
    .rept 16
    b .LsealException
    .space 124
    .endr
.LsealException:
    mrs x15, ESR_EL1
    ubfx x16, x15, #26, #6
    cmp x16, #0x21
    b.ne .LcheckStoreFault
    and w15, w15, #63
    cmp w15, #15
    b.ne .Lfailure
    mrs x15, ELR_EL1
    cmp x15, x20
    b.ne .Lfailure
    mrs x15, FAR_EL1
    cmp x15, x20
    b.ne .Lfailure
    adr x15, .LexecuteDenied
    msr ELR_EL1, x15
    eret
.LcheckStoreFault:
    mrs x15, ELR_EL1
    adr x16, .LforbiddenStore
    cmp x15, x16
    b.ne .Lfailure
    mrs x15, FAR_EL1
    cmp x15, x13
    b.ne .Lfailure
    mrs x15, ESR_EL1
    lsr x16, x15, #26
    and w16, w16, #63
    cmp w16, #0x25
    b.ne .Lfailure
    and w15, w15, #127
    cmp w15, #0x4f // Запись, отказ в доступе L3.
    b.ne .Lfailure
    adr x15, .LsealReturned
    msr ELR_EL1, x15
    eret
.LsealReturned:
    msr VBAR_EL1, x12
    isb
    ldr x15, [x13]
    cmp x15, x14
    b.ne .Lfailure
#endif
#endif
.LreplayVersion:
#ifdef FUMA_SUB_DIRECT
    sub x20, x20, #8
#else
    sub x20, x20, #4096
#endif
    sub w24, w24, #1
#ifdef FUMA_WIDE_SUM
    add w21, w24, w24, lsl #6
#else
    mov w21, w24
#endif
#ifdef FUMA_SUBTRACT
    mov w0, #4096
    blr x20
    add w9, w0, w21
    cmp w9, #4096
    b.ne .Lfailure
    mov w0, #8192
    blr x20
    add w9, w0, w21
    cmp w9, #8192
#else
    mov w0, #17
    blr x20
    add w9, w21, #17
    cmp w0, w9
    b.ne .Lfailure
    mov w0, #256
    blr x20
    add w9, w21, #256
    cmp w0, w9
#endif
    b.ne .Lfailure
    cbnz w24, .LreplayVersion
#if defined(FUMA_OPTIMIZER) || defined(FUMA_TRANSLATOR_RECORD)
    adrp x9, .Lrejected
    ldr x9, [x9, :lo12:.Lrejected]
#ifdef FUMA_EXPECT_REJECTION
    cbz x9, .Lfailure
#elif defined(FUMA_SUB_STEP)
    // Отказ допустим только при проверке ещё не опубликованного шага.
    cbz x9, 1f
    adr x10, .LsubPending
    ldr x10, [x10]
    cbz x10, .Lfailure
1:
#else
    cbnz x9, .Lfailure
#endif
#endif
    ldr x9, [x19]
    cmp x9, x22
    b.ne .Lfailure
#ifdef FUMA_SUB_MEMORY
    bl .LmeasureCode
#endif
#ifdef FUMA_SUB_DISK
#ifdef FUMA_SUB_CHILD
    adrp x9, .Lrejected
    ldr x9, [x9, :lo12:.Lrejected]
#if defined(FUMA_SUB_STEP) && defined(FUMA_CYCLE_DIAGNOSTICS)
    cbz x9, 1f
    mov w0, #28
    b .LchoiceFault
1:
#else
    cbnz x9, .Lstop
#endif
#endif
    adr x9, .LsubPending
    ldr x9, [x9]
#ifdef FUMA_SUB_IO
    cbnz x9, 8f
    bl .LrestoreConsoleIO
    b .LreportSubIO
8:
#else
#ifdef FUMA_AUTO_ADVANCE
    cbnz x9, .LcontinueAdvance
    ldr w10, .LsaveDecision
    cbz w10, .LdecisionSaved
    ldr w10, .Lattempt
    cbz w10, .LdecisionSaved
    // Только после проверки и исполнения родителя. Запись завершается FLUSH.
    bl .LrestoreIO
    ldr w0, .LsaveDecision
    adr x1, .LdecisionHeader
    mov w2, #512
    bl .LpageWrite
.LdecisionSaved:
#ifdef FUMA_CYCLE_DIAGNOSTICS
    // Сообщаем причину только после успешного исполнения прежнего выпуска.
    adr x10, .Lattempt
    ldp w11, w19, [x10]
    cbz w11, .Lstop
    cmp w19, #28
    b.ne .Lstop
    bl .LrestoreConsoleIO
    adr x9, .LreplayMessage
    b .LsendChoiceStatus
#else
    b .Lstop
#endif
.LcontinueAdvance:
#else
    cbz x9, .Lstop
#endif
#endif
#ifdef FUMA_AUTO_ADVANCE
    // Перед записью граф получает номер области и ресурс среды.
    ldr w12, .LcodeBank
    mov w10, #12288
    udiv w12, w12, w10
    ldr w8, .LbankCount
    bl .LchooseBank
    cbnz w0, .LcheckNextBank
    // Родитель тем же графом выбирает следующий размер выдачи.
    // Для количества верхняя граница включительна, для индекса исключительна.
    ldr w12, .LbankCount
    ldr w8, .LbankLimit
    add w8, w8, #1
    bl .LchooseBank
    cbz w0, 1f
    ldr w10, .LbankLimit
    cmp w0, w10
    b.hi .Lfailure
    ldr w10, .LbankCount
    add w10, w10, #1
    cmp w0, w10
    b.ne .Lfailure
    adr x9, .LbankCount
    str w0, [x9]
    mov w8, w0
    ldr w12, .LcodeBank
    mov w10, #12288
    udiv w12, w12, w10
    bl .LchooseBank
    cbz w0, .Lfailure
.LcheckNextBank:
    ldr w10, .LbankCount
    cmp w0, w10
    b.hs .Lfailure
    mov w10, #12288
    mul w0, w0, w10
    ldr w10, .LcodeBank
    cmp w0, w10
    b.ls .Lfailure
1:  adr x9, .LnextBank
    str w0, [x9]
#endif
    bl .LrestoreIO
#ifdef FUMA_RESULT_RULE
    adr x9, .LsubPending
    ldr x9, [x9]
    adr x10, .LresultSector
    ldr x21, [x10]
    cmp x21, #1088
    mov x10, #703
    mov x11, #719
    csel x10, x11, x10, eq
    cmp x9, x10
    b.ne .LwriteStepRecord
    cbz x21, .LwriteStepRecord
    adr x9, .LruleVersion
    ldr w9, [x9]
    cmp w9, #1
    b.ne .LwriteStepRecord
    adrp x19, eval_buffer
    add x19, x19, :lo12:eval_buffer
    add x19, x19, #57344
    adr x9, .LresultOffset
    ldr x20, [x9]
    b .LwriteRulePage
.LwriteStepRecord:
#endif
#ifdef FUMA_SUB_STEP
    adr x9, .LstepHeader
    ldr w10, [x9, #512]
    cbz w10, 7f
    adrp x19, eval_buffer
    add x19, x19, :lo12:eval_buffer
    add x19, x19, #8192
    mov x0, x19
    mov w1, #8192
    bl .Lcrc32Bytes
    adr x9, .LstepHeader
    str w0, [x9, #8]
    adr x9, .LstepOffset
    ldr x20, [x9]
#ifdef FUMA_SUB_DISK_ONLY
    mov x21, #48
#ifdef FUMA_RULE_BRANCH
    adr x9, .LbranchOffset
    ldr x9, [x9]
    add x21, x21, x9
#endif
#else
    mov x21, #0
#endif
    and x20, x20, #-512
    add x0, x21, #152
    mov x1, x19
    mov w2, #3584
    bl .LstepWrite
    add x0, x21, #168
    add x1, x19, #3584
    mov w2, #3584
    bl .LstepWrite
    add x0, x21, #184
    add x1, x19, #4096
    add x1, x1, #3072
    mov w2, #1024
    bl .LstepWrite
    add x0, x21, #186
    adr x1, .LstepHeader
    mov w2, #512
    bl .LpageWrite
#ifdef FUMA_SELF_TRANSFORM
    adr x9, .LruleVersion
    ldr w9, [x9]
    cmp w9, #1
    b.ne 7f
    // После приёмки STP2 фиксируем тело TRF2 до заголовка.
    add x19, x19, #40960
    mov x21, #1040
    mov x20, #0
.LwriteRulePage:
    mov x0, x19
    mov w1, #4104
    bl .Lcrc32Bytes
    str w0, [x19, #4104]
#ifdef FUMA_RESULT_RULE
    // За концом TRF3 и TRF4 нули уже сверены.
    cmp x21, #1040
    b.eq .LwriteFullRule
    ldr w2, [x19, #4100]
    add w2, w2, #511
    and w2, w2, #-512
    cmp w2, #3584
    b.hi .LwriteFullRule
    mov x0, x21
    mov x1, x19
    bl .LstepWrite
    b .LwriteRuleHeader
.LwriteFullRule:
#endif
    mov x0, x21
    mov x1, x19
    mov w2, #3584
    bl .LstepWrite
    add x0, x21, #8
    add x1, x19, #3584
    mov w2, #512
    bl .LstepWrite
.LwriteRuleHeader:
    add x0, x21, #9
    add x1, x19, #4096
    mov w2, #512
    bl .LpageWrite
#endif
7:
#endif
    adrp x9, .LsubOffset
    ldr x9, [x9, :lo12:.LsubOffset]
    cmp x9, #4096
    b.eq 1f
    and x9, x9, #-512
    adr x10, .LsubPending
    ldp x0, x1, [x10]
    add x1, x1, x9
    add x0, x0, #1
    add x0, x0, x9, lsr #9
    mov w2, #4096
    sub w2, w2, w9
    bl .LpageWrite
1:
#ifdef FUMA_BREAK_AFTER_DATA
    b .Lstop
#endif
    adr x1, .LsubRecord
    adr x9, .LsubPending
    ldr x0, [x9]
    mov w2, #512
    bl .LpageWrite
#ifdef FUMA_AUTO_ADVANCE
    adr x9, .LsubPending
    ldr x1, [x9, #8]
    adrp x0, .LverifiedPage
    add x0, x0, :lo12:.LverifiedPage
    mov x2, #4096
    bl memcpy
    // Только после публикации. Повторный выбор выполняют те же графы FUMA.
    adr x9, .LsubPending
    ldr x10, [x9]
    adr x11, .LlastPublished
    ldr x12, [x11]
    cmp x10, x12
    b.ls .Lfailure
    str x10, [x11]
    adr x11, .LcodeBank
    ldr w12, .LnextBank
    cbz w12, .Lstop
    str w12, [x11]
    stp xzr, xzr, [x9]
    adr x9, .LbranchOffset
    str xzr, [x9]
    adr x9, .LresultOffset
    stp xzr, xzr, [x9]
    adr x9, .Lattempt
    str xzr, [x9]
    adr x9, .LstepOffset
    str xzr, [x9]
    adr x9, .LsubOffset
    str xzr, [x9]
    adr x9, .LsubRecord
    mov w10, #'1'
    strb w10, [x9, #3]
    str wzr, [x9, #12]
    str xzr, [x9, #32]
    adr x9, .LstepHeader
    strb w10, [x9, #3]
    str wzr, [x9, #20]
    str xzr, [x9, #512]
    adr x9, .LruleVersion
    str wzr, [x9]
    adr x9, .Lrequest
    str wzr, [x9]
    adr x9, .Ldesc
    mov w10, #1
    strh w10, [x9, #14]
    mov w10, #3
    strh w10, [x9, #28]
    mov x0, xzr
    adr x1, .Lsector
    adr x9, .Lavail
    ldrh w10, [x9, #2]
    add w10, w10, #1
    adr x9, .LexpectedRead
    str w10, [x9]
    ldr w2, =(152 * 512)
    bl .LreadWindow
    b .LresumeCycle
#ifdef FUMA_TEST_FETCH_REBUILD
.balign 8
.LfetchResult: .incbin FUMA_FETCH_RESULT
.LfetchResultEnd:
#ifdef FUMA_FETCH_SECTOR
.balign 8
.LrecipeSectorRule: .incbin FUMA_FETCH_SECTOR
.LrecipeSectorRuleEnd:
#endif
#ifdef FUMA_FETCH_SAVE
.balign 8
.LfetchSlot: .incbin FUMA_FETCH_SLOT_RULE
.LfetchSlotEnd:
#endif
#endif
#ifdef FUMA_TEST_FETCH_NEXT
.balign 8
.LnewTranslator: .incbin FUMA_TEST_FETCH_NEXT
.LnewTranslatorEnd:
.balign 8
.LfetchSelector: .incbin FUMA_FETCH_SELECTOR
.LfetchSelectorEnd:
#ifdef FUMA_FETCH_LOAD
.balign 8
.LfetchBinding: .incbin FUMA_FETCH_BINDING
.LfetchBindingEnd:
.balign 8
.LrecipeRoot: .incbin FUMA_RECIPE_ROOT
.LrecipeRootEnd:
.balign 8
.LcodeMappings: .incbin FUMA_CODE_MAPPINGS
.LcodeMappingsEnd:
#endif
.pushsection .bss.probe, "aw", %nobits
.balign 8
#ifdef FUMA_FETCH_SECTOR
.balign 4096
.LfetchRecipe: .space 5120
.LrecipeSector: .space 8
#ifdef FUMA_TEST_FETCH_SHIFT
    .space 4096
#endif
#else
.LfetchRecipe: .space 4112
#endif
.popsection
#endif
.balign 8
.LframeSplit: .incbin FUMA_PROGRAM_SPLIT
.LframeSplitEnd:
.balign 8
.LprogramPA: .quad 0
.LextensionBytes: .word 0
.balign 8
.LbootFDT: .quad 0
.LcheckFrameBank:
    ldr x0, .LbootFDT
    cbz x0, .Lfailure
    ldr w9, [x0, #4]
    rev w9, w9
    adds x9, x0, x9
    b.cs .Lfailure
    cmp x2, x0
    b.ls .LframesDisjoint
    cmp x1, x9
    b.lo .Lfailure
.LframesDisjoint:
#ifdef FUMA_TEST_PAGE_BANK
    adrp x9, .LprogramFrame
    add x9, x9, :lo12:.LprogramFrame
    cmp x1, x9
    b.hs 1f
    adrp x9, image_end
    add x9, x9, :lo12:image_end
    cmp x1, x9
    b.lo 1f
    ldr w9, .LcodeBank
    cbz w9, 1f
    mov x2, #-1
1:
#endif
.LframeBankAllows: .incbin FUMA_PAGE_BANK_CODE
.LextensionPlan: .incbin FUMA_EXTENSION_RULE
.LextensionPlanEnd:
.balign 8
.LlastPublished: .quad 0
.LparentLength: .quad 0
.LsaveDecision: .word 0
.LdecisionLimit: .word 7
.balign 16
.LgrantSector: .zero 512
.LdecisionHeader: .zero 512
.LexpectedRead: .word 1
.LbankLimit: .word 0
.LbankCount: .word 0
.LcodeBank: .word 0
.LnextBank: .word 0
#ifdef FUMA_DISK_POLICIES
.LalternateUsed: .word 0
#endif
.LbankOwners: .zero 4 * FUMA_CODE_BANKS
.LownerSlot:
    ldr w10, .LcodeBank
    mov w11, #FUMA_VERSION_BYTES
    udiv w10, w10, w11
    ldr w11, .LbankCount
    cmp w10, w11
    b.hs .LbadBankGrant
    adr x9, .LbankOwners
    add x9, x9, x10, lsl #2
    ret
.LclaimBank:
    // Ноль означает успешный переход из свободного состояния.
    ldaxr w0, [x9]
    cbnz w0, 1f
    stlxr w13, w12, [x9]
    cbnz w13, .LclaimBank
    ret
1:  clrex
    ret
#ifdef FUMA_DISK_POLICIES
.LvalidatePolicy:
    ldr w9, [x3, #1012]
    cmp w9, w2
    b.ne .LbadBankGrant
    ldr w9, [x3, #1016]
    sub w10, w9, #2
    cmp w10, #1010
    b.hi .LbadBankGrant
1:  cmp w9, #1012
    b.hs 2f
    ldrb w10, [x3, x9]
    cbnz w10, .LbadBankGrant
    add w9, w9, #1
    b 1b
2:  mov x0, x3
    mov w1, #1020
    stp x3, x30, [sp, #-16]!
    bl .Lcrc32Bytes
    ldp x3, x30, [sp], #16
    ldr w9, [x3, #1020]
    cmp w0, w9
    b.ne .LbadBankGrant
    ret
#endif
.LchooseBank:
    adrp x0, .LbankRule
    add x0, x0, :lo12:.LbankRule
#ifdef FUMA_DISK_POLICIES
    ldr w1, [x0, #1016]
#else
    ldr x1, =(.LbankRuleEnd - .LbankRule)
#endif
    b .LnumericPair
#ifdef FUMA_DISK_POLICIES
    .pushsection .bss.probe, "aw", %nobits
    .balign 16
.LbankRule: .space 1024
.LretryRule: .space 1024
    .popsection
#else
.LbankRule: .incbin FUMA_BANK_RULE
.LbankRuleEnd:
#endif
.balign 4
#endif
#ifdef FUMA_SUB_IO
.LreportSubIO:
#ifdef FUMA_SUB_MEMORY
    adr x9, .LmemoryReport
#else
    adr x9, .LioReport
#endif
    ldp x10, x11, [x9]
    adr x9, .LtxMessage
    stp x10, x11, [x9]
    mov x6, #1
    b .LdispatchTx
#else
    b .Lstop
#endif
#ifdef FUMA_SUB_MEMORY
.LmeasureCode:
    adr x9, .LmemoryReport
#if defined(FUMA_SUB_PACKED) && !defined(FUMA_SUB_DIRECT)
    str x30, [sp, #-16]!
    // Отдельная страница принадлежит только этой пробе. До публикации
    // собираем 64 проверенные пары SUB/RET, сохраняя исходные страницы.
    adrp x10, .LpackedCode
    add x10, x10, :lo12:.LpackedCode
    adrp x11, .LchainGrant
    ldr w11, [x11, :lo12:.LchainGrant]
    add x11, x19, x11
    mov x12, #0
1:
    bl .LplacePacked
    sub x14, x0, #8
    cmp x14, x12
    b.ne .Lfailure
    ldr x13, [x10, x14]
    cbnz x13, .Lfailure
    ldr x13, [x11]
    cbz x13, .Lfailure
    str x13, [x10, x14]
    add x14, x10, x14
    dc cvau, x14
    add x11, x11, #4096
    mov x12, x0
    cmp x12, #512
    b.lo 1b
    strh w12, [x9, #14]
    // Повторная заявка на последнюю запись должна получить отказ.
    sub x12, x12, #8
    bl .LplacePacked
    cbnz x0, .Lfailure
    add x12, x12, #8
    dsb ish
1:
    sub x12, x12, #8
    add x14, x10, x12
    ic ivau, x14
    cbnz x12, 1b
    dsb ish
    isb
    // Сравниваем исполнение со старой цепочкой на новом аргументе.
    mov x12, #512
1:
    sub x11, x11, #4096
    sub x12, x12, #8
    mov w0, #32768
    blr x11
    mov w13, w0
    add x14, x10, x12
    mov w0, #32768
    blr x14
    cmp w0, w13
    b.ne .Lfailure
    cbnz x12, 1b
    ldr x30, [sp], #16
    mov w11, #4096
#else
    adrp x10, .LversionA
    add x10, x10, :lo12:.LversionA
    adr x11, .LrootGrant
    ldr w11, [x11, #4]
#ifdef FUMA_AUTO_ADVANCE
    // Корневая выдача описывает один банк. Считаем все выданные банки.
    ldr w12, .LbankCount
    mul w11, w11, w12
#endif
#endif
    lsr w12, w11, #12
    strh w12, [x9, #6]
    add x11, x10, x11
    mov w13, #0
    mov w14, #0
    mov w15, #0
    mrs x12, SCTLR_EL1
    tst x12, #1
    b.eq .Lfailure
1:
    at s1e1r, x10
    isb
    mrs x12, PAR_EL1
    tbnz x12, #0, 2f
    add w13, w13, #1
    ubfx x12, x12, #12, #36
    cmp x12, x10, lsr #12
    cinc w14, w14, eq
    ldr x12, [x10]
    cmp x12, #0
    cinc w15, w15, ne
2:
    add x10, x10, #4096
    cmp x10, x11
    b.lo 1b
    strh w13, [x9, #8]
    strh w14, [x9, #10]
    strh w15, [x9, #12]
    ret
.balign 8
.LmemoryReport:
    .ascii "FUMEM1"
    .zero 10
#endif
#ifdef FUMA_SUB_PACKED
.LplacePacked:
    stp x9, x10, [sp, #-48]!
    stp x11, x12, [sp, #16]
    str x30, [sp, #32]
    ldr x8, [x10, x12]
    cmp x8, #0
    cset w8, eq
    lsr x12, x12, #3
    bl .LpackedEnd
    ldr x30, [sp, #32]
    ldp x11, x12, [sp, #16]
    ldp x9, x10, [sp], #48
    ret
.LpackedEnd:
    adr x0, .Lplacement
    mov x1, #(.LplacementEnd - .Lplacement)
    b .LnumericPair
.Lplacement: .incbin FUMA_SUB_PACKED
.LplacementEnd:
#endif
.balign 8
.LsubRecord:
    .ascii "SUB1"
    .zero 507
    .byte 0xa5
#ifdef FUMA_SUB_STEP
.LstepWrite:
    // x20 — число уже подтверждённых байтов в целых секторах.
    cmp x20, x2
    b.lo 1f
    sub x20, x20, x2
    ret
1:  add x0, x0, x20, lsr #9
    add x1, x1, x20
    sub x2, x2, x20
    mov x20, #0
    b .LpageWrite
.balign 8
.LstepHeader:
    .ascii "STP1"
    .zero 507
    .byte 0xa5
    .quad 0
.LstepOffset: .quad 0
#endif
.LsubOffset: .quad 0
.LsubPending: .quad 0, 0
#endif
#ifdef FUMA_TRANSLATOR_RECORD
    adr x20, .Lsector + 113 * 512
    ldr w9, [x20, #8]
    cbnz w9, .LresumeChoiceRoot
    adr x9, .Lsector + 3 * 512
    ldp x10, x11, [x9]
    stp x10, x11, [x20]
    adr x0, .Loptimizer
    ldr w1, =(.LoptimizerEnd - .Loptimizer)
    bl .Lcrc32Bytes
    adrp x9, .Lrejected
    ldr x9, [x9, :lo12:.Lrejected]
    cmp x9, #0
    cset w10, ne
    stp w0, w10, [x20, #16]
    mov x0, x20
    mov w1, #24
    bl .Lcrc32Bytes
    mvn w9, w0
    stp w0, w9, [x20, #24]
    bl .LrestoreIO
    mov x0, #113
    mov x1, x20
    mov w2, #512
    bl .LpageWrite
#ifdef FUMA_BREAK_AFTER_CHOICE
    b .Lstop
#endif
    b .LappendChoiceRoot
.LresumeChoiceRoot:
    ldr x9, [x20, #512]
    cbnz x9, .LresumeChoiceMirror
    bl .LrestoreIO
.LappendChoiceRoot:
    // После FLUSH записи 113 дописываем только пустой корень.
    adr x9, .Lsector + 113 * 512
    add x1, x9, #512
    ldr x10, .LchoiceHeader
    str x10, [x1]
    ldp x10, x11, [x9]
    stp x10, x11, [x1, #8]
    ldp x10, x11, [x9, #16]
    stp x10, x11, [x1, #24]
    mov x0, #114
    mov w2, #512
    bl .LpageWrite
    b .LappendChoiceMirror
.LresumeChoiceMirror:
    ldr x9, [x20, #1024]
    cbnz x9, .LsaveTranslator
    bl .LrestoreIO
.LappendChoiceMirror:
    adr x1, .Lsector + 114 * 512
    mov x0, #115
    mov w2, #512
    bl .LpageWrite
.LsaveTranslator:
    adr x9, .Lsector + 113 * 512
    ldr w9, [x9, #20]
    cbnz w9, .Lstop
    adr x9, .Lsector + 116 * 512
    ldrb w9, [x9]
    cbnz w9, .Lstop
    bl .LrestoreIO
    adrp x1, .Lcompact
    add x1, x1, :lo12:.Lcompact
    mov x0, #116
    mov w2, #4096
    bl .LpageWrite
    b .Lstop
#endif
#ifdef FUMA_CYCLE_DISK
    adr x10, .Lsector
    ldr x11, [x10, #512]
    cbz x11, .LsaveAfterReplay
.LcopyRequest:
    // Неизменяемая заявка в секторе 20, граф в секторах 21–23.
    adr x9, .Lsector + 20 * 512
    ldr w10, [x9]
    cbz w10, .LplanCopies
    movz w11, #0x5546
    movk w11, #0x414d, lsl #16
    cmp w10, w11
    b.ne .Lfailure
    ldrb w22, [x9, #4]
    ldrb w10, [x9, #5]
    eor w10, w10, w22
    cmp w10, #255
    b.ne .Lfailure
    adr x0, .Lsector + 21 * 512
    ldrb w9, [x0, #FUMA_MIRROR_SIZE]
    cbz w9, 1f
    bl .LverifyCopySeed
    b 2f
1:  mov w1, #FUMA_MIRROR_SIZE
    bl .Lcrc32Bytes
    ldr w9, =FUMA_MIRROR_CRC
    cmp w0, w9
    b.ne .Lfailure
2:  ldr w19, .LcodeSector
    cmp w19, #64
    b.lo .Lfailure
    cmp w19, #104
    b.hi .Lfailure
    lsr w12, w19, #3
    sub w12, w12, #6
    mov w8, w22
    adr x0, .Lsector + 21 * 512
    mov x1, #FUMA_MIRROR_SIZE
    bl .LnumericPair
    cbz w0, .Lstop
    cmp w22, #7
    b.hi .Lfailure
    cmp w0, w22
    b.hi .Lfailure
    mov w21, w0
    mov w12, w21
    mov w8, #1
    adrp x0, .Lselector
    add x0, x0, :lo12:.Lselector
    mov x1, #FUMA_SELECTOR_SIZE
    bl .LnumericPair
    add w20, w0, #32
    add w9, w19, #8
    cmp x20, x9
    b.ne .Lfailure
    adr x9, .Lsector
    add x22, x9, x19, lsl #9
    add x10, x9, x20, lsl #9
    add x19, x21, #32
    add x24, x9, x19, lsl #9
    // Допускаем пустую страницу или точную копию после обрыва.
    mov x11, #4096
    mov x12, xzr
    mov x13, xzr
1:  sub x11, x11, #8
    ldr x14, [x10, x11]
    ldr x15, [x22, x11]
    orr x12, x12, x14
    eor x14, x14, x15
    orr x13, x13, x14
    cbnz x11, 1b
    cbz x12, 2f
    cbnz x13, .Lfailure
2:  mov x26, x12
    // Пустой хвост каталогов проверен до выбора источника.
    stp w21, w0, [x24]
    sub x9, x24, #512
    ldr x10, [x9, #8]
    str x10, [x24, #8]
    ldr w10, [x9, #16]
    ldr w11, [x9, #508]
    stp w10, w11, [x24, #16]
    mov x0, x24
    mov w1, #508
    bl .Lcrc32Bytes
    str w0, [x24, #508]
    mrs x21, SCTLR_EL1
    bl .LrestoreIO
    cbnz x26, 3f
    mov x0, x20
    mov x1, x22
    mov w2, #4096
    bl .LpageWrite
3:  mov x0, x19
    mov x1, x24
    mov w2, #512
    bl .LpageWrite
    // Только подтверждённый каталог становится источником следующего шага.
    bl .LresumeCopies
    adr x9, .Lsector + 21 * 512
    ldrb w9, [x9, #FUMA_MIRROR_SIZE]
    cbz w9, .Lstop
    mov x0, x22
    adr x1, .Lsector
    add x1, x1, x20, lsl #9
    mov x2, #256
    bl .LpageCopyChunks
    adr x9, .LcodeSector
    str w20, [x9]
    b .LcopyRequest
.LresumeCopies:
    dsb sy
    msr SCTLR_EL1, x21
    isb
    ret
.LverifyCopySeed:
    mov x15, x30
    mov w1, #1536
    bl .Lcrc32Bytes
    ldr w9, =FUMA_COPY_SEED_CRC
    cmp w0, w9
    b.ne .Lfailure
    ret x15
.LplanCopies:
    ldr w9, .LcodeSector
    cbz w9, .Lstop
    // Наличие второй программы включает автономную заявку.
    adr x0, .Lsector + 21 * 512
    ldrb w9, [x0, #FUMA_MIRROR_SIZE]
    cbz w9, .Lstop
    bl .LverifyCopySeed
    adr x9, .Lsector + 20 * 512
    mov x10, #64
    bl .LrequireBlank
    ldr w19, .LcodeSector
    cmp w19, #64
    b.lo .Lfailure
    cmp w19, #104
    b.hi .Lfailure
    adr x9, .Lsector
    add x9, x9, x19, lsl #9
    add x9, x9, #4096
    adr x10, .Lsector + 112 * 512
    mov w8, wzr
.LscanCopyPage:
    cmp x9, x10
    b.hs .LcopyBudget
    mov w11, #512
1:  ldr x12, [x9], #8
    cbnz x12, .LcopyBudget
    subs w11, w11, #1
    b.ne 1b
    add w8, w8, #1
    b .LscanCopyPage
.LcopyBudget:
    lsr w20, w19, #3
    sub w20, w20, #6
    add w21, w20, w8
    mov w12, w20
    adr x0, .Lsector + 21 * 512 + FUMA_MIRROR_SIZE
    mov x1, #FUMA_GOAL_SIZE
    bl .LnumericPair
    cbz w0, .Lstop
    cmp w0, w20
    b.ls .Lfailure
    cmp w0, w21
    b.hi .Lfailure
    adr x1, .Lsector + 20 * 512
    movz w9, #0x5546
    movk w9, #0x414d, lsl #16
    str w9, [x1]
    strb w0, [x1, #4]
    mvn w9, w0
    strb w9, [x1, #5]
    mrs x21, SCTLR_EL1
    bl .LrestoreIO
    mov x0, #20
    mov w2, #512
    bl .LpageWrite
    bl .LresumeCopies
    b .LcopyRequest
.LsaveAfterReplay:
    // Обратный обход вернул указатель к началу цепочки.
    mov w24, #64
    add x20, x20, #64, lsl #12
.LsaveCode:
#if defined(FUMA_AUTO_SEED) && !defined(FUMA_TEST_STEP)
    // Сохраняем продолжение до переключения отображения для VirtIO.
    stp x19, x20, [sp, #-32]!
    stp x21, x22, [sp, #16]
    mrs x10, SCTLR_EL1
    adr x9, .LsavedControl
    str x10, [x9]
#endif
    // Бит 0 — поколение, бит 1 — основной сектор занят фрагментом.
    lsr w21, w24, #5
    sub w21, w21, #1
    cmp w21, #1
    b.hi .Lfailure
    ldr x9, .Lfragment
    cbz x9, 7f
    cmp x9, x24
    b.ne .Lfailure
    orr w21, w21, #2
7:  bl .LpolicyAddress
    ldrb w9, [x0]
    cbnz w9, 6f
    adrp x0, .Lslots
    add x0, x0, :lo12:.Lslots
6:  mov x1, #FUMA_SLOT_SIZE
    bl .Ldecision
    mov w26, #0
.LcheckSlot:
    // Допуск ограничен своим поколением и свободным банком.
    and w9, w0, #1
    orr w9, w9, w0, lsr #3
    cmp w9, w21
    b.ne .LrejectSlot
    tst w0, #14
    b.ne .Lfailure
    mov w26, w0
    // Рабочий буфер индексируется логическим номером поколения.
    lsr x0, x24, #5
    sub x0, x0, #1
    adr x10, .Lsector
    add x10, x10, x0, lsl #9
    sub x11, x20, #32, lsl #12
1:  ldr x12, [x11]
    add x11, x11, #4096
    mvn x13, x12
    stp x12, x13, [x10]
    dc cvac, x10
    add x10, x10, #16
    cmp x11, x20
    b.lo 1b
    dsb sy
    bl .LrestoreIO
    ldr w9, .LnewPolicy
    cbz w9, 6f
    bl .LpolicyAddress
    mov x1, x0
    ldr w0, .LpolicyBank
    mov w2, #512
    bl .LpageWrite
6:  cmp w24, #64
    b.ne .LcheckPending
    adr x9, .Lsector + 33 * 512
    ldr w9, [x9]
    cbz w9, .LcheckPending
    // Публикуем копию двух секторов кода как новую общую страницу.
    // После обрыва допустимы только пустое место или полный точный повтор.
    // Даже целиком нулевая опубликованная страница занята.
    adr x9, .Lsector + 34 * 512
    ldr w10, [x9]
    cbnz w10, 2f
    adr x9, .Lsector + 64 * 512
    mov x10, #512
1:  ldr x11, [x9], #8
    cbnz x11, 2f
    subs x10, x10, #1
    b.ne 1b
    adr x0, .Lsector
    adr x1, .Lsector + 64 * 512
    mov x2, #64
    bl .LpageCopyChunks
    mov x0, #64
    adr x1, .Lsector + 64 * 512
    mov w2, #4096
    bl .LpageWrite
    b 4f
2:  adr x9, .Lsector + 64 * 512
    adr x10, .Lsector
    mov x11, #128
3:  ldr x12, [x9], #8
    ldr x13, [x10], #8
    cmp x12, x13
    b.ne .Lfailure
    subs x11, x11, #1
    b.ne 3b
    mov x10, #384
    bl .LrequireBlank
4:  adr x9, .Lsector + 34 * 512
    ldr w10, [x9]
    cbnz w10, .LcheckPending
    mov w10, #2
    mov w11, #32
    stp w10, w11, [x9]
    adr x10, .Lsector + 33 * 512
    ldr x11, [x10, #8]
    str x11, [x9, #8]
    adr x0, .Lsector + 64 * 512
    mov w1, #4096
    bl .Lcrc32Bytes
    adr x9, .Lsector + 34 * 512
    str w0, [x9, #16]
    mov x0, x9
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .Lsector + 34 * 512
    str w0, [x1, #508]
    mov x0, #34
    mov w2, #512
    bl .LpageWrite
    bl .LbindCatalog
.LcheckPending:
    ldr w9, .LpendingCount
    cbz w9, 8f
    cmp w9, w24
    b.ne .Lfailure
    // Сверяем восстановленный код с намерением до первой записи.
    bl .LcycleRoot
    mov x19, #1024
    bl .LcheckRecord
    cbz x10, .Lfailure
    b 9f
8:  mov x19, #2
    bl .LwriteRecord
9:
    lsr x0, x24, #5
    sub x0, x0, #1
    adr x1, .Lsector
    add x1, x1, x0, lsl #9
    ldr x9, .Lfragment
    cbz x9, 8f
    cmp x9, x24
    b.ne .Lfailure
    mov x15, x1
    add x14, x1, #8192
    bl .LmatchPrefix
8:  mov x0, x26
    mov w2, #512
    bl .LpageWrite
#ifdef FUMA_BREAK_AFTER_DATA
    b .Lstop
#endif
    b .LpublishRoot
#endif
    b .Lstop
#ifdef FUMA_CYCLE_DISK
.balign 8
.LcycleIO: .zero 24
.LverifiedCRC: .word 0
.LsecondCRC: .word 0
.LcodeSector: .word 0
#ifdef FUMA_AUTO_SEED
.LpublishFirst: .word 0
.balign 8
.LsavedControl: .quad 0
#endif
.LbindCatalog:
    mov x17, x30
    adr x0, .Lsector + 34 * 512
    mov w1, #508
    ldr w4, .LsecondCRC
    mvn w4, w4
    bl .Lcrc32Continue
    adr x9, .LsecondCRC
    str w0, [x9]
    ret x17
.LrejectSlot:
#ifdef FUMA_EXPECT_OCCUPIED
    // Контрольный образ подтверждает только отказ для пары (1, 0).
    cmp w21, #1
    b.ne .Lfailure
    cbnz w0, .Lfailure
    b .Lstop
#else
    // Исправляем только предложение адреса до намерения и внешней записи.
    cbnz w26, .Lfailure
    mov w26, #1
    mov w8, w0
    mov w12, w21
    adrp x0, .Lrepair
    add x0, x0, :lo12:.Lrepair
    mov x1, #FUMA_REPAIR_SIZE
    bl .LnumericPair
    cmp w0, #1
    b.ne .Lfailure
    mov w8, w0
    bl .LpolicyAddress
    mov x19, x0
    ldrb w9, [x19]
    cbnz w9, .Lfailure
    sub sp, sp, #16
    bl .Lformat
    adrp x0, .Lbuilder
    add x0, x0, :lo12:.Lbuilder
    mov x1, #FUMA_BUILDER_SIZE
    bl .LrunGraph
    add sp, sp, #16
    // FUMA выпускает целый граф. Копируем его без правки байтов.
    cmp x0, #FUMA_SLOT_SIZE
    b.ne .Lfailure
    mov x2, x0
    mov x0, x19
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #2048
    bl memcpy
    add x0, x19, #256
    adrp x1, .Lchoice
    add x1, x1, :lo12:.Lchoice
    mov x2, #256
    bl memcpy
    bl .LtestPolicy
    adr x9, .LnewPolicy
    str w26, [x9]
    mov x0, x19
    mov x1, #FUMA_SLOT_SIZE
    bl .Ldecision
    b .LcheckSlot
#endif
.LnewPolicy: .word 0
.LpolicyBank: .word 18
.LpolicyAddress:
    ldr w9, .LpolicyBank
    cbnz w9, 1f
    adrp x0, .Lslots
    add x0, x0, :lo12:.Lslots
    ret
1:
    adr x0, .Lsector
    add x0, x0, x9, lsl #9
    ret
// Проверяем каждую заявку по разметке диска независимо от исходной таблицы.
.LtestPolicy:
    stp x21, x30, [sp, #-16]!
    bl .LpolicyAddress
    ldr w9, .LpolicyBank
    cmp w9, #18
    b.eq 1f
    mov x15, x0
    adr x14, .Lsector + 18 * 512
    bl .LmatchPrefix
    ldr w9, .LpolicyBank
    cmp w9, #112
    b.ne 1f
    adr x14, .Lsector + 19 * 512
    bl .LmatchPrefix
1:  bl .LpolicyAddress
    add x0, x0, #256
    mov w1, #256
    bl .Lcrc32Bytes
    ldr w9, =FUMA_CHOICE_CRC
    cmp w0, w9
#if defined(FUMA_CYCLE_DIAGNOSTICS) && !defined(FUMA_EXPECT_SLOT_REFUSAL)
    b.ne .LslotBadCRC
#else
    b.ne .Lfailure
#endif
    bl .LpolicyAddress
    // Два массива по четыре числа 0…99 занимают до 29 байт JSON.
    stp x19, x20, [sp, #-48]!
    add x20, sp, #48
    mov w9, #93
    strb w9, [x20, #-1]!
    bl .LcollectFourSlots
    mov w9, #44
    strb w9, [x20, #-1]!
    adrp x0, .Lslots
    add x0, x0, :lo12:.Lslots
    bl .LcollectFourSlots
    mov w9, #91
    strb w9, [x20, #-1]!
    mov x2, x20
    add x3, sp, #48
    sub x3, x3, x2
    adrp x0, .LslotMask
    add x0, x0, :lo12:.LslotMask
    mov x1, #FUMA_SLOT_MASK_SIZE
    bl .LrunGraph
    mov x13, #0
    bl .LparseDecision
    ldp x19, x20, [sp], #48
    cmp w0, #3
    b.hi .Lfailure
    mov w21, w0
    bl .LpolicyAddress
    add x0, x0, #256
    mov x1, #FUMA_CHOICE_SIZE
    bl .Ldecision
#ifdef FUMA_EXPECT_SLOT_REFUSAL
    // Контрольный образ принимает только явный отказ графа для двух непригодных программ.
    cbnz w21, .Lfailure
    cmp w0, #99
    b.eq .Lstop
    b .Lfailure
#elif defined(FUMA_CYCLE_DIAGNOSTICS)
    cbnz w21, .LslotDecisionReady
    cmp w0, #99
    b.ne .Lfailure
    bl .LrestoreConsoleIO
    adr x9, .LslotRefusalMessage
    b .LsendSlotResult
.LslotBadCRC:
    bl .LrestoreConsoleIO
    adr x9, .LslotCRCMessage
.LsendSlotResult:
    ldp x10, x11, [x9]
    adr x9, .LtxMessage
    stp x10, x11, [x9]
    mov x6, #1
    b .LdispatchTx
    .balign 8
.LslotCRCMessage: .ascii "FUMA:SLOTCRC:01\n"
.LslotRefusalMessage: .ascii "FUMA:SLOTERR:99\n"
#ifdef FUMA_BANK_REPORT
// Передаём в FUMA банк, смещение отвергнутой записи и границы программы.
.LbankRecordRejected:
    sub x13, x12, #16
    b .LbankReport
.LbankWordRejected:
    sub x13, x10, #8
.LbankReport:
    adr x9, .Lsector
    sub x13, x13, x9
    ldr w12, .LpolicyBank
    adr x9, .Lsector + 18 * 512
    ldrb w14, [x9]
    ldrb w8, [x9, #(255 + FUMA_CHOICE_SIZE)]
    adr x0, .LbankGraph
    mov x1, #(.LbankGraphEnd - .LbankGraph)
    bl .LpageNumbers
    cmp w0, #18
    b.eq 1f
    cmp w0, #19
    b.ne .Lfailure
    bl .LrestoreConsoleIO
    adr x9, .Lbank19Message
    b .LsendSlotResult
1:  bl .LrestoreConsoleIO
    adr x9, .Lbank18Message
    b .LsendSlotResult
.Lbank18Message: .ascii "FUMA:SLOTERR:18\n"
.Lbank19Message: .ascii "FUMA:SLOTERR:19\n"
.LbankGraph: .incbin FUMA_BANK_REPORT
.LbankGraphEnd:
.balign 4
#endif
.LslotDecisionReady:
#endif
    cbnz w0, 2f
    tst w21, #1
    b.eq .Lfailure
    adr x9, .LpolicyBank
    str wzr, [x9]
    ldp x21, x30, [sp], #16
    ret
2:  cmp w0, #18
    b.ne .Lfailure
    lsr w21, w21, #1
    cbz w21, .Lfailure
    // Связываем второй корень с содержимым независимо от банка 18 или 19.
    bl .LpolicyAddress
    mov w1, #512
    ldr w4, .LverifiedCRC
    mvn w4, w4
    bl .Lcrc32Continue
    adr x9, .LsecondCRC
    str w0, [x9]
    ldp x21, x30, [sp], #16
    ret
// Транспорт собирает ответы справа налево. Граф на диске определяет пригодность.
.LcollectFourSlots:
    str x30, [sp, #-16]!
    mov x19, x0
    mov w21, #3
    mov w9, #93
1:  strb w9, [x20, #-1]!
    mov x0, x19
    mov x1, #FUMA_SLOT_SIZE
    bl .Ldecision
    mov w8, w0
    mov x2, x20
    bl .LformatAt
    mov x20, x2
    mov w9, #44
    subs w21, w21, #1
    b.ge 1b
    mov w9, #91
    strb w9, [x20, #-1]!
    ldr x30, [sp], #16
    ret
// Вход — одна цифра в w21, ответ — целое от 0 до 99.
.Ldecision:
    mov w9, #1
    b 1f
.LreserveDecision:
    mov w9, #2
1:  stp x30, x9, [sp, #-32]!
    add w9, w21, #48
    strb w9, [sp, #16]
    add x2, sp, #16
    mov x3, #1
    bl .LrunGraph
    ldp x30, x13, [sp], #32
    b .LparseDecision
.LpendingCount: .word 0
.balign 8
.Lfragment: .quad 0
// x14 — исходный сектор, x15 — полная версия. Допустим только
// совпадающий непустой префикс с полностью нулевым хвостом.
.LmatchPrefix:
    mov x16, #512
5:  subs x16, x16, #1
    b.eq .Lfailure
    ldrb w9, [x14, x16]
    cbz w9, 5b
    cmp x16, #511
    b.eq .Lfailure
6:  ldrb w9, [x14, x16]
    ldrb w10, [x15, x16]
    cmp w9, w10
    b.ne .Lfailure
    subs x16, x16, #1
    b.pl 6b
    ret
.LrestoreIO:
#ifdef FUMA_AUTO_ADVANCE
    adr x9, .LcycleIO
    ldp x27, x28, [x9]
    ret
#endif
.LrestoreConsoleIO:
#ifdef FUMA_AUTO_ADVANCE
    ret
#endif
    adr x9, .LcycleIO
    ldp x27, x28, [x9]
    ldr x10, [x9, #16]
    dsb sy
    msr SCTLR_EL1, x10
    isb
    ret
// Запись либо полностью пуста, либо точно совпадает с вычисленным корнем.
.LcheckRecord:
    add x12, x1, x19
    ldp x10, x11, [x12], #16
    orr x13, x10, x11
    cbz x13, 5f
    cmp x10, x2
#ifdef FUMA_BANK_REPORT
    b.ne .LbankRecordRejected
#else
    b.ne .Lfailure
#endif
    cmp x11, x3
    b.ne .Lfailure
    mov x10, #1
5:  mov x13, #62
6:  ldr x11, [x12], #8
    cbnz x11, .Lfailure
    subs x13, x13, #1
    b.ne 6b
    ret
.LemptySecond:
    adr x10, .Lsector
    add x11, x10, #8192
    mov x12, #512
7:  subs x12, x12, #8
    ldr x13, [x11, #512]
    cbnz x13, .Lfailure
    add x11, x11, #8
    b.ne 7b
    add x10, x10, #512
    mov x12, #4
5:  mov x13, #64
6:  ldr x11, [x10], #8
#ifdef FUMA_BANK_REPORT
    cbnz x11, .LbankWordRejected
#else
    cbnz x11, .Lfailure
#endif
    subs x13, x13, #1
    b.ne 6b
    add x10, x10, #512
    subs x12, x12, #1
    b.ne 5b
    ret
.LresumePublication:
    cmp x24, #64
    b.eq 5f
    bl .LemptySecond
5:  bl .LrestoreIO
    adr x9, .Lavail
    ldrh w22, [x9, #2]
    cmp w20, #1
    b.eq 6f
    mov x19, #0
    bl .LwriteRecord
    add w22, w22, #2
6:  bl .LconfirmRoot
    adr x9, .Lavail
    ldrh w10, [x9, #2]
    add w22, w22, #2
    cmp w10, w22
    b.ne .Lfailure
    b .Lstop
.LpublishRoot:
    mov x19, #0
    bl .LwriteRecord
    bl .LconfirmRoot
#if defined(FUMA_AUTO_SEED) && !defined(FUMA_TEST_STEP)
    ldr x21, .LsavedControl
    bl .LresumeCopies
    ldp x21, x22, [sp, #16]
    ldp x19, x20, [sp], #32
    cmp w24, #32
    b.eq .LnextVersion
    cmp w24, #64
    b.ne .Lfailure
    // Повторно проверяем опубликованную страницу перед планированием.
    adr x21, .Lsector + 32 * 512
    add x0, x21, #1024
    bl .LpageCatalog
    cmp w0, #2
    b.ne .Lfailure
    adr x9, .Lsector
    sub x10, x1, x9
    lsr x10, x10, #9
    adr x9, .LcodeSector
    str w10, [x9]
    b .LcopyRequest
#else
    b .Lstop
#endif
.LconfirmRoot:
    mov x19, #4
.LwriteRecord:
    mov x21, x30
    bl .LcycleRoot
    add x0, x0, x19
    add x1, x1, x19, lsl #9
    stp x2, x3, [x1]
    mov w2, #512
    bl .LpageWrite
    ret x21
// x24 — число версий. Возвращаем сектор, буфер и пару слов корня.
.LcycleRoot:
    mov x17, x30
    adr x0, .Lsector
    lsl w1, w24, #4
    bl .Lcrc32Bytes
    ldr w2, .LverifiedCRC
    ldr w3, .LsecondCRC
    cmp x24, #64
    csel w2, w3, w2, eq
    orr x2, x2, x0, lsl #32
    mov w3, w24
    mvn w4, w24
    orr x3, x3, x4, lsl #32
    lsr x0, x24, #5
    add x0, x0, #1
    adr x1, .Lsector
    add x1, x1, x0, lsl #9
    ret x17
#include "запись-страницы-vz.S.inc"
#include "копирование-страницы-vz.S.inc"
    .set page_bytes, 4096
    .set page_first_sector, 8
    .set page_second_sector, 16
#include "каталог-страниц.S.inc"
#include "crc32-байты.S.inc"
    .ltorg
#endif

// В eval_buffer: код JSON с 512, выражение с 2048, перед ним заголовок
// графа эталонного исполнения, за ним отдельный буфер ответа интерпретатора.
.Ltranslate:
#if defined(FUMA_OPTIMIZER) || defined(FUMA_TRANSLATOR_RECORD)
    adrp x0, .Lcompact
    add x0, x0, :lo12:.Lcompact
#ifdef FUMA_TRANSLATOR_RECORD
    adr x9, .Lsector + 116 * 512
    ldrb w10, [x9]
    cmp w10, #0
    csel x0, x9, x0, ne
#endif
    adrp x1, .LcompactSize
    ldr x1, [x1, :lo12:.LcompactSize]
    adrp x9, .Lrejected
    ldr x9, [x9, :lo12:.Lrejected]
#ifdef FUMA_SUB_CHILD
    cbnz x9, 1f
    adrp x9, .LsubCandidateSize
    ldr x9, [x9, :lo12:.LsubCandidateSize]
    cbz x9, 1f
    mov x1, x9
    adrp x0, .LsubCandidate
    add x0, x0, :lo12:.LsubCandidate
    b 1f
#else
    cbz x9, 1f
#endif
#endif
    adrp x0, .Ltranslator
    add x0, x0, :lo12:.Ltranslator
    mov x1, #(.LtranslatorEnd - .Ltranslator)
1:
#ifdef FUMA_TEST_FETCH_NEXT
    // Связываем вторую страницу с графом, фактически переданным исполнителю.
    add x9, x19, #4096
    cmp x20, x9
    b.ne .LfetchTranslate
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
    mrs x10, VBAR_EL1
    adr x11, .LfetchVectors
    cmp x10, x11
    b.eq .LuseFetchRecipe
    cbz x1, .LbadBankGrant
    cmp x1, #4096
    b.hi .LbadBankGrant
    stp x0, x1, [sp, #-48]!
    stp x2, x3, [sp, #16]
    stp x9, x30, [sp, #32]
    str x20, [x9]
    str w1, [x9, #8]
    mov x2, x1
    mov x1, x0
    add x0, x9, #16
    bl memcpy
    ldp x0, x1, [sp]
    bl .Lcrc32Bytes
    ldp x9, x30, [sp, #32]
    str w0, [x9, #12]
    ldp x2, x3, [sp, #16]
    ldp x0, x1, [sp], #48
    b .LfetchTranslate
.LuseFetchRecipe:
    // Обработчик разрешил ровно одну трансляцию по историческому графу.
    ldr w10, [sp, #56]
    cmp w10, #2
    b.ne .LbadBankGrant
    str wzr, [sp, #56]
    add x0, x9, #16
    ldr w1, [x9, #8]
.LfetchTranslate:
#endif
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #512
    b .Levaluate
.LrunGraph:
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #2048
.Levaluate:
    mov x7, #512
.LevaluateSized:
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    b .LevaluateIsolated
#ifdef FUMA_BRANCH_FOLD
.LmeasureTrial:
    mov x2, x20
    mov x3, x21
    mov x7, #4096
    adrp x4, workspace
    add x4, x4, :lo12:workspace
    mov x5, #(1 << 20)
    b .LmeasureIsolated
#endif

.Lcompare:
    // Исполняем исходное выражение из первого графа независимо от выпуска.
    stp x24, x30, [sp, #-16]!
    mov w0, w25
    blr x20
#ifdef FUMA_BAD_LAST_COMPARE
    cmp w24, #63
    b.ne 1f
    cmp w25, #256
    cinc w0, w0, eq
1:
#endif
    mov w27, w0
    sub sp, sp, #16
    mov w8, w25
    bl .Lformat
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #2048
    mov x1, x28
    add x6, x0, #1536
    mov x23, x6
#ifdef FUMA_FETCH_LOAD
    // Граф допуска использовал буфер результата. Исходник остался в рецепте.
    adrp x0, .LfetchRecipe
    add x0, x0, :lo12:.LfetchRecipe
    add x0, x0, #4096
    add x0, x0, #16
#endif
    bl .Levaluate
    cmp x0, #10
    b.hi .Lfailure
    mov x24, x0
    mov w8, w27
    bl .Lformat
    cmp x3, x24
    b.ne .Lfailure
    mov x0, x23
    mov x1, x2
    mov x2, x3
    bl memcmp
    add sp, sp, #16
    cbnz w0, .Lfailure
    ldp x24, x30, [sp], #16
    ret

.Lformat:
    add x2, sp, #16
.LformatAt:
    mov w9, #10
    mov x3, #0
.Ldecimal:
    udiv x10, x8, x9
    msub x11, x10, x9, x8
    add w11, w11, #48
    strb w11, [x2, #-1]!
    add x3, x3, #1
    mov x8, x10
    cbnz x8, .Ldecimal
    ret

.LbuildSum:
    sub sp, sp, #32
    str x30, [sp, #16]
    bl .Lformat
#ifdef FUMA_SUB_DISK
    adr x0, .LsubNext
    mov x1, #(.LsubNextEnd - .LsubNext)
#else
    adrp x0, .LnextSum
    add x0, x0, :lo12:.LnextSum
    mov x1, #(.LnextSumEnd - .LnextSum)
#endif
    bl .LrunGraph
    ldr x30, [sp, #16]
    add sp, sp, #32
    cmp x0, #512
    b.hi .Lfailure
    cbz x0, .Lfailure
    mov x3, x0
    // Результат первого графа остаётся входом второго до конца вызова.
    adrp x2, eval_buffer
    add x2, x2, :lo12:eval_buffer
    add x2, x2, #2048
    ret
.LpublishVersion:
    mov x23, x30
    mov w8, w21
#ifdef FUMA_FETCH_LOAD
    mrs x9, VBAR_EL1
    adr x10, .LfetchVectors
    cmp x9, x10
    b.ne .LbuildLiveSource
    adrp x1, .LfetchRecipe
    add x1, x1, :lo12:.LfetchRecipe
    ldr w28, [x1, #4624]
    sub x9, x28, #1
    cmp x9, #511
    b.hi .LbadBankGrant
    add x1, x1, #4096
    add x1, x1, #16
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #2048
    mov x2, x28
    bl memcpy
    mov x2, x0
    mov x3, x28
    b .LsourceReady
.LbuildLiveSource:
#endif
    bl .LbuildSum
    mov x28, x3
#ifdef FUMA_FETCH_LOAD
.LsourceReady:
#endif
#ifdef FUMA_SUB_RETRY
    cbnz x20, 1f
    cbz x25, 1f
    adrp x0, eval_buffer
    add x0, x0, :lo12:eval_buffer
    add x0, x0, #4096
    mov x1, x25
    sub x6, x0, #3584
    bl .Levaluate
    b 2f
1:
#endif
    bl .Ltranslate
2:
    cmp x0, #512
    b.hi .Lfailure
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #512
    add x2, x1, x0
#include "восемь-байтов-json.S.inc"
#ifdef FUMA_CYCLE_DISK
    b .LcheckCode
.LinstallCode:
    mov x23, x30
#endif
.LcheckCode:
#ifdef FUMA_TEST_RESTORED_IMM12
    // Искажаем только последнюю пробу восстановленного транслятора.
    cbnz x20, 9f
    cbnz x25, 9f
    cmp x21, #4095
    b.ne 9f
#ifndef FUMA_TEST_BAD_PARENT
    ldr w9, .Lattempt
    cbnz w9, 9f
#endif
    eor x3, x3, #1024
9:
#endif
#if defined(FUMA_OPTIMIZER) || defined(FUMA_TRANSLATOR_RECORD)
    ubfx x8, x3, #10, #12
    cmp x8, x21
    b.eq 1f
#ifdef FUMA_FETCH_LOAD
    // Для исторического выпуска несовпадение операнда окончательно.
    mrs x9, VBAR_EL1
    adr x10, .LfetchVectors
    cmp x9, x10
    b.ne .LrejectSubStep
    // После вызова транслятора x17 по ABI свободен. Как и при публикации,
    // находим запись по странице восстанавливаемого кода.
    and x13, x20, #-4096
    FUMA_CODE_PTE x13
    ldr x9, [x17]
    tbz x9, #53, .LbadBankGrant
    mov w0, #28
    b .LchoiceFault
#endif
#ifdef FUMA_TRANSLATOR_RECORD

    adr x9, .Lsector + 113 * 512
    ldr w9, [x9, #8]
    cbnz w9, .Lfailure
#endif
#ifdef FUMA_SUB_STEP
.LrejectSubStep:
#ifdef FUMA_SUB_RETRY
    cbnz x20, 8f
    cbz x25, 8f
    ldp x23, x28, [sp, #16]
    ldp x20, x21, [sp], #32
    mov w0, #28
    b .LretryStep
8:
#endif
    adr x9, .LsubPending
    ldr x9, [x9]
#ifdef FUMA_AUTO_ADVANCE
    cbnz x9, .LrejectPending
.LretryRestored:
    // До размещения кода допускается один переход к родителю по решению FUMA.
    cbnz x20, .LrejectRestored
    ldr x9, .LlastPublished
    cbnz x9, .LrejectRestored
    ldr x9, .LparentLength
    cbz x9, .LrejectRestored
    ldr w8, .Lattempt
    mov w12, #28
    bl .LchooseRetry
    cmp w0, #1
    b.ne .LrejectRestored
    adr x9, .Lattempt
    ldr w10, [x9]
    cbnz w10, .LrejectRestored
    mov w10, #28
    stp w0, w10, [x9]
    adrp x0, .LsubCandidate
    add x0, x0, :lo12:.LsubCandidate
    adrp x1, .LverifiedPage
    add x1, x1, :lo12:.LverifiedPage
    mov x2, #4096
    bl memcpy
#ifdef FUMA_TEST_RESTORED_IMM12
    // Независимое чтение SUB5 из контрольного диска после выбора родителя.
    mov x0, #703
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #40960
    mov w2, #4608
    bl .LreadWindow
    adrp x1, eval_buffer
    add x1, x1, :lo12:eval_buffer
    add x1, x1, #40960
    ldr w9, [x1, #4]
    ldr x10, .LparentLength
    cmp x9, x10
    b.ne .Lfailure
    add x1, x1, #512
    adrp x0, .LsubCandidate
    add x0, x0, :lo12:.LsubCandidate
    mov x2, #4096
    bl memcmp
    cbnz w0, .Lfailure
#endif
    ldr x21, .LparentLength
    adrp x9, .LsubCandidateSize
    str x21, [x9, :lo12:.LsubCandidateSize]
    b .LnewChoice
.LrejectRestored:
    mov w0, #28
    b .LchoiceFault
.LrejectPending:
#else
    cbz x9, .Lfailure
#endif
#endif
    // Отказ дописываем отдельно. До публикации повторяем выпуск исходным графом.
    adrp x9, .Lrejected
    ldr x10, [x9, :lo12:.Lrejected]
    cbnz x10, .Lfailure
    mov x10, #1
    str x10, [x9, :lo12:.Lrejected]
    mov x30, x23
    b .LpublishVersion
1:
#endif
    // Профиль разрешает ровно одну операцию W0,W0,#imm12 без сдвига и RET.
    mov x8, x3
    bfc x8, #10, #12
#ifdef FUMA_SUBTRACT
    movz x9, #0x5100, lsl #16
#else
    movz x9, #0x1100, lsl #16
#endif
    movk x9, #0x03c0, lsl #32
    movk x9, #0xd65f, lsl #48
    cmp x8, x9
#ifdef FUMA_SUB_STEP
    b.ne .LrejectSubStep
    // Пробный выпуск заканчивается после проверки обоих слов ARM64.
    cbnz x20, 1f
    ret x23
1:
#else
    b.ne .Lfailure
#endif
#ifdef FUMA_SUB_DIRECT
    adrp x9, .LchainGrant
    add x9, x9, :lo12:.LchainGrant
    cmp x25, x9
    b.ne 1f
    // Сверяем адрес с выданной областью перед единственной записью.
    ldp w9, w10, [x25]
    sub x11, x20, x19
    cmp x11, x10
    b.hs .Lfailure
    add x9, x9, x24, lsl #3
    cmp x11, x9
    b.ne .Lfailure
    ldr x0, [x20]
    cbnz x0, .Lfailure
    b 2f
1:
#endif
    bl .LvalidateDestination
2:
#ifdef FUMA_SKIP_PAGE
    cmp w0, #3
    b.ne .Lfailure
    cmp x8, #4096
    b.ne .Lfailure
    ldr x10, [x20]
    cbnz x10, .Lfailure
    b .Lstop
#endif
    cbnz w0, .Lfailure
#ifdef FUMA_AUTO_ADVANCE
    // Повторно открываем только незавершённую страницу последовательности.
    and x13, x20, #-4096
    FUMA_CODE_PTE x13
    orr x14, x13, #0x700
    orr x14, x14, #3
    orr x14, x14, #0x60000000000000
    ldr x15, [x17]
    tst x20, #4095
    b.ne .LappendPacked
    cmp x15, x14
    b.ne .LbadBankGrant
    b .LemitWritable
.LappendPacked:
    add x9, x19, #8192
    cmp x13, x9
    b.ne .LbadBankGrant
    bic x9, x14, #0x20000000000000
    orr x9, x9, #0x80
    cmp x15, x9
    b.ne .LbadBankGrant
    bl .LchangeCodeAccess
.LemitWritable:
#endif
#ifdef FUMA_FETCH_SECTOR
    mov x16, x20
    add x9, x19, #4096
    cmp x20, x9
    b.ne .LfetchStore
    adrp x9, .LfetchRecipe
    add x9, x9, :lo12:.LfetchRecipe
    ldr w10, [x9, #4632]
    add x16, x20, x10
.LfetchStore:
#define FUMA_STORE_TARGET x16
#else
#define FUMA_STORE_TARGET x20
#endif
    str x3, [FUMA_STORE_TARGET]
#ifdef FUMA_SUB_MEMORY
    adr x9, .LmemoryReport
    ldrh w10, [x9, #14]
    add w10, w10, #8
    strh w10, [x9, #14]
#endif
    dc cvau, FUMA_STORE_TARGET
    dsb ish
    ic ivau, FUMA_STORE_TARGET
#undef FUMA_STORE_TARGET
    dsb ish
    isb
#ifdef FUMA_TEST_SEALED_STORE
    mrs x12, VBAR_EL1
    adr x13, .LsealVectors
    msr VBAR_EL1, x13
    isb
    blr x20
    b .LbadBankGrant
.LexecuteDenied:
    msr VBAR_EL1, x12
    isb
#endif
#ifdef FUMA_TEST_FETCH_REBUILD
    // В обработчике сравниваем ещё не исполняемую страницу с исходной.
    mrs x9, VBAR_EL1
    adr x10, .LfetchVectors
    cmp x9, x10
    b.ne .LnoFetchCheck
    mov x0, x20
    mov w1, #4096
    bl .Lcrc32Bytes
    ldr w9, [sp, #48]
    cmp w0, w9
    b.eq .LnoFetchCheck
    ldr x9, [x17]
    tbz x9, #53, .LbadBankGrant
    mov w0, #30
    b .LchoiceFault
.LnoFetchCheck:
#endif
#ifdef FUMA_AUTO_ADVANCE
    ldr x14, [x17]
    bic x14, x14, #0x20000000000000
    orr x14, x14, #0x80
    bl .LchangeCodeAccess
#endif
    ret x23
#ifdef FUMA_AUTO_ADVANCE
#include "смена-прав-кода.S.inc"
#endif

// w0 возвращает причину отказа, x20 и код в x3 сохраняются.
.LvalidateDestination:
    // [смещение, начало, конец, есть предшественник или начало, цель пуста].
    // Недоступные наблюдения остаются нулями.
    stp x3, x30, [sp, #-80]!
    adr x10, .Lobservations
    ldr w11, [x10]
    str w11, [sp, #72]
    mov w11, #93
    strb w11, [sp, #76]
    mov w11, #49
    mov w0, #1
    // Сверяем границы и выравнивание до чтения целевого адреса.
#ifdef FUMA_AUTO_ADVANCE
    bl .LownerSlot
    ldar w10, [x9]
    cmp w10, #1
    b.ne .LbadBankGrant
    mov w11, #49
#endif
    adrp x9, .LversionA
    add x9, x9, :lo12:.LversionA
#ifdef FUMA_AUTO_ADVANCE
    ldr w10, .LcodeBank
    add x9, x9, x10
#endif
    sub x8, x20, x9
    ldp w12, w13, [x25]
    cmp x8, x12
    b.lo 2f
    cmp x8, x13
    b.hs 2f
    cmp x8, #(FUMA_VERSION_BYTES / 4096), lsl #12
    b.hs 2f
    mov w0, #2
    tst x8, #4095
    b.ne 2f
    mov w0, #3
    // При последовательном выпуске ненулевой предшественник обязателен.
    cmp x8, x12
    b.eq 1f
    sub x10, x20, #4096
    ldr x10, [x10]
    cbz x10, 2f
1:  strb w11, [sp, #73]
    ldr x10, [x20]
    mov w0, #4
    cbnz x10, 2f
    strb w11, [sp, #75]
    mov w0, wzr
2:  stp x0, x8, [sp, #16]
    add x2, sp, #72
    mov x8, x13
    bl .LformatAt
    mov w11, #44
    strb w11, [x2, #-1]!
    mov x8, x12
    bl .LformatAt
    mov w11, #44
    strb w11, [x2, #-1]!
    ldr x8, [sp, #24]
    cmp x8, #0
    cneg x8, x8, mi
    bl .LformatAt
    ldr x10, [sp, #24]
    tbz x10, #63, 3f
    mov w11, #45
    strb w11, [x2, #-1]!
3:  mov w11, #91
    strb w11, [x2, #-1]!
    add x3, sp, #77
    sub x3, x3, x2
    adrp x0, .Lpermit
    add x0, x0, :lo12:.Lpermit
    mov x1, #(.LpermitEnd - .Lpermit)
    // Не затираем выражение для независимого сравнения на смещении 2048.
    adrp x6, eval_buffer
    add x6, x6, :lo12:eval_buffer
    add x6, x6, #1024
    bl .Levaluate
    cmp x0, #1
    b.ne .Lfailure
    adrp x9, eval_buffer
    add x9, x9, :lo12:eval_buffer
    ldrb w0, [x9, #1024]
    sub w0, w0, #48
    ldp x10, x8, [sp, #16]
    ldp x3, x30, [sp], #80
    cmp w0, w10
    b.ne .LpermissionMismatch
    ret
.LpermissionMismatch:
#ifdef FUMA_EXPECT_VETO
    cbnz w10, .Lfailure
    cmp w0, #4
    b.ne .Lfailure
    cmp x20, x19
    b.ne .Lfailure
    ldr x10, [x20]
    cbnz x10, .Lfailure
    b .Lstop
#else
    b .Lfailure
#endif
// Выбор по номеру версии, независимо от запрошенного адреса.
.LselectGrant:
    cmp w24, #64
    b.hs .Lfailure
    adrp x25, .LgenerationGrants
    add x25, x25, :lo12:.LgenerationGrants
    // Если граф сразу остановился, действует вся область цепочки.
    ldr w10, [x25, #4]
    cbnz w10, 3f
    sub x25, x25, #8
    ret
3:  ldr w9, [x25]
    add x9, x9, x24, lsl #12
1:  ldr w10, [x25, #4]
    cmp x9, x10
    b.lo 2f
    ldr w10, [x25, #20]
    add x25, x25, #16
    cbnz w10, 1b
    sub x25, x25, #8
2:
    ret

.balign 8
.LrootGrant: .word 0, FUMA_VERSION_BYTES
// x25 — родитель, x26 — два новых дескриптора, w8 — размер хвоста.
.Ldelegate:
    stp x8, x30, [sp, #-16]!
    bl .LsplitPages
    ldp x8, x30, [sp], #16
    cbz w0, 1f
    cbz w8, .Lfailure
    ldp w9, w10, [x25]
    add x11, x9, x0, lsl #12
    cmp x11, x10
    b.hs .Lfailure
    add x12, x11, x8, lsl #12
    cmp x12, x10
    b.ne .Lfailure
#ifdef FUMA_AUTO_ADVANCE
    // При смене банка граф должен подтвердить прежнее разбиение.
    ldr w12, .LcodeBank
    cbz w12, 2f
    ldp w12, w13, [x26]
    cmp w12, w9
    ccmp w13, w11, #0, eq
    b.ne .Lfailure
    ldp w12, w13, [x26, #8]
    cmp w12, w11
    ccmp w13, w10, #0, eq
    b.ne .Lfailure
    ret
2:
#endif
    ldp x12, x13, [x26]
    orr x12, x12, x13
    cbnz x12, .Lfailure
    stp w9, w11, [x26]
    stp w11, w10, [x26, #8]
1:  ret

#if defined(FUMA_FETCH_LOAD) || defined(FUMA_BANK_REPORT)
// Четыре числа до 16 цифр, три запятые, две скобки и адрес возврата.
#define FUMA_PAIR_STACK 80
#elif defined(FUMA_TEST_FETCH_REBUILD)
#define FUMA_PAIR_STACK 48
#else
#define FUMA_PAIR_STACK 32
#endif
.macro FUMA_BEGIN_NUMBERS
    str x30, [sp, #-FUMA_PAIR_STACK]!
    add x2, sp, #(FUMA_PAIR_STACK - 1)
    mov w9, #93
    strb w9, [x2]
.endm
#if defined(FUMA_TEST_FETCH_REBUILD) || defined(FUMA_BANK_REPORT)
#if defined(FUMA_FETCH_LOAD) || defined(FUMA_BANK_REPORT)
.LpageNumbers:
    FUMA_BEGIN_NUMBERS
    bl .LformatAt
    mov w9, #44
    strb w9, [x2, #-1]!
    mov x8, x14
    b .LlastTriple
#endif
.LnumericTriple:
    // В прежнем интерфейсе первые два аргумента занимают по 32 бита.
    mov w12, w12
    mov w13, w13
    FUMA_BEGIN_NUMBERS
.LlastTriple:
    bl .LformatAt
    mov w9, #44
    strb w9, [x2, #-1]!
    mov x8, x13
    b .LlastPair
#endif
.LsplitPages:
    adrp x0, .Lsplit
    add x0, x0, :lo12:.Lsplit
    mov x1, #(.LsplitEnd - .Lsplit)
.LpairDecision:
    ldp w12, w9, [x25]
    sub w12, w9, w12
    lsr w12, w12, #12
.LnumericPair:
    mov w12, w12
    FUMA_BEGIN_NUMBERS
.LlastPair:
    bl .LformatAt
    mov w9, #44
    strb w9, [x2, #-1]!
    mov x8, x12
    bl .LformatAt
    mov w9, #91
    strb w9, [x2, #-1]!
    add x3, sp, #FUMA_PAIR_STACK
    sub x3, x3, x2
    bl .LrunGraph
    ldr x30, [sp], #FUMA_PAIR_STACK
#undef FUMA_PAIR_STACK
    // После вызова x13 произволен. До девяти цифр помещаются в w11.
    mov x13, #8
.LparseDecision:
    sub x9, x0, #1
    cmp x9, x13
    b.hi .Lfailure
    adrp x9, eval_buffer
    add x9, x9, :lo12:eval_buffer
    add x9, x9, #2048
    mov w10, #10
    mov w11, #0
1:  ldrb w12, [x9], #1
    sub w12, w12, #48
    cmp w12, #9
    b.hi .Lfailure
    madd w11, w11, w10, w12
    subs x0, x0, #1
    b.ne 1b
    mov w0, w11
    ret

#ifdef FUMA_CYCLE_DISK
#ifdef FUMA_SEED_PROGRAM
// Непустую часть принимаем только при полном совпадении с образом.
.LseedPart:
    ldr x12, [x9]
    cbz x12, .LseedBlank
    orr w24, w24, w14
1:  ldr x12, [x9], #8
    ldr x13, [x11], #8
    cmp x12, x13
    b.ne .LseedRejected
    subs x10, x10, #1
    b.ne 1b
    ret
#endif
.LinvalidFirstCatalog:
    mov w14, #4
.LseedRejected:
#ifdef FUMA_EXPECT_SEED_REJECTION
    // 1, 2, 4, 8 — часть установки, 16 — занятый хвост, 32 — пропуск.
    cmp w14, #FUMA_EXPECT_SEED_REJECTION
    b.eq .Lstop
#endif
    b .Lfailure
.LrequireBlank:
    mov w14, wzr
.LseedBlank:
    ldr x11, [x9], #8
    cbnz x11, .LseedRejected
    subs x10, x10, #1
    b.ne .LseedBlank
    ret
#endif
.Lobservations: .ascii ",0,0"
.balign 4

.section .rodata.cases, "a"
#ifdef FUMA_SUB_EVOLVE
#ifdef FUMA_SUB_STEP
#ifdef FUMA_SUB_RETRY
.balign 8
.Lattempt: .quad 0
#ifndef FUMA_DISK_POLICIES
.LretryRule: .incbin FUMA_SUB_RETRY
.LretryRuleEnd:
#endif
#ifdef FUMA_SUB_TRANSFORM
.balign 8
.LtrialSize: .quad 0
#ifdef FUMA_SELF_TRANSFORM
.LruleVersion: .word 0
#ifdef FUMA_RESULT_RULE
.balign 8
.LresultOffset: .quad 0
.LresultSector: .quad 0
.LresultRoute: .incbin FUMA_RESULT_RULE
.LresultRouteEnd:
#endif
#ifdef FUMA_RULE_BRANCH
.balign 8
.LbranchOffset: .quad 0
.LbranchPolicy: .incbin FUMA_RULE_BRANCH
.LbranchPolicyEnd:
#ifdef FUMA_BRANCH_FOLD
.LfoldRule: .incbin FUMA_BRANCH_FOLD
.LfoldRuleEnd:
.LcostPolicy: .incbin FUMA_BRANCH_COST
.LcostPolicyEnd:
#endif
#endif
#endif
#ifndef FUMA_TRANSFORM_PAGE
.Ltransform: .incbin FUMA_SUB_TRANSFORM
.LtransformEnd:
#endif
#elif defined(FUMA_SUB_TRIAL)
.LtrialStep: .incbin FUMA_SUB_TRIAL
.LtrialStepEnd:
#else
.Lfallback: .incbin FUMA_SUB_FALLBACK
.LfallbackEnd:
#endif
#endif
#if defined(FUMA_SUB_TRIAL) || defined(FUMA_SUB_TRANSFORM)
.Lcontinuation: .incbin FUMA_CONTINUATION
.LcontinuationEnd:
#endif
.Ladmission: .incbin FUMA_SUB_ADMISSION
.LadmissionEnd:
.LsubRepair: .incbin FUMA_SUB_REPAIR
.LsubRepairEnd:
#ifndef FUMA_SUB_DISK_ONLY
.LsubStep: .incbin FUMA_SUB_STEP
.LsubStepEnd:
.LsubFix: .incbin FUMA_SUB_FIX
.LsubFixEnd:
#endif
#endif
#ifndef FUMA_SUB_DISK_ONLY
.LsubOptimizer:
    .incbin FUMA_SUB_EVOLVE
.LsubOptimizerEnd:
#endif
#endif
.LrangeError:
    .ascii "диапазон-JSON"
.LerrorEnd:
#ifdef FUMA_TRANSLATOR_RECORD
.Loptimizer:
.LderiveRule:
    .incbin FUMA_DERIVE_RULE
.LderiveRuleEnd:
.LpageCheck:
    .incbin FUMA_PAGE_CHECK
.LpageCheckEnd:
.LoptimizerEnd:
.LchoiceCheck:
    .incbin FUMA_CHOICE_CHECK
.LchoiceCheckEnd:
.balign 8
.LchoiceMessage: .ascii "FUMA:CHOICE:010\n"
#endif
#ifdef FUMA_SUB_DISK
.balign 8
.LchoiceMessage: .ascii "FUMA:CHOICE:020\n"
#if defined(FUMA_AUTO_ADVANCE) && defined(FUMA_CYCLE_DIAGNOSTICS)
.LreplayMessage: .ascii "FUMA:REPLAY:000\n"
#endif
.LsectorPolicy: .incbin FUMA_SUB_SECTOR
.LsectorPolicyEnd:
.LsubPolicy: .incbin FUMA_SUB_DECISION
.LsubPolicyEnd:
.LsubNext: .incbin FUMA_SUB_NEXT
.LsubNextEnd:
#endif
#if defined(FUMA_OPTIMIZER) && !defined(FUMA_NO_REOPTIMIZE)
.Loptimizer:
    .incbin FUMA_OPTIMIZER
.LoptimizerEnd:
#endif
#ifdef FUMA_CYCLE_DISK
// Резерв дискового формата. Последний байт занят размером группы.
// Две начальные страницы и хотя бы одна страница продолжения.
.macro FUMA_FRAME_PAD start
    .if (. - \start) < 8192
    .zero 12287 - (. - \start)
    .else
    .zero 4095 - ((. - \start) % 4096)
    .endif
.endm
#ifdef FUMA_SEED_PROGRAM
.balign 16
#ifdef FUMA_AUTO_SEED
.LcopySeed:
    .incbin FUMA_AUTO_SEED
#endif
.Lseed:
    .incbin FUMA_CYCLE_GRAPH
    .incbin FUMA_NEXT_SUM
    .incbin FUMA_RECOVERY
    .incbin FUMA_SLOTS
    .incbin FUMA_PERMIT
    .incbin FUMA_SPLIT
    .incbin FUMA_POLICY
    .incbin FUMA_REPAIR
    .incbin FUMA_BUILDER
    .incbin FUMA_SELECTOR
    .incbin FUMA_CHOICE
    .incbin FUMA_RESERVE
    .incbin FUMA_SLOT_MASK
    FUMA_FRAME_PAD .Lseed
#ifdef FUMA_GROUP_16
    .byte 16
#else
    .byte 32
#endif
.set .LseedExtension, .Lseed + 8192
#endif
.section .bss.probe, "aw", %nobits
.balign 4096
#ifdef FUMA_AUTO_ADVANCE
.section .fuma_program, "aw", %nobits
    .space (3 * FUMA_CODE_BANKS * 4096)
#endif
.LprogramFrame:
.Ltranslator: .space FUMA_TRANSLATOR_SIZE
.LtranslatorEnd:
.LnextSum: .space FUMA_NEXT_SIZE
.LnextSumEnd:
.Lrecovery: .space FUMA_RECOVERY_SIZE
.Lslots: .space FUMA_SLOT_SIZE
.Lpermit: .space FUMA_PERMIT_SIZE
.LpermitEnd:
.Lsplit: .space FUMA_SPLIT_SIZE
.LsplitEnd:
.Lpolicy: .space FUMA_POLICY_SIZE
.LpolicyEnd:
.Lrepair: .space FUMA_REPAIR_SIZE
.Lbuilder: .space FUMA_BUILDER_SIZE
.Lselector: .space FUMA_SELECTOR_SIZE
.Lchoice: .space 256
.Lreserve: .space FUMA_RESERVE_SIZE
.LslotMask: .space FUMA_SLOT_MASK_SIZE
.LprogramPayloadEnd:
#ifdef FUMA_AUTO_ADVANCE
    // До .zero разность меток абсолютна. Окно кратно странице,
    // поэтому достаточно проверить полезные байты с маркером и минимум.
    .if (512 - 3 * FUMA_CODE_BANKS) < 3 || (. - .LprogramFrame + 1) > (512 - 3 * FUMA_CODE_BANKS) * 4096
    .error "Program exceeds mapping window"
    .endif
#endif
    FUMA_FRAME_PAD .LprogramFrame
.LgroupSize: .space 1
#ifdef FUMA_AUTO_ADVANCE
.section .bss.probe, "aw", %nobits
#endif
#else
.Ltranslator:
    .incbin FUMA_CYCLE_GRAPH
.LtranslatorEnd:
.LnextSum:
    .incbin FUMA_NEXT_SUM
.LnextSumEnd:
.Lpermit:
    .incbin FUMA_PERMIT
.LpermitEnd:
.Lsplit:
    .incbin FUMA_SPLIT
.LsplitEnd:
.Lpolicy:
    .incbin FUMA_POLICY
.LpolicyEnd:
.LgroupSize:
#ifdef FUMA_GROUP_16
    .byte 16
#else
    .byte 32
#endif
#endif
.section .bss.probe, "aw", %nobits
.balign 8
#if defined(FUMA_OPTIMIZER) || defined(FUMA_TRANSLATOR_RECORD)
.Lrejected: .space 8
.LcompactSize: .space 8
#ifdef FUMA_SUB_CHILD
.LsubCandidateSize: .space 8
.LsubCandidate: .space 4096
#ifdef FUMA_AUTO_ADVANCE
.LverifiedPage: .space 4096
#endif
#endif
#if defined(FUMA_TRANSLATOR_RECORD) || defined(FUMA_SUB_DISK)
    .if FUMA_TRANSLATOR_SIZE > 4096
    .error "Граф транслятора превышает страницу"
    .endif
.Lcompact: .space 4096
#else
.Lcompact: .space .LtranslatorEnd - .Ltranslator
#endif
.balign 8
#endif
.LinitialGrant: .space 8
.LchainGrant: .space 8
.LgenerationGrants: .space 65 * 16
.balign 4096
#ifdef FUMA_AUTO_ADVANCE
.set .LversionA, image_end
#else
.LversionA:
#ifdef FUMA_SUB_DIRECT
    .space 3 * 4096
#else
    .space 66 * 4096
#endif
.LversionsEnd:
#endif
#if defined(FUMA_SUB_PACKED) && !defined(FUMA_SUB_DIRECT)
.LpackedCode: .space 4096
#endif
.text
