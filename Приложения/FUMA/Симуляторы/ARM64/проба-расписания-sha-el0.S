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



.arch armv8.4-a+sha2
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
    load 29, 0x3141592687654321, 0xfedcba98feedcafe
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha1h s30, s29
    check 0x61d950c8, 0
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha1su1 v30.4s, v29.4s
    check 0x4080e82246ea1ebc, 0xad945df8fdb97532
    load 30, 0xdeadbeef12345678, 0x1020304080000001
#ifdef FUMA_BAD_SHA_SCHEDULE
    sha1su1 v30.4s, v29.4s
#else
    sha256su0 v30.4s, v29.4s
#endif
    check 0xf1ae1eefbe077183, 0x134a337b0e344261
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
