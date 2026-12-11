// Восемь секторов по общему профилю. Первое слово каждого сектора — результат графа FUMA.

.text
.option norvc
.option norelax
#ifdef FUMA_LINUX_PAGE
    .globl _start
_start:
    lla s8, .Lreply
#endif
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
#ifdef FUMA_LINUX_PAGE
    lla a1, .Lreply
    sub a2, s8, a1
    li t0, 10
    sb t0, 0(s8)
    addi a2, a2, 1
    j .Llinux_report
#else
    li t0, 0x100000
    li t1, 0x5555
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt
#endif
.Lfailure:
#ifdef FUMA_LINUX_PAGE
    lla a1, .Lrefusal
    li a2, .Lrefusal_end - .Lrefusal
    j .Llinux_report
.Lio_failure:
    lla a1, .Lio_refusal
    li a2, .Lio_refusal_end - .Lio_refusal
.Llinux_report:
    mv t4, a1
    mv t5, a2
.Lwrite_chunk:
    li a0, 1
    mv a1, t4
    mv a2, t5
    li a7, 64 // write
    ecall
    blez a0, .Lpoweroff
    add t4, t4, a0
    sub t5, t5, a0
    bnez t5, .Lwrite_chunk
.Lpoweroff:
    li a0, 0xfee1dead
    li a1, 0x28121969
    li a2, 0x4321fedc
    li a3, 0
    li a7, 142 // reboot
    ecall
    ebreak
.Lread_journal:
    li a0, -100
    lla a1, .Ldisk_path
    li a2, 0
    li a3, 0
    li a7, 56 // openat
    ecall
    bltz a0, .Lio_failure
    mv t4, a0
    lla t5, .Ljournal_buffer
    li t6, DISK_BYTES
.Lread_chunk:
    mv a0, t4
    mv a1, t5
    mv a2, t6
    li a7, 63 // read
    ecall
    blez a0, .Lio_failure
    add t5, t5, a0
    sub t6, t6, a0
    bnez t6, .Lread_chunk
    mv a0, t4
    li a7, 57 // close
    ecall
    bnez a0, .Lio_failure
    ret
.Lbyte:
    lla t2, .Lhex
    srli t1, a0, 4
    andi t1, t1, 15
    add t1, t1, t2
    lbu t1, 0(t1)
    sb t1, 0(s8)
    andi t1, a0, 15
    add t1, t1, t2
    lbu t1, 0(t1)
    sb t1, 1(s8)
    addi s8, s8, 2
    ret
#else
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
#endif
.Lgraph:
#include FUMA_RV64_GRAPH
#include "разрешить-начальный-журнал.S.inc"
#ifdef FUMA_LINUX_PAGE
.section .rodata
.Lhex:
    .ascii "0123456789abcdef"
.Ldisk_path:
    .asciz "/page.raw"
.Lrefusal:
    .ascii "FUMA:LINUX:RV64:PAGE:NO\n"
.Lrefusal_end:
.Lio_refusal:
    .ascii "FUMA:LINUX:RV64:PAGE:IO\n"
.Lio_refusal_end:
.bss
.p2align 3
.Ljournal_buffer:
    .zero DISK_BYTES
.Lreply:
    .zero 8197
#else
#define FUMA_RV64_PAGE_CACHE 1
#include "журнал-virtio-blk.S.inc"
#endif
