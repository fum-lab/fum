#ifdef FUMA_GIC_GROUP0
#define GIC_GROUP_ENABLE ICC_IGRPEN0_EL1
#define GIC_HIGHEST_PENDING ICC_HPPIR0_EL1
#define GIC_ACKNOWLEDGE ICC_IAR0_EL1
#define GIC_END_INTERRUPT ICC_EOIR0_EL1
#else
#define GIC_GROUP_ENABLE ICC_IGRPEN1_EL1
#define GIC_HIGHEST_PENDING ICC_HPPIR1_EL1
#define GIC_ACKNOWLEDGE ICC_IAR1_EL1
#define GIC_END_INTERRUPT ICC_EOIR1_EL1
#endif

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
#ifdef FUMA_GIC_GROUP0
    ldr w13, [x10, #0x80]
    bic w13, w13, w11
    str w13, [x10, #0x80]
    ldr w13, [x10, #0x80]
    tst w13, w11
    b.ne halt
#else
    str w11, [x10, #0x80]
#endif
    str w11, [x10, #0x100]
    mov w12, #PRIORITY_IRQ1
    movk w12, #PRIORITY_IRQ2, lsl #16
    str w12, [x10, #0x400]
#ifdef FUMA_GIC_GROUP0
    mov w12, #0x11
#else
    mov w12, #0x12
#endif
    str w12, [x9]
2:
    ldr w12, [x9]
    tbnz w12, #31, 2b
#ifdef FUMA_GIC_GROUP0
    tbz w12, #0, halt
#endif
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
    msr GIC_GROUP_ENABLE, x12
    isb
#ifdef FUMA_GIC_SGI
    mrs x13, MPIDR_EL1
    and x14, x13, #255
    cmp x14, #16
    b.hs halt
#ifdef FUMA_GIC_ZERO_TARGET
    mov x15, #0
#else
    mov x15, #1
    lsl x15, x15, x14
#endif
    ubfx x14, x13, #8, #8
    bfi x15, x14, #16, #8
    ubfx x14, x13, #16, #8
    bfi x15, x14, #32, #8
    ubfx x14, x13, #32, #8
    bfi x15, x14, #48, #8
    orr x14, x15, #0x1000000
    msr FUMA_GIC_SGI, x14
    orr x14, x15, #0x2000000
    msr FUMA_GIC_SGI, x14
#else
    str w11, [x10, #0x200]
#endif
    dsb sy
    isb
#ifdef FUMA_GIC_GROUP0
    mrs x13, GIC_GROUP_ENABLE
    tbz x13, #0, halt
#endif
#ifdef FUMA_GIC_CHECK_PENDING
    ldr w14, [x10, #0x200]
    and w14, w14, #6
    cmp w14, #FUMA_GIC_CHECK_PENDING
    b.ne halt
    b report_sgi
#endif
    mrs x12, GIC_HIGHEST_PENDING
#ifdef FUMA_BAD_GIC_ORDER
    cmp x12, #SECOND_IRQ
    b.eq halt
#else
    cmp x12, #FIRST_IRQ
    b.ne halt
#endif
    mrs x12, GIC_ACKNOWLEDGE
    cmp x12, #FIRST_IRQ
    b.ne halt
    mrs x13, ICC_RPR_EL1
    cmp x13, #0x40
    b.ne halt
    msr GIC_END_INTERRUPT, x12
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
    mrs x12, GIC_ACKNOWLEDGE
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
    mrs x12, GIC_ACKNOWLEDGE
    cmp x12, #SECOND_IRQ
    b.ne halt
    mrs x13, ICC_RPR_EL1
    cmp x13, #0x80
    b.ne halt
    msr GIC_END_INTERRUPT, x12
    isb
#ifdef FUMA_SPLIT_GIC_EOI
    msr ICC_DIR_EL1, x12
    dsb sy
    isb
    ldr w14, [x10, #0x300]
    tbnz w14, #SECOND_IRQ, halt
#endif
    mrs x12, GIC_ACKNOWLEDGE
    cmp x12, #1023
    b.ne halt
report_sgi:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
