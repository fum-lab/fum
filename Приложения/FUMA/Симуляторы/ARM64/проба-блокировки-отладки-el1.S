.text
.macro check_oseccr baseline, observed, failure
    mrs \baseline, OSECCR_EL1
    .irp mask, 1, 16, 65536
        eor x11, \baseline, #\mask
        msr OSECCR_EL1, x11
        isb
        mrs \observed, OSECCR_EL1
        cmp \baseline, \observed
        b.ne \failure
    .endr
.endm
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
check_oseccr x4, x5, halt
mrs x6, OSLSR_EL1
cmp x3, x6
b.ne halt
    msr OSLAR_EL1, xzr
    isb
    mrs x10, OSLSR_EL1
    tbnz x10, #1, restoreFailure
    check_oseccr x7, x8, restoreFailure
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
