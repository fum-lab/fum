// Проверка транспорта. Сектор 0 хранит длину снимка в байтах.
// Сохраняем вход и возвращаем прочитанные байты во вторую половину диска.
    bl .LreadOperand
    cbnz w0, .Lfailure
    adr x10, .Lsector
    ldr x21, [x10]
    cmp x21, #512
    b.lo .Lfailure
    tbnz x21, #63, .Lfailure
#ifdef FUMA_VZ_RESTORE_INPUT
    sub x22, x21, #512 // Длина тела без дополнения последнего сектора.
#endif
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
#ifdef FUMA_VZ_RESTORE_INPUT
#include "разметка-холста.h"
    adr x10, .Lsector
    cmp x20, #1
    b.ne .LcheckInputBody
    ldp x11, x12, [x10]
    cbnz x11, .LrejectHeader
    cmp x12, #1
    b.ne .LrejectHeader
    ldr x11, [x10, #16]
    cmp x11, #1
    b.hi .LrejectHeader
    ldrb w11, [x10, #SHEET_EXTENDED_OFFSET]
    cmp w11, #2
    b.eq .LrestoreRange
    // Встроенная строка уже имеет формат короткой записи редактора.
    cbnz x22, .LrejectHeader
    cmp w11, #1
    b.hi .LrejectHeader
    mov w12, #60
    mov w13, #SHEET_EXTENDED_LIMIT
    csel w12, w13, w12, eq
    ldrb w13, [x10, #24]
    cmp w13, w12
    b.hi .LrejectHeader
    ldrb w24, [x10, #468]
    cbz w24, .LinputReady
    sub w24, w24, #1
    add x10, x10, #25
    b .LcheckInputCaret
.LrestoreRange:
    ldr x24, [x10, #24]
    cmp x24, x22
    b.hi .LrejectCaret
    stp x22, x24, [x10, #24]
    // Заменяем описание последней правки заголовком диапазона LEAP.
    add x11, x10, #40
    add x12, x10, #512
.LclearPatch:
    str xzr, [x11], #8
    cmp x11, x12
    b.lo .LclearPatch
    mov w11, #3
    strb w11, [x10, #SHEET_EXTENDED_OFFSET]
    b .LinputReady
.LcheckInputBody:
    sub x11, x20, #2
    lsl x11, x11, #9
    sub x13, x22, x11
    sub x12, x24, x11
    cmp x12, #512
    b.hs .LinputReady
    mov x24, x12
.LcheckInputCaret:
    cmp x24, x13
    b.hi .LrejectCaret
    b.eq .LinputReady
    ldrb w11, [x10, x24]
    and w11, w11, #0xc0
    cmp w11, #0x80
    b.eq .LrejectCaret // Каретка попала внутрь скаляра UTF-8.
.LinputReady:
#endif
    add x0, x20, x21
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    add x20, x20, #1
    cmp x20, x21
    b.ls .LnextInputSector
    b .Lstop
#ifdef FUMA_VZ_RESTORE_INPUT
.LrejectHeader:
    mov w11, #1
    b .LrejectInput
.LrejectCaret:
    mov w11, #2
.LrejectInput:
    // Явная причина в отдельном секторе команды. Исходные данные неизменны.
    adr x10, .Lsector
    mov x12, #32
.LzeroInputStatus:
    stp xzr, xzr, [x10], #16
    subs x12, x12, #1
    b.ne .LzeroInputStatus
    adr x10, .Lsector
    str x11, [x10, #8]
    mov x20, x21
    mov x0, #0
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    b .Lstop
#endif
