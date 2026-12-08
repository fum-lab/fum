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
.macro verify op, width, count, index_lo, index_hi, result_lo, result_hi
    ldr x8, =0x9897969594939291
    ins v2.d[0], x8
    ldr x8, =0xa09f9e9d9c9b9a99
    ins v2.d[1], x8
    ldr x8, =\index_lo
    ins v3.d[0], x8
    ldr x8, =\index_hi
    ins v3.d[1], x8
    .if \count == 1
        \op v2.\width, {v30.16b}, v3.\width
    .elseif \count == 2
        \op v2.\width, {v30.16b, v31.16b}, v3.\width
    .elseif \count == 3
        \op v2.\width, {v30.16b, v31.16b, v0.16b}, v3.\width
    .else
        \op v2.\width, {v30.16b, v31.16b, v0.16b, v1.16b}, v3.\width
    .endif
    umov x8, v2.d[0]
    ldr x9, =\result_lo
    cmp x8, x9
    b.ne halt
    umov x8, v2.d[1]
    ldr x9, =\result_hi
    cmp x8, x9
    b.ne halt
.endm

first_access:
    ldr x8, =0xe09d5a17d4914e0b
    ins v30.d[0], x8
    ldr x8, =0xf8b5722feca96623
    ins v30.d[1], x8
    ldr x8, =0x10cd8a4704c17e3b
    ins v31.d[0], x8
    ldr x8, =0x28e5a25f1cd99653
    ins v31.d[1], x8
    ldr x8, =0x40fdba7734f1ae6b
    ins v0.d[0], x8
    ldr x8, =0x5815d28f4c09c683
    ins v0.d[1], x8
    ldr x8, =0x702deaa76421de9b
    ins v1.d[0], x8
    ldr x8, =0x884502bf7c39f6b3
    ins v1.d[1], x8
#ifdef FUMA_BAD_SIMD_TABLE
    verify tbl, 8b, 1, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f9, 0x0
#else
    verify tbl, 8b, 1, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
#endif
    verify tbl, 8b, 1, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbl, 8b, 1, 0x7f800f00fffe1110, 0x0, 0xf80b00000000, 0x0
    verify tbl, 16b, 1, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbl, 16b, 1, 0x7f800f00fffe1110, 0xffffffffffffffff, 0xf80b00000000, 0x0
    verify tbl, 8b, 2, 0x18191a1b1c1d1e1f, 0x0, 0x5396d91c5fa2e528, 0x0
    verify tbl, 8b, 2, 0x1011121314151617, 0x0, 0x3b7ec104478acd10, 0x0
    verify tbl, 8b, 2, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbl, 8b, 2, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbl, 8b, 2, 0x7f801f00fffe2120, 0x0, 0x280b00000000, 0x0
    verify tbl, 16b, 2, 0x18191a1b1c1d1e1f, 0x1011121314151617, 0x5396d91c5fa2e528, 0x3b7ec104478acd10
    verify tbl, 16b, 2, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbl, 16b, 2, 0x7f801f00fffe2120, 0xffffffffffffffff, 0x280b00000000, 0x0
    verify tbl, 8b, 3, 0x28292a2b2c2d2e2f, 0x0, 0x83c6094c8fd21558, 0x0
    verify tbl, 8b, 3, 0x2021222324252627, 0x0, 0x6baef13477bafd40, 0x0
    verify tbl, 8b, 3, 0x18191a1b1c1d1e1f, 0x0, 0x5396d91c5fa2e528, 0x0
    verify tbl, 8b, 3, 0x1011121314151617, 0x0, 0x3b7ec104478acd10, 0x0
    verify tbl, 8b, 3, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbl, 8b, 3, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbl, 8b, 3, 0x7f802f00fffe3130, 0x0, 0x580b00000000, 0x0
    b 1f
    .ltorg
1:
    verify tbl, 16b, 3, 0x28292a2b2c2d2e2f, 0x2021222324252627, 0x83c6094c8fd21558, 0x6baef13477bafd40
    verify tbl, 16b, 3, 0x18191a1b1c1d1e1f, 0x1011121314151617, 0x5396d91c5fa2e528, 0x3b7ec104478acd10
    verify tbl, 16b, 3, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbl, 16b, 3, 0x7f802f00fffe3130, 0xffffffffffffffff, 0x580b00000000, 0x0
    verify tbl, 8b, 4, 0x38393a3b3c3d3e3f, 0x0, 0xb3f6397cbf024588, 0x0
    verify tbl, 8b, 4, 0x3031323334353637, 0x0, 0x9bde2164a7ea2d70, 0x0
    verify tbl, 8b, 4, 0x28292a2b2c2d2e2f, 0x0, 0x83c6094c8fd21558, 0x0
    verify tbl, 8b, 4, 0x2021222324252627, 0x0, 0x6baef13477bafd40, 0x0
    verify tbl, 8b, 4, 0x18191a1b1c1d1e1f, 0x0, 0x5396d91c5fa2e528, 0x0
    verify tbl, 8b, 4, 0x1011121314151617, 0x0, 0x3b7ec104478acd10, 0x0
    verify tbl, 8b, 4, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbl, 8b, 4, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbl, 8b, 4, 0x7f803f00fffe4140, 0x0, 0x880b00000000, 0x0
    verify tbl, 16b, 4, 0x38393a3b3c3d3e3f, 0x3031323334353637, 0xb3f6397cbf024588, 0x9bde2164a7ea2d70
    verify tbl, 16b, 4, 0x28292a2b2c2d2e2f, 0x2021222324252627, 0x83c6094c8fd21558, 0x6baef13477bafd40
    verify tbl, 16b, 4, 0x18191a1b1c1d1e1f, 0x1011121314151617, 0x5396d91c5fa2e528, 0x3b7ec104478acd10
    verify tbl, 16b, 4, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbl, 16b, 4, 0x7f803f00fffe4140, 0xffffffffffffffff, 0x880b00000000, 0x0
    verify tbx, 8b, 1, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbx, 8b, 1, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    b 1f
    .ltorg
