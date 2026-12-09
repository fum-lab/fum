// EL1 проверяет разрешение и отказ доступа к SP_EL0 при обоих SPSel.

// EL1 проверяет адресные отказы чтения ACTLR_EL2 и ICC_NMIAR1_EL1.

// Проверяет фактические отказы записи CNTFRQ_EL0 в Apple VM.
.text
.Limage:
    b start
    .long 0
    .quad 0
    .quad .Lend-.Limage
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    mrs x19, SPSel
    msr SPSel, #1
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mrs x3, SP_EL0
    eor x4, x3, #16
    msr SP_EL0, x4
    isb
    mrs x5, SP_EL0
    msr SP_EL0, x3
    isb
#ifdef FUMA_BAD_SPSEL
    cmp x5, x3
    b.eq halt
#else
    cmp x5, x4
    b.ne halt
#endif
    msr SPSel, #0
    isb
    mov x20, #0
restricted:
    mrs x5, SP_EL0
    msr SP_EL0, x4
    cmp x20, #2
    b.ne halt
    msr SPSel, #1
    isb
    mrs x5, SP_EL0
    cmp x5, x3
    b.ne halt
    tbnz x19, #0, finish
    msr SPSel, #0
    isb
finish:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cbnz x0, halt
    mrs x0, SPSR_EL1
    and x0, x0, #0x1f
    cmp x0, #4
    b.ne halt
    cmp x20, #2
    b.hs halt
    mrs x0, ELR_EL1
    adr x1, restricted
    add x1, x1, x20, lsl #2
    cmp x0, x1
    b.ne halt
    add x20, x20, #1
    add x0, x0, #4
    msr ELR_EL1, x0
    eret
halt:
    wfe
    b halt
.balign 2048
vectors:
    b trap
    .space 0x7fc
.Lend:
