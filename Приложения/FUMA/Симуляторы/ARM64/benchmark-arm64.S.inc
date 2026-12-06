// Замер прямого выпуска FUMA. VirtIO Block передаёт отчёт после замера.
    .p2align 2
.LmeasureFUMAGraph:
    bl .LreadOperand
    cmp w0, #2
    b.ne .Lfailure
    adr x19, .LbenchInputs
    adr x24, .LbenchInputsEnd
    mov x20, #0
    mov x21, #0
    movz x22, #0x86a0
    movk x22, #1, lsl #16 // 100 000 проходов по набору.

    isb
    mrs x25, cntvct_el0
.LbenchRound:
    mov x23, x19
.LbenchRow:
    ldp x0, x1, [x23]
    ldr x2, [x23, #16]
    bl .Lcompute
    add x20, x20, x0
    add x21, x21, x1
    add x23, x23, #24
    cmp x23, x24
    b.lo .LbenchRow
    subs x22, x22, #1
    b.ne .LbenchRound
    isb
    mrs x14, cntvct_el0
    sub x14, x14, x25
    mrs x15, cntfrq_el0
    adr x25, .Lsector
    stp x14, x15, [x25]
    stp x20, x21, [x25, #16]
    add x25, x25, #32

    // Вне замера сохраняем значения и признаки успеха для побайтной сверки.
    mov x23, x19
.LbenchCapture:
    ldp x0, x1, [x23]
    ldr x2, [x23, #16]
    bl .Lcompute
    stp x0, x1, [x25], #16
    add x23, x23, #24
    cmp x23, x24
    b.lo .LbenchCapture
    mov x0, #1
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    b .Lstop

    .balign 8
.LbenchInputs:
    .include FUMA_A64_BENCH_INPUTS
.LbenchInputsEnd:
    .if .LbenchInputsEnd - .LbenchInputs != 9 * 24
    .error "Для замера нужны девять троек входов"
    .endif
