// Проба границы вычислителя. RV64IM, QEMU virt, 128 МиБ RAM.
.section .text
.option norvc
.option norelax

.set input_offset, 1024
.set workspace, 0x87ffe000
.set output, 0x87fff000
.set stack_top, 0x88000000

    auipc s0, 0
    addi s0, s0, input_offset
    li sp, stack_top
    li s1, workspace
    li s2, output
    sb zero, 0(s1)
    sb zero, 0(s2)

    mv a0, s0
    li a1, 1
    addi a2, s0, 1
    li a3, 1
    mv a4, s1
    li a5, 1
    mv a6, s2
    li a7, 0
    jal ra, .Lprobe
    li t0, 1
    bne a0, t0, .Lfail
    lbu t0, 0(s1)
    bnez t0, .Lfail
    lbu t0, 0(s2)
    bnez t0, .Lfail

    mv a0, s0
    li a1, 1
    addi a2, s0, 1
    li a3, 1
    mv a4, s1
    li a5, 1
    mv a6, s2
    li a7, 1
    jal ra, .Lprobe
    bnez a0, .Lfail
    li t0, 1
    bne a1, t0, .Lfail
    lbu t0, 0(s1)
    li t1, 19
    bne t0, t1, .Lfail
    lbu t0, 0(s2)
    li t1, 42
    bne t0, t1, .Lfail

    li t1, 0x0a4b4f3a414d5546 // FUMA:OK\n
    li t4, 0x5555
    j .Lreport
.Lfail:
    li t1, 0x0a4f4e3a414d5546 // FUMA:NO\n
    li t4, 0x13333
.Lreport:
    li t0, 0x10000000
.Lbyte:
    lbu t2, 5(t0)
    andi t2, t2, 0x20
    beqz t2, .Lbyte
    sb t1, 0(t0)
    srli t1, t1, 8
    bnez t1, .Lbyte
    li t0, 0x100000
    sw t4, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

// Четыре пары «указатель, размер». Ответ: статус и длина.
.Lprobe:
    andi t0, sp, 15
    bnez t0, .Lfail
    beqz a1, .Lshort
    beqz a3, .Lshort
    beqz a5, .Lshort
    beqz a7, .Lshort
    addi sp, sp, -16
    lbu t0, 0(a0)
    sd t0, 0(sp)
    lbu t1, 0(a2)
    sb t1, 0(a4)
    ld t0, 0(sp)
    lbu t1, 0(a4)
    add t0, t0, t1
    sb t0, 0(a6)
    addi sp, sp, 16
    li a0, 0
    li a1, 1
    ret
.Lshort:
    li a0, 1
    li a1, 0
    ret

.org input_offset
    .byte 23, 19
