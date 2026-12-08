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
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret



first_access:
    adr x0, data
    ldr x1, =0x8877665544332211
    str x1, [x0]
    mov x2, #3
    movi v30.16b, #0xff
    ldr b30, [x0, x2]
    fmov x3, d30
    cmp x3, #0x44
    b.ne halt
    umov x3, v30.d[1]
    cbnz x3, halt
    movi v30.16b, #0xa5
    mov x2, #5
    str b30, [x0, x2]
    mov x2, #1
    prfm pldl1keep, [x0, x2, lsl #3]
    ldr x3, [x0]
#ifdef FUMA_BAD_REGOFF
    ldr x4, =0x8877665544332211
#else
    ldr x4, =0x8877a55544332211
#endif
    cmp x3, x4
    b.ne halt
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
