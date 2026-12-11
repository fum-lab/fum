// Восемь секторов по общему профилю. Первое слово каждого сектора — результат графа FUMA.

.text
.option norvc
.option norelax
    jal ra, .Lread_journal
    li s0, 0
    li s1, 0x10000000
    lla s4, .Ljournal_buffer
    li t0, 4096
    add s4, s4, t0
    ld t0, 0(s4)
    li t1, 0x31304356524d5546 // FUMRVC01
    bne t0, t1, .Lrebuild
    ld t0, 8(s4)
    li t1, RECIPE_ADDRESS
    bne t0, t1, .Lrebuild
    addi s4, s4, 512
    mv a0, s4
    li a1, 4096
    jal ra, .Lcrc
    li t0, PAGE_CRC
    bne a0, t0, .Lrebuild
    li s2, 4096
.Lcached_byte:
    lbu a0, 0(s4)
    jal ra, .Lbyte
    addi s4, s4, 1
    addi s2, s2, -1
    bnez s2, .Lcached_byte
    li a0, 'H'
    j .Lsuccess
.Lrebuild:
    lla a0, .Ljournal_buffer
    li a1, 4096
    li a2, RECIPE_ADDRESS
    li a3, 0x10000
    jal ra, .Lresolve
    li t0, 24
    bne a1, t0, .Lfailure
    andi t0, a0, 7
    bnez t0, .Lfailure
    mv s4, a0
    jal ra, .Lcrc
    li t0, RECIPE_CRC
    bne a0, t0, .Lfailure
    ld s5, 0(s4)
    ld s6, 8(s4)
    ld s7, 16(s4)
.Lsector:
    mv a0, s5
    mv a1, s6
    add a2, s0, s7
    jal ra, .Lgraph
    li t0, 1
    bne a1, t0, .Lfailure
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
    li a0, 'R'
.Lsuccess:
    jal ra, .Lbyte
    addi a0, s0, '0'
    jal ra, .Lbyte
    li t0, 0x100000
    li t1, 0x5555
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt
.Lfailure:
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
#include "разрешить-начальный-журнал.S.inc"
#define FUMA_RV64_PAGE_CACHE 1
#include "журнал-virtio-blk.S.inc"
