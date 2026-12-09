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
    mrs x1, ID_AA64DFR0_EL1
    ubfx x2, x1, #12, #4
    cmp x2, #5
    b.ne halt
    ubfx x2, x1, #20, #4
    cmp x2, #3
    b.ne halt
    mrs x3, DBGBVR5_EL1
    mrs x4, DBGWVR3_EL1
    mov x5, #0x1240
    msr DBGBVR5_EL1, x5
    mov x6, #0x5680
    msr DBGWVR3_EL1, x6
    isb
    mrs x7, DBGBVR5_EL1
    mrs x8, DBGWVR3_EL1
    msr DBGBVR5_EL1, x3
    msr DBGWVR3_EL1, x4
    cmp x7, x5
    b.ne halt
    cmp x8, x6
    b.ne halt
    // Clear only the enable bit, then restore both control registers.
    mrs x3, DBGBCR5_EL1
    mrs x4, DBGWCR3_EL1
    bic x5, x3, #1
    bic x6, x4, #1
    msr DBGBCR5_EL1, x5
    msr DBGWCR3_EL1, x6
    isb
    mrs x7, DBGBCR5_EL1
    mrs x8, DBGWCR3_EL1
    msr DBGBCR5_EL1, x3
    msr DBGWCR3_EL1, x4
    isb
    cmp x7, x5
    b.ne halt
    cmp x8, x6
    b.ne halt
    mov x9, #0
    adr x10, breakMissing
breakMissing:
    mrs x7, DBGBVR6_EL1
    cmp x9, #1
    b.ne halt
    adr x10, watchMissing
watchMissing:
    mrs x8, DBGWVR4_EL1
    cmp x9, #2
    b.ne halt
    adr x10, breakControlMissing
breakControlMissing:
    mrs x7, DBGBCR6_EL1
    cmp x9, #3
    b.ne halt
    adr x10, watchControlMissing
watchControlMissing:
    mrs x8, DBGWCR4_EL1
#ifdef FUMA_BAD_DEBUG_BANK
    cmp x9, #3
    b.eq halt
#else
    cmp x9, #4
    b.ne halt
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
sync:
    mrs x11, ESR_EL1
    lsr x11, x11, #26
    cbnz x11, halt
    mrs x11, ELR_EL1
    cmp x11, x10
    b.ne halt
    add x11, x11, #4
    msr ELR_EL1, x11
    add x9, x9, #1
    eret
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x200
    b sync
    .space 0x5fc
end:
