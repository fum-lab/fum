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
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, restricted
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    mov x20, #0
    isb
    eret
restricted:
#include FUMA_WORDS
report:
    svc #0
    b halt
trap:
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    mrs x1, ELR_EL1
    cmp x20, #(report-restricted)/4
    b.eq check_svc
#if FUMA_EXPECTED_EC == 0
    cbnz x0, halt
#else
    cmp x0, #FUMA_EXPECTED_EC
    b.ne halt
#endif
#ifdef FUMA_BAD
    cbz x20, halt
#endif
    adr x2, restricted
    add x2, x2, x20, lsl #2
    cmp x1, x2
    b.ne halt
    add x20, x20, #1
    add x1, x1, #4
    msr ELR_EL1, x1
    eret
check_svc:
    cmp x0, #21
    b.ne halt
    adr x2, report
    add x2, x2, #4
    cmp x1, x2
    b.ne halt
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
end:
