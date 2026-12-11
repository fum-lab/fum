// Проверочная таблица материала: адрес u64, число диапазонов u64, тело 4096 байт.
// Запись с нулём диапазонов хранит готовые байты источника.
.text
.option norvc
.option norelax
    li sp, 0x82000000
    li s7, 256 // Общий предел разрешений адресов.
    li a0, 4440
    li a1, 0x81000000
    li a2, 0
    jal ra, .Lresolve
    li s0, 0x81000000
    li s1, 4096
    li t0, 0x10000000
.Lemit:
    lbu t1, 0(s0)
    sb t1, 0(t0)
    addi s0, s0, 1
    addi s1, s1, -1
    bnez s1, .Lemit
    li t0, 0x100000
    li t1, 0x5555
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

// a0: адрес, a1: отдельный целевой буфер, a2: глубина.
.Lresolve:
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
    lla s3, .Ltable
    lla t0, .Lend
    li t1, 4112
.Lfind:
    bgeu s3, t0, .Lreject
    ld t2, 0(s3)
    beq t2, s0, .Lfound
    add s3, s3, t1
    j .Lfind
.Lfound:
    ld s4, 8(s3)
    addi s3, s3, 16
    beqz s4, .Lleaf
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
    jal ra, .Lresolve
    lwu t0, 8(s3)
    add a0, s1, s5
    add a0, a0, t0
    mv a1, s1
    mv a2, s6
    jal ra, .Lcopy
    sub s5, s5, s6
    add s1, s1, s6
    addi s3, s3, 16
    addi s4, s4, -1
    bnez s4, .Lrange
    bnez s5, .Lreject
    j .Lreturn
.Lleaf:
    mv a0, s3
    mv a1, s1
    li a2, 4096
    jal ra, .Lcopy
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
.Lreject:
    li t0, 0x100000
    li t1, 0x13333
    sw t1, 0(t0)
    j .Lhalt

.balign 8
.Ltable:
    .incbin FUMA_NESTED_INPUT
.Lend:
