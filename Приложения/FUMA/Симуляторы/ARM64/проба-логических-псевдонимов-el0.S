// EL0 сверяет результаты MOV, MVN и флаги TST.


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



.macro value expected
    ldr x3, =\expected
    cmp x2, x3
    b.ne halt
.endm
.macro flags expected
    mrs x3, nzcv
    lsr x3, x3, #28
    cmp x3, #\expected
    b.ne halt
.endm
first_access:
    ldr x1, =0x80000000800000a5
    orr w2, wzr, #0x00ff00ff
#ifdef FUMA_BAD_LOGICAL_ALIAS
    value 0x00ff00fe
#else
    value 0x00ff00ff
#endif
    orr x2, xzr, #0x00ff00ff00ff00ff
    value 0x00ff00ff00ff00ff
    tst w1, #0x80000000
    flags 8
    tst x1, #0x8000000000000000
    flags 8
    mov w2, w1
    value 0x800000a5
    mov x2, x1
    value 0x80000000800000a5
    mvn w2, w1
    value 0x7fffff5a
    mvn x2, x1
    value 0x7fffffff7fffff5a
    mov x0, #1
    tst w1, w0, lsl #31
    flags 8
    tst x1, x0, lsl #63
    flags 8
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
