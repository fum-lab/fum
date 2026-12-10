// RV64IM virt. Рецепт содержит поля, а гостевой UART выводит только собранные слова.
.section .text
.option norvc
.option norelax
    lla s0, .Lrecipe
    lla s1, .Lrecipe_end
    lla s2, .Loutput
    mv s3, s2
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu s4, 0(s0)
    addi s0, s0, 4
    beqz s4, .Lfailure
    li t0, 1024
    bgtu s4, t0, .Lfailure
.Lword:
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu t1, 0(s0)
    addi s0, s0, 4
    beqz t1, .Lfailure
    li t2, 32
    bgtu t1, t2, .Lfailure
    li t3, 0                 // Собранное слово.
    li t4, 0                 // Занятые биты.
.Lfield:
    addi t0, s0, 12
    bgtu t0, s1, .Lfailure
    lwu a0, 0(s0)            // Смещение.
    lwu a1, 4(s0)            // Ширина.
    lwu a2, 8(s0)            // Значение без сдвига.
    addi s0, s0, 12
    beqz a1, .Lfailure
    bgeu a0, t2, .Lfailure
    bgtu a1, t2, .Lfailure
    add a3, a0, a1
    bgtu a3, t2, .Lfailure
    srl a3, a2, a1
    bnez a3, .Lfailure
    li a3, 1
    sll a3, a3, a1
    addi a3, a3, -1
    sll a3, a3, a0
    and a4, t4, a3
    bnez a4, .Lfailure
    or t4, t4, a3
    sll a2, a2, a0
    or t3, t3, a2
    addi t1, t1, -1
    bnez t1, .Lfield
    li t0, 0xffffffff
    bne t4, t0, .Lfailure
    sw t3, 0(s2)
    addi s2, s2, 4
    addi s4, s4, -1
    bnez s4, .Lword
    bne s0, s1, .Lfailure
    lla s2, .Loutput_end      // Неиспользуемый хвост страницы заполнен нулями.

    li t0, 0x10000000         // UART машины virt.
.Lbyte:
    lbu t1, 5(t0)
    andi t1, t1, 0x20
    beqz t1, .Lbyte
    lbu t1, 0(s3)
    sb t1, 0(t0)
    addi s3, s3, 1
    bne s3, s2, .Lbyte
    li t1, 0x5555
    j .Lfinish
.Lfailure:
    li t1, 0x13333
.Lfinish:
    li t0, 0x100000
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

.p2align 2
.Lrecipe:
    .incbin FUMA_AARCH64_RECIPE
.Lrecipe_end:
.p2align 2
.Loutput:
    .space 4096
.Loutput_end:
