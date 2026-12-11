// Вход a0 — адрес, a3 — ожидаемый банк ссылки либо -1 для корня.
.Lindexed_header:
    addi sp, sp, -16
    sd ra, 8(sp)
    mv a5, a0
    mv a4, a3
    li a6, 84
    li a7, 16
.Lindex_seek:
    beqz a7, .Lreject
    addi a7, a7, -1
    jal ra, .Lindex_sector
    ld t0, 0(a0)
    li t1, 0x33305844494d5546 // FUMIDX03
    beq t0, t1, .Lindex_branch
    li t1, 0x323046454c4d5546 // FUMLEF02
    bne t0, t1, .Lreject
    ld t0, 8(a0)
    ld t1, 16(a0)
    bltu a5, t0, .Lreject
    bgtu a5, t1, .Lreject
    ld a6, 24(a0)
    li t0, 17
    bgtu a6, t0, .Lreject
    li t0, -1
    beq a4, t0, .Lindex_bank
    bne a4, a6, .Lreject
.Lindex_bank:
    li t0, 2
    bltu a6, t0, .Lreject
    li t0, 2
    bne a6, t0, .Lindex_bank_header
    li t0, 4120
    bne a5, t0, .Lreject
    li a1, 17
    j .Lindex_return
.Lindex_bank_header:
    addi a6, a6, -2
    li t0, 9
    mul a6, a6, t0
    addi a6, a6, 136
    jal ra, .Lindex_sector
    ld t0, 8(a0)
    li t1, 4096
    bne t0, t1, .Lreject
    ld t0, 0(a0)
    li t1, 0x32304549564d5546 // FUMVIE02
    beq t0, t1, .Lindex_view
    li t1, 0x313053424f4d5546 // FUMOBS01
    bne t0, t1, .Lreject
    ld t0, 24(a0)
    bne a5, t0, .Lreject
    ld a5, 16(a0)
    addi a6, a6, -8
    slli t0, a6, 9
    lla a0, .Ljournal_buffer
    add a0, a0, t0
    li a1, 4096
    jal ra, .Lcrc
    bne a0, a5, .Lreject
    slli t0, a6, 9
    lla a0, .Ljournal_buffer
    add a0, a0, t0
    li a1, 0
    j .Lindex_return
.Lindex_view:
    ld t0, 16(a0)
    bne a5, t0, .Lreject
    ld a1, 24(a0)
    beqz a1, .Lreject
    li t0, 16
    bgtu a1, t0, .Lreject
    addi a0, a0, 32
.Lindex_return:
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

.Lindex_branch:
    ld t0, 8(a0)
    beqz t0, .Lreject
    li t1, 20
    bgtu t0, t1, .Lreject
    addi a0, a0, 16
.Lindex_item:
    beqz t0, .Lreject
    ld t1, 0(a0)
    ld t2, 8(a0)
    bltu a5, t1, .Lindex_next
    bgtu a5, t2, .Lindex_next
    ld a6, 16(a0)
    li t1, 112
    bltu a6, t1, .Lreject
    li t1, 128
    bgeu a6, t1, .Lreject
    j .Lindex_seek
.Lindex_next:
    addi a0, a0, 24
    addi t0, t0, -1
    j .Lindex_item

// Адрес сектора a6, в ответе его указатель. CRC32 в последних четырёх байтах.
.Lindex_sector:
    addi sp, sp, -16
    sd ra, 8(sp)
    slli t5, a6, 9
    lla t6, .Ljournal_buffer
    add t6, t6, t5
    mv a0, t6
    li a1, 508
    jal ra, .Lcrc
    lwu t0, 508(t6)
    bne a0, t0, .Lreject
    mv a0, t6
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
