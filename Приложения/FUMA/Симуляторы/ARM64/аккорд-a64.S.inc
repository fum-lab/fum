// Проверка перехода аккорда, скомпилированного из графа FUMA.
    .p2align 2
.LcheckChord:
    bl .LreadOperand
    cmp w0, #2
    b.ne .Lfailure
    adr x9, .LchordStackEnd
    mov sp, x9
    adr x19, .LchordCases
    adr x20, .LchordCasesEnd
    adr x21, .Lsector
.LchordCase:
    mov x0, x19
    mov x1, x21
    bl .Lcompute
    add x19, x19, #8
    add x21, x21, #6
    cmp x19, x20
    b.lo .LchordCase
    mov x0, #1
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    b .Lstop

.LchordCases:
    .include FUMA_A64_CHORD_CASES
.LchordCasesEnd:
    .if (.LchordCasesEnd - .LchordCases) == 0 || (.LchordCasesEnd - .LchordCases) > (512 / 6) * 8
    .error "Эталоны аккорда не помещаются в один сектор"
    .endif
    .balign 16
    .zero 4096
.LchordStackEnd:
