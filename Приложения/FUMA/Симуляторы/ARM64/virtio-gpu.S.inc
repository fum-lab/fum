// Один запрос GET_DISPLAY_INFO через упакованную управляющую очередь.
.macro gpu_enable_queue index, descriptors, driver_event, device_event
    mov w10, #\index
    strh w10, [x9, #0x16]
    ldrh w10, [x9, #0x18]
    cmp w10, #2
    b.lo .LblockError
    cmp w10, #1024
    b.hi .LblockError
    queue_address \descriptors, 0x20
    queue_address \driver_event, 0x28
    queue_address \device_event, 0x30
    mov w10, #1
    strh w10, [x9, #0x1c]
    ldrh w10, [x9, #0x1c]
    cmp w10, #1
    b.ne .LblockError
.endm

.p2align 2
.LgpuDisplayInfo:
    // В проверенном профиле common и notify лежат в одном BAR.
    ldrb w10, [x16, #4]
    ldrb w11, [x15, #4]
    cmp w10, w11
    b.ne .LblockError
    ldr w17, [x16, #16]
    ldr w18, [x16, #12]
    ldr w10, [x16, #8]
    add x16, x24, x10
    ldrh w10, [x19, #4]
    orr w10, w10, #4 // Bus Master Enable.
    strh w10, [x19, #4]

    strb wzr, [x9, #0x14]
.LgpuResetWait:
    ldrb w10, [x9, #0x14]
    cbnz w10, .LgpuResetWait
    mov w10, #3
    strb w10, [x9, #0x14]
    mov w10, #1
    str w10, [x9]
    ldr w11, [x9, #4]
    tbz w11, #0, .LblockError // VERSION_1.
    tbz w11, #2, .LblockError // RING_PACKED.
    str wzr, [x9, #8]
    str wzr, [x9, #0xc]
    str w10, [x9, #8]
    mov w10, #5
    str w10, [x9, #0xc]
    mov w10, #11
    strb w10, [x9, #0x14]
    ldrb w10, [x9, #0x14]
    cmp w10, #11
    b.ne .LblockError

    gpu_enable_queue 1, .LgpuCursor, .LgpuCursorDriver, .LgpuCursorDevice
    gpu_enable_queue 0, .LgpuControl, .LgpuControlDriver, .LgpuControlDevice
    ldrh w10, [x9, #0x1e]
    mul x10, x10, x17
    add x11, x16, x10
    tst x11, #1
    b.ne .LblockError
    add x11, x10, #2
    cmp x11, x18
    b.hi .LblockError
    add x16, x16, x10

    adr x11, .LgpuControl
    adr x10, .LgpuRequest
    str x10, [x11]
    adr x10, .LgpuResponse
    str x10, [x11, #16]
    dsb sy
    mov w10, #15
    strb w10, [x9, #0x14]
    dsb sy
    ldrb w10, [x9, #0x14]
    cmp w10, #15
    b.ne .LblockError

    // Второй дескриптор готов до передачи головы цепочки устройству.
    mov w10, #0x82 // AVAIL | WRITE.
    strh w10, [x11, #30]
    dmb sy
    mov w10, #0x81 // AVAIL | NEXT.
    strh w10, [x11, #14]
    dsb sy
    strh wzr, [x16]

.LgpuWaitUsed:
    ldrh w10, [x11, #14]
    tbz w10, #15, .LgpuWaitUsed
    dmb sy
    ldr w10, [x11, #8]
    cmp w10, #408
    b.ne .LblockError
    adr x10, .LgpuResponse
    ldr w11, [x10]
    mov w12, #0x1101 // OK_DISPLAY_INFO.
    cmp w11, w12
    b.ne .LblockError
    ldp w11, w12, [x10, #32]
    cmp w11, #FUMA_GPU_DISPLAY_WIDTH
    b.ne .LblockError
    cmp w12, #480
    b.ne .LblockError
    ldr w11, [x10, #40]
    cmp w11, #1
    b.ne .LblockError
    mov w0, #0
    ret

.balign 16
.LgpuControl:
    .quad 0
    .long 24
    .short 0, 0
    .quad 0
    .long 408
    .short 0, 0
    .zero (1024 - 2) * 16
.LgpuControlDriver:
    .short 0, 1 // Запрет уведомлений от устройства.
.LgpuControlDevice:
    .zero 4

.balign 16
.LgpuCursor:
    .zero 1024 * 16
.LgpuCursorDriver:
    .short 0, 1
.LgpuCursorDevice:
    .zero 4

.balign 8
.LgpuRequest:
    .long 0x0100, 0 // GET_DISPLAY_INFO.
    .quad 0, 0
.LgpuResponse:
    .zero 408