1:
    verify tbx, 8b, 1, 0x7f800f00fffe1110, 0x0, 0x9897f80b94939291, 0x0
    verify tbx, 16b, 1, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbx, 16b, 1, 0x7f800f00fffe1110, 0xffffffffffffffff, 0x9897f80b94939291, 0xa09f9e9d9c9b9a99
    verify tbx, 8b, 2, 0x18191a1b1c1d1e1f, 0x0, 0x5396d91c5fa2e528, 0x0
    verify tbx, 8b, 2, 0x1011121314151617, 0x0, 0x3b7ec104478acd10, 0x0
    verify tbx, 8b, 2, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbx, 8b, 2, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbx, 8b, 2, 0x7f801f00fffe2120, 0x0, 0x9897280b94939291, 0x0
    verify tbx, 16b, 2, 0x18191a1b1c1d1e1f, 0x1011121314151617, 0x5396d91c5fa2e528, 0x3b7ec104478acd10
    verify tbx, 16b, 2, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbx, 16b, 2, 0x7f801f00fffe2120, 0xffffffffffffffff, 0x9897280b94939291, 0xa09f9e9d9c9b9a99
    verify tbx, 8b, 3, 0x28292a2b2c2d2e2f, 0x0, 0x83c6094c8fd21558, 0x0
    verify tbx, 8b, 3, 0x2021222324252627, 0x0, 0x6baef13477bafd40, 0x0
    verify tbx, 8b, 3, 0x18191a1b1c1d1e1f, 0x0, 0x5396d91c5fa2e528, 0x0
    verify tbx, 8b, 3, 0x1011121314151617, 0x0, 0x3b7ec104478acd10, 0x0
    verify tbx, 8b, 3, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbx, 8b, 3, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbx, 8b, 3, 0x7f802f00fffe3130, 0x0, 0x9897580b94939291, 0x0
    verify tbx, 16b, 3, 0x28292a2b2c2d2e2f, 0x2021222324252627, 0x83c6094c8fd21558, 0x6baef13477bafd40
    verify tbx, 16b, 3, 0x18191a1b1c1d1e1f, 0x1011121314151617, 0x5396d91c5fa2e528, 0x3b7ec104478acd10
    b 1f
    .ltorg
1:
    verify tbx, 16b, 3, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbx, 16b, 3, 0x7f802f00fffe3130, 0xffffffffffffffff, 0x9897580b94939291, 0xa09f9e9d9c9b9a99
    verify tbx, 8b, 4, 0x38393a3b3c3d3e3f, 0x0, 0xb3f6397cbf024588, 0x0
    verify tbx, 8b, 4, 0x3031323334353637, 0x0, 0x9bde2164a7ea2d70, 0x0
    verify tbx, 8b, 4, 0x28292a2b2c2d2e2f, 0x0, 0x83c6094c8fd21558, 0x0
    verify tbx, 8b, 4, 0x2021222324252627, 0x0, 0x6baef13477bafd40, 0x0
    verify tbx, 8b, 4, 0x18191a1b1c1d1e1f, 0x0, 0x5396d91c5fa2e528, 0x0
    verify tbx, 8b, 4, 0x1011121314151617, 0x0, 0x3b7ec104478acd10, 0x0
    verify tbx, 8b, 4, 0x8090a0b0c0d0e0f, 0x0, 0x2366a9ec2f72b5f8, 0x0
    verify tbx, 8b, 4, 0x1020304050607, 0x0, 0xb4e91d4175a9de0, 0x0
    verify tbx, 8b, 4, 0x7f803f00fffe4140, 0x0, 0x9897880b94939291, 0x0
    verify tbx, 16b, 4, 0x38393a3b3c3d3e3f, 0x3031323334353637, 0xb3f6397cbf024588, 0x9bde2164a7ea2d70
    verify tbx, 16b, 4, 0x28292a2b2c2d2e2f, 0x2021222324252627, 0x83c6094c8fd21558, 0x6baef13477bafd40
    verify tbx, 16b, 4, 0x18191a1b1c1d1e1f, 0x1011121314151617, 0x5396d91c5fa2e528, 0x3b7ec104478acd10
    verify tbx, 16b, 4, 0x8090a0b0c0d0e0f, 0x1020304050607, 0x2366a9ec2f72b5f8, 0xb4e91d4175a9de0
    verify tbx, 16b, 4, 0x7f803f00fffe4140, 0xffffffffffffffff, 0x9897880b94939291, 0xa09f9e9d9c9b9a99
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
