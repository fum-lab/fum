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

    .section .rodata,"a"
.Lok:
    .ascii "FUMA:LINUX:RV64:OK\n"
.LokEnd:
.Lno:
    .ascii "FUMA:LINUX:RV64:NO\n"
.LnoEnd:
