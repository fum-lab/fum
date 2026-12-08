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



.macro verify word, arrangement, low, high
    movi v30.\arrangement, #7
    msr FPSR, xzr
    .inst \word
    umov x2, v30.d[0]
    ldr x3, =\low
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =\high
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
.endm
first_access:
    adr x0, values
    ldr q29, [x0]
    adr x0, selected
    ldr q12, [x0]
#ifdef FUMA_BAD_SIMD_ELEMENT
    verify 0xf6c23be, 4s, 0xefffc007e0004007, 0x1fffc00710004007
#else
    verify 0x0f7c23be, 4s, 0xefffc007e0004007, 0x1fffc00710004007
#endif
    verify 0x0f7c33be, 4s, 0xdfff8007c0008007, 0x3fff800720008007
    verify 0x0f7c63be, 4s, 0x100040071fffc007, 0xe0004007efffc007
    verify 0x0f7c73be, 4s, 0x200080073fff8007, 0xc0008007dfff8007
    verify 0x4f7c83be, 8h, 0xc0004000c0004000, 0x80004000c0004000
    verify 0x0f7ca3be, 4s, 0xefffc000e0004000, 0x1fffc00010004000
    verify 0x0f7cb3be, 4s, 0xdfff8000c0008000, 0x3fff800020008000
    verify 0x4f7cc3be, 8h, 0x3fff2000dfffc000, 0xefff1000fff70006
    verify 0x4f7cd3be, 8h, 0x40002001e000c001, 0xefff1001fff80007
    verify 0x6f7c03be, 8h, 0xc0074007c0074007, 0x80074007c0074007
    verify 0x2f7c23be, 4s, 0x2fffc00720004007, 0x1fffc00710004007
    verify 0x6f7c43be, 8h, 0x4007c0074007c007, 0x8007c0074007c007
    verify 0x2f7c63be, 4s, 0xd0004007dfffc007, 0xe0004007efffc007
    verify 0x2f7ca3be, 4s, 0x2fffc00020004000, 0x1fffc00010004000
    verify 0x6f7cd3be, 8h, 0x40072008e007c008, 0xf0061008ffff000e
    verify 0x6f7cf3be, 8h, 0xc008e00720084007, 0x1008f00700100001
    b report
    .ltorg
    .balign 16
values: .hword -32767,-16385,16385,32767,13,-17,8193,-8194
selected: .hword 1,3,7,16384,-1,-3,-7,-16384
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
