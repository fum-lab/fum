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



.macro prepare_slot vector, slot, count, lane, bytes, access_suffix, reg, load, replicate
        .if \slot < \count
            mov x5, #(17 + \slot)
            .if \load
                str\access_suffix \reg\()5, [x0, #(\slot * \bytes)]
                movi \vector\().16b, #0xff
            .else
                ins \vector\().\lane\()[1], \reg\()5
            .endif
        .endif
.endm
.macro compare_slot vector, slot, count, lane, bytes, access_suffix, reg, load, replicate
        .if \slot < \count
            .if \replicate
                ldr x7, =((17 + \slot) * 0x0101010101010101)
                umov x8, \vector\().d[0]
                cmp x8, x7
                b.ne halt
                umov x8, \vector\().d[1]
                cmp x8, x7
                b.ne halt
            .elseif \load
                .set lane_index, 0
                .rept (16 / \bytes)
                    umov \reg\()8, \vector\().\lane\()[lane_index]
                    .if lane_index == 1
                        mov x7, #(17 + \slot)
                    .else
                        movn \reg\()7, #0
                        .if \bytes < 4
                            and w7, w7, #((1 << (8 * \bytes)) - 1)
                        .endif
                    .endif
                    cmp x8, x7
                    b.ne halt
                    .set lane_index, lane_index + 1
                .endr
            .else
                ldr\access_suffix \reg\()5, [x4, #(\slot * \bytes)]
                cmp x5, #(17 + \slot)
                b.ne halt
            .endif
        .endif
.endm
.macro verify op, count, lane, bytes, access_suffix, reg, load, replicate, vectors, control=0
    adr x0, data
    mov w5, #0x7f
    strb w5, [x0, #(\count * \bytes)]
    strb w5, [x0, #(\count * \bytes + 16)]
    prepare_slot v20, 0, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    prepare_slot v21, 1, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    prepare_slot v22, 2, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    prepare_slot v23, 3, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    .set step, (\count * \bytes)
    .if register_step
        .set step, (step + 16)
        mov x6, #step
#ifdef FUMA_BAD_POST_INDEX
        .if \control
            sub x6, x6, #16
        .endif
#endif
        .if \replicate
            \op {\vectors}, [x0], x6
        .else
            \op {\vectors}[1], [x0], x6
        .endif
    .elseif \replicate
        \op {\vectors}, [x0], #step
    .else
        \op {\vectors}[1], [x0], #step
    .endif
    adr x4, data
    add x4, x4, #step
    cmp x0, x4
    b.ne halt
    ldrb w5, [x0]
    cmp w5, #0x7f
    b.ne halt
    adr x4, data
    compare_slot v20, 0, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    compare_slot v21, 1, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    compare_slot v22, 2, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    compare_slot v23, 3, \count, \lane, \bytes, "\access_suffix", \reg, \load, \replicate
    b .Lafter_pool\@
    .ltorg
.Lafter_pool\@:
.endm
.macro verify_all
    verify st1, 1, b, 1, "b", w, 0, 0, "v20.b", 1
    verify st3, 3, b, 1, "b", w, 0, 0, "v20.b, v21.b, v22.b", 0
    verify st1, 1, h, 2, "h", w, 0, 0, "v20.h", 0
    verify st3, 3, h, 2, "h", w, 0, 0, "v20.h, v21.h, v22.h", 0
    verify st1, 1, s, 4, "", w, 0, 0, "v20.s", 0
    verify st1, 1, d, 8, "", x, 0, 0, "v20.d", 0
    verify st3, 3, s, 4, "", w, 0, 0, "v20.s, v21.s, v22.s", 0
    verify st3, 3, d, 8, "", x, 0, 0, "v20.d, v21.d, v22.d", 0
    verify st2, 2, b, 1, "b", w, 0, 0, "v20.b, v21.b", 0
    verify st4, 4, b, 1, "b", w, 0, 0, "v20.b, v21.b, v22.b, v23.b", 0
    verify st2, 2, h, 2, "h", w, 0, 0, "v20.h, v21.h", 0
    verify st4, 4, h, 2, "h", w, 0, 0, "v20.h, v21.h, v22.h, v23.h", 0
    verify st2, 2, s, 4, "", w, 0, 0, "v20.s, v21.s", 0
    verify st2, 2, d, 8, "", x, 0, 0, "v20.d, v21.d", 0
    verify st4, 4, s, 4, "", w, 0, 0, "v20.s, v21.s, v22.s, v23.s", 0
    verify st4, 4, d, 8, "", x, 0, 0, "v20.d, v21.d, v22.d, v23.d", 0
    verify ld1, 1, b, 1, "b", w, 1, 0, "v20.b", 0
    verify ld3, 3, b, 1, "b", w, 1, 0, "v20.b, v21.b, v22.b", 0
    verify ld1, 1, h, 2, "h", w, 1, 0, "v20.h", 0
    verify ld3, 3, h, 2, "h", w, 1, 0, "v20.h, v21.h, v22.h", 0
    verify ld1, 1, s, 4, "", w, 1, 0, "v20.s", 0
    verify ld1, 1, d, 8, "", x, 1, 0, "v20.d", 0
    verify ld3, 3, s, 4, "", w, 1, 0, "v20.s, v21.s, v22.s", 0
    verify ld3, 3, d, 8, "", x, 1, 0, "v20.d, v21.d, v22.d", 0
    verify ld1r, 1, b, 1, "b", w, 1, 1, "v20.16b", 0
    verify ld3r, 3, b, 1, "b", w, 1, 1, "v20.16b, v21.16b, v22.16b", 0
    verify ld2, 2, b, 1, "b", w, 1, 0, "v20.b, v21.b", 0
    verify ld4, 4, b, 1, "b", w, 1, 0, "v20.b, v21.b, v22.b, v23.b", 0
    verify ld2, 2, h, 2, "h", w, 1, 0, "v20.h, v21.h", 0
    verify ld4, 4, h, 2, "h", w, 1, 0, "v20.h, v21.h, v22.h, v23.h", 0
    verify ld2, 2, s, 4, "", w, 1, 0, "v20.s, v21.s", 0
    verify ld2, 2, d, 8, "", x, 1, 0, "v20.d, v21.d", 0
    verify ld4, 4, s, 4, "", w, 1, 0, "v20.s, v21.s, v22.s, v23.s", 0
    verify ld4, 4, d, 8, "", x, 1, 0, "v20.d, v21.d, v22.d, v23.d", 0
    verify ld2r, 2, b, 1, "b", w, 1, 1, "v20.16b, v21.16b", 0
    verify ld4r, 4, b, 1, "b", w, 1, 1, "v20.16b, v21.16b, v22.16b, v23.16b", 0
.endm
first_access:
    .set register_step, 0
    verify_all
    .set register_step, 1
    verify_all
    b report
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
    .space 64
end:
