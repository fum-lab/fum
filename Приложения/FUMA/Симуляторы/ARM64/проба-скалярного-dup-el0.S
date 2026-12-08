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



.macro verify dest, lane, index, expected
    ldr x2, =0x0123456789abcdef
    fmov d29, x2
    ldr x2, =0x13579bdf2468ace0
    ins v29.d[1], x2
    movi v30.16b, #0xff
    msr FPSR, xzr
    dup \dest, v29.\lane\()[\index]
    umov x2, v30.d[0]
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cbnz x2, halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    verify b30, b, 15, 0x13
    verify h30, h, 7, 0x1357
    verify s30, s, 3, 0x13579bdf
#ifdef FUMA_BAD_DUP_LANE
    verify d30, d, 0, 0x13579bdf2468ace0
#else
    verify d30, d, 1, 0x13579bdf2468ace0
#endif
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
