.arch armv8.5-a
.text
.macro check_write reg, mask
    mrs x2, \reg
    eor x3, x2, #\mask
    msr \reg, x3
    isb
    mrs x4, \reg
    msr \reg, x2
    isb
    mrs x5, \reg
#ifdef FUMA_BAD_SYSTEM_WRITE
    mov x3, x2
#endif
    cmp x4, x3
#ifdef FUMA_BAD_SYSTEM_WRITE
    b.eq halt
#else
    b.ne halt
#endif
    cmp x5, x2
    b.ne halt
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
#ifdef FUMA_STATE_WRITES
    check_write TPIDRRO_EL0, 0x80
    check_write ESR_EL1, 1
    check_write PAR_EL1, 0x1000
    check_write DIT, 0x1000000
    check_write PAN, 0x400000
    check_write UAO, 0x800000
#else
    check_write TPIDR_EL1, 128
    check_write CONTEXTIDR_EL1, 1
    check_write CSSELR_EL1, 1
    check_write ELR_EL1, 4
    check_write FAR_EL1, 256
    check_write SPSR_EL1, 0x80000000
    check_write CNTKCTL_EL1, 2
    check_write MAIR_EL1, 0x80
    check_write DAIF, 0x80
#endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
