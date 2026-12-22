// Вывод кадра через упакованную управляющую очередь VirtIO GPU.
.set GPU_CONTROL_SIZE, 8
.set GPU_FRAME_WIDTH, 640
.set GPU_FRAME_HEIGHT, 480
.set GPU_FRAME_BYTES, GPU_FRAME_WIDTH * GPU_FRAME_HEIGHT * 4

.macro gpu_enable_queue index, minimum, descriptors, driver_event, device_event, fixed_size=0
    mov w10, #\index
    strh w10, [x9, #0x16]
    ldrh w10, [x9, #0x18]
    cmp w10, #\minimum
    b.lo .LblockError
    cmp w10, #1024
    b.hi .LblockError
    .if \fixed_size
    mov w10, #\fixed_size
    strh w10, [x9, #0x18]
    .endif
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

    gpu_enable_queue 1, 2, .LgpuCursor, .LgpuCursorDriver, .LgpuCursorDevice
    gpu_enable_queue 0, GPU_CONTROL_SIZE, .LgpuControl, .LgpuControlDriver, .LgpuControlDevice, GPU_CONTROL_SIZE
    ldrh w10, [x9, #0x1e]
    mul x10, x10, x17
    add x11, x16, x10
    tst x11, #1
    b.ne .LblockError
    add x11, x10, #2
    cmp x11, x18
    b.hi .LblockError
    add x16, x16, x10

    mov x28, x30
    adr x21, .LgpuControl
    adr x10, .LgpuPhase
    mov w11, #0x80
    str w11, [x10]
    mov w10, #15
    dsb sy
    strb w10, [x9, #0x14]
    dsb sy
    ldrb w10, [x9, #0x14]
    cmp w10, #15
    b.ne .LblockError

    adr x0, .LgpuGetDisplay
    mov w1, #24
    mov w2, #408
    mov w3, #0x1101
    bl .LgpuSubmit
    ldp w11, w12, [x0, #32]
    cmp w11, #FUMA_GPU_DISPLAY_WIDTH
    b.ne .Lfailure
    cmp w12, #GPU_FRAME_HEIGHT
    b.ne .Lfailure
    ldr w11, [x0, #40]
    cmp w11, #1
    b.ne .Lfailure

#ifdef FUMA_WINDOW_GPU
    mov x27, x16
    adrp x10, .LwindowStackEnd
    add x10, x10, :lo12:.LwindowStackEnd
    mov sp, x10
    mov x26, #0
    bl .LwindowFrame
#elif defined(FUMA_A64_SHEET_PIXELS)
    // Отрисовка графем меняет x16. Адрес уведомления GPU переживает вызов в x27.
    mov x27, x16
    bl .LdrawSheetSnapshot
    mov x16, x27
#else
    bl .LgpuTestColors
    bl .LgpuFillTestFrame
#endif
    adr x0, .LgpuCreate
    mov w1, #40
    bl .LgpuSubmit2D

    adr x0, .LgpuAttach
    adr x10, .LgpuPixels
    str x10, [x0, #32]
    mov w1, #48
    bl .LgpuSubmit2D

    adr x0, .LgpuScanout
    mov w1, #48
    bl .LgpuSubmit2D

#ifdef FUMA_VIDEO_FRAMES
    // Декодированные кадры идут за буфером VirtIO GPU в образе.
    adr x23, .LgpuPixels
    mov x24, #(GPU_FRAME_BYTES / 4096)
    lsl x24, x24, #12
    add x25, x23, x24
    mov x26, #FUMA_VIDEO_FRAMES
    mrs x27, cntfrq_el0
    mov x10, #FUMA_VIDEO_FPS
    udiv x27, x27, x10
    mrs x22, cntvct_el0
.LvideoNext:
    mov x10, x23
    mov x11, x24
.LvideoCopy:
    ldp x12, x13, [x25], #16
    stp x12, x13, [x10], #16
    subs x11, x11, #16
    b.ne .LvideoCopy
    bl .LgpuPresent
    add x22, x22, x27
.LvideoWait:
    isb
    mrs x10, cntvct_el0
    cmp x10, x22
    b.lo .LvideoWait
    subs x26, x26, #1
    b.ne .LvideoNext
    add x25, x23, x24
    mov x26, #FUMA_VIDEO_FRAMES
    b .LvideoNext
#endif
    bl .LgpuPresent
#ifdef FUMA_WINDOW_GPU
    // Следующий кадр меняет буфер только после завершения FLUSH.
.LwindowNext:
    add x26, x26, #1
    cmp x26, x25
    b.hs .LwindowDone
    bl .LwindowFrame
    bl .LgpuPresent
    b .LwindowNext
.LwindowFrame:
    mov x24, x30
    adr x0, .LgpuPixels
    mov x1, x26
    bl fuma_window_gpu
    cbz w0, .Lfailure
    mov w25, w0
    mov x16, x27
    ret x24
.LwindowDone:
#endif
#ifdef FUMA_GPU_TWO_FRAMES
    mov x0, #3
    bl .LgpuWaitForCapture
    bl .LgpuTestColors
    mov w10, w11
    mov w11, w12
    mov w12, w10
    bl .LgpuFillTestFrame
    bl .LgpuPresent
#endif
#ifdef FUMA_GPU_HOLD_FRAME
#ifdef FUMA_A64_MIXED_JOURNAL
    adr x10, .LinputCommon
    ldr x10, [x10]
    cbnz x10, .LgpuReturn
#endif
    mov x0, #8
    bl .LgpuWaitForCapture
#endif
#ifdef FUMA_A64_MIXED_JOURNAL
.LgpuReturn:
#endif
    mov w0, #0
    ret x28

.LgpuPresent:
    mov x15, x30
    adr x0, .LgpuTransfer
    mov w1, #56
    bl .LgpuSubmit2D
    adr x0, .LgpuFlush
    mov w1, #48
    bl .LgpuSubmit2D
    ret x15

#ifdef FUMA_GPU_HOLD_FRAME
.LgpuWaitForCapture:
    mrs x11, cntfrq_el0
    mrs x10, cntvct_el0
    madd x11, x11, x0, x10
.LgpuHoldFrame:
    isb
    mrs x10, cntvct_el0
    cmp x10, x11
    b.lo .LgpuHoldFrame
    ret
#endif

#ifndef FUMA_A64_SHEET_PIXELS
.LgpuTestColors:
    mov w11, #0x4032
    movk w11, #0xd8, lsl #16
    mov w12, #0x66cc
    movk w12, #0x33, lsl #16
    ret

.LgpuFillTestFrame:
    adr x10, .LgpuPixels
    mov w13, #GPU_FRAME_HEIGHT
.LgpuFillRow:
    mov w14, #(GPU_FRAME_WIDTH / 2)
.LgpuFillLeft:
    str w11, [x10], #4
    subs w14, w14, #1
    b.ne .LgpuFillLeft
    mov w14, #(GPU_FRAME_WIDTH / 2)
.LgpuFillRight:
    str w12, [x10], #4
    subs w14, w14, #1
    b.ne .LgpuFillRight
    subs w13, w13, #1
    b.ne .LgpuFillRow
    ret
#endif

.LgpuSubmit2D:
    mov w2, #24
    mov w3, #0x1100
.LgpuSubmit:
    // Одна команда занимает два соседних дескриптора. Пара не пересекает границу кольца.
    adr x5, .LgpuPhase
    ldr w6, [x5]
    ldr x8, [x0, #8]
    adr x4, .LgpuResponse
    str wzr, [x4]
    str x0, [x21]
    str w1, [x21, #8]
    str x4, [x21, #16]
    str w2, [x21, #24]
    orr w10, w6, #2 // WRITE.
    strh w10, [x21, #30]
    dmb sy
    orr w10, w6, #1 // NEXT.
    strh w10, [x21, #14]
    dsb sy
    strh wzr, [x16]
.LgpuWaitUsed:
    ldrh w10, [x21, #14]
    eor w10, w10, w6
    tbz w10, #15, .LgpuWaitUsed
    dmb sy
    ldr w10, [x21, #8]
    cmp w10, w2
    b.ne .Lfailure
    ldr w10, [x4]
    cmp w10, w3
    b.ne .Lfailure
    ldr x10, [x4, #8]
    cmp x10, x8
    b.ne .Lfailure
    add x21, x21, #32
    adr x10, .LgpuControlDriver
    cmp x21, x10
    b.ne .LgpuSubmitDone
    adr x21, .LgpuControl
    mov w10, #0x8080
    eor w6, w6, w10
    str w6, [x5]
.LgpuSubmitDone:
    mov x0, x4
    ret

.balign 16
.LgpuControl:
    .zero GPU_CONTROL_SIZE * 16
.LgpuControlDriver:
    .short 0, 1
.LgpuControlDevice:
    .zero 4
.LgpuPhase:
    .word 0
.balign 16
.LgpuCursor:
    .zero 1024 * 16
.LgpuCursorDriver:
    .short 0, 1
.LgpuCursorDevice:
    .zero 4

.balign 8
.LgpuGetDisplay:
    .long 0x0100, 0 // GET_DISPLAY_INFO.
    .quad 0, 0
.LgpuCreate:
    .long 0x0101, 1 // RESOURCE_CREATE_2D с FENCE.
    .quad 1, 0
    .long 1, FUMA_GPU_RESOURCE_FORMAT, GPU_FRAME_WIDTH, GPU_FRAME_HEIGHT
.LgpuAttach:
    .long 0x0106, 1 // RESOURCE_ATTACH_BACKING.
    .quad 2, 0
    .long 1, 1
    .quad 0
    .long GPU_FRAME_BYTES, 0
.LgpuScanout:
    .long 0x0103, 1 // SET_SCANOUT.
    .quad 3, 0
    .long 0, 0, GPU_FRAME_WIDTH, GPU_FRAME_HEIGHT, 0, 1
.LgpuTransfer:
    .long 0x0105, 1 // TRANSFER_TO_HOST_2D.
    .quad 4, 0
    .long 0, 0, GPU_FRAME_WIDTH, GPU_FRAME_HEIGHT
    .quad 0
    .long 1, 0
.LgpuFlush:
    .long 0x0104, 1 // RESOURCE_FLUSH.
    .quad 5, 0
    .long 0, 0, GPU_FRAME_WIDTH, GPU_FRAME_HEIGHT, 1, 0
.LgpuResponse:
    .zero 408

#ifdef FUMA_A64_SHEET_PIXELS
#include "кадр-листов.S.inc"
#endif
