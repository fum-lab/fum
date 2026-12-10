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
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    mrs x2, DBGCLAIMCLR_EL1
    mov x3, #1
    msr DBGCLAIMCLR_EL1, x3
    isb
    mrs x4, DBGCLAIMCLR_EL1
    tbnz x4, #0, halt
    mov x3, #1
    msr DBGCLAIMSET_EL1, x3
    isb
    mrs x4, DBGCLAIMCLR_EL1
#ifdef FUMA_CLAIM_UNCHANGED
    tbz x4, #0, clear_claim
    b halt
#else
    tbz x4, #0, halt
    b clear_claim
#endif
clear_claim:
    msr DBGCLAIMCLR_EL1, x3
    isb
    mrs x4, DBGCLAIMCLR_EL1
    tbnz x4, #0, halt
    tbz x2, #0, check_final
    msr DBGCLAIMSET_EL1, x3
    isb
check_final:
    mrs x4, DBGCLAIMCLR_EL1
    cmp x4, x2
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
