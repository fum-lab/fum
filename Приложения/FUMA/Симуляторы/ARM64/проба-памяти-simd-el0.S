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



.macro address mode
    mov x11, x10
    .ifc \mode,post
        add x11, x10, #16
    .endif
    .ifc \mode,unscaled
        add x11, x10, #17
    .endif
.endm
.macro memory op, kind, mode
    .ifc \mode,pos
        \op \kind\()0, [x11,#16]
    .endif
    .ifc \mode,pre
        \op \kind\()0, [x11,#16]!
    .endif
    .ifc \mode,post
        \op \kind\()0, [x11],#16
    .endif
    .ifc \mode,unscaled
        \op \kind\()0, [x11,#-1]
    .endif
    .ifc \mode,reg
        \op \kind\()0, [x11,x12]
    .endif
.endm
.macro check_address mode
    .ifc \mode,pre
        add x9, x10, #16
    .endif
    .ifc \mode,post
        add x9, x10, #32
    .endif
    .ifc \mode,unscaled
        add x9, x10, #17
    .endif
    .ifc \mode,pos
        mov x9, x10
    .endif
    .ifc \mode,reg
        mov x9, x10
    .endif
    cmp x11, x9
    b.ne halt
.endm
.macro verify store, load, kind, mode, low, high
    stp xzr, xzr, [x10]
    stp xzr, xzr, [x10,#16]
    stp xzr, xzr, [x10,#32]
    ins v0.d[0], x13
    ins v0.d[1], x14
    address \mode
#ifdef FUMA_BAD_SIMD_MEMORY
    .ifc \kind, b
        memory \store, h, \mode
    .else
        memory \store, \kind, \mode
    .endif
#else
    memory \store, \kind, \mode
#endif
    check_address \mode
    ldp x8, x9, [x10,#16]
    ldr x15, =\low
    cmp x8, x15
    b.ne halt
    ldr x16, =\high
    cmp x9, x16
    b.ne halt
    ldp x8, x9, [x10]
    orr x8, x8, x9
    cbnz x8, halt
    ldp x8, x9, [x10,#32]
    orr x8, x8, x9
    cbnz x8, halt
    ins v0.d[0], x14
    ins v0.d[1], x13
    address \mode
    memory \load, \kind, \mode
    check_address \mode
    umov x8, v0.d[0]
    cmp x8, x15
    b.ne halt
    umov x9, v0.d[1]
    cmp x9, x16
    b.ne halt
.endm
first_access:
    adr x10, data
    mov x12, #16
    ldr x13, =0xf1e2d3c4b5a69788
    ldr x14, =0x1020304050607080
    verify str, ldr, b, pos, 0x88, 0x0
    verify str, ldr, h, pos, 0x9788, 0x0
    verify str, ldr, s, pos, 0xb5a69788, 0x0
    verify str, ldr, d, pos, 0xf1e2d3c4b5a69788, 0x0
    verify str, ldr, q, pos, 0xf1e2d3c4b5a69788, 0x1020304050607080
    b 1f
    .ltorg
1:
    verify str, ldr, b, pre, 0x88, 0x0
    verify str, ldr, h, pre, 0x9788, 0x0
    verify str, ldr, s, pre, 0xb5a69788, 0x0
    verify str, ldr, d, pre, 0xf1e2d3c4b5a69788, 0x0
    verify str, ldr, q, pre, 0xf1e2d3c4b5a69788, 0x1020304050607080
    b 1f
    .ltorg
1:
    verify str, ldr, b, post, 0x88, 0x0
    verify str, ldr, h, post, 0x9788, 0x0
    verify str, ldr, s, post, 0xb5a69788, 0x0
    verify str, ldr, d, post, 0xf1e2d3c4b5a69788, 0x0
    verify str, ldr, q, post, 0xf1e2d3c4b5a69788, 0x1020304050607080
    b 1f
    .ltorg
1:
    verify stur, ldur, b, unscaled, 0x88, 0x0
    verify stur, ldur, h, unscaled, 0x9788, 0x0
    verify stur, ldur, s, unscaled, 0xb5a69788, 0x0
    verify stur, ldur, d, unscaled, 0xf1e2d3c4b5a69788, 0x0
    verify stur, ldur, q, unscaled, 0xf1e2d3c4b5a69788, 0x1020304050607080
    b 1f
    .ltorg
1:
    verify str, ldr, b, reg, 0x88, 0x0
    verify str, ldr, h, reg, 0x9788, 0x0
    verify str, ldr, s, reg, 0xb5a69788, 0x0
    verify str, ldr, d, reg, 0xf1e2d3c4b5a69788, 0x0
    verify str, ldr, q, reg, 0xf1e2d3c4b5a69788, 0x1020304050607080
    b 1f
    .ltorg
1:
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
