// Сценарий virt. Сравнивает одинаковые серии непрямых вызовов на входе [2,3,4].

.text
.option norvc
.option norelax
    jal s7, .Lgraph_series
#include FUMA_RV64_GRAPH
.Lgraph_series:
    li s8, 24000000
    jal s4, .Lseries
    mv s5, s0
    jal s7, .Lcontrol_series
    ret
.Lcontrol_series:
    li s8, 2400000
    jal s4, .Lseries
    mv s6, s0
    mv a0, s5
    jal s4, .Lprint
    mv a0, s6
    jal s4, .Lprint
    li t0, 0x100000
    li t1, 0x5555
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt
.Lseries:
    li s1, 1200000
    li s2, 0
    rdtime s3
.Lloop:
    li a0, 2
    li a1, 3
    li a2, 4
    jalr ra, s7, 0
    add s2, s2, a0
    addi s1, s1, -1
    bnez s1, .Lloop
    rdtime s0
    sub s0, s0, s3
    bne s2, s8, .Lfail
    beqz s0, .Lfail
    jr s4
.Lfail:
    li t0, 0x100000
    li t1, 0x13333
    sw t1, 0(t0)
    j .Lhalt
.Lprint:
    li t0, 0x10000000
    li t1, 60
.Ldigit:
    srl t2, a0, t1
    andi t2, t2, 15
    sltiu t3, t2, 10
    bnez t3, .Ldecimal
    addi t2, t2, 39
.Ldecimal:
    addi t2, t2, 48
    sb t2, 0(t0)
    addi t1, t1, -4
    bgez t1, .Ldigit
    li t2, 10
    sb t2, 0(t0)
    jr s4
