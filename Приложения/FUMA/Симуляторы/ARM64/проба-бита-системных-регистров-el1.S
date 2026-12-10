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
#include "проверка-бита-регистра.S.inc"
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
#ifdef FUMA_DISR
check_bit DISR_EL1, 1, 1
#else
check_bit AFSR0_EL1, 1, 1
check_bit AFSR1_EL1, 0, 2
check_bit AMAIR_EL1, 0, 3
check_bit SPSel, 0, 4
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
