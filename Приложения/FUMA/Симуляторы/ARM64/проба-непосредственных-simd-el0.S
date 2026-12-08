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



.macro verify word, init, lo, hi
    movi v30.16b, #\init
    .inst \word
    umov x2, v30.d[0]
    ldr x3, =\lo
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =\hi
    cmp x2, x3
    b.ne halt
.endm
first_access:
#ifdef FUMA_BAD_SIMD_IMMEDIATE
    verify 0x4f00065e, 255, 0x0000120000001200, 0x0000120000001200
#else
    verify 0x4f00265e, 255, 0x0000120000001200, 0x0000120000001200
#endif
    verify 0x4f00365e, 1,   0x0101130101011301, 0x0101130101011301
    verify 0x4f01a69e, 255, 0x3400340034003400, 0x3400340034003400
    verify 0x4f01b69e, 1,   0x3501350135013501, 0x3501350135013501
    verify 0x4f02c6de, 255, 0x000056ff000056ff, 0x000056ff000056ff
    verify 0x4f03e71e, 255, 0x7878787878787878, 0x7878787878787878
    verify 0x4f03f71e, 255, 0x3fc000003fc00000, 0x3fc000003fc00000
    verify 0x4f03ff1e, 255, 0x3e003e003e003e00, 0x3e003e003e003e00
    verify 0x6f00265e, 0,   0xffffedffffffedff, 0xffffedffffffedff
    verify 0x6f00365e, 255, 0xffffedffffffedff, 0xffffedffffffedff
    verify 0x6f01a69e, 0,   0xcbffcbffcbffcbff, 0xcbffcbffcbffcbff
    verify 0x6f01b69e, 255, 0xcbffcbffcbffcbff, 0xcbffcbffcbffcbff
    verify 0x6f02c6de, 0,   0xffffa900ffffa900, 0xffffa900ffffa900
    verify 0x2f05e55e, 255, 0xff00ff00ff00ff00, 0x0
    verify 0x6f05e55e, 255, 0xff00ff00ff00ff00, 0xff00ff00ff00ff00
    verify 0x6f03f71e, 255, 0x3ff8000000000000, 0x3ff8000000000000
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
