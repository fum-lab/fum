// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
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
    mrs x0, CPACR_EL1
    ubfx x0, x0, #20, #2
    cmp x0, #3
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret



first_access:
    mov x10, #0x3c
    adr x11, at_brk
    adr x12, after_brk
    mov x13, #0x1234
at_brk:
    brk #0x1234
after_brk:
    mov x10, #0
    adr x11, at_udf
    adr x12, after_udf
    mov x13, #0
at_udf:
    udf #0x314
after_udf:
    mov x10, #0x15
    adr x11, after_svc
    mov x13, #0x321
    svc #0x321
after_svc:
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x1, x0, #26
    cmp x1, x10
    b.ne halt
    ubfx x0, x0, #0, #16
#ifdef FUMA_BAD_SYNDROME
    eor x13, x13, #1
#endif
    cmp x0, x13
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    cmp x0, x11
    b.ne halt
    cmp x10, #0x15
    b.eq passed
    msr ELR_EL1, x12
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
.balign 16
data:
    .space 48
end:
