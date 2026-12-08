// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
.arch armv8.5-a
.text
image:
    b start
    .long 0
    .quad 0
    .quad end-image
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    mrs x0, CPACR_EL1
    ubfx x0, x0, #20, #2
    cmp x0, #3
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret



.macro memory_bytes count, interleaved, write
    mov x5, #0
    mov x6, #\count
.Lbytes\@:
    .if \interleaved
        udiv x8, x5, x6
        msub x7, x8, x6, x5
    .else
        lsr x7, x5, #4
    .endif
    add w7, w7, #17
    .if \write
        strb w7, [x4, x5]
    .else
        ldrb w9, [x4, x5]
        cmp w9, w7
        b.ne halt
    .endif
    add x5, x5, #1
    cmp x5, #(16 * \count)
    b.lo .Lbytes\@
.endm
.macro compare_vector vector, byte
    ldr x7, =(\byte * 0x0101010101010101)
    umov x8, \vector\().d[0]
    cmp x8, x7
    b.ne halt
    umov x8, \vector\().d[1]
    cmp x8, x7
    b.ne halt
.endm
.macro verify op, count, interleaved, load, vectors, control=0
    adr x4, data
    mov x0, x4
    mov w9, #0x7f
    strb w9, [x4, #(16 * \count)]
    .if \load
        memory_bytes \count, \interleaved, 1
        movi v20.16b, #0xff
        movi v21.16b, #0xff
        movi v22.16b, #0xff
        movi v23.16b, #0xff
    .else
        movi v20.16b, #17
        movi v21.16b, #18
        movi v22.16b, #19
        movi v23.16b, #20
    .endif
    \op {\vectors}, [x0], #(16 * \count)
#ifdef FUMA_BAD_STRUCTURE_STEP
    .if \control
        add x9, x4, #(16 * \count + 1)
    .else
        add x9, x4, #(16 * \count)
    .endif
#else
    add x9, x4, #(16 * \count)
#endif
    cmp x0, x9
    b.ne halt
    ldrb w9, [x0]
    cmp w9, #0x7f
    b.ne halt
    .if \load
        compare_vector v20, 17
        .if \count > 1
            compare_vector v21, 18
        .endif
        .if \count > 2
            compare_vector v22, 19
        .endif
        .if \count > 3
            compare_vector v23, 20
        .endif
    .else
        memory_bytes \count, \interleaved, 0
    .endif
.endm
first_access:
    verify st4, 4, 1, 0, "v20.16b, v21.16b, v22.16b, v23.16b", 1
    verify st1, 4, 0, 0, "v20.16b, v21.16b, v22.16b, v23.16b", 0
    verify st3, 3, 1, 0, "v20.16b, v21.16b, v22.16b", 0
    verify st1, 3, 0, 0, "v20.16b, v21.16b, v22.16b", 0
    verify st1, 1, 0, 0, "v20.16b", 0
    verify st2, 2, 1, 0, "v20.16b, v21.16b", 0
    verify st1, 2, 0, 0, "v20.16b, v21.16b", 0
    verify ld4, 4, 1, 1, "v20.16b, v21.16b, v22.16b, v23.16b", 0
    verify ld1, 4, 0, 1, "v20.16b, v21.16b, v22.16b, v23.16b", 0
    verify ld3, 3, 1, 1, "v20.16b, v21.16b, v22.16b", 0
    verify ld1, 3, 0, 1, "v20.16b, v21.16b, v22.16b", 0
    verify ld1, 1, 0, 1, "v20.16b", 0
    verify ld2, 2, 1, 1, "v20.16b, v21.16b", 0
    verify ld1, 2, 0, 1, "v20.16b, v21.16b", 0
    b report
    .ltorg
report:
    svc #0
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_REGISTER_EXPECTED_EC
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, report
    add x1, x1, #4
    cmp x0, x1
    b.ne halt
passed:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
.balign 16
data:
    .space 80
end:
