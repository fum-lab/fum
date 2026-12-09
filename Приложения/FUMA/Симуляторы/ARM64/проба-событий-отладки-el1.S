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
    msr DAIFSet, #0xf
    msr SPSel, #1
    adr x0, vectors
    msr VBAR_EL1, x0
    mrs x0, MDSCR_EL1
    orr x0, x0, #(1 << 15)
    orr x0, x0, #(1 << 13)
    msr MDSCR_EL1, x0
    adr x10, instruction
    msr DBGBVR5_EL1, x10
    mov x0, #0x1e3
    msr DBGBCR5_EL1, x0
    adr x14, data
    msr DBGWVR3_EL1, x14
    mov x0, #0x1ff3
    msr DBGWCR3_EL1, x0
    mov x9, #0
    isb
    msr DAIFClr, #8
    isb
instruction:
    nop
    cmp x9, #1
    b.ne halt
    adr x10, store
    mov x15, #0x135
store:
    str x15, [x14]
    cmp x9, #2
    b.ne halt
    ldr x16, [x14]
    cmp x16, x15
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
sync:
    mrs x11, ELR_EL1
    cmp x11, x10
    b.ne halt
    mrs x11, ESR_EL1
    lsr x12, x11, #26
    cbnz x9, watch
    cmp x12, #0x31
    b.ne halt
    msr DBGBCR5_EL1, xzr
    b resume
watch:
#ifdef FUMA_BAD_DEBUG_EVENT
    cmp x12, #0x34
    b.eq halt
#else
    cmp x12, #0x35
    b.ne halt
#endif
    tbz x11, #6, halt
    mrs x13, FAR_EL1
    cmp x13, x14
    b.ne halt
    msr DBGWCR3_EL1, xzr
resume:
    add x9, x9, #1
    isb
    eret
halt:
    wfe
    b halt
.balign 8
data:
    .quad 0
.balign 2048
vectors:
    .space 0x200
    b sync
    .space 0x5fc
end:
