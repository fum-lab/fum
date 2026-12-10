    .section .text.start,"ax"
    .globl _start
_start:
    call fuma_check_catalog
    bnez a0, .Lfailure
    call fuma_check_normalization
    bnez a0, .Lfailure
    call fuma_check_altered
    li t0, 1
    bne a0, t0, .Lfailure
    li a0, -100 // AT_FDCWD
    lla a1, .LjournalPath
    li a2, 0
    li a3, 0
    li a7, 56 // openat
    ecall
    bltz a0, .Lfailure
    mv s3, a0
    lla s0, .LjournalBuffer
    li s1, FUMA_UCD_JOURNAL_BYTES
    mv s2, s0
    mv s4, s1
.LreadJournal:
    mv a0, s3
    mv a1, s2
    mv a2, s4
    li a7, 63 // read
    ecall
    blez a0, .Lfailure
    add s2, s2, a0
    sub s4, s4, a0
    bnez s4, .LreadJournal
    mv a0, s3
    li a7, 57 // close
    ecall
    bnez a0, .Lfailure
#include "проверить-источники-ucd.S.inc"
    ld a0, 0(sp)
    ld a1, 8(sp)
    ld a2, 16(sp)
    ld a3, 24(sp)
    ld a4, 32(sp)
    ld a5, 40(sp)
    call fuma_check_graphemes
    bnez a0, .Lfailure
    ld a0, 48(sp)
    ld a1, 56(sp)
    ld a2, 64(sp)
    ld a3, 72(sp)
    addi sp, sp, 80
    call fuma_check_normalization_journal
    bnez a0, .Lfailure
    lla a1, .Lok
    li a2, .LokEnd - .Lok
    j .Lreport
.Lfailure:
    lla a1, .Lno
    li a2, .LnoEnd - .Lno
.Lreport:
    li a0, 1
    li a7, 64 // write
    ecall
    li a0, 0xfee1dead
    li a1, 0x28121969
    li a2, 0x4321fedc // LINUX_REBOOT_CMD_POWER_OFF
    li a3, 0
    li a7, 142
    ecall
    li a0, 1
    li a7, 93 // exit
    ecall
.Lwait:
    j .Lwait
#define FUMA_RV64_UCD_JOURNAL 1
#include "разрешить-начальный-журнал.S.inc"

    .globl fuma_fault_property_page
fuma_fault_property_page:
    addi sp, sp, -16
    sd ra, 8(sp)
    lla a4, .LpropertyFrame
    call fuma_build_property_page
    bnez a0, .Lfailure
    lla a0, .LpropertyFrame
    ld ra, 8(sp)
    addi sp, sp, 16
    ret

    .globl fuma_try_property_disk_page
    .globl fuma_publish_property_disk_page
fuma_try_property_disk_page:
fuma_publish_property_disk_page:
    li a0, 0
    ret

    .section .rodata,"a"
.Lok:
    .ascii "FUMA:LINUX:RV64:OK\n"
.LokEnd:
.Lno:
    .ascii "FUMA:LINUX:RV64:NO\n"
.LnoEnd:
.LjournalPath:
    .asciz "/journal.bin"
.LucdResourceIDs:
    .byte 9, 10, 11, 1, 12
.LucdResourceIDsEnd:
    .p2align 3
#include FUMA_INITIAL_QUERIES

    .bss
    .p2align 3
.LjournalBuffer:
    .skip FUMA_UCD_JOURNAL_BYTES
    .p2align 12
.LpropertyFrame:
    .skip 4096
