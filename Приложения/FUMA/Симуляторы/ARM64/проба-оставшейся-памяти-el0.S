// Гость сверяет результат двух кодировок BFC на EL0.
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
#if defined(FUMA_PAC_BRANCH_EL0) || defined(FUMA_PAUTH_DATA_EL0)
    mov x0, #0x135
    msr APIAKeyLo_EL1, x0
    mov x0, #0x246
    msr APIAKeyHi_EL1, x0
    mov x0, #0x357
    msr APIBKeyLo_EL1, x0
    mov x0, #0x468
    msr APIBKeyHi_EL1, x0
#if defined(FUMA_PAUTH_DATA_EL0)
    mov x0, #0x579
    msr APDAKeyLo_EL1, x0
    mov x0, #0x68a
    msr APDAKeyHi_EL1, x0
    mov x0, #0x79b
    msr APDBKeyLo_EL1, x0
    mov x0, #0x8ac
    msr APDBKeyHi_EL1, x0
    mov x0, #0x9bd
    msr APGAKeyLo_EL1, x0
    mov x0, #0xace
    msr APGAKeyHi_EL1, x0
    adr x0, image
    msr SP_EL0, x0
#endif
    mrs x0, SCTLR_EL1
    orr x0, x0, #0xc0000000
#if defined(FUMA_PAUTH_DATA_EL0)
    orr x0, x0, #0x08000000
    orr x0, x0, #0x00002000
#endif
    msr SCTLR_EL1, x0
    isb
#endif
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret
.macro verify word, sign, offset, writeback
    adr x3, payload
    sub x3, x3, #(\offset)
    \sign x3
    mov x5, x3
    .inst \word
    ldr x4, =0x1122334455667788
    cmp x30, x4
    b.ne halt
    .if \writeback
        adr x5, payload
    .endif
    cmp x3, x5
    b.ne halt
.endm
.macro verify_literal reg, lo, hi
    umov x2, v30.d[0]
    ldr x3, =\lo
    cmp x2, x3
    b.ne halt
    umov x2, v30.d[1]
    ldr x3, =\hi
    cmp x2, x3
    b.ne halt
.endm
.macro literal reg, positive, negative, lo, hi
    movi v30.16b, #255
    .balign 16
    .inst \positive
    b 2f
    .space 8
1:  .quad 0x8877665544332211, 0x1020304050607080
2:  verify_literal \reg, \lo, \hi
    movi v30.16b, #255
    b 4f
    .balign 16
3:  .quad 0x8877665544332211, 0x1020304050607080
4:  .inst \negative
    verify_literal \reg, \lo, \hi
.endm
first_access:
    literal s, 0x1c00009e, 0x1cffff9e, 0x44332211, 0
    literal d, 0x5c00009e, 0x5cffff9e, 0x8877665544332211, 0
#ifdef FUMA_BAD_MEMORY_OFFSET
    literal q, 0x9cffff9e, 0x9cffff9e, 0x8877665544332211, 0x1020304050607080
#else
    literal q, 0x9c00009e, 0x9cffff9e, 0x8877665544332211, 0x1020304050607080
#endif
    .inst 0xd8000080
    .inst 0xd8ffff80
    b ordered_access
    .ltorg
.macro verify_ordered word, expected
    mov x30, #-1
    .inst \word
    ldr x4, =\expected
    cmp x30, x4
    b.ne halt
    adr x4, ordered_payload
    cmp x3, x4
    b.ne halt
.endm
ordered_access:
    adr x3, ordered_payload
#ifdef FUMA_BAD_MEMORY_WIDTH
    verify_ordered 0x78bfc07e, 0x88
#else
    verify_ordered 0x38bfc07e, 0x88
#endif
    verify_ordered 0x78bfc07e, 0x7788
    verify_ordered 0xb8bfc07e, 0x55667788
    verify_ordered 0xf8bfc07e, 0x1122334455667788
    .inst 0xf89f0060
    .inst 0xf9800860
    adr x4, ordered_payload
    cmp x3, x4
    b.ne halt
    ldr x4, [x3]
    ldr x5, =0x1122334455667788
    cmp x4, x5
    b.ne halt
    b pac_access
    .ltorg
    .balign 16
    .space 16
ordered_payload:
    .quad 0x1122334455667788, 0
    .space 16
.macro verify_pac word, sign, offset, writeback
    adr x3, pac_payload
    sub x3, x3, #(\offset)
    \sign x3
    mov x5, x3
    .inst \word
    ldr x4, =0x1122334455667788
    cmp x30, x4
    b.ne halt
    .if \writeback
        adr x5, pac_payload
    .endif
    cmp x3, x5
    b.ne halt
.endm
pac_access:
#ifdef FUMA_BAD_MEMORY_KEY
    verify_pac 0xf820247e, pacdzb, 16, 0
#else
    verify_pac 0xf820247e, pacdza, 16, 0
#endif
    verify_pac 0xf8202c7e, pacdza, 16, 1
    verify_pac 0xf8ffe47e, pacdzb, -16, 0
    verify_pac 0xf8ffec7e, pacdzb, -16, 1
    b report
    .ltorg
    .balign 16
pac_payload:
    .quad 0x1122334455667788, 0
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
