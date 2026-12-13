// Проверка транспорта. Сектор 0 хранит длину снимка в байтах.
// Сохраняем вход и возвращаем прочитанные байты во вторую половину диска.
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x10, .Lsector
    ldr x21, [x10]
    cmp x21, #512
    b.lo .Lfailure
    tbnz x21, #63, .Lfailure
    add x21, x21, #511
    lsr x21, x21, #9
    mov x20, #1
.LnextInputSector:
    adr x10, .Lrequest
    str wzr, [x10]
    str x20, [x10, #8]
    adr x10, .Ldesc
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
    mov w13, #513
    bl .LsubmitBlock
    cbnz w0, .Lfailure
    add x0, x20, x21
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    add x20, x20, #1
    cmp x20, x21
    b.ls .LnextInputSector
    b .Lstop
