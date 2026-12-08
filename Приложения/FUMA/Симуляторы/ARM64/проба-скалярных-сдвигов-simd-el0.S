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



.macro verify word, expected
    ldr x2, =0x8123456789abcdef
    fmov d29, x2
    ldr x2, =0x76543210fedcba99
    fmov d30, x2
    msr FPSR, xzr
    .inst \word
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
#ifdef FUMA_BAD_SIMD_SCALAR_SHIFT
    verify 0x7f7f07be, 0xc091a2b3c4d5e6f7
#else
    verify 0x5f7f07be, 0xc091a2b3c4d5e6f7
#endif
    verify 0x5f7907be, 0xff02468acf13579b
    verify 0x5f4007be, 0xffffffffffffffff
    verify 0x5f7f17be, 0x36e5d4c4c3b2a190
    verify 0x5f7917be, 0x7556789bcdf01234
    verify 0x5f4017be, 0x76543210fedcba98
    verify 0x5f7f27be, 0xc091a2b3c4d5e6f8
    verify 0x5f7927be, 0xff02468acf13579c
    verify 0x5f4027be, 0x0
    verify 0x5f7f37be, 0x36e5d4c4c3b2a191
    verify 0x5f7937be, 0x7556789bcdf01235
    verify 0x5f4037be, 0x76543210fedcba99
    verify 0x5f4057be, 0x8123456789abcdef
    verify 0x5f4757be, 0x91a2b3c4d5e6f780
    verify 0x5f7f57be, 0x8000000000000000
    verify 0x7f7f07be, 0x4091a2b3c4d5e6f7
    verify 0x7f7907be, 0x102468acf13579b
    verify 0x7f4007be, 0x0
    verify 0x7f7f17be, 0xb6e5d4c4c3b2a190
    verify 0x7f7917be, 0x7756789bcdf01234
    verify 0x7f4017be, 0x76543210fedcba99
    verify 0x7f7f27be, 0x4091a2b3c4d5e6f8
    verify 0x7f7927be, 0x102468acf13579c
    verify 0x7f4027be, 0x1
    verify 0x7f7f37be, 0xb6e5d4c4c3b2a191
    verify 0x7f7937be, 0x7756789bcdf01235
    verify 0x7f4037be, 0x76543210fedcba9a
    verify 0x7f7f47be, 0x4091a2b3c4d5e6f7
    verify 0x7f7947be, 0x7702468acf13579b
    verify 0x7f4047be, 0x76543210fedcba99
    verify 0x7f4057be, 0x8123456789abcdef
    verify 0x7f4757be, 0x91a2b3c4d5e6f799
    verify 0x7f7f57be, 0xf6543210fedcba99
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
