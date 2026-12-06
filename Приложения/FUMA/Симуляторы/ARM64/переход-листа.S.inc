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
#ifdef FUMA_A64_CANVAS_SELECTION
    bl .Lcompute
    str x0, [x21], #8
#else
    bl .LsheetTransition
    stp x0, x1, [x21], #16
    str x2, [x21], #8
#endif
    cmp x19, x20
    b.lo .LsheetCase
    mov x0, #1
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    b .Lstop

#ifdef FUMA_A64_CANVAS_SELECTION
    .set .LsheetResultSize, 8
#else
    .include FUMA_A64_SHEET_CODE
    .set .LsheetResultSize, 24
#endif

    .balign 8
.LsheetCases:
    .include FUMA_A64_SHEET_CASES
.LsheetCasesEnd:
    .if (.LsheetCasesEnd - .LsheetCases) == 0 || .LsheetCasesEnd - .LsheetCases > (512 / .LsheetResultSize) * 40
    .error "Эталоны перехода листов не помещаются в один сектор"
    .endif
