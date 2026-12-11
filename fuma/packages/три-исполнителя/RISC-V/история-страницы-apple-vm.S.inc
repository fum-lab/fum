// Разрешает запись FUMRES01 из банка 2. Возвращает поля в порядке FUMJRN01.
.Lapple_recipe:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd a0, 0(sp)
    li a6, 136
    jal ra, .Lindex_sector
    mv a7, a0
    ld t0, 0(a7)
    li t1, 0x32305349484d5546 // FUMHIS02
    bne t0, t1, .Lreject
    ld a4, 8(a7)
    li t0, 12288
    bgtu a4, t0, .Lreject
    ld a5, 32(a7)
    beqz a5, .Lreject
    andi t0, a5, 1
    bnez t0, .Lreject
    li t0, 4096
    bgtu a5, t0, .Lreject
    lla a6, .Ljournal_buffer
    li t0, (128 * 512)
    add a6, a6, t0
    mv a0, a6
    li a1, 4096
    jal ra, .Lcrc
    lwu t0, 40(a7)
    bne a0, t0, .Lreject

    li a3, 0x81300000
    mv t0, a3
    li t1, 1536
.Lhistory_zero:
    sd zero, 0(t0)
    addi t0, t0, 8
    addi t1, t1, -1
    bnez t1, .Lhistory_zero
    mv t0, a3
    mv t1, a4
.Lhistory_pair:
    beqz a5, .Lhistory_decoded
    lbu t2, 0(a6)
    lbu t3, 1(a6)
    beqz t2, .Lreject
    bgtu t2, t1, .Lreject
    sub t1, t1, t2
    addi a6, a6, 2
    addi a5, a5, -2
.Lhistory_run:
    sb t3, 0(t0)
    addi t0, t0, 1
    addi t2, t2, -1
    bnez t2, .Lhistory_run
    j .Lhistory_pair
.Lhistory_decoded:
    bnez t1, .Lreject
    mv a6, a3
    li a5, 16
.Lhistory_page:
    mv a0, a6
    li a1, 4096
    jal ra, .Lcrc
    add t0, a7, a5
    lwu t0, 0(t0)
    bne a0, t0, .Lreject
    li t0, 4096
    add a6, a6, t0
    addi a5, a5, 4
    li t0, 28
    bltu a5, t0, .Lhistory_page

    ld t0, 0(sp)
    addi t1, t0, 40
    bgtu t1, a4, .Lreject
    andi t1, t0, 7
    bnez t1, .Lreject
    add t1, a3, t0
    ld t2, 0(t1)
    li t3, 0x31305345524d5546 // FUMRES01
    bne t2, t3, .Lreject
    ld t2, 8(t1)
    li t3, 0x123456789000
    bne t2, t3, .Lreject
    ld t2, 16(t1)
    ld t3, 24(t1)
    ld t4, 32(t1)
    bgeu t4, t0, .Lreject
    or t5, t2, t3
    andi t5, t5, 7
    bnez t5, .Lreject
    bgeu t2, t4, .Lreject
    bgeu t3, t4, .Lreject
    sub t5, t4, t2
    li t6, 16
    bltu t5, t6, .Lreject
    sub t5, t4, t3
    li t6, 8
    bltu t5, t6, .Lreject
    add t2, t2, a3
    add t3, t3, a3
    ld t0, 0(t3)
    ld t1, 0(t2)
    ld t2, 8(t2)
    li a0, 0x81303000
    sd t0, 0(a0)
    sd t1, 8(a0)
    sd t2, 16(a0)
    li a1, 24
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
