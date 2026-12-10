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

.macro timer ctl,cval,tval,count,index
    mrs x12, \ctl
    mrs x13, \cval
    mov x14, #2
    msr \ctl, x14
    isb
    mrs x15, \ctl
    and x15, x15, #3
    cmp x15, x14
    b.ne halt
    msr \cval, xzr
    isb
    mrs x15, \cval
    cbnz x15, halt
    mrs x16, \count
    mov x14, #0x100000
    msr \tval, x14
    isb
    mrs x15, \cval
    mrs x17, \count
    add x16, x16, x14
    add x17, x17, x14
    cmp x15, x16
    .if FUMA_CONTROL == \index
        b.hs halt
    .else
        b.lo halt
    .endif
    cmp x15, x17
    b.hi halt
    msr \cval, x13
    msr \ctl, x12
    isb
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    mrs x0, CNTFRQ_EL0
    .if FUMA_CONTROL == 1
        cbnz x0, halt
    .else
        cbz x0, halt
    .endif
    mrs x0, CNTPCT_EL0
    mrs x1, CNTPCT_EL0
    cmp x1, x0
    b.lo halt
    mrs x0, CNTVCT_EL0
    mrs x1, CNTVCT_EL0
    cmp x1, x0
    b.lo halt
    mrs x0, CTR_EL0
    cbz x0, halt
    timer CNTP_CTL_EL0,CNTP_CVAL_EL0,CNTP_TVAL_EL0,CNTPCT_EL0,2
    timer CNTV_CTL_EL0,CNTV_CVAL_EL0,CNTV_TVAL_EL0,CNTVCT_EL0,3
    msr DAIFClr, #2
    mrs x0, DAIF
    tbnz x0, #7, halt
    msr DAIFSet, #2
    mrs x0, DAIF
.if FUMA_CONTROL == 4
    tbnz x0, #7, halt
.else
    tbz x0, #7, halt
.endif
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 4096
end:
