    .p2align 2
.LcheckPrefixes:
    adr x19, .LprefixCases
    adr x20, .LprefixCasesEnd
    adr x22, .LprefixOutput
    mov x23, #-1
.LnextPrefixCase:
    mov x9, #65
.LclearPrefixOutput:
    subs x9, x9, #1
    str x23, [x22, x9, lsl #3]
    b.ne .LclearPrefixOutput
    ldp x1, x4, [x19]
    ldp x3, x21, [x19, #16]
    add x0, x19, #32
    mov x2, x22
    bl .LmapPrefixes
    mov x9, #0
    cmn x21, #1
    b.eq .LprefixExpectedRefusal
    cmp x0, x22
    b.ne .Lfailure
    cmp x1, x21
    b.ne .Lfailure
    add x10, x19, #112
.LcomparePrefix:
    cmp x9, x21
    b.eq .LcheckPrefixTail
    ldr x11, [x10, x9, lsl #3]
    ldr x12, [x22, x9, lsl #3]
    cmp x11, x12
    b.ne .Lfailure
    add x9, x9, #1
    b .LcomparePrefix
.LprefixExpectedRefusal:
    orr x11, x0, x1
    cbnz x11, .Lfailure
.LcheckPrefixTail:
    cmp x9, #65
    b.eq .LprefixCaseDone
    ldr x11, [x22, x9, lsl #3]
    cmp x11, x23
    b.ne .Lfailure
    add x9, x9, #1
    b .LcheckPrefixTail
.LprefixCaseDone:
    add x19, x19, #632
    cmp x19, x20
    b.lo .LnextPrefixCase
    b .Lstop

    .include FUMA_A64_PREFIX_CODE

    .balign 8
.LprefixOutput:
    .zero 65 * 8
.LprefixCases:
    .include FUMA_A64_PREFIX_CASES
.LprefixCasesEnd:
