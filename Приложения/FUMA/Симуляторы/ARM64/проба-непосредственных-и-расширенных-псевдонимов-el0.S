// EL0 сверяет чтение SP через MOV и флаги CMN и CMP.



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
    mov x4, sp
    ldr x5, =0x0000000180000100
    mov sp, x5
    mov w2, wsp
#ifdef FUMA_BAD_STACK_ALIAS
    value 0x80000101
#else
    value 0x80000100
#endif
    mov x2, sp
    value 0x0000000180000100
    mov sp, x4
    mov x0, #-3
    cmn w0, #3
    flags 6
    cmn x0, #3
    flags 6
    mov x0, #9
    cmp w0, #9
    flags 6
    cmp x0, #9
    flags 6
    mov x1, #255
    cmn w0, w1, sxtb #1
    flags 2
    cmn x0, w1, sxtb #1
    flags 2
    cmp w0, w1, sxtb #1
    flags 0
    cmp x0, w1, sxtb #1
    flags 0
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
