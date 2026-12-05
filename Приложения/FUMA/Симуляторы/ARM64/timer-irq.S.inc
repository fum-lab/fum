// QEMU virt, GICv2, один процессор, EL1. Запись содержит идентификатор IRQ и отсчёт CNTVCT_EL0.
.LreadTimerEvents:
    mrs x9, CurrentEL
    cmp x9, #4
    b.ne .Lfailure
    msr DAIFSet, #2
    adr x9, .LtimerVectors
    msr VBAR_EL1, x9
    mov x9, #0x08000000 // GICD
    mov x10, #0x08010000 // GICC
    mov w11, #(1 << 27)
    str w11, [x9, #0x100] // ISENABLER0
    mov w11, #0xff
    str w11, [x10, #4] // PMR
    mov w11, #1
    str w11, [x9]
    str w11, [x10]
    adr x13, .LtimerLog
    mov x0, #0
    mov x12, #4096
    msr CNTV_TVAL_EL0, x12
    msr CNTV_CTL_EL0, x11
    dsb sy
    isb
#if FUMA_TIMER_IRQ > 0
    msr DAIFClr, #2
#endif
.LwaitTimer:
    cmp x0, #FUMA_TIMER_EVENTS
    b.eq .LtimerDone
    wfe
    b .LwaitTimer
.LtimerDone:
    msr DAIFSet, #2
    adr x9, .LtimerLog
.LcountTimerLog:
    mov x0, #0
    mov x12, #0
.LreadTimerLog:
    cmp x9, x13
    b.eq .LtimerLogDone
    ldp x10, x11, [x9], #16
    cmp x10, #27
    b.ne .Lfailure
    cmp x11, x12
    b.ls .Lfailure
    mov x12, x11
    add x0, x0, #1
    b .LreadTimerLog
.LtimerLogDone:
#ifndef FUMA_TIMER_REPLAY
    cmp x0, #FUMA_TIMER_EVENTS
    b.ne .Lfailure
#endif
    ret

.LtimerIRQ:
    mov x10, #0x08010000
    ldr w11, [x10, #0x0c] // IAR
    and w9, w11, #0x3ff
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
    str w11, [x10, #0x10] // EOIR
    sev
    eret

#if defined(FUMA_TIMER_SAVE) || defined(FUMA_TIMER_REPLAY)
    .balign 8
.LtimerMagic:
    .ascii "FUMIRQ01"
#endif

#ifdef FUMA_TIMER_SAVE
.if FUMA_TIMER_EVENTS < 1 || FUMA_TIMER_EVENTS > 31
    .error "Timer journal exceeds the sector capacity"
.endif
.LwriteTimerSector:
    adr x9, .LtimerLog
    adr x10, .Lsector
    ldr x11, .LtimerMagic
    stp x11, x25, [x10], #16
    mov x13, x25
.LcopyTimerLog:
    ldp x11, x12, [x9], #16
    stp x11, x12, [x10], #16
    subs x13, x13, #1
    b.ne .LcopyTimerLog
    adr x9, .Lsector
    add x9, x9, #512
.LclearTimerSector:
    cmp x10, x9
    b.hs .LwriteSector
    stp xzr, xzr, [x10], #16
    b .LclearTimerSector
#endif

#ifdef FUMA_TIMER_REPLAY
.LreadTimerSector:
    adr x9, .Lsector
    ldp x10, x11, [x9], #16
    ldr x12, .LtimerMagic
    cmp x10, x12
    b.ne .Lfailure
    cbz x11, .Lfailure
    cmp x11, #31
    b.hi .Lfailure
    add x13, x9, x11, lsl #4
    adr x10, .Lsector
    add x10, x10, #512
    mov x11, x13
.LcheckTimerSectorPadding:
    cmp x11, x10
    b.eq .LcountTimerLog
    ldp x12, x14, [x11], #16
    orr x12, x12, x14
    cbnz x12, .Lfailure
    b .LcheckTimerSectorPadding
#endif

    .balign 16
.LtimerLog:
    .space (16 * FUMA_TIMER_EVENTS)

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
