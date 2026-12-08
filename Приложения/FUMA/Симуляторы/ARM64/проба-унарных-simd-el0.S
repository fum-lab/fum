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
.macro verify op, width, left_lo, left_hi, result_lo, result_hi
    ldr x8, =0xa5a5a5a5a5a5a5a5
    ins v0.d[0], x8
    ins v0.d[1], x8
    ldr x8, =\left_lo
    ins v1.d[0], x8
    ldr x8, =\left_hi
    ins v1.d[1], x8
    msr FPSR, xzr
    \op v0.\width, v1.\width
    umov x8, v0.d[0]
    ldr x9, =\result_lo
    cmp x8, x9
    b.ne halt
    umov x8, v0.d[1]
    ldr x9, =\result_hi
    cmp x8, x9
    b.ne halt
    mrs x8, FPSR
    cbnz x8, halt
.endm

first_access:
#ifdef FUMA_BAD_SIMD_UNARY
    verify rev64, 8b, 0x201aa557f80ff00, 0x0, 0xff807f55aa0103, 0x0
#else
    verify rev64, 8b, 0x201aa557f80ff00, 0x0, 0xff807f55aa0102, 0x0
#endif
    verify rev64, 8b, 0x80ff65347f810302, 0x0, 0x203817f3465ff80, 0x0
    verify rev64, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0xff807f55aa0102, 0x123456789abcdef0
    verify rev64, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x203817f3465ff80, 0xb77b611604081122
    verify rev64, 4h, 0x7fff8000ffff0000, 0x0, 0xffff80007fff, 0x0
    verify rev64, 4h, 0x7f008100030002, 0x0, 0x200030081007f, 0x0
    verify rev64, 8h, 0x7fff8000ffff0000, 0x2000100aa0055, 0xffff80007fff, 0x5500aa00010002
    verify rev64, 8h, 0x7f008100030002, 0x8000ff87651234, 0x200030081007f, 0x1234876500ff0080
    verify rev64, 2s, 0xffffffff00000000, 0x0, 0xffffffff, 0x0
    verify rev64, 2s, 0x300000002, 0x0, 0x200000003, 0x0
    verify rev64, 4s, 0xffffffff00000000, 0x7fffffff80000000, 0xffffffff, 0x800000007fffffff
    verify rev64, 4s, 0x300000002, 0x7f00000081, 0x200000003, 0x810000007f
    verify rev32, 8b, 0x201aa557f80ff00, 0x0, 0x55aa010200ff807f, 0x0
    verify rev32, 8b, 0x80ff65347f810302, 0x0, 0x3465ff800203817f, 0x0
    verify rev32, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0x55aa010200ff807f, 0x9abcdef012345678
    verify rev32, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x3465ff800203817f, 0x4081122b77b6116
    verify rev32, 4h, 0x7fff8000ffff0000, 0x0, 0x80007fff0000ffff, 0x0
    verify rev32, 4h, 0x7f008100030002, 0x0, 0x81007f00020003, 0x0
    verify rev32, 8h, 0x7fff8000ffff0000, 0x2000100aa0055, 0x80007fff0000ffff, 0x10002005500aa
    verify rev32, 8h, 0x7f008100030002, 0x8000ff87651234, 0x81007f00020003, 0xff008012348765
    b 1f
    .ltorg
1:
    verify rev16, 8b, 0x201aa557f80ff00, 0x0, 0x10255aa807f00ff, 0x0
    verify rev16, 8b, 0x80ff65347f810302, 0x0, 0xff803465817f0203, 0x0
    verify rev16, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0x10255aa807f00ff, 0xdef09abc56781234
    verify rev16, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0xff803465817f0203, 0x112204086116b77b
    verify cnt, 8b, 0x201aa557f80ff00, 0x0, 0x101040407010800, 0x0
    verify cnt, 8b, 0x80ff65347f810302, 0x0, 0x108040307020201, 0x0
    verify cnt, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0x101040407010800, 0x406050404040302
    verify cnt, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x108040307020201, 0x202010103030606
    verify rbit, 8b, 0x201aa557f80ff00, 0x0, 0x408055aafe01ff00, 0x0
    verify rbit, 8b, 0x80ff65347f810302, 0x0, 0x1ffa62cfe81c040, 0x0
    verify rbit, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0x408055aafe01ff00, 0xf7b3d591e6a2c48
    verify rbit, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x1ffa62cfe81c040, 0x448810206886deed
    verify mvn, 8b, 0x201aa557f80ff00, 0x0, 0xfdfe55aa807f00ff, 0x0
    verify mvn, 8b, 0x80ff65347f810302, 0x0, 0x7f009acb807efcfd, 0x0
    verify mvn, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0xfdfe55aa807f00ff, 0xf21436587a9cbed
    verify mvn, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x7f009acb807efcfd, 0xddeef7fbe99e8448
    verify cls, 8b, 0x201aa557f80ff00, 0x0, 0x506000000000707, 0x0
    verify cls, 8b, 0x80ff65347f810302, 0x0, 0x7000100000505, 0x0
    verify cls, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0x506000000000707, 0x301000000000102
    verify cls, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x7000100000505, 0x102030402000000
    b 1f
    .ltorg
1:
    verify cls, 4h, 0x7fff8000ffff0000, 0x0, 0xf000f, 0x0
    verify cls, 4h, 0x7f008100030002, 0x0, 0x80007000d000d, 0x0
    verify cls, 8h, 0x7fff8000ffff0000, 0x2000100aa0055, 0xf000f, 0xd000e00070008
    verify cls, 8h, 0x7f008100030002, 0x8000ff87651234, 0x80007000d000d, 0x7000700000002
    verify cls, 2s, 0xffffffff00000000, 0x0, 0x1f0000001f, 0x0
    verify cls, 2s, 0x300000002, 0x0, 0x1d0000001d, 0x0
    verify cls, 4s, 0xffffffff00000000, 0x7fffffff80000000, 0x1f0000001f, 0x0
    verify cls, 4s, 0x300000002, 0x7f00000081, 0x1d0000001d, 0x1800000017
    verify clz, 8b, 0x201aa557f80ff00, 0x0, 0x607000101000008, 0x0
    verify clz, 8b, 0x80ff65347f810302, 0x0, 0x10201000606, 0x0
    verify clz, 16b, 0x201aa557f80ff00, 0xf0debc9a78563412, 0x607000101000008, 0x1010203
    verify clz, 16b, 0x80ff65347f810302, 0x2211080416617bb7, 0x10201000606, 0x203040503010100
    verify clz, 4h, 0x7fff8000ffff0000, 0x0, 0x1000000000010, 0x0
    verify clz, 4h, 0x7f008100030002, 0x0, 0x90008000e000e, 0x0
    verify clz, 8h, 0x7fff8000ffff0000, 0x2000100aa0055, 0x1000000000010, 0xe000f00080009
    verify clz, 8h, 0x7f008100030002, 0x8000ff87651234, 0x90008000e000e, 0x8000800000003
    verify clz, 2s, 0xffffffff00000000, 0x0, 0x20, 0x0
    verify clz, 2s, 0x300000002, 0x0, 0x1e0000001e, 0x0
    verify clz, 4s, 0xffffffff00000000, 0x7fffffff80000000, 0x20, 0x100000000
    verify clz, 4s, 0x300000002, 0x7f00000081, 0x1e0000001e, 0x1900000018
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
end:
