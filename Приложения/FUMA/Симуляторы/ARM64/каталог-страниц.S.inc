// x0 — каталог. Возвращаем поколение и адрес каталога при подкачке
// либо адрес общего сектора в образе при полном чтении.
.LpageCatalog:
    mov x17, x30
    mov x15, x0
    mov w1, #508
    bl .Lcrc32Bytes
    ldr w9, [x15, #508]
    cmp w0, w9
    b.ne .LpageInvalid
    ldp w12, w13, [x15]
#ifdef FUMA_SESSION_PAGE
    // Поколение привязано к слоту каталога и соответствующей странице.
    sub x9, x15, x21
    cmp x9, x12, lsl #9
    b.ne .LpageInvalid
    ldr w9, [x15, #20]
    cmp w9, #3
    b.hi .LpageInvalid
    cmp w12, #3
    b.ne 2f
    // Третий корень наследует обе начальные страницы из первого банка.
    cmp w9, #3
    b.ne .LpageInvalid
    cmp w13, #page_old_sector
    b.ne .LpageInvalid
    b .LpageCatalogReady
2:
    cmp w12, #1
    b.ne 1f
    cbnz w9, .LpageInvalid
1:
#elif defined(FUMA_CYCLE_DISK)
    sub w9, w12, #1
    cmp w9, #6
    b.hi .LpageInvalid
    sub x9, x15, x21
    cmp x9, x12, lsl #9
    b.ne .LpageInvalid
#else
    cmp w12, #1
    b.eq 5f
    cmp w12, #2
    b.ne .LpageInvalid
5:
#endif
    add w9, w12, #2
    lsl w9, w9, #3
    cmp w9, w13
    b.ne .LpageInvalid
#ifdef FUMA_VZ_PAGE_PAGING
.LpageCatalogReady:
    mov x14, x15
#else
    add x14, x21, x13, lsl #9
    add x0, x21, #(page_first_sector * 512)
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    ldr w9, [x15, #8]
    cmp w0, w9
    b.ne .LpageInvalid
    add x0, x21, #(page_second_sector * 512)
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    ldr w9, [x15, #12]
    cmp w0, w9
    b.ne .LpageInvalid
    mov x0, x14
    mov w1, #page_bytes
    bl .Lcrc32Bytes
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
