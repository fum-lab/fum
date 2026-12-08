.text
.Limage:
    b primary
    .long 0
    .quad 0
    .quad .Lend-.Limage
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0

.equ rounds, 4096

// Победитель видит нулевое старое значение, проигравший — запись победителя.
.macro check_winner winner, primary_old, secondary_old
    lsl x28, x27, #2
    orr x28, x28, #1
    cmp \winner, x28
    b.ne 1f
    cbnz \primary_old, .Lfailure
    cmp \secondary_old, \winner
    b.ne .Lfailure
    b 2f
1:
    lsl x28, x27, #2
    orr x28, x28, #2
    cmp \winner, x28
    b.ne .Lfailure
    cmp \primary_old, \winner
    b.ne .Lfailure
    cbnz \secondary_old, .Lfailure
2:
.endm

.macro check_old_half first, second
    mvn x28, \first
    cmp \first, #0
    csel x28, xzr, x28, eq
    cmp \second, x28
    b.ne .Lfailure
.endm

.macro wait_round address
1:
    ldar x28, [\address]
    cmp x28, x27
    b.ne 1b
.endm

primary:
    mrs x9, mpidr_el1
    and x9, x9, #255
    cbnz x9, .Lfailure
    bl .LmapNormalRAM
    bl .LcheckMMU
    movz x0, #3
    movk x0, #0xc400, lsl #16
    mov x1, #1
    adr x2, secondary
    adr x3, scalar
    hvc #0
    cbnz x0, .Lfailure
    bl .LsharedAddresses
    mov x26, #1
.LprimaryRound:
    str xzr, [x19]
    stp xzr, xzr, [x20]
    stlr x27, [x21]
    wait_round x22
    stlr x27, [x23]
    bl .Lattempt
    wait_round x24

    ldr x8, [x19]
    ldp x9, x10, [x25]
    check_winner x8, x14, x9
    ldp x8, x11, [x20]
    check_winner x8, x15, x10
    mvn x8, x8
#if defined(FUMA_CAS_BAD_PAIR)
    eor x8, x8, #1
#endif
    cmp x11, x8
    b.ne .Lfailure
    ldr x11, [x25, #16]
    check_old_half x15, x16
    check_old_half x10, x11
    cmp x27, #rounds
    b.eq .Ldone
    add x27, x27, #1
    b .LprimaryRound

.Ldone:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0

.Lfailure:
    wfe
    b .Lfailure

secondary:
    mrs x9, mpidr_el1
    and x9, x9, #255
    cmp x9, #1
    b.ne .Lfailure
    adr x9, scalar
    cmp x0, x9
    b.ne .Lfailure
    adr x0, .LramTable
    bl .LactivateNormalRAM
    bl .LcheckMMU
    bl .LsharedAddresses
    mov x26, #2
.LsecondaryRound:
    wait_round x21
    stlr x27, [x22]
    wait_round x23
    bl .Lattempt
    stp x14, x15, [x25]
    str x16, [x25, #16]
    stlr x27, [x24]
    cmp x27, #rounds
    b.eq .Lfailure
    add x27, x27, #1
    b .LsecondaryRound

.Lattempt:
    orr x12, x26, x27, lsl #2
    mov x8, #0
    casal x8, x12, [x19]
    mov x14, x8
    mov x8, #0
    mov x9, #0
    mvn x13, x12
    caspal x8, x9, x12, x13, [x20]
    mov x15, x8
    mov x16, x9
    ret

.LsharedAddresses:
    adr x19, scalar
    adr x20, pair
    adr x21, start_round
    adr x22, ready
    adr x23, go
    adr x24, done
    adr x25, secondary_observation
    mov x27, #1
    ret

.LcheckMMU:
    mrs x9, CurrentEL
    cmp x9, #4
    b.ne .Lfailure
    mrs x9, SCTLR_EL1
    tbz x9, #0, .Lfailure
    tbz x9, #2, .Lfailure
    ret

#include "ram-mmu.S.inc"

    .balign 128, 0
scalar: .quad 0
    .balign 128, 0
pair: .quad 0, 0
    .balign 128, 0
start_round: .quad 0
    .balign 128, 0
ready: .quad 0
    .balign 128, 0
go: .quad 0
    .balign 128, 0
done: .quad 0
    .balign 128, 0
secondary_observation: .quad 0, 0, 0
.Lend:
