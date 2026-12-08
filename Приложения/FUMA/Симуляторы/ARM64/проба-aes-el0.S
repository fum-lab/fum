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



.arch_extension aes
.macro verify op, input, expected
    ldr x2, =\input
    dup v29.2d, x2
    movi v30.16b, #0
    msr FPSR, xzr
    \op v30.16b, v29.16b
    ldr x3, =\expected
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    verify aese, 0, 0x6363636363636363
    verify aesd, 0, 0x5252525252525252
#ifdef FUMA_BAD_AES_DIRECTION
    verify aesimc, 0x305dbfd4305dbfd4, 0xe5816604e5816604
#else
    verify aesmc, 0x305dbfd4305dbfd4, 0xe5816604e5816604
#endif
    verify aesimc, 0xe5816604e5816604, 0x305dbfd4305dbfd4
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
