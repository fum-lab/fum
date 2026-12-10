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
    mrs x6, CPACR_EL1
    orr x7, x6, #(3 << 20)
    msr CPACR_EL1, x7
    isb
check_bit FPCR, 0, 1, 0x400000
check_bit FPSR, 0, 2
    msr CPACR_EL1, x6
    isb
check_bit NZCV, 0, 3, 0x80000000
check_bit TPIDR_EL0, 0, 4
check_bit TPIDRRO_EL0, 0, 5
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
