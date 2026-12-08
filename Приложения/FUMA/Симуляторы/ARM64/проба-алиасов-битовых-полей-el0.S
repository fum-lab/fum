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



.macro verify op, dest, src, lsb, expected
    mov x29, #0xbc
    mov x30, #0xa5
    \op \dest, \src, #\lsb, #4
    ldr x3, =\expected
    cmp x30, x3
    b.ne halt
.endm
first_access:
    verify sbfiz, w30, w29, 3, 0xffffffe0
    verify sbfx, w30, w29, 2, 0xffffffff
    verify bfxil, w30, w29, 2, 0xaf
    verify ubfiz, w30, w29, 3, 0x60
    verify ubfx, w30, w29, 2, 0x0f
    verify sbfiz, x30, x29, 3, 0xffffffffffffffe0
#ifdef FUMA_BAD_BITFIELD_SIGN
    verify ubfx, x30, x29, 2, 0xffffffffffffffff
#else
    verify sbfx, x30, x29, 2, 0xffffffffffffffff
#endif
    verify bfxil, x30, x29, 2, 0xaf
    verify ubfiz, x30, x29, 3, 0x60
    verify ubfx, x30, x29, 2, 0x0f
    b report
    .ltorg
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
