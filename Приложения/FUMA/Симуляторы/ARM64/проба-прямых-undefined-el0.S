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
    adr x0, vectors
    msr VBAR_EL1, x0
#if defined(FUMA_TDCC)
    mrs x21, MDSCR_EL1
    orr x22, x21, #0x1000
    msr MDSCR_EL1, x22
    isb
    mrs x22, MDSCR_EL1
    tbz x22, #12, halt
#elif defined(FUMA_GIC_AP)
    mrs x21, ICC_SRE_EL1
    orr x22, x21, #1
    msr ICC_SRE_EL1, x22
    isb
    mrs x22, ICC_SRE_EL1
    tbz x22, #0, halt
    mrs x22, ICC_CTLR_EL1
    ubfx x22, x22, #8, #3
    cmp x22, #4
    b.ne halt
#elif defined(FUMA_DEBUG_SLOTS)
    mrs x22, ID_AA64DFR0_EL1
    ubfx x23, x22, #12, #4
    cmp x23, #5
    b.ne halt
    ubfx x23, x22, #20, #4
    cmp x23, #3
    b.ne halt
#endif
    adr x0, restricted
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    mov x20, #0
    isb
    eret
restricted:
#include FUMA_WORDS
report:
    svc #0
    b halt
trap:
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    mrs x1, ELR_EL1
    cmp x20, #(report-restricted)/4
    b.eq check_svc
#if FUMA_EXPECTED_EC == 0
    cbnz x0, halt
#else
    cmp x0, #FUMA_EXPECTED_EC
    b.ne halt
#endif
#ifdef FUMA_BAD
    cbz x20, halt
#endif
    adr x2, restricted
    add x2, x2, x20, lsl #2
    cmp x1, x2
    b.ne halt
    add x20, x20, #1
    add x1, x1, #4
    msr ELR_EL1, x1
    eret
check_svc:
    cmp x0, #21
    b.ne halt
    adr x2, report
    add x2, x2, #4
    cmp x1, x2
    b.ne halt
#if defined(FUMA_TDCC)
    msr MDSCR_EL1, x21
    isb
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
end:
