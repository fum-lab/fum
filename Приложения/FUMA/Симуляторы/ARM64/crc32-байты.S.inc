.Lcrc32Bytes:
    mov w4, #-1
// Для продолжения в w4 передаётся инвертированный CRC префикса.
.Lcrc32Continue:
    mov w5, w1
    movz w8, #0x8320
    movk w8, #0xedb8, lsl #16
6:  ldrb w6, [x0], #1
    eor w4, w4, w6
    mov w7, #8
7:  eor w6, w8, w4, lsr #1
    tst w4, #1
    lsr w4, w4, #1
    csel w4, w6, w4, ne
    subs w7, w7, #1
    b.ne 7b
    subs w5, w5, #1
    b.ne 6b
    mvn w0, w4
    ret
