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



.macro verify op, dest, src, width, expected_true, expected_false, uses_src=0
    mov x2, #7
    .irp equal, 1, 0
        mov x3, #\equal
        cmp x3, #1
        .if \uses_src
            \op \dest, \src, eq
        .else
            \op \dest, eq
        .endif
        .if \equal
            ldr x4, =\expected_true
        .else
            ldr x4, =\expected_false
        .endif
        cmp x30, x4
        b.ne halt
    .endr
.endm
first_access:
    verify cset, w30, w2, 32, 1, 0
    verify cinc, w30, w2, 32, 8, 7, 1
    verify csetm, w30, w2, 32, 0xffffffff, 0
    verify cinv, w30, w2, 32, 0xfffffff8, 7, 1
    verify cneg, w30, w2, 32, 0xfffffff9, 7, 1
#ifdef FUMA_BAD_CONDSEL
    verify cset, x30, x2, 64, 0, 0
#else
    verify cset, x30, x2, 64, 1, 0
#endif
    verify cinc, x30, x2, 64, 8, 7, 1
    verify csetm, x30, x2, 64, -1, 0
    verify cinv, x30, x2, 64, -8, 7, 1
    verify cneg, x30, x2, 64, -7, 7, 1
    svc #0
after_svc:
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #21
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, after_svc
    cmp x0, x1
    b.ne halt
passed:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
    .ltorg
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
.balign 16
data:
    .space 48
end:
