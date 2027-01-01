// QEMU virt, GICv2, один процессор, EL1. Запись содержит идентификатор IRQ и отсчёт CNTVCT_EL0.
.LreadTimerEvents:
    mrs x9, CurrentEL
    cmp x9, #4
    b.ne .Lfailure
    msr DAIFSet, #2
    adr x9, .LtimerVectors
    msr VBAR_EL1, x9
#if defined(FUMA_GIC_VERSION) && FUMA_GIC_VERSION == 3
#ifdef FUMA_VZ
    mov x9, #0x10000000 // Apple VM GICD
    mov x10, #0x10010000 // Apple VM GICR
#else
    mov x9, #0x08000000 // QEMU virt GICD
    mov x10, #0x080a0000 // QEMU virt GICR
#endif
    ldr w11, [x10, #0x14] // GICR_WAKER
    bic w11, w11, #2
    str w11, [x10, #0x14]
.LwaitRedistributor:
    ldr w11, [x10, #0x14]
    tbnz w11, #2, .LwaitRedistributor
    add x10, x10, #0x10000 // SGI/PPI frame
    mov w11, #(1 << 27)
    str w11, [x10, #0x80] // IGROUPR0
    str w11, [x10, #0x100] // ISENABLER0
    mov w11, #0x12 // ARE_NS | EnableGrp1
    str w11, [x9]
.LwaitDistributor:
    ldr w11, [x9]
    tbnz w11, #31, .LwaitDistributor
    mrs x11, ICC_SRE_EL1
    orr x11, x11, #1
    msr ICC_SRE_EL1, x11
    isb
#ifdef FUMA_VZ
    mrs x11, ICC_SRE_EL1
#ifdef FUMA_TIMER_EXPECT_SRE_CLEAR
    tbnz x11, #0, .Lfailure
#else
    tbz x11, #0, .Lfailure
#endif
#endif
    mov x11, #0xff
    msr ICC_PMR_EL1, x11
    msr ICC_CTLR_EL1, xzr
    mov x11, #1
    msr ICC_IGRPEN1_EL1, x11
#else
    mov x9, #0x08000000 // GICD
    mov x10, #0x08010000 // GICC
    mov w11, #(1 << 27)
    str w11, [x9, #0x100] // ISENABLER0
    mov w11, #0xff
    str w11, [x10, #4] // PMR
    mov w11, #1
    str w11, [x9]
    str w11, [x10]
#endif
    adr x13, .LtimerLog
    mov x0, #0
#ifdef FUMA_VZ_QUOTA_TIMER
    isb
    mrs x9, CNTVCT_EL0
    add x10, x9, x5
    msr CNTV_CVAL_EL0, x10
    isb
    mrs x10, CNTV_CVAL_EL0
    stp x9, x10, [x1]
#else
    mov x12, #4096
#ifdef FUMA_VZ
    isb
    mrs x9, CNTVCT_EL0
#endif
    msr CNTV_TVAL_EL0, x12
#ifdef FUMA_VZ
    isb
    mrs x10, CNTV_CVAL_EL0
    mrs x14, CNTVCT_EL0
    // Время записи, выведенное из CVAL, лежит между двумя отсчётами.
    sub x10, x10, x12
    sub x10, x10, x9
    sub x14, x14, x9
    cmp x10, x14
#ifdef FUMA_TIMER_EXPECT_CVAL_OUTSIDE
    b.ls .Lfailure
#else
    b.hi .Lfailure
#endif
#endif
#endif
    msr CNTV_CTL_EL0, x11
    dsb sy
    isb
#ifdef FUMA_TIMER_CHECK_MASKED
    // Дожидаемся истечения таймера с закрытой маской IRQ.
    mrs x11, DAIF
    tbz x11, #7, .Lfailure
    mov x12, #0x400000
.LwaitMaskedTimer:
    mrs x11, CNTV_CTL_EL0
    tbnz x11, #2, .LmaskedTimerPending
    subs x12, x12, #1
    b.ne .LwaitMaskedTimer
    b .Lfailure
.LmaskedTimerPending:
    cbnz x0, .Lfailure
    adr x9, .LtimerLog
    cmp x9, x13
    b.ne .Lfailure
    msr CNTV_CTL_EL0, xzr
    b .Lstop
#elif FUMA_TIMER_IRQ > 0
#ifdef FUMA_VZ_CONTEXT
    // Вход через ERET открывает IRQ точно на границе возобновления.
    cmp x8, #12
    b.hi .Lfailure
    tst x8, #3
    b.ne .Lfailure
    adr x10, .LquotaWork
    add x10, x10, x8
    msr ELR_EL1, x10
    mrs x10, SPSel
    orr x10, x10, #4
    bic x14, x3, #128
    orr x10, x10, x14
    msr SPSR_EL1, x10
    eret
#else
    msr DAIFClr, #2
#endif
#ifdef FUMA_VZ_QUOTA_TIMER
.LquotaWork:
#ifdef FUMA_VZ_SHARED_TICK
    ldr x7, [x6]
#endif
#ifdef FUMA_VZ_CONTEXT
    // Однократный вход. При повторном старте вместо продолжения разность вырастет.
    add x2, x2, #1
.LquotaPair:
#endif
    add x2, x2, #1
#ifdef FUMA_VZ_CONTEXT
    add x7, x7, #1
#endif
#ifdef FUMA_VZ_CONTEXT
    b .LquotaPair
#else
    b .LquotaWork
#endif
.LquotaResume:
    msr VBAR_EL1, x4
    isb
    stp x12, x2, [x1, #16]
    str x9, [x1, #32]
#ifdef FUMA_VZ_SHARED_TICK
    str x7, [x1, #40]
#endif
    msr DAIF, x3
    ret
#endif
#ifdef FUMA_VZ
    isb
    mrs x14, DAIF
#ifdef FUMA_TIMER_EXPECT_IRQ_MASKED_AFTER_CLEAR
    tbz x14, #7, .Lfailure
#else
    tbnz x14, #7, .Lfailure
#endif
#endif
#endif
.LwaitTimer:
    cmp x0, #FUMA_TIMER_EVENTS
    b.eq .LtimerDone
    wfe
    b .LwaitTimer
.LtimerDone:
    msr DAIFSet, #2
#ifdef FUMA_VZ
    isb
    mrs x14, DAIF
#ifdef FUMA_TIMER_EXPECT_IRQ_UNMASKED_AFTER_SET
    tbnz x14, #7, .Lfailure
#else
    tbz x14, #7, .Lfailure
#endif
#endif
    adr x9, .LtimerLog
    mov x24, x30
    bl .LcountTimerLog
    mov x30, x24
    cmp x0, #FUMA_TIMER_EVENTS
    b.ne .Lfailure
    ret

.LcountTimerLog:
    mov x0, #0
    mov x12, #0
.LreadTimerLog:
    cmp x9, x13
    b.eq .LtimerLogDone
    ldp x10, x11, [x9], #16
    cmp x10, #27
    b.ne .LinvalidTimerSector
    cmp x11, x12
    b.ls .LinvalidTimerSector
    mov x12, x11
    add x0, x0, #1
    b .LreadTimerLog
.LtimerLogDone:
    ret
.LinvalidTimerSector:
    mov w0, #0
    ret

.LtimerIRQ:
#if defined(FUMA_GIC_VERSION) && FUMA_GIC_VERSION == 3
    mrs x11, ICC_IAR1_EL1
    and w9, w11, #0xffffff
#else
    mov x10, #0x08010000
    ldr w11, [x10, #0x0c] // IAR
    and w9, w11, #0x3ff
#endif
    cmp w9, #27
    b.ne .Lfailure
    msr CNTV_CTL_EL0, xzr
    mrs x12, CNTVCT_EL0
    stp x9, x12, [x13], #16
    add x0, x0, #1
    cmp x0, #FUMA_TIMER_EVENTS
    b.eq .LtimerEOI
    mov x12, #4096
    msr CNTV_TVAL_EL0, x12
    mov x12, #1
    msr CNTV_CTL_EL0, x12
.LtimerEOI:
    isb
#if defined(FUMA_GIC_VERSION) && FUMA_GIC_VERSION == 3
    msr ICC_EOIR1_EL1, x11
#else
    str w11, [x10, #0x10] // EOIR
#endif
#ifdef FUMA_VZ_QUOTA_TIMER
#ifdef FUMA_VZ_CONTEXT
    mrs x10, ELR_EL1
    adr x8, .LquotaWork
    sub x10, x10, x8
    stp x2, x7, [x6]
    str x10, [x6, #16]
    stp x7, x10, [x1, #64]
#endif
    adr x10, .LquotaResume
    msr ELR_EL1, x10
    mrs x10, SPSR_EL1
    orr x10, x10, #128
    msr SPSR_EL1, x10
#endif
    sev
    eret

#if defined(FUMA_TIMER_SAVE) || defined(FUMA_TIMER_REPLAY)
    .balign 8
.LtimerMagic:
    .ascii "FUMIRQ02"
#ifdef FUMA_TIMER_REPLAY
.LtimerMagicV1:
    .ascii "FUMIRQ01"
#endif
#endif

#ifdef FUMA_TIMER_SAVE
.if FUMA_TIMER_EVENTS < 1 || FUMA_TIMER_EVENTS > 31
    .error "Timer journal exceeds the sector capacity"
.endif
.LpreserveTimerSector:
    mov x25, x30
    bl .LvalidateTimerSector
    mov x30, x25
    cbz x0, .LnoPreviousTimerSector
    mov x0, #2
    b .LwriteSnapshotSector
.LnoPreviousTimerSector:
    mov w0, #0
    ret

.LwriteTimerSector:
    adr x10, .Lsector
    ldr x11, .LtimerMagic
    stp x11, x25, [x10]
    mov x10, x13
    adr x9, .Lsector
    add x9, x9, #512
.LclearTimerSector:
    cmp x10, x9
    b.hs .LsealTimerSector
    stp xzr, xzr, [x10], #16
    b .LclearTimerSector
.LsealTimerSector:
    mov x24, x30
    bl .LtimerCRC
    mov x30, x24
    adr x10, .Lsector
    str w0, [x10, #12]
    b .LwriteSector
#endif

#ifdef FUMA_TIMER_REPLAY
.LreadTimerSector:
    mov x25, x30
    bl .LvalidateTimerSector
    cbnz x0, .LreplayTimerSectorDone
    bl .LreadPreviousTimerSector
    cbnz w0, .Lfailure
    bl .LvalidateTimerSector
    cbz x0, .Lfailure
.LreplayTimerSectorDone:
    ret x25
#endif

#if defined(FUMA_TIMER_SAVE) || defined(FUMA_TIMER_REPLAY)
.LvalidateTimerSector:
    adr x9, .Lsector
    ldp x10, x11, [x9], #16
    ldr x12, .LtimerMagic
    cmp x10, x12
    b.eq .LverifyTimerCRC
#ifdef FUMA_TIMER_REPLAY
    ldr x12, .LtimerMagicV1
    cmp x10, x12
    b.ne .LinvalidTimerSector
    adr x12, .Lrequest
    ldr x12, [x12, #8]
    cmp x12, #1
    b.ne .LinvalidTimerSector
    b .LcheckTimerLength
#else
    b .LinvalidTimerSector
#endif
.LverifyTimerCRC:
    mov x24, x30
    bl .LtimerCRC
    mov x30, x24
    lsr x12, x11, #32
    cmp w0, w12
    b.ne .LinvalidTimerSector
    mov w11, w11
.LcheckTimerLength:
    cbz x11, .LinvalidTimerSector
    cmp x11, #31
    b.hi .LinvalidTimerSector
    add x13, x9, x11, lsl #4
    adr x10, .Lsector
    add x10, x10, #512
    mov x11, x13
.LcheckTimerSectorPadding:
    cmp x11, x10
    b.eq .LcountTimerLog
    ldp x12, x14, [x11], #16
    orr x12, x12, x14
    cbnz x12, .LinvalidTimerSector
    b .LcheckTimerSectorPadding

// CRC-32 от сектора, кроме четырёх байтов самого CRC.
.LtimerCRC:
    adr x15, .Lsector
    mov w16, #0
    mov w0, #-1
    movz w18, #0x8320
    movk w18, #0xedb8, lsl #16
.LtimerCRCByte:
    cmp w16, #12
    b.ne .LtimerCRCRead
    add w16, w16, #4
.LtimerCRCRead:
    ldrb w17, [x15, w16, uxtw]
    eor w0, w0, w17
    mov w17, #8
.LtimerCRCBit:
    and w19, w0, #1
    neg w19, w19
    and w19, w19, w18
    eor w0, w19, w0, lsr #1
    subs w17, w17, #1
    b.ne .LtimerCRCBit
    add w16, w16, #1
    cmp w16, #512
    b.lo .LtimerCRCByte
    mvn w0, w0
    ret
#endif

#ifdef FUMA_TIMER_SAVE
    .set .LtimerLog, .Lsector + 16
#else
    .balign 16
.LtimerLog:
    .space (16 * FUMA_TIMER_EVENTS)
#endif

    .balign 2048
.LtimerVectors:
    .rept 2
    b .Lfailure
    .balign 128
    b .LtimerIRQ
    .balign 128
    b .Lfailure
    .balign 128
    b .Lfailure
    .balign 128
    .endr
    .rept 8
    b .Lfailure
    .balign 128
    .endr
