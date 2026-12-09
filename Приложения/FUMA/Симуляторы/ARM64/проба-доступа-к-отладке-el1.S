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
    mov x9, #0
    adr x10, dlrRead
dlrRead:
    mrs x7, DLR_EL0
    cmp x9, #1
    b.ne halt
    adr x10, dlrWrite
dlrWrite:
    msr DLR_EL0, xzr
    cmp x9, #2
    b.ne halt
    adr x10, dspsrRead
dspsrRead:
    mrs x7, DSPSR_EL0
    cmp x9, #3
    b.ne halt
    adr x10, dspsrWrite
dspsrWrite:
    msr DSPSR_EL0, xzr
#ifdef FUMA_BAD_DEBUG_RUNNING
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
