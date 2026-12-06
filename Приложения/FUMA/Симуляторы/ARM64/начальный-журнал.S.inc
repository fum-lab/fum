// Проверка начального журнала после штатного входа через Image.
#if !defined(FUMA_A64_UCD_JOURNAL) && !defined(FUMA_A64_CLDR_JOURNAL)
.LcheckInitialData:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne .Lfailure
    bl .LmapNormalRAM
    adr x19, .LinitialJournal
    adr x20, .LinitialQueries
    ldp x0, x21, [x19]
    ldr x1, .LinitialMagic
    cmp x0, x1
    b.ne .Lfailure
    ldr x22, .LinitialSize
    add x23, x19, #16
    ldr x24, .LinitialQueryCount
    cmp x21, x24
    b.ne .Lfailure
    mov x0, x19
    bl .LinitialReadOnly
.LnextInitialQuery:
    ldp x2, x3, [x20], #16
    bl .LresolveInitialData
    mov x25, x0
    mov x26, x1
    ldp x4, x27, [x20], #16
    cmp x4, x26
    b.ne .Lfailure
    bl .LinitialReadOnly
    add x0, x25, x26
    sub x0, x0, #1
    bl .LinitialReadOnly
    mov x0, x25
    mov w1, w26
    bl .Lcrc32Bytes
    cmp x0, x27
    b.ne .Lfailure
    subs x24, x24, #1
    b.ne .LnextInitialQuery
    b .Lstop

#endif

// x2 = идентификатор, x3 = версия. Возвращает адрес и длину в x0/x1.
.LresolveInitialData:
    mov x4, x23
    mov x5, x21
.LscanInitialRecords:
    cbz x5, .Lfailure
    ldp x6, x7, [x4], #32
    sub x5, x5, #1
    cmp x6, x2
    b.ne .LscanInitialRecords
    cmp x7, x3
    b.ne .LscanInitialRecords
    ldp x6, x1, [x4, #-16]
    lsl x7, x21, #5
    add x7, x7, #16
    cmp x6, x7
    b.lo .Lfailure
    cbz x1, .Lfailure
    lsr x7, x1, #32
    cbnz x7, .Lfailure
    adds x7, x6, x1
    b.cs .Lfailure
    cmp x7, x22
    b.hi .Lfailure
    add x0, x19, x6
    ret

#if !defined(FUMA_A64_UCD_JOURNAL) && !defined(FUMA_A64_CLDR_JOURNAL)
.LinitialReadOnly:
    at S1E1R, x0
    isb
    mrs x1, PAR_EL1
    tbnz x1, #0, .Lfailure
    at S1E1W, x0
    isb
    mrs x1, PAR_EL1
    tbz x1, #0, .Lfailure
    // Permission fault, уровень 1.
    ubfx x1, x1, #1, #6
    cmp x1, #13
    b.ne .Lfailure
    ret

#include "crc32-байты.S.inc"
#endif
    .balign 8
.LinitialMagic:
    .ascii "FUMJRN01"
.LinitialSize:
    .quad .LinitialJournalEnd - .LinitialJournal
#include FUMA_INITIAL_QUERIES
    .balign 4096, 0
    .globl fum_initial_journal
fum_initial_journal:
.LinitialJournal:
    .incbin FUMA_INITIAL_JOURNAL
.LinitialJournalEnd:
