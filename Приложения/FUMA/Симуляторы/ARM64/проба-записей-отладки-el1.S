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
    .set slot, 0
    .irp reg, DBGPRCR_EL1,OSDLR_EL1
        .set slot, slot+1
        mrs x2, \reg
        msr \reg, x2
        isb
        mrs x5, \reg
        cmp x5, x2
        .if slot == FUMA_CONTROL
            b.eq halt
        .else
            b.ne halt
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
