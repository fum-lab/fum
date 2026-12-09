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
    msr SPSel, #1
    mrs x21, VBAR_EL1
    adr x0, vectors
    msr VBAR_EL1, x0
    mrs x20, CPACR_EL1
    bic x22, x20, #0x300000
    msr CPACR_EL1, x22
    isb
    mov x23, #0
trapped:
    fmov d0, xzr
    cmp x23, #1
    b.ne halt
    orr x22, x22, #0x300000
    msr CPACR_EL1, x22
    isb
    mov x1, #7
    fmov d0, x1
    fmov x2, d0
    cmp x2, #7
    b.ne halt
    msr CPACR_EL1, x20
    isb
    mrs x0, CPACR_EL1
    cmp x0, x20
    b.ne halt
    msr VBAR_EL1, x21
    isb
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
    b halt
.org vectors+0x200
    mrs x0, ESR_EL1
    lsr x0, x0, #26
#ifdef FUMA_BAD_CPACR
    cmp x0, #8
#else
    cmp x0, #7
#endif
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, trapped
    cmp x0, x1
    b.ne halt
    add x0, x0, #4
    msr ELR_EL1, x0
    mov x23, #1
    eret
.org vectors+0x800
.balign 4096
end:
