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
mrs x3, OSLSR_EL1
tbz x3, #1, halt
mrs x4, OSECCR_EL1
msr OSECCR_EL1, x4
isb
mrs x5, OSECCR_EL1
cmp x4, x5
b.ne halt
mrs x6, OSLSR_EL1
cmp x3, x6
b.ne halt
    msr OSLAR_EL1, xzr
    isb
    mrs x10, OSLSR_EL1
    tbnz x10, #1, restoreFailure
    mrs x7, OSECCR_EL1
    msr OSECCR_EL1, x7
    isb
    mrs x8, OSECCR_EL1
    cmp x7, x8
    b.ne restoreFailure
    mov x9, #1
    msr OSLAR_EL1, x9
    isb
    mrs x10, OSLSR_EL1
#ifdef FUMA_BAD_OS_LOCK
    eor x10, x10, #2
#endif
    cmp x10, x3
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
restoreFailure:
    mov x9, #1
    msr OSLAR_EL1, x9
    isb
    b halt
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
