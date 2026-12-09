// Проверяет исход точного слова FP16 на EL1 с разрешённым AdvSIMD.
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
    mrs x0, CPACR_EL1
    orr x0, x0, #(3 << 20)
    msr CPACR_EL1, x0
    isb
    movi v0.16b, #0
    movi v1.16b, #0
    movi v2.16b, #0
    .inst 0x4e22d420 // FADD v0.8h, v1.8h, v2.8h
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mov x20, #0
restricted:
    .inst FP16_WORD
    cmp x20, #EXPECTED_COUNT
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
    cmp x20, #1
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
