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
    msr DAIFSet, #0xf
    mrs x1, ICC_SRE_EL1
    orr x1, x1, #1
    msr ICC_SRE_EL1, x1
    isb
    mrs x1, ICC_SRE_EL1
    tbz x1, #0, halt
    mrs x2, ICC_CTLR_EL1
    ubfx x2, x2, #8, #3
    add x2, x2, #1
    cmp x2, #5
    b.lo halt
    mov x3, #8
    sub x3, x3, x2
    mov x4, #0xff
    lsr x4, x4, x3
    lsl x4, x4, x3
#ifdef FUMA_BAD_GIC_PRIORITY
    eor x4, x4, #0x80
#endif
    mrs x5, ICC_PMR_EL1
    mov x6, #0xff
    msr ICC_PMR_EL1, x6
    isb
    mrs x6, ICC_PMR_EL1
    msr ICC_PMR_EL1, x5
    isb
    cmp x6, x4
    b.ne halt
    mrs x6, ICC_PMR_EL1
    cmp x6, x5
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
