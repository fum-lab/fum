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
    mrs x1, ICC_SRE_EL1
    orr x1, x1, #1
    msr ICC_SRE_EL1, x1
    isb
    mrs x1, ICC_SRE_EL1
    tbz x1, #0, halt
#ifdef FUMA_GIC_GROUP0_EMPTY
    mrs x3, ICC_IGRPEN0_EL1
    msr ICC_IGRPEN0_EL1, xzr
    isb
    mrs x4, ICC_IGRPEN0_EL1
    tbnz x4, #0, halt
    mrs x5, ICC_HPPIR0_EL1
    mrs x6, ICC_IAR0_EL1
    msr ICC_IGRPEN0_EL1, x3
    isb
    mrs x4, ICC_IGRPEN0_EL1
    cmp x4, x3
    b.ne halt
    cmp x5, #1023
    b.ne halt
#ifdef FUMA_BAD_GIC_EMPTY
    cmp x6, #1022
    b.eq halt
#else
    cmp x6, #1023
    b.ne halt
#endif
    b shutdown
#endif
#if defined(FUMA_GIC_BINARY_POINTS) || defined(FUMA_GIC_GROUP_ENABLE)
    .macro verify_writable_bits reg, mask, first, second, control=0
        mrs x3, \reg
        mov x4, #\first
        msr \reg, x4
        isb
        mrs x5, \reg
        and x5, x5, #\mask
        cmp x5, x4
        b.ne halt
        mov x4, #\second
        msr \reg, x4
        isb
        mrs x5, \reg
        msr \reg, x3
        isb
        and x5, x5, #\mask
        .if \control
            cmp x5, #(\second ^ 1)
            b.eq halt
        .else
            cmp x5, x4
            b.ne halt
        .endif
        mrs x5, \reg
        cmp x5, x3
        b.ne halt
    .endm
#ifdef FUMA_GIC_BINARY_POINTS
#ifdef FUMA_BAD_GIC_BPR
    verify_writable_bits ICC_BPR0_EL1, 7, 5, 6, 1
#else
    verify_writable_bits ICC_BPR0_EL1, 7, 5, 6
#endif
    verify_writable_bits ICC_BPR1_EL1, 7, 5, 6
#else
#ifdef FUMA_BAD_GIC_GROUP
    verify_writable_bits ICC_IGRPEN0_EL1, 1, 0, 1, 1
#else
    verify_writable_bits ICC_IGRPEN0_EL1, 1, 0, 1
#endif
    verify_writable_bits ICC_IGRPEN1_EL1, 1, 0, 1
#endif
    b shutdown
#endif
    mrs x2, ICC_CTLR_EL1
    ubfx x2, x2, #8, #3
    cmp x2, #4
    b.ne halt
    mrs x3, ICC_AP0R0_EL1
    mrs x4, ICC_AP1R0_EL1
    msr ICC_AP0R0_EL1, x3
    msr ICC_AP1R0_EL1, x4
    isb
    mrs x5, ICC_AP0R0_EL1
    mrs x6, ICC_AP1R0_EL1
    cmp x5, x3
    b.ne halt
    cmp x6, x4
    b.ne halt
    mov x9, #0
    adr x10, ap0Missing
ap0Missing:
    mrs x7, ICC_AP0R1_EL1
    cmp x9, #1
    b.ne halt
    adr x10, ap1Missing
ap1Missing:
    mrs x8, ICC_AP1R1_EL1
    cmp x9, #2
    b.ne halt
    adr x10, ap0WriteMissing
ap0WriteMissing:
    msr ICC_AP0R1_EL1, xzr
    cmp x9, #3
    b.ne halt
    adr x10, ap1WriteMissing
ap1WriteMissing:
    msr ICC_AP1R1_EL1, xzr
#ifdef FUMA_BAD_GIC_APR
    cmp x9, #3
    b.eq halt
#else
    cmp x9, #4
    b.ne halt
#endif
shutdown:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
sync:
    mrs x11, ESR_EL1
    lsr x11, x11, #26
    cbnz x11, halt
    mrs x11, ELR_EL1
    cmp x11, x10
    b.ne halt
    add x11, x11, #4
    msr ELR_EL1, x11
    add x9, x9, #1
    eret
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x200
    b sync
    .space 0x5fc
end:
