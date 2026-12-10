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
    check_bit APIAKeyLo_EL1, 0, 1
    check_bit APIAKeyHi_EL1, 0, 2
    check_bit APIBKeyLo_EL1, 0, 3
    check_bit APIBKeyHi_EL1, 0, 4
    check_bit APDAKeyLo_EL1, 0, 5
    check_bit APDAKeyHi_EL1, 0, 6
    check_bit APDBKeyLo_EL1, 0, 7
    check_bit APDBKeyHi_EL1, 0, 8
    check_bit APGAKeyLo_EL1, 0, 9
    check_bit APGAKeyHi_EL1, 0, 10
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
