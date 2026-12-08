#if defined(FUMA_MESSAGE_LOR_WITHOUT_REGIONS)
#define FUMA_MESSAGE_ACQUIRE ldlar
#define FUMA_MESSAGE_RELEASE stllr
#else
#define FUMA_MESSAGE_ACQUIRE ldar
#define FUMA_MESSAGE_RELEASE stlr
#endif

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

primary:
    mrs x9, mpidr_el1
    and x9, x9, #0xff
    cbnz x9, .Lfailure
    bl .LmapNormalRAM
    bl .LcheckMMU
#if defined(FUMA_MESSAGE_LOR_WITHOUT_REGIONS)
    mrs x9, lorid_el1
    cbnz x9, .Lfailure
#endif
    movz x0, #3
    movk x0, #0xc400, lsl #16
    mov x1, #1
    adr x2, secondary
    adr x3, payload
    hvc #0
    cbnz x0, .Lfailure
    adr x19, payload
    sub x20, x19, #128
    sub x21, x19, #256
    mov x22, #1
.Lsend:
#if defined(FUMA_MESSAGE_BAD_PAYLOAD)
    eor x23, x22, #1
    str x23, [x19]
#else
    str x22, [x19]
#endif
    mvn x23, x22
    str x23, [x19, #8]
#if defined(FUMA_MESSAGE_LSE)
    swpl x22, xzr, [x20]
#else
    FUMA_MESSAGE_RELEASE x22, [x20]
#endif
.LwaitAck:
    FUMA_MESSAGE_ACQUIRE x24, [x21]
    cmp x24, x22
    b.ne .LwaitAck
    cmp x22, #4096
    b.eq .Ldone
    add x22, x22, #1
    b .Lsend
.Ldone:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0

.Lfailure:
    wfe
    b .Lfailure

secondary:
    mrs x9, mpidr_el1
    and x9, x9, #0xff
    cmp x9, #1
    b.ne .Lfailure
    adr x19, payload
    cmp x0, x19
    b.ne .Lfailure
    adr x0, .LramTable
    bl .LactivateNormalRAM
    bl .LcheckMMU
#if defined(FUMA_MESSAGE_LOR_WITHOUT_REGIONS)
    mrs x9, lorid_el1
    cbnz x9, .Lfailure
#endif
    sub x20, x19, #128
    sub x21, x19, #256
    mov x22, #1
.Lreceive:
#if defined(FUMA_MESSAGE_LSE)
    ldadda xzr, x23, [x20]
#else
    FUMA_MESSAGE_ACQUIRE x23, [x20]
#endif
    cmp x23, x22
    b.ne .Lreceive
    ldp x23, x24, [x19]
    cmp x23, x22
    b.ne .Lfailure
    mvn x23, x22
    cmp x24, x23
    b.ne .Lfailure
    FUMA_MESSAGE_RELEASE x22, [x21]
    cmp x22, #4096
    b.eq .Lfailure
    add x22, x22, #1
    b .Lreceive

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
    .space 256, 0 // Отдельные линии для подтверждения и публикации.
payload:
    .quad 0, 0
.Lend:
