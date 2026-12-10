// a0: начало каталога, a1: длина, a2/a3: идентификатор и версия.
.Lresolve:
    li t0, 16
    bltu a1, t0, .Lfailure
    ld t0, 0(a0)
    li t1, 0x31304e524a4d5546  // FUMJRN01
    bne t0, t1, .Lfailure
    ld t0, 8(a0)
    addi t1, a1, -16
    srli t1, t1, 5
    bgtu t0, t1, .Lfailure
    slli t1, t0, 5
    addi t1, t1, 16          // Первый допустимый байт данных.
    addi t2, a0, 16
    li t3, 0                 // Нет выбранной записи.
.Lsearch:
    beqz t0, .Lfound
    ld t4, 0(t2)
    bne t4, a2, .Lnext_entry
    ld t4, 8(t2)
    bne t4, a3, .Lnext_entry
    bnez t3, .Lfailure
    ld t3, 16(t2)
    ld t5, 24(t2)
    bltu t3, t1, .Lfailure
    bgtu t3, a1, .Lfailure
    sub t4, a1, t3
    bgtu t5, t4, .Lfailure
#ifndef FUMA_RV64_UCD_JOURNAL
    andi t4, t3, 3
    bnez t4, .Lfailure
#endif
.Lnext_entry:
    addi t2, t2, 32
    addi t0, t0, -1
    j .Lsearch
.Lfound:
    beqz t3, .Lfailure
    add a0, a0, t3
    mv a1, t5
    ret

// CRC32 (IEEE) проверяет байты выбранного рецепта до выдачи страницы.
.Lcrc:
    add t0, a0, a1
    li t1, 0xffffffff
    li t2, 0xedb88320
.Lcrc_byte:
    beq a0, t0, .Lcrc_done
    lbu t3, 0(a0)
    xor t1, t1, t3
    li t3, 8
.Lcrc_bit:
    andi t4, t1, 1
    srli t1, t1, 1
    beqz t4, .Lcrc_next
    xor t1, t1, t2
.Lcrc_next:
    addi t3, t3, -1
    bnez t3, .Lcrc_bit
    addi a0, a0, 1
    j .Lcrc_byte
.Lcrc_done:
    li t0, 0xffffffff
    xor a0, t1, t0
    ret
