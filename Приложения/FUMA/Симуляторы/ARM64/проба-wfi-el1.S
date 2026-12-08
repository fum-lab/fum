// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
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
    msr DAIFSet, #2
    adr x0, vectors
    msr VBAR_EL1, x0
    mov x9, #0x10000000
    mov x10, #0x10010000
    ldr w11, [x10, #0x14]
    bic w11, w11, #2
    str w11, [x10, #0x14]
wait_redistributor:
    ldr w11, [x10, #0x14]
    tbnz w11, #2, wait_redistributor
    add x10, x10, #0x10000
    mov w11, #(1 << 27)
    str w11, [x10, #0x80]
    str w11, [x10, #0x100]
    mov w11, #0x12
    str w11, [x9]
wait_distributor:
    ldr w11, [x9]
    tbnz w11, #31, wait_distributor
    mrs x11, ICC_SRE_EL1
    orr x11, x11, #1
    msr ICC_SRE_EL1, x11
    isb
    mov x11, #0xff
    msr ICC_PMR_EL1, x11
    msr ICC_CTLR_EL1, xzr
    mov x11, #1
    msr ICC_IGRPEN1_EL1, x11
    mov x12, #0x400000
    msr CNTV_TVAL_EL0, x12
    msr CNTV_CTL_EL0, x11
    dsb sy
    isb
    mov x20, #0
    msr DAIFClr, #2
#ifdef FUMA_BAD_WFI
    nop
#else
    wfi
#endif
after_wait:
    cmp x20, #1
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
irq:
    mrs x0, ICC_IAR1_EL1
    cmp x0, #27
    b.ne halt
    mrs x1, ELR_EL1
    adr x2, after_wait
    cmp x1, x2
    b.ne halt
    msr CNTV_CTL_EL0, xzr
    msr ICC_EOIR1_EL1, x0
    mov x20, #1
    eret
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x80
    b irq
    .space 0x1fc
    b irq
    .space 0x57c
end:
