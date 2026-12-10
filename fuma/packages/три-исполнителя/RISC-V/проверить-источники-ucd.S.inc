// s0, s1: начало и длина журнала. На стеке остаются пять пар адрес/длина.
    lla s2, .LinitialQueries
    lla s7, .LucdResourceIDs
    addi sp, sp, -80
    mv s4, sp
.LverifyUCD:
    lbu s3, 0(s7)
    mv a0, s0
    mv a1, s1
    mv a2, s3
    li a3, 0x110000
    call .Lresolve
    sd a0, 0(s4)
    sd a1, 8(s4)
    lla t0, .LinitialQueryCount
    ld t0, 0(t0)
    mv t1, s2
.LucdQuery:
    beqz t0, .Lfailure
    ld t2, 0(t1)
    ld t3, 8(t1)
    beq t2, s3, .LucdQueryVersion
.LucdQueryNext:
    addi t1, t1, 32
    addi t0, t0, -1
    j .LucdQuery
.LucdQueryVersion:
    li t2, 0x110000
    bne t3, t2, .LucdQueryNext
    ld t2, 16(t1)
    bne a1, t2, .Lfailure
    ld s5, 24(t1)
    call .Lcrc
    bne a0, s5, .Lfailure
    addi s7, s7, 1
    addi s4, s4, 16
    lla t0, .LucdResourceIDsEnd
    bne s7, t0, .LverifyUCD
