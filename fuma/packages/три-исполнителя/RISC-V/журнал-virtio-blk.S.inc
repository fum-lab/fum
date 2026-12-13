// QEMU virt, современный VirtIO MMIO. Один запрос чтения с сектора 0.
#ifdef FUMA_RV64_UCD_JOURNAL_DISK
    .equ journal_transfer_bytes, FUMA_UCD_DISK_BYTES
    .equ journal_dma_delta, 0x40000000
#elif defined(FUMA_RV64_LEAP_DISK)
    .equ journal_transfer_bytes, 4096
    .equ journal_dma_delta, 0x40000000
#elif defined(FUMA_NESTED_DISK_CRC)
    .equ journal_transfer_bytes, FUMA_NESTED_DISK_BYTES
    .equ journal_dma_delta, 0
#elif defined(FUMA_RV64_PAGE_CACHE)
    .equ journal_transfer_bytes, 8704
    .equ journal_dma_delta, 0
#else
    .equ journal_transfer_bytes, 4096
    .equ journal_dma_delta, 0
#endif
.macro journal_dma destination, source, scratch
    .if journal_dma_delta
        li \scratch, journal_dma_delta
        add \destination, \source, \scratch
    .else
        mv \destination, \source
    .endif
.endm
.Lread_journal:
    li s6, 0x10001000
    li t0, 0x10009000
    li t1, 0x74726976
.Lmmio_next:
    beq s6, t0, .Lfailure
    lw t2, 0(s6)
    bne t2, t1, .Lmmio_skip
    lw t2, 8(s6)
    li t3, 2                 // VirtIO Block device ID.
    beq t2, t3, .Lmmio_found
.Lmmio_skip:
    li t2, 4096
    add s6, s6, t2
    j .Lmmio_next
.Lmmio_found:
#ifdef FUMA_UCD_FRAME_CRC
    lla t0, .Lblock_device
    sd s6, 0(t0)
#endif
    lw t2, 4(s6)
    li t3, 2
    bne t2, t3, .Lfailure    // Только версия транспорта 2.
    sw zero, 0x70(s6)
    fence iorw, iorw
    li t0, 3
    sw t0, 0x70(s6)
    li t0, 1
    sw t0, 0x14(s6)
    lw t1, 0x10(s6)
    andi t1, t1, 1
    beqz t1, .Lfailure       // VIRTIO_F_VERSION_1.
    sw zero, 0x24(s6)
    sw zero, 0x20(s6)
    sw t0, 0x24(s6)
    sw t0, 0x20(s6)
    li t0, 11
    sw t0, 0x70(s6)
    fence iorw, iorw
    lw t0, 0x70(s6)
    andi t0, t0, 8
    beqz t0, .Lfailure
    sw zero, 0x30(s6)
    lw t0, 0x34(s6)
    li t1, 8
    bltu t0, t1, .Lfailure
    sw t1, 0x38(s6)

    lla t0, .Lblock_descriptors
    journal_dma t1, t0, t3
    sw t1, 0x80(s6)
    srli t1, t1, 32
    sw t1, 0x84(s6)
    lla t1, .Lblock_request
    journal_dma t1, t1, t3
    sd t1, 0(t0)
    li t1, 16
    sw t1, 8(t0)
    li t1, 0x10001          // NEXT, следующий дескриптор 1.
    sw t1, 12(t0)
    lla t1, .Ljournal_buffer
    journal_dma t1, t1, t3
    sd t1, 16(t0)
    li t1, journal_transfer_bytes
    sw t1, 24(t0)
    li t1, 0x20003          // NEXT | WRITE, следующий дескриптор 2.
    sw t1, 28(t0)
    lla t1, .Lblock_status
    journal_dma t1, t1, t3
    sd t1, 32(t0)
    li t1, 1
    sw t1, 40(t0)
    li t1, 2                 // WRITE. Последний дескриптор.
    sw t1, 44(t0)

    lla t0, .Lblock_available
    journal_dma t1, t0, t3
    sw t1, 0x90(s6)
    srli t1, t1, 32
    sw t1, 0x94(s6)
    lla t2, .Lblock_used
    journal_dma t1, t2, t3
    sw t1, 0xa0(s6)
    srli t1, t1, 32
    sw t1, 0xa4(s6)
    li t1, 1
    sw t1, 0x44(s6)
    li t3, 15
    fence iorw, iorw
    sw t3, 0x70(s6)
    sh t1, 2(t0)             // Элемент 0 уже указывает на дескриптор 0.
    fence iorw, iorw
    sw zero, 0x50(s6)
.Lblock_wait:
    lhu t0, 2(t2)
    beqz t0, .Lblock_wait
    fence iorw, iorw
    bne t0, t1, .Lfailure
    lw t0, 4(t2)
    bnez t0, .Lfailure
    lw t0, 8(t2)
    li t1, journal_transfer_bytes + 1
    bne t0, t1, .Lfailure
    lla t0, .Lblock_status
    lbu t1, 0(t0)
    bnez t1, .Lfailure
    ret

#ifdef FUMA_UCD_FRAME_CRC
.Lread_ucd_frame:
    lla t0, .Lblock_request
    li t1, journal_transfer_bytes / 512
    sd t1, 8(t0)
    lla t0, .Lblock_descriptors
    lla t1, .LucdDiskFrame
    journal_dma t1, t1, t3
    sd t1, 16(t0)
    li t1, 4096
    sw t1, 24(t0)
    lla t0, .Lblock_status
    li t1, 255
    sb t1, 0(t0)
    lla t0, .Lblock_available
    li t1, 2
    fence iorw, iorw
    sh t1, 2(t0)
    fence iorw, iorw
    lla t0, .Lblock_device
    ld t0, 0(t0)
    sw zero, 0x50(t0)
    lla t2, .Lblock_used
.LucdDiskWait:
    lhu t0, 2(t2)
    li t1, 1
    beq t0, t1, .LucdDiskWait
    fence iorw, iorw
    li t1, 2
    bne t0, t1, .Lfailure
    lw t0, 12(t2)
    bnez t0, .Lfailure
    lla t0, .Lblock_status
    lbu t1, 0(t0)
    bnez t1, .LucdDiskNoFrame
    lw t0, 16(t2)
    li t1, 4097
    bne t0, t1, .Lfailure
    lla a0, .LucdDiskFrame
    ret
.LucdDiskNoFrame:
    li a0, 0
    ret

    .pushsection .bss.journal,"aw",@nobits
    .p2align 12
.LucdDiskFrame:
    .zero 4096
.Lblock_device:
    .zero 8
    .popsection
#endif

#ifdef FUMA_RV64_LEAP_DISK
// Кольцо уже приняло чтение. Второй запрос записывает снимок и его продолжение.
.Lwrite_leap_snapshot:
    lla t0, .Lblock_request
    li t1, 1                  // VIRTIO_BLK_T_OUT
    sw t1, 0(t0)
    lla t2, fuma_leap_write_sector
    lw t2, 0(t2)
    beqz t2, .LleapVerified
    mv t1, t2
    sd t1, 8(t0)
    lla t0, .Lblock_descriptors
    lla t1, .Ljournal_buffer
    slli t2, t2, 9
    add t1, t1, t2
    journal_dma t1, t1, t3
    sd t1, 16(t0)
    li t1, 512
    lla t3, .Ljournal_buffer
    add t3, t3, t2
    lbu t4, 470(t3)         // Профиль выбранного снимка.
    li t5, 3
    bne t4, t5, .LleapWriteSize
    ld t4, 24(t3)          // Длина проверена при подготовке результата.
    addi t4, t4, 511
    andi t4, t4, -512
    add t1, t1, t4
.LleapWriteSize:
    sw t1, 24(t0)
    li t1, 0x20001           // NEXT, данные доступны устройству на чтение.
    sw t1, 28(t0)
    lla t0, .Lblock_status
    li t1, 255
    sb t1, 0(t0)
    lla t0, .Lblock_available
    li t1, 2
    fence iorw, iorw
    sh t1, 2(t0)
    fence iorw, iorw
    sw zero, 0x50(s6)

    lla t2, .Lblock_used
.LleapDiskWait:
    lhu t0, 2(t2)
    li t1, 1
    beq t0, t1, .LleapDiskWait
    fence iorw, iorw
    li t1, 2
    bne t0, t1, .Lfailure
    lw t0, 12(t2)
    bnez t0, .Lfailure
    lw t0, 16(t2)
    li t1, 1                  // Устройство записывает только статус.
    bne t0, t1, .Lfailure
    lla t0, .Lblock_status
    lbu a0, 0(t0)
    ret
.LleapVerified:
    li a0, 0
    ret
#endif

.p2align 4
.Lblock_descriptors:
    .space 128
.p2align 2
.Lblock_available:
    .space 22
.p2align 2
.Lblock_used:
    .space 70
.p2align 3
.Lblock_request:
    .space 16
.Lblock_status:
    .byte 0xff
#ifdef FUMA_RV64_UCD_JOURNAL_DISK
    .pushsection .bss.journal,"aw",@nobits
#endif
.p2align 3
.Ljournal_buffer:
    .space journal_transfer_bytes
#ifdef FUMA_RV64_UCD_JOURNAL_DISK
    .popsection
#endif
