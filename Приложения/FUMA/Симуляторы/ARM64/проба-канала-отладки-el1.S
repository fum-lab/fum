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
    msr SPSel, #1
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mrs x3, MDCCINT_EL1
    msr MDCCINT_EL1, x3
    isb
    mrs x4, MDCCINT_EL1
#ifdef FUMA_BAD_DEBUG_CHANNEL
    eor x4, x4, #1
#endif
    cmp x3, x4
    b.ne halt
    mrs x5, MDCCSR_EL0
    mrs x6, MDCCSR_EL0
    cmp x5, x6
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
sync:
    b halt
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x200
    b sync
    .space 0x5fc
end:
