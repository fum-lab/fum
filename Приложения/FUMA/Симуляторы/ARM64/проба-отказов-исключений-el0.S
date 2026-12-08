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



.macro verify op
    adr x11, 1f
    adr x12, 2f
1:
    \op #0x51
    b halt
2:
.endm
first_access:
    verify hvc
    verify smc
    verify hlt
    verify dcps1
    verify dcps2
    verify dcps3
    adr x11, after_svc
    svc #0
after_svc:
    b halt
trap:
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    cmp x0, x11
    b.ne halt
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #0x15
    b.eq passed
#ifdef FUMA_BAD_CLASS
    cmp x0, #1
    b.ne halt
#else
    cbnz x0, halt
#endif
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
