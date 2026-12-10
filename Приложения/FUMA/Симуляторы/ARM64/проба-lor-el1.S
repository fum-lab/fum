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
    msr DAIFSet, #15
    mrs x4, LORID_EL1
    cbnz x4, halt
    .set lor_index, 0
    .irp reg, LORC_EL1,LOREA_EL1,LORN_EL1,LORSA_EL1
        mrs x11, \reg
        cbnz x11, halt
        msr \reg, xzr
        isb
        mrs x11, \reg
        .set lor_index, lor_index + 1
        .if lor_index == FUMA_CONTROL
        cbz x11, halt
        .else
        cbnz x11, halt
        .endif
    .endr
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
