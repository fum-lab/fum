// Образ пробы: команда, два каталога, две версии, исходная и новая общая
// страница, резерв. На диске проверяем сектор, в RAM отображаем страницу 4 КиБ.
    .set page_address, 0x0000123456789000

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
    cmp w20, #6
    b.hi .Lfailure

    // Новый каталог отправляет обе ссылки на общую страницу в сектор 6.
    // Шаблон каталога и новая нагрузка находятся в резерве команды.
    cmp w20, #6
    b.eq .LpageReuse
    add x1, x21, #(5 * 512)
    mov x0, #6
    bl .LpageWrite
    cmp w20, #1
    b.eq .Lstop

    add x1, x21, #(7 * 512)
    cmp w20, #2
    b.ne 1f
    bl .LpagePartialCatalog
1:  mov x0, #2
    bl .LpageWrite
    cmp w20, #3
    b.ls .Lstop

    add x1, x21, #(7 * 512)
    cmp w20, #4
    b.ne 2f
    bl .LpagePartialCatalog
2:  mov x0, #1
    bl .LpageWrite
    cmp w20, #4
    b.eq .Lstop
.LpageReuse:
    adr x1, .LpageReplacement
    mov x0, #5
    bl .LpageWrite
    b .Lstop

// Сохраняем только начало нового каталога; остальной сектор не опубликован.
.LpagePartialCatalog:
    ldp x2, x3, [x1]
    adr x1, .LpagePartial
    stp x2, x3, [x1]
    ret

// x0 — сектор, x1 — адрес буфера. Ожидаем запись и отдельный FLUSH.
.LpageWrite:
    mov x25, x30
    adr x10, .Ldesc
    str x1, [x10, #16]
    mov w11, #512
    str w11, [x10, #24]
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    ret x25

#endif

.LpageRecover:
    // Команда чтения задаёт допустимые слоты и независимо ожидаемое поколение.
    ldr w20, [x21, #4]
    ldr w24, [x21, #8]
    cbz w20, .Lfailure
    cmp w20, #3
    b.hi .Lfailure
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
    cmp w0, w22
    csel x19, x1, x19, hi
    csel w22, w0, w22, hi
4:  cbz w22, .Lfailure
    cmp w22, w24
    b.ne .Lfailure

#ifdef FUMA_VZ_PAGE_PAGING
    b .LpagePaging
#else
    // В RAM каждая версия занимает собственный физический кадр.
    // Обе по очереди видны по одному адресу, общая страница — по следующему.
    add x0, x21, #(3 * 512)
    adr x1, .LpageFirst
    bl .LpageCopy
    add x0, x21, #(4 * 512)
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

// x0 — каталог. Возвращаем поколение и адрес каталога при подкачке
// либо адрес общего сектора в образе при полном чтении.
.LpageCatalog:
    mov x17, x30
    mov x15, x0
    mov w1, #508
    bl .LpageCRC
    ldr w9, [x15, #508]
    cmp w0, w9
    b.ne .LpageInvalid
    ldp w12, w13, [x15]
    cmp w12, #1
    b.eq 5f
    cmp w12, #2
    b.ne .LpageInvalid
5:  add w9, w12, #4
    cmp w9, w13
    b.ne .LpageInvalid
#ifdef FUMA_VZ_PAGE_PAGING
    mov x14, x15
#else
    add x14, x21, x13, lsl #9
    add x0, x21, #(3 * 512)
    mov w1, #512
    bl .LpageCRC
    ldr w9, [x15, #8]
    cmp w0, w9
    b.ne .LpageInvalid
    add x0, x21, #(4 * 512)
    mov w1, #512
    bl .LpageCRC
    ldr w9, [x15, #12]
    cmp w0, w9
    b.ne .LpageInvalid
    mov x0, x14
    mov w1, #512
    bl .LpageCRC
    ldr w9, [x15, #16]
    cmp w0, w9
    b.ne .LpageInvalid
#endif
    mov w0, w12
    mov x1, x14
    ret x17
.LpageInvalid:
    mov w0, #0
    mov x1, #0
    ret x17

// CRC-32 IEEE: каталог без поля CRC, страницы целиком.
.LpageCRC:
    mov w4, #-1
    mov w5, w1
    movz w8, #0x8320
    movk w8, #0xedb8, lsl #16
6:  ldrb w6, [x0], #1
    eor w4, w4, w6
    mov w7, #8
7:  eor w6, w8, w4, lsr #1
    tst w4, #1
    lsr w4, w4, #1
    csel w4, w6, w4, ne
    subs w7, w7, #1
    b.ne 7b
    subs w5, w5, #1
    b.ne 6b
    mvn w0, w4
    ret

#ifdef FUMA_VZ_PAGE_PAGING
.LpagePaging:
    mov x18, x19 // Выбранный каталог остаётся в буфере метаданных.
    mrs x24, SCTLR_EL1
    mov x29, #0
    ldr w0, [x18, #4]
    ldr w2, [x18, #16]
    adr x1, .LpageCommon
    bl .LpageFetch
    adr x19, .LpageFirst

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
    cmp w10, #5 // Метаданные, общая страница и три чтения кадра версий.
    b.ne .Lfailure
    b .Lstop

.LpageFetchVersion:
    mov x17, x30
    add x0, x20, #1
    ldr w2, [x18, x20, lsl #2]
    mov x1, x19
    bl .LpageFetch
    mov x30, x17
    b .LpageReadVersion

// x0 — сектор, x1 — единственный выделенный кадр, w2 — CRC из каталога.
.LpageFetch:
    mov x25, x30
    mov x22, x1
    mov w23, w2
    mov x4, #4096
    mov x5, #0xaaaaaaaaaaaaaaaa
1:  subs x4, x4, #8
    str x5, [x22, x4]
    b.ne 1b

    adr x10, .Lavail
    ldrh w12, [x10, #2]
#ifdef FUMA_TEST_PAGE_SKIP_READ
    cmp w12, #4
    b.eq 2f
#endif
    adr x10, .Lrequest
    str wzr, [x10]
    str x0, [x10, #8]
    adr x10, .Ldesc
    adr x11, .LpageInput
    str x11, [x10, #16]
    mov w11, #512
    str w11, [x10, #24]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    mov x9, x27
    mov x16, x28
    add w12, w12, #1
    mov w13, #513
    bl .LsubmitBlock
    cbnz w0, .Lfailure
    adr x0, .LpageInput
    mov x1, x22
    bl .LpageCopy
2:  mov x0, x22
    mov w1, #512
    bl .LpageCRC
    cmp w0, w23
    b.ne .Lfailure
    ret x25
#endif

.LpageCopy:
    mov x2, #32
9:  ldp x3, x4, [x0], #16
    stp x3, x4, [x1], #16
    subs x2, x2, #1
    b.ne 9b
    ret

.LpageReadVersion:
    mov x26, x30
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
    ldr x25, =page_address
    ldr x23, [x25]
    mov x0, x20
    mov x1, #3
    mov x2, #4
    bl .Lcompute
    cmp x1, #1
    b.ne .Lfailure
    cmp x0, x23
    b.ne .Lfailure
    ldr x23, [x25, #4096]
    mov x0, #4
    mov x1, #3
    mov x2, #4
    bl .Lcompute
    cmp x1, #1
    b.ne .Lfailure
    cmp x0, x23
    b.ne .Lfailure
    dsb sy
    msr SCTLR_EL1, x24
    isb
    ret x26

#ifndef FUMA_VZ_PAGE_PAGING
    .balign 8
.LpagePartial:
    .space 512, 0
.LpageReplacement:
    .fill 512, 1, 0x44
#endif
#ifdef FUMA_VZ_PAGE_PAGING
    .balign 8
.LpageInput:
    .space 512, 0
#endif
    .ltorg
    .balign 4096, 0
.LpageFirst:
    .space 4096, 0
#ifndef FUMA_VZ_PAGE_PAGING
.LpageSecond:
    .space 4096, 0
#endif
.LpageCommon:
    .space 4096, 0
