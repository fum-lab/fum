// x19 указывает на целевое слово. Соседние слова отличны от цели.
.macro memory_case word, base, start, finish, expected, store=0
    add \base, x19, #\start
    add x20, x19, #\finish
    ldr x13, =\expected
    .if \store
    stp x17, x18, [x19]
    stp x18, x18, [x19, #16]
    .else
    mov x11, #-1
    .endif
    msr NZCV, x12
    .inst \word
    mrs x14, NZCV
    cmp x14, x12
    b.ne halt
    cmp \base, x20
    b.ne halt
    .if \store
    ldp x14, x15, [x19]
    cmp x14, x13
    b.ne halt
    cmp x15, x18
    b.ne halt
    ldp x14, x15, [x19, #16]
    cmp x14, x18
    b.ne halt
    cmp x15, x18
    b.ne halt
    .else
    cmp x11, x13
    b.ne halt
    .endif
.endm
