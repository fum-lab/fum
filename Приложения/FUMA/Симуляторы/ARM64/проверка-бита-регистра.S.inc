#ifndef FUMA_CONTROL
#define FUMA_CONTROL 0
#endif
.macro check_bit reg, unchanged, index, mask=1
    mrs x2, \reg
    eor x3, x2, #\mask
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
