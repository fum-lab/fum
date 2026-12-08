// Проверенный кадр больше не доступен через виртуальный адрес.
.LpageTimingRetire:
    ldr x0, =page_address
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    add x10, x10, x11, lsl #3
    str xzr, [x10]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    at S1E1R, x0
    isb
    mrs x11, PAR_EL1
    tbz x11, #0, .Lfailure
    adr x10, .LpageTimingReceipt
    mrs x11, CNTVCT_EL0
    ldr x12, [x10, #24]
    cmp x11, x12
    b.ls .Lfailure
    stp x11, x0, [x10, #32]
    mov x11, #page_bytes
    stp x19, x11, [x10, #48]
    adr x12, .Lsector
    ldr x11, [x12, #32]
    str x11, [x10, #64]
    ldr x11, [x12, #80]
    cbz x11, .Lfailure
    mrs x12, CNTFRQ_EL0
    cbz x12, .Lfailure
    stp x11, x12, [x10, #8]
    ret

.LpageTimingPersist:
    mov x26, x30
    adr x10, .Lsector
    ldr x20, [x10, #72]
    cmp x20, #1
    b.hi .Lfailure
    add x20, x20, #84
    mov x0, x20
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .LpageInput
    mov x11, #512
.LpageTimingSlot:
    subs x11, x11, #8
    ldr x12, [x10, x11]
    cbnz x12, .Lfailure
    b.ne .LpageTimingSlot
    adr x0, .LpageTimingReceipt
    mov w1, #508
    bl .Lcrc32Bytes
    adr x1, .LpageTimingReceipt
    str w0, [x1, #508]
    mov x0, x20
    mov w2, #512
    bl .LpageWrite
    ret x26

    .balign 16
.LpageTimingReceipt:
    .ascii "FUMMET01"
    .space 504, 0
