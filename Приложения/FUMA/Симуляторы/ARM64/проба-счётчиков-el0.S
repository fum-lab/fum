// Гость сверяет класс и адрес исключений доступов к таймерам и регистрам кэша с EL0.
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
#ifdef FUMA_CACHE_EL0
    mrs x0, SCTLR_EL1
    tst x0, #0xc000
    b.ne halt
    adr x3, scratch
#elif defined(FUMA_CACHE_MAINTENANCE_EL0)
    mrs x0, CLIDR_EL1
    ubfx x0, x0, #24, #3
    cbz x0, halt
    mrs x0, ID_AA64ISAR1_EL1
    and x0, x0, #15
    cmp x0, #2
    b.lo halt
    mrs x0, SCTLR_EL1
    tbnz x0, #26, halt
    adr x3, scratch
#elif defined(FUMA_CACHE_POU_EL0)
    mrs x0, CTR_EL0
    tbnz x0, #29, halt
    mrs x0, SCTLR_EL1
    tbnz x0, #26, halt
    adr x3, scratch
#elif defined(FUMA_RCTX_EL0)
    mrs x0, ID_AA64ISAR1_EL1
    ubfx x0, x0, #40, #4
    cbz x0, halt
    mrs x0, SCTLR_EL1
    tbnz x0, #10, halt
    mov x3, #0
#else
    mrs x0, CNTKCTL_EL1
#ifdef FUMA_PHYSICAL_TIMER
    tst x0, #0x200
#elif defined(FUMA_VIRTUAL_TIMER)
    tst x0, #0x100
#else
    tst x0, #3
#endif
    b.ne halt
#endif
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    mov w20, #0
    isb
    eret
first_access:
#ifdef FUMA_CACHE_EL0
    mrs x2, CTR_EL0
    dc zva, x3
#elif defined(FUMA_CACHE_MAINTENANCE_EL0)
    dc cvac, x3
    dc civac, x3
    dc cvap, x3
    dc cvadp, x3
#elif defined(FUMA_CACHE_POU_EL0)
    dc cvau, x3
    ic ivau, x3
#elif defined(FUMA_RCTX_EL0)
    cfp rctx, x3
    cpp rctx, x3
    dvp rctx, x3
#elif defined(FUMA_PHYSICAL_TIMER)
    mrs x3, CNTP_CTL_EL0
    msr CNTP_CTL_EL0, xzr
    mrs x3, CNTP_CVAL_EL0
    msr CNTP_CVAL_EL0, xzr
    mrs x3, CNTP_TVAL_EL0
    msr CNTP_TVAL_EL0, xzr
#elif defined(FUMA_VIRTUAL_TIMER)
    mrs x3, CNTV_CTL_EL0
    msr CNTV_CTL_EL0, xzr
    mrs x3, CNTV_CVAL_EL0
    msr CNTV_CVAL_EL0, xzr
    mrs x3, CNTV_TVAL_EL0
    msr CNTV_TVAL_EL0, xzr
#else
    mrs x3, CNTFRQ_EL0
    mrs x3, CNTPCT_EL0
    mrs x3, CNTVCT_EL0
#endif
past_accesses:
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_COUNTER_EXPECTED_EC
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, first_access
    add x1, x1, x20, lsl #2
    cmp x0, x1
    b.ne halt
    add w20, w20, #1
    cmp w20, #(past_accesses-first_access)/4
    b.eq passed
    add x0, x0, #4
    msr ELR_EL1, x0
    eret
passed:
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
#if defined(FUMA_CACHE_EL0) || defined(FUMA_CACHE_MAINTENANCE_EL0) || defined(FUMA_CACHE_POU_EL0)
.balign 2048
scratch:
    .space 2048
#endif
end:
