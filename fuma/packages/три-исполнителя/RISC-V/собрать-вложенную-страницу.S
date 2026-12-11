// Проверочная таблица материала: адрес u64, число диапазонов u64, тело 4096 байт.
// Запись с нулём диапазонов хранит готовые байты источника.
.text
.option norvc
.option norelax
    li sp, 0x82000000
#ifdef FUMA_NESTED_FAULT
    j .Lstart_sv39
#else
    jal ra, .Lbuild_nested
#endif
.Lreport:
    li s0, 0x81000000
    li s1, 4096
    li t0, 0x10000000
.Lemit:
    lbu t1, 0(s0)
    sb t1, 0(t0)
    addi s0, s0, 1
    addi s1, s1, -1
    bnez s1, .Lemit
#ifdef FUMA_NESTED_RECIPE
    addi t1, s9, '0'
    sb t1, 0(t0)
#endif
#ifdef FUMA_NESTED_FAULT
    addi t1, s11, '0'
    sb t1, 0(t0)
#endif
    li t0, 0x100000
    li t1, 0x5555
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

.Lbuild_nested:
    addi sp, sp, -16
    sd ra, 8(sp)
#ifdef FUMA_NESTED_DISK_CRC
    jal ra, .Lread_journal
    lla a0, .Ljournal_buffer
    li a1, FUMA_NESTED_DISK_BYTES
    jal ra, .Lcrc
    li t0, FUMA_NESTED_DISK_CRC
    bne a0, t0, .Lreject
#endif
    li s9, 0
    li s7, 256 // Общий предел разрешений адресов.
    li a0, 4440
    li a1, 0x81000000
    li a2, 0
    li a3, -1
    jal ra, .Lnested_resolve
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

#ifdef FUMA_NESTED_FAULT
#include "промах-вложенной-страницы-sv39.S.inc"
#endif

// a0: адрес, a1: отдельный целевой буфер, a2: глубина.
.Lnested_resolve:
    beqz s7, .Lreject
    addi s7, s7, -1
    li t0, 16
    bgeu a2, t0, .Lreject
    addi sp, sp, -64
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)
    mv s0, a0
    mv s1, a1
    mv s2, a2
#ifdef FUMA_NESTED_INDEX
    jal ra, .Lindexed_header
    mv s3, a0
    mv s4, a1
#else
#ifdef FUMA_NESTED_DISK_CRC
    lla s3, .Ljournal_buffer
    li t0, 16448
    add t0, s3, t0
#else
    lla s3, .Ltable
    lla t0, .Lend
#endif
    li t1, 4112
.Lfind:
    bgeu s3, t0, .Lreject
    ld t2, 0(s3)
    beq t2, s0, .Lnested_found
    add s3, s3, t1
    j .Lfind
.Lnested_found:
    ld s4, 8(s3)
    addi s3, s3, 16
#endif
    beqz s4, .Lleaf
#ifdef FUMA_NESTED_RECIPE
    li t0, 17
    beq s4, t0, .Lrecipe
#endif
    li t0, 16
    bgtu s4, t0, .Lreject
    li s5, 4096
.Lrange:
    ld a0, 0(s3)
    bgeu a0, s0, .Lreject
    lwu t0, 8(s3)
    lwu s6, 12(s3)
    beqz s6, .Lreject
    bgtu s6, s5, .Lreject
    add t1, t0, s6
    li t2, 4096
    bgtu t1, t2, .Lreject
    add a1, s1, s5
    addi a2, s2, 1
#ifdef FUMA_NESTED_INDEX
    ld a3, 16(s3)
#endif
    jal ra, .Lnested_resolve
    lwu t0, 8(s3)
    add a0, s1, s5
    add a0, a0, t0
    mv a1, s1
    mv a2, s6
    jal ra, .Lcopy
    sub s5, s5, s6
    add s1, s1, s6
#ifdef FUMA_NESTED_INDEX
    addi s3, s3, 24
#else
    addi s3, s3, 16
#endif
    addi s4, s4, -1
    bnez s4, .Lrange
    bnez s5, .Lreject
    j .Lreturn
.Lleaf:
    mv a0, s3
    mv a1, s1
    li a2, 4096
    jal ra, .Lcopy
    j .Lreturn
#ifdef FUMA_NESTED_RECIPE
.Lrecipe:
    bnez s9, .Lcopy_recipe
#ifdef FUMA_NESTED_APPLE
    mv a0, s0
    jal ra, .Lapple_recipe
#else
#ifdef FUMA_NESTED_DISK_CRC
    lla a0, .Ljournal_buffer
#ifdef FUMA_NESTED_INDEX
    li t0, (272 * 512)
#else
    li t0, 16448
#endif
    add a0, a0, t0
#else
    lla a0, .Lrecipe_journal
#endif
    li a1, 4096
    mv a2, s0
    li a3, 0x10000
    jal ra, .Lresolve
#endif
    li t0, 24
    bne a1, t0, .Lreject
    andi t0, a0, 7
    bnez t0, .Lreject
    mv s3, a0
    jal ra, .Lcrc
    li t0, FUMA_NESTED_RECIPE_CRC
    bne a0, t0, .Lreject
    ld s4, 0(s3)
    ld s5, 8(s3)
    ld s6, 16(s3)
    li s3, 0x81100000
.Lrecipe_sector:
    mv a0, s4
    mv a1, s5
    add a2, s6, s9
    jal ra, .Lgraph
    li t0, 1
    bne a1, t0, .Lreject
    sd a0, 0(s3)
    addi t0, s9, 32
    addi t1, s3, 8
    addi s3, s3, 512
.Lrecipe_fill:
    sb t0, 0(t1)
    addi t1, t1, 1
    bne t1, s3, .Lrecipe_fill
    addi s9, s9, 1
    li t0, 8
    bne s9, t0, .Lrecipe_sector
    li a0, 0x81100000
    li a1, 4096
    jal ra, .Lcrc
    li t0, FUMA_NESTED_PAGE_CRC
    bne a0, t0, .Lreject
.Lcopy_recipe:
    li a0, 0x81100000
    mv a1, s1
    li a2, 4096
    jal ra, .Lcopy
#endif
.Lreturn:
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    addi sp, sp, 64
    ret
.Lcopy:
    lbu t0, 0(a0)
    sb t0, 0(a1)
    addi a0, a0, 1
    addi a1, a1, 1
    addi a2, a2, -1
    bnez a2, .Lcopy
    ret
.Lfailure:
.Lreject:
    li t0, 0x100000
    li t1, 0x13333
    sw t1, 0(t0)
    j .Lhalt

.balign 8
.Ltable:
#ifndef FUMA_NESTED_DISK_CRC
    .incbin FUMA_NESTED_INPUT
#endif
.Lend:
#ifdef FUMA_NESTED_INDEX
#include "дисковый-индекс-вложенной-страницы.S.inc"
#endif
#ifdef FUMA_NESTED_APPLE
#include "история-страницы-apple-vm.S.inc"
#endif
#ifdef FUMA_NESTED_RECIPE
#include "разрешить-начальный-журнал.S.inc"
.Lgraph:
#include FUMA_NESTED_GRAPH
.balign 8
.Lrecipe_journal:
#ifdef FUMA_NESTED_DISK_CRC
#include "журнал-virtio-blk.S.inc"
#else
    .incbin FUMA_NESTED_RECIPE, 0, 4096
#endif
#endif
