.arch armv8.5-a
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

.macro select_vectors table, resume
    adr x21, \table
    msr VBAR_EL1, x21
    isb
    mrs x22, VBAR_EL1
    cmp x22, x21
    b.ne halt
    adr x19, \resume
    svc #0
\resume:
.endm

start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    msr SPSel, #1
    mrs x20, VBAR_EL1
    select_vectors vectors_a, after_a
    cmp x23, #1
    b.ne halt
    select_vectors vectors_b, after_b
#ifdef FUMA_BAD_VBAR
    cmp x23, #1
#else
    cmp x23, #2
#endif
    b.ne halt
    msr VBAR_EL1, x20
    isb
    mrs x22, VBAR_EL1
    cmp x22, x20
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt

.macro table name, mark
    .balign 2048
\name:
    b halt
    .org \name+0x200
    mov x23, #\mark
    b handle
    .org \name+0x800
.endm
table vectors_a, 1
table vectors_b, 2
handle:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #0x15
    b.ne halt
    mrs x0, ELR_EL1
    cmp x0, x19
    b.ne halt
    eret
.balign 4096
end:
