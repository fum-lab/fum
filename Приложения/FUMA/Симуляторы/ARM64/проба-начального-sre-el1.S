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
    mrs x1, ICC_SRE_EL1
#ifdef FUMA_EXPECT_ZERO
    tbnz x1, #0, halt
#else
    tbz x1, #0, halt
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
