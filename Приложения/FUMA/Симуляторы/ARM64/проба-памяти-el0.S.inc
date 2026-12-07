// Образы данных и ожидания заданы отдельно от кодировок инструкций.
.macro access_word word, expected
    ldr x13, =\expected
    msr NZCV, x12
    .inst \word
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
.endm

.macro load_case word, expected
    mov x11, #-1
    access_word \word, \expected
    cmp x11, x13
    b.ne halt
.endm

.macro store_case word, expected
    stp x17, x18, [x9, #16]
    access_word \word, \expected
    ldp x14, x15, [x9, #16]
    cmp x14, x13
    b.ne halt
    cmp x15, x18
    b.ne halt
.endm

    adr x9, .Lmemory
    mov sp, x9
    mov x12, #0xf0000000
    ldr x16, =0x0123456789abcdef
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
    load_case 0x3940212b, 0x81 // LDRB_32
    load_case 0x39c023eb, 0x00000000ffffff81 // LDRSB_32
    load_case 0x3980212b, -127 // LDRSB_64
    load_case 0x794013eb, 0xd181 // LDRH_32
    load_case 0x79c0112b, 0x00000000ffffd181 // LDRSH_32
    load_case 0x798013eb, -11903 // LDRSH_64
    load_case 0xb940092b, 0xf3e2d181 // LDR_32
    load_case 0xb9800beb, 0xfffffffff3e2d181 // LDRSW_64
#if FUMA_REGISTER_EXPECTED_EC == 21
    load_case 0xf940052b, 0x88776655f3e2d181 // LDR_64
#else
    load_case 0xf940052b, 0x88776655f3e2d180
#endif
    store_case 0x39004130, 0x11223344556677ef // STRB_32
    store_case 0x790023f0, 0x112233445566cdef // STRH_32
    store_case 0xb9001130, 0x1122334489abcdef // STR_32
    store_case 0xf9000bf0, 0x0123456789abcdef // STR_64
    adr x14, .Lmemory
    cmp x9, x14
    b.ne halt
    cmp sp, x14
    b.ne halt
    b report
    .ltorg
    .balign 16
.Lmemory:
    .quad 0, 0x88776655f3e2d181, 0, 0
