// Восемь секторов по общему профилю. Первое слово каждого сектора — результат графа FUMA.

.text
.option norvc
.option norelax
    li s0, 0
    li s1, 0x10000000
.Lsector:
    li a0, RECIPE_INPUT
    li a1, RECIPE_OFFSET
    addi a2, s0, RECIPE_START
    jal ra, .Lgraph
    li t0, 1
    bne a1, t0, .Lfail
    mv s3, a0
    li s2, 8
.Lword:
    mv a0, s3
    jal ra, .Lbyte
    srli s3, s3, 8
    addi s2, s2, -1
    bnez s2, .Lword
    li s2, 504
.Lfill:
    addi a0, s0, 32
    jal ra, .Lbyte
    addi s2, s2, -1
    bnez s2, .Lfill
    addi s0, s0, 1
    li t0, 8
    bne s0, t0, .Lsector
    li t0, 0x100000
    li t1, 0x5555
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt
.Lfail:
    li t0, 0x100000
    li t1, 0x13333
    sw t1, 0(t0)
    j .Lhalt
.Lbyte:
    lbu t1, 5(s1)
    andi t1, t1, 32
    beqz t1, .Lbyte
    sb a0, 0(s1)
    ret
.Lgraph:
#include FUMA_RV64_GRAPH
