// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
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
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    mrs x0, CPACR_EL1
    ubfx x0, x0, #20, #2
    cmp x0, #3
    b.ne halt
    adr x0, end
    msr SP_EL0, x0
    mov x0, #0x135
    msr APIAKeyLo_EL1, x0
    mov x0, #0x246
    msr APIAKeyHi_EL1, x0
    mov x0, #0x357
    msr APIBKeyLo_EL1, x0
    mov x0, #0x468
    msr APIBKeyHi_EL1, x0
    mrs x0, SCTLR_EL1
    orr x0, x0, #0xc0000000
    msr SCTLR_EL1, x0
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret



.macro verify sign, restore, reg
    adr x19, data
    mov \reg, x19
    \sign
    cmp \reg, x19
    b.eq halt
    \restore
    cmp \reg, x19
    b.ne halt
.endm
first_access:
    mov x16, #0x1234
    verify pacia1716, autia1716, x17
    verify pacib1716, autib1716, x17
    verify paciaz, autiaz, x30
    verify pacibz, autibz, x30
    verify paciasp, autiasp, x30
#ifdef FUMA_BAD_AUTH
    verify pacibsp, nop, x30
#else
    verify pacibsp, autibsp, x30
#endif
    verify paciaz, xpaclri, x30
    b report
report:
    svc #0
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_REGISTER_EXPECTED_EC
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, report
    add x1, x1, #4
    cmp x0, x1
    b.ne halt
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
