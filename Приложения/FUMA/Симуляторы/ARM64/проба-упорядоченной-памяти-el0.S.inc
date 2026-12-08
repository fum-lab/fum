.macro access_ordered word
    msr NZCV, x12
    .inst \word
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
.endm
.macro load_ordered word, expected
    mov x9, #-1
    access_ordered \word
    ldr x13, =\expected
    cmp x9, x13
    b.ne halt
.endm
.macro store_ordered word, expected
    stp x17, x18, [x10]
    mov x9, x16
    access_ordered \word
    ldp x14, x15, [x10]
    ldr x13, =\expected
    cmp x14, x13
    b.ne halt
    cmp x15, x18
    b.ne halt
.endm

    adr x10, .Lordered_memory
    mov sp, x10
    mov x12, #0xa0000000
    ldr x16, =0x0123456789abcdef
    ldr x17, =0x1122334455667788
    ldr x18, =0xfedcba9876543210
#if !defined(FUMA_LIMITED_ORDER_EL0)
    load_ordered 0x08dffd49, 0x81
    load_ordered 0x48dffd49, 0xd181
    load_ordered 0x88dffd49, 0xf3e2d181
    load_ordered 0xc8dfffe9, 0x88776655f3e2d181
#else
    load_ordered 0x08df7d49, 0x81
    load_ordered 0x48df7d49, 0xd181
    load_ordered 0x88df7d49, 0xf3e2d181
    load_ordered 0xc8df7fe9, 0x88776655f3e2d181
#endif
#if !defined(FUMA_LIMITED_ORDER_EL0)
    store_ordered 0x089ffd49, 0x11223344556677ef
    store_ordered 0x489ffd49, 0x112233445566cdef
    store_ordered 0x889ffd49, 0x1122334489abcdef
    store_ordered 0xc89fffe9, 0x0123456789abcdef
#else
    store_ordered 0x089f7d49, 0x11223344556677ef
    store_ordered 0x489f7d49, 0x112233445566cdef
    store_ordered 0x889f7d49, 0x1122334489abcdef
    store_ordered 0xc89f7fe9, 0x0123456789abcdef
#endif
    adr x14, .Lordered_memory
    cmp x10, x14
    b.ne halt
    cmp sp, x14
    b.ne halt
    b report
    .ltorg
    .balign 16
.Lordered_memory:
    .quad 0x88776655f3e2d181, 0xfedcba9876543210
