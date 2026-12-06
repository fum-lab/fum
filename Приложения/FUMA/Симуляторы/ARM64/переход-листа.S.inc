    .p2align 2
.LcheckSheetTransition:
    bl .LreadOperand
    cmp w0, #2
    b.ne .Lfailure
    adr x19, .LsheetCases
    adr x20, .LsheetCasesEnd
    adr x21, .Lsector
.LsheetCase:
    ldp x0, x1, [x19], #16
    ldp x2, x3, [x19], #16
    ldr x4, [x19], #8
    bl .LsheetTransition
    stp x0, x1, [x21], #16
    str x2, [x21], #8
    cmp x19, x20
    b.lo .LsheetCase
    mov x0, #1
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    b .Lstop

    .include FUMA_A64_SHEET_CODE

    .balign 8
.LsheetCases:
    .include FUMA_A64_SHEET_CASES
.LsheetCasesEnd:
    .if (.LsheetCasesEnd - .LsheetCases) == 0 || .LsheetCasesEnd - .LsheetCases > (512 / 24) * 40
    .error "Эталоны перехода листов не помещаются в один сектор"
    .endif
