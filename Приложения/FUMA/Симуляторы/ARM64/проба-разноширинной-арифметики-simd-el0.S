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



first_access:
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
#ifdef FUMA_BAD_SIMD_DIFF
    .inst 0x2e7c03be
#else
    .inst 0x0e7c03be
#endif
    umov x2, v30.d[0]
    ldr x3, =0x800000000
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x1600000012
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c13be
    umov x2, v30.d[0]
    ldr x3, =0x1000471234569
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x12345685fffe000b
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c23be
    umov x2, v30.d[0]
    ldr x3, =0xfffffffefffffffc
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xfffffffcfffffffc
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c33be
    umov x2, v30.d[0]
    ldr x3, =0xfffa71234565
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x1234566bfffdfff5
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, wide_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c43be
    umov x2, v30.d[0]
    ldr x3, =0x5555fffc00017123
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x0
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c53be
    umov x2, v30.d[0]
    ldr x3, =0x300000005
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x500000005
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, wide_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c63be
    umov x2, v30.d[0]
    ldr x3, =0xcf12000000007122
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x0
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c73be
    umov x2, v30.d[0]
    ldr x3, =0x200000004
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x400000004
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c83be
    umov x2, v30.d[0]
    ldr x3, =0x10fffffffd
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x760000004e
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7c93be
    umov x2, v30.d[0]
    ldr x3, =0x1ffffffff9
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xeb0000009b
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7ca3be
    umov x2, v30.d[0]
    ldr x3, =0xfffffff200000005
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xffffff8cffffffb4
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7cb3be
    umov x2, v30.d[0]
    ldr x3, =0xffffffe300000009
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xffffff17ffffff67
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7cc3be
    umov x2, v30.d[0]
    ldr x3, =0xffffffffc
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x750000004d
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e7cd3be
    umov x2, v30.d[0]
    ldr x3, =0x1efffffff8
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xea0000009a
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, poly_a
    ldr q29, [x0]
    adr x0, poly_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x0e3ce3be
    umov x2, v30.d[0]
    ldr x3, =0x18000f00080003
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x50003f0030001b
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c03be
    umov x2, v30.d[0]
    ldr x3, =0x800010000
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x1600000012
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c13be
    umov x2, v30.d[0]
    ldr x3, =0x1000471234569
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x12345685fffe000b
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c23be
    umov x2, v30.d[0]
    ldr x3, =0xfffffffe0000fffc
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xfffffffcfffffffc
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c33be
    umov x2, v30.d[0]
    ldr x3, =0xfffa71234565
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x1234566bfffdfff5
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, wide_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c43be
    umov x2, v30.d[0]
    ldr x3, =0x5556fffc00017124
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x0
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c53be
    umov x2, v30.d[0]
    ldr x3, =0x30000fffd
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x500000005
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, wide_a
    ldr q29, [x0]
    adr x0, wide_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c63be
    umov x2, v30.d[0]
    ldr x3, =0xcf13000000017123
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x0
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c73be
    umov x2, v30.d[0]
    ldr x3, =0x20000fffc
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x400000004
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7c83be
    umov x2, v30.d[0]
    ldr x3, =0x100001fffd
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x760000004e
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7ca3be
    umov x2, v30.d[0]
    ldr x3, =0xfffffff2fffe0005
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0xffffff8cffffffb4
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    adr x0, narrow_a
    ldr q29, [x0]
    adr x0, narrow_b
    ldr q28, [x0]
    movi v30.4s, #1
    msr FPSR, xzr
    .inst 0x2e7cc3be
    umov x2, v30.d[0]
    ldr x3, =0xf0001fffc
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =0x750000004d
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    cbnz x2, halt
    movi v29.8h, #0x80, lsl #8
    movi v28.8h, #0x80, lsl #8
    msr FPSR, xzr
    .inst 0x0e7cd3be
    ldr x3, =0x7fffffff7fffffff
    umov x2, v30.d[0]
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    cmp x2, x3
    b.ne halt
    mrs x2, FPSR
    mov x3, #0x08000000
    cmp x2, x3
    b.ne halt
    b report
    .ltorg
    .balign 16
narrow_a: .hword 65534,3,7,9, 0,0,0,0
narrow_b: .hword 2,5,11,13, 0,0,0,0
wide_a: .word 1898136935,65535,4294836224,305419896
wide_b: .word 40960,2,4294836224,1126270821
poly_a: .byte 1,2,3,4,5,6,7,8,0,0,0,0,0,0,0,0
poly_b: .byte 3,4,5,6,7,8,9,10,0,0,0,0,0,0,0,0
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
