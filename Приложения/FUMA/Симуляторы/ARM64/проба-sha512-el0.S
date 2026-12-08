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



.arch armv8.4-a+sha3
.macro load dest, low, high
    ldr x2, =\low
    fmov d\dest, x2
    ldr x2, =\high
    ins v\dest\().d[1], x2
.endm
.macro check low, high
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
    msr FPSR, xzr
    load 29, 0x23456789abcdef01, 0xdeadbeef12345678
    load 28, 0x8000000000000001, 0xfeedcafe98765432
    load 30, 0x5a5a123456789abc, 0x1234fedcba985a5a
#ifdef FUMA_BAD_SHA512_HALF
    sha512h2 q30, q29, v28.2d
#else
    sha512h q30, q29, v28.2d
#endif
    check 0x9dc202404e7e509f, 0xef05f48c851751c3
    load 30, 0x5a5a123456789abc, 0x1234fedcba985a5a
    sha512h2 q30, q29, v28.2d
    check 0xdeb7cdc1f49f21d6, 0xb47a417da5dc9e5b
    load 30, 0x5a5a123456789abc, 0x1234fedcba985a5a
    sha512su0 v30.2d, v29.2d
    check 0xad8634a18efc207f, 0xa2fc7b4909b2fc0b
    load 30, 0x5a5a123456789abc, 0x1234fedcba985a5a
    sha512su1 v30.2d, v29.2d, v28.2d
    check 0x81a01ff02aaa1589, 0x8dfb2431ed462f65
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
