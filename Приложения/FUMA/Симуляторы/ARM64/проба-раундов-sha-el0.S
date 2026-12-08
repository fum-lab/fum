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
    load 28, 0xa54ff53abb67ae85, 0x1f83d9ab510e527f
    load 30, 0xdeadbeef12345678, 0x1020304080000001
#ifdef FUMA_BAD_SHA_ROUND
    sha1p q30, s29, v28.4s
#else
    sha1c q30, s29, v28.4s
#endif
    check 0x18cb9ca876a87373, 0x4255f02a1ca22035
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha1p q30, s29, v28.4s
    check 0xecfacab55d55ac80, 0xb5f953d585ee5285
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha1m q30, s29, v28.4s
    check 0xb88ee3096f99473b, 0x465dfc3a9da3a235
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha1su0 v30.4s, v29.4s, v28.4s
    check 0x6bc27b952953f8fc, 0x3ee2b0cd566b115f
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha256h q30, q29, v28.4s
    check 0xb53f1fc42933e460, 0x7cd3975fa38d41a3
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha256h2 q30, q29, v28.4s
    check 0xce46284d6c9ce56c, 0x91ea5ba085dbfb15
    load 30, 0xdeadbeef12345678, 0x1020304080000001
    sha256su1 v30.4s, v29.4s, v28.4s
    check 0x758296b426d9b0d0, 0xe519b3996d585c74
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
