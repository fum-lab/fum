// EL1 проверяет адресные отказы чтения ACTLR_EL2 и ICC_NMIAR1_EL1.

// Режим FUMA_DEBUG_INSTRUCTIONS проверяет отказы команд отладки и выбранного SYSL.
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
    mrs x0, ID_AA64PFR0_EL1
    ubfx x0, x0, #8, #8
    cbnz x0, halt
#ifndef FUMA_DEBUG_INSTRUCTIONS
    mrs x0, ID_AA64PFR1_EL1
    ubfx x0, x0, #36, #4
    cbnz x0, halt
#endif
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mov x20, #0
restricted:
#ifdef FUMA_DEBUG_INSTRUCTIONS
    dcps1 #0x51
    dcps2 #0x51
    dcps3 #0x51
    drps
    hlt #0x51
    sysl x9, #0, c0, c0, #0
#else
    mrs x3, ACTLR_EL2
    mrs x3, S3_0_C12_C9_5
#endif
restricted_end:
    cmp x20, #(restricted_end-restricted)/4
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
#ifdef FUMA_BAD_SYS_AVAILABILITY
    cmp x0, #24
    b.ne halt
#else
    cbnz x0, halt
#endif
    mrs x0, SPSR_EL1
    and x0, x0, #0x1e
    cmp x0, #4
    b.ne halt
    cmp x20, #(restricted_end-restricted)/4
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
    .space 0x1fc
    b trap
    .space 0x5fc
.Lend:
