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
#ifndef FUMA_CONTROL
#define FUMA_CONTROL 0
#endif
.macro check_bit reg, unchanged, index
    mrs x2, \reg
    eor x3, x2, #1
    msr \reg, x3
    isb
    mrs x4, \reg
    msr \reg, x2
    isb
    mrs x5, \reg
    cmp x5, x2
    b.ne halt
.if (\unchanged && FUMA_CONTROL != \index) || (!\unchanged && FUMA_CONTROL == \index)
    cmp x4, x2
.else
    cmp x4, x3
.endif
    b.ne halt
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
check_bit AFSR0_EL1, 1, 1
check_bit AFSR1_EL1, 0, 2
check_bit AMAIR_EL1, 0, 3
check_bit SPSel, 0, 4
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
