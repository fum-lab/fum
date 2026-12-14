// CRC32 IEEE одного сектора. Только при наличии FEAT_CRC32.
// x0 — адрес 512 байт, w0 — результат. Сохраняет регистры решения FUMA.
    .arch_extension crc
.Lcrc32SectorHardware:
    mov w4, #-1
    mov w5, #32
1:  ldp x6, x7, [x0], #16
    crc32x w4, w4, x6
    crc32x w4, w4, x7
    subs w5, w5, #1
    b.ne 1b
    mvn w0, w4
    ret
