// Ответ Custom VirtIO: ASCII-число отчётов, затем четыре отчёта Boot HID.
    .p2align 2
.LcheckLiveHID:
    bl .LreadOperand
    cmp w0, #4
    b.ne .Lfailure
    adr x10, .Lsector
    add x10, x10, #1
    adr x11, .LliveHIDExpected
    mov w12, #32
.LliveHIDCompare:
    ldrb w13, [x10], #1
    ldrb w14, [x11], #1
    cmp w13, w14
    b.ne .Lfailure
    subs w12, w12, #1
    b.ne .LliveHIDCompare
    b .Lstop
.LliveHIDExpected:
    .byte 0,0,40,0,0,0,0,0
    .byte 0,0,0,0,0,0,0,0
    .byte 0,0,41,0,0,0,0,0
    .byte 0,0,0,0,0,0,0,0
