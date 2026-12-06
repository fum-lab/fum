// QEMU virt, RV64, один hart. Образ целиком в .text, таблица с фиксированным смещением.
.section .text
.option norvc
.option norelax
.set table_offset, 1024
    auipc s0, 0
    addi s0, s0, table_offset
    ld s1, 0(s0)
    addi s0, s0, 8
.Lnext:
    ld a0, 0(s0)
    ld a1, 8(s0)
    ld a2, 16(s0)
    jal ra, .Lgraph
    ld t0, 24(s0)
    ld t1, 32(s0)
    bne a0, t0, .Lfail
    bne a1, t1, .Lfail
    addi s0, s0, 40
    addi s1, s1, -1
    bnez s1, .Lnext
    li t1, 0x0a4b4f3a414d5546 // FUMA:OK\n
    li t4, 0x5555
    j .Lreport
.Lfail:
    li t1, 0x0a4f4e3a414d5546 // FUMA:NO\n
    li t4, 0x13333
.Lreport:
    li t0, 0x10000000 // UART 16550
.Lbyte:
    lbu t2, 5(t0)
    andi t2, t2, 0x20
    beqz t2, .Lbyte
    sb t1, 0(t0)
    srli t1, t1, 8
    bnez t1, .Lbyte
    li t0, 0x100000 // SiFive test finisher
    sw t4, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

.p2align 2
.Lgraph:
#include FUMA_RV64_GRAPH
.org table_offset
#include FUMA_RV64_CASES
