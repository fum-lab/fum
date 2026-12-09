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
#if !defined(FUMA_DEBUG_INSTRUCTIONS) && !defined(FUMA_DEBUG_SLOTS) && !defined(FUMA_EL2_REGISTER_REJECTIONS)
    mrs x0, ID_AA64PFR1_EL1
    ubfx x0, x0, #36, #4
    cbnz x0, halt
#endif
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mov x20, #0
#ifdef FUMA_DEBUG_SLOTS
    mrs x0, ID_AA64DFR0_EL1
    ubfx x1, x0, #12, #4
    cmp x1, #5
    b.ne halt
    ubfx x1, x0, #20, #4
    cmp x1, #3
    b.ne halt
.macro verify_slot reg
    mrs x4, \reg
    msr \reg, x4
    mrs x3, \reg
    cmp x3, x4
    b.ne halt
.endm
#ifdef FUMA_DEBUG_ALL_SLOTS
    .irp n, 0,1,2,3,4,5
        verify_slot DBGBVR\n\()_EL1
        verify_slot DBGBCR\n\()_EL1
    .endr
    .irp n, 0,1,2,3
        verify_slot DBGWVR\n\()_EL1
        verify_slot DBGWCR\n\()_EL1
    .endr
#else
    verify_slot DBGBVR5_EL1
    verify_slot DBGBCR5_EL1
    verify_slot DBGWVR3_EL1
    verify_slot DBGWCR3_EL1
#endif
#endif
restricted:
#ifdef FUMA_DEBUG_INSTRUCTIONS
    dcps1 #0x51
    dcps2 #0x51
    dcps3 #0x51
    drps
    hlt #0x51
    sysl x9, #0, c0, c0, #0
#elif defined(FUMA_DEBUG_SLOTS)
#ifdef FUMA_DEBUG_ALL_SLOTS
#ifdef FUMA_BAD_DEBUG_ALL_SLOTS
#define FUMA_FIRST_DEBUG_SLOT 5
#else
#define FUMA_FIRST_DEBUG_SLOT 6
#endif
    .irp n, FUMA_FIRST_DEBUG_SLOT,7,8,9,10,11,12,13,14,15
        mrs x3, DBGBVR\n\()_EL1
        msr DBGBVR\n\()_EL1, xzr
        mrs x3, DBGBCR\n\()_EL1
        msr DBGBCR\n\()_EL1, xzr
    .endr
    .irp n, 4,5,6,7,8,9,10,11,12,13,14,15
        mrs x3, DBGWVR\n\()_EL1
        msr DBGWVR\n\()_EL1, xzr
        mrs x3, DBGWCR\n\()_EL1
        msr DBGWCR\n\()_EL1, xzr
    .endr
#else
    mrs x3, DBGBVR6_EL1
    msr DBGBVR6_EL1, xzr
    mrs x3, DBGBCR6_EL1
    msr DBGBCR6_EL1, xzr
    mrs x3, DBGWVR4_EL1
    msr DBGWVR4_EL1, xzr
    mrs x3, DBGWCR4_EL1
    msr DBGWCR4_EL1, xzr
#endif
#elif defined(FUMA_EL2_REGISTER_REJECTIONS)
#include FUMA_EL2_REGISTER_REJECTIONS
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
    cbnz x0, halt
#ifdef FUMA_BAD_SYS_AVAILABILITY
#ifndef FUMA_CONTROL_EXCEPTION_CLASS
#define FUMA_CONTROL_EXCEPTION_CLASS 24
#endif
    cmp x0, #FUMA_CONTROL_EXCEPTION_CLASS
    b.eq halt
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
