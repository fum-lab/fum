// Проверяет продолжение исполнения и X0 после одного SMC в Apple VM.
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
    mrs x0, ID_AA64PFR0_EL1
    ubfx x0, x0, #8, #8
    cbnz x0, halt
    adr x0, vectors
    msr VBAR_EL1, x0
    isb
    mov w0, #0xffffffff
    smc #0x51
#ifdef FUMA_BAD_SMC_RESULT
    mov x1, #-1
#else
    mov w1, #0xffffffff
#endif
    cmp x0, x1
    b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
.rept 16
    b halt
    .space 124
.endr
end:
