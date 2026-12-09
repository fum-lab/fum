#ifdef FUMA_REVERSE_GIC_ORDER
#define FIRST_IRQ 1
#define SECOND_IRQ 2
#define PRIORITY_IRQ1 0x4000
#define PRIORITY_IRQ2 0x80
#else
#define FIRST_IRQ 2
#define SECOND_IRQ 1
#define PRIORITY_IRQ1 0x8000
#define PRIORITY_IRQ2 0x40
#endif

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
    mrs x1, ICC_SRE_EL1
    orr x1, x1, #1
    msr ICC_SRE_EL1, x1
    isb
    mrs x1, ICC_SRE_EL1
    tbz x1, #0, halt
    mov x9, #0x10000000
    mov x10, #0x10010000
    ldr w11, [x10, #0x14]
    bic w11, w11, #2
    str w11, [x10, #0x14]
1:
    ldr w11, [x10, #0x14]
    tbnz w11, #2, 1b
    add x10, x10, #0x10000
    mov w11, #6
    str w11, [x10, #0x80]
    str w11, [x10, #0x100]
    mov w12, #PRIORITY_IRQ1
    movk w12, #PRIORITY_IRQ2, lsl #16
    str w12, [x10, #0x400]
    mov w12, #0x12
    str w12, [x9]
2:
    ldr w12, [x9]
    tbnz w12, #31, 2b
#ifdef FUMA_SPLIT_GIC_EOI
    mrs x12, ICC_CTLR_EL1
    orr x12, x12, #2
    msr ICC_CTLR_EL1, x12
    isb
    mrs x12, ICC_CTLR_EL1
    tbz x12, #1, halt
#else
    msr ICC_CTLR_EL1, xzr
#endif
    mov x12, #0x80
    msr ICC_PMR_EL1, x12
    mov x12, #1
    msr ICC_IGRPEN1_EL1, x12
    isb
    str w11, [x10, #0x200]
    dsb sy
    isb
    mrs x12, ICC_HPPIR1_EL1
#ifdef FUMA_BAD_GIC_ORDER
    cmp x12, #SECOND_IRQ
    b.eq halt
#else
    cmp x12, #FIRST_IRQ
    b.ne halt
#endif
    mrs x12, ICC_IAR1_EL1
    cmp x12, #FIRST_IRQ
    b.ne halt
    mrs x13, ICC_RPR_EL1
    cmp x13, #0x40
    b.ne halt
    msr ICC_EOIR1_EL1, x12
    isb
#ifdef FUMA_SPLIT_GIC_EOI
    mrs x13, ICC_RPR_EL1
    cmp x13, #0xff
    b.ne halt
    ldr w14, [x10, #0x300]
#ifdef FUMA_BAD_GIC_DEACTIVATE
    tbnz w14, #FIRST_IRQ, halt
#else
    tbz w14, #FIRST_IRQ, halt
#endif
    msr ICC_DIR_EL1, x12
    dsb sy
    isb
    ldr w14, [x10, #0x300]
    tbnz w14, #FIRST_IRQ, halt
#endif
    mrs x12, ICC_IAR1_EL1
#ifdef FUMA_BAD_GIC_THRESHOLD
    cmp x12, #SECOND_IRQ
    b.eq halt
#else
    cmp x12, #1023
    b.ne halt
#endif
    ldr w14, [x10, #0x200]
    tbz w14, #SECOND_IRQ, halt
    mov x12, #0xff
    msr ICC_PMR_EL1, x12
    isb
    mrs x12, ICC_IAR1_EL1
    cmp x12, #SECOND_IRQ
    b.ne halt
    mrs x13, ICC_RPR_EL1
    cmp x13, #0x80
    b.ne halt
    msr ICC_EOIR1_EL1, x12
    isb
#ifdef FUMA_SPLIT_GIC_EOI
    msr ICC_DIR_EL1, x12
    dsb sy
    isb
    ldr w14, [x10, #0x300]
    tbnz w14, #SECOND_IRQ, halt
#endif
    mrs x12, ICC_IAR1_EL1
    cmp x12, #1023
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
