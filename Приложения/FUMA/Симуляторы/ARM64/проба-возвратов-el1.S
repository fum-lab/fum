// Проверяет переходы EL1 → EL0 и восстановление NZCV через SPSR_EL1.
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
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, stack
    mov sp, x0
    mov x0, #0x135
    msr APIAKeyLo_EL1, x0
    mov x0, #0x246
    msr APIAKeyHi_EL1, x0
    mov x0, #0x357
    msr APIBKeyLo_EL1, x0
    mov x0, #0x468
    msr APIBKeyHi_EL1, x0
    mrs x0, SCTLR_EL1
    orr x0, x0, #0xc0000000
    msr SCTLR_EL1, x0
    isb
    mov x20, #0
    mov x21, #0

.macro prepare_return target, flags
    adr x0, \target
    mov x12, #\flags
    orr x1, x12, #0x3c0
    msr SPSR_EL1, x1
.endm

.macro sign_elr key
    mov x2, x0
    paci\key x0, sp
    eor x2, x2, x0
    orr x21, x21, x2
.endm

    prepare_return first, 0xa0000000
    msr ELR_EL1, x0
    eret
    b halt
return_ia:
    prepare_return second, 0x50000000
    sign_elr a
    msr ELR_EL1, x0
    eretaa
    b halt
return_ib:
    prepare_return third, 0x30000000
    sign_elr b
    msr ELR_EL1, x0
    eretab
    b halt

first:
    svc #1
first_end:
    b halt
second:
    svc #2
second_end:
    b halt
third:
    svc #3
third_end:
    b halt

trap:
    mrs x0, ESR_EL1
    lsr x1, x0, #26
    cmp x1, #21
    b.ne halt
    and x0, x0, #0xffff
    add x20, x20, #1
    cmp x0, x20
    b.ne halt
    mrs x1, SPSR_EL1
    tst x1, #0x1f
    b.ne halt
    and x1, x1, #0xf0000000
#if FUMA_REGISTER_EXPECTED_EC != 21
    eor x12, x12, #0x10000000
#endif
    cmp x1, x12
    b.ne halt
    mrs x0, ELR_EL1
    cmp x20, #1
    b.eq check_first
    cmp x20, #2
    b.eq check_second
    cmp x20, #3
    b.ne halt
    adr x1, third_end
    cmp x0, x1
    b.ne halt
    cbz x21, halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
check_first:
    adr x1, first_end
    cmp x0, x1
    b.ne halt
    b return_ia
check_second:
    adr x1, second_end
    cmp x0, x1
    b.ne halt
    b return_ib
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
.balign 16
stack:
end:
