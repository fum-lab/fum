// Вариант опыта с одним преемником. Сектор 87 хранит только правило.
.LextensionStart:
    mov x0, #87
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
    adr x10, .Lsector
    ldr w11, [x10, #80]
    cmp w11, #5
    b.hi .Lfailure
    cmp w11, #3
    b.eq .LextensionBuild
    adr x10, .LpageInput
    mov x12, #512
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    cbnz x13, .LextensionOccupied
    b.ne 1b
    cmp w11, #1
    b.eq .Lstop
.LextensionBuild:
    // A читается по защищённому адресу. B ещё не отображена.
    dsb sy
    msr SCTLR_EL1, x20
    isb
    ldr x10, =page_address
    adr x11, .LpageCommon
    mov x12, #512
1:  ldr x13, [x10], #8
    add x13, x13, #1
    str x13, [x11], #8
    subs x12, x12, #1
    b.ne 1b
    dsb sy
    msr SCTLR_EL1, x24
    isb
    adr x0, .LpageCommon
    mov w1, #page_bytes
    bl .Lcrc32Bytes
    adr x10, .LextensionRule
    ldr w11, .LpageReplayCRC
    stp w11, w0, [x10, #32]
    adr x11, .Lsector
    ldr w12, [x11, #80]
    cmp w12, #3
    b.eq .LextensionVerify
    cmp w12, #4
    b.eq .Lstop
    mov x0, #87
    mov x1, x10
    mov w2, #512
    bl .LpageWrite
    adr x11, .Lsector
    ldr w12, [x11, #80]
    cmp w12, #5
    b.eq .Lstop
    mov x0, #87
    adr x1, .LpageInput
    bl .LpageReadHistorySector
    cbnz w0, .Lfailure
.LextensionVerify:
    adr x10, .LextensionRule
    adr x11, .LpageInput
    mov x12, #512
1:  subs x12, x12, #8
    ldr x13, [x10, x12]
    ldr x14, [x11, x12]
    cmp x13, x14
    b.ne .LextensionMismatch
    cbnz x12, 1b
    ldr x0, =page_address + 8192
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    ldr x12, [x10, x11, lsl #3]
    cbnz x12, .Lfailure
    adr x12, .LpageCommon
    orr x12, x12, #0x780
    orr x12, x12, #3
    str x12, [x10, x11, lsl #3]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    msr SCTLR_EL1, x20
    isb
    b .LpageFaultLoad

.LextensionCompare:
    ldr x10, =page_address
    mov x12, #512
1:  ldr x11, [x10], #8
    ldr x13, [x0], #8
    add x11, x11, #1
    cmp x11, x13
    b.ne .Lfailure
    subs x12, x12, #1
    b.ne 1b
    dsb sy
    msr SCTLR_EL1, x24
    isb
    // Отдельный буфер свидетельства для побайтной сверки на хосте.
    mov x0, #88
    adr x1, .LpageCommon
    mov w2, #page_bytes
    bl .LpageWrite
    b .Lstop

.LextensionOccupied:
    mov w11, #1
    b .LextensionReject
.LextensionMismatch:
    mov w11, #2
.LextensionReject:
    adr x1, .LextensionRejection
    str w11, [x1, #8]
    mov x0, #96
    mov w2, #512
    bl .LpageWrite
    b .Lstop

    .balign 8
.LextensionRejection:
    .ascii "FUMREJ02"
    .space 504, 0
.LextensionRule:
    .ascii "FUMADD01"
    .quad page_address, page_address + 8192, 4120
    .space 480, 0
