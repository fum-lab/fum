    mov w9, #3
    mov w10, #5
    mov w11, #2
    madd w12, w9, w10, w11
#if FUMA_REGISTER_EXPECTED_EC == 21
    cmp x12, #17
#else
    cmp x12, #18
#endif
    b.ne halt
    msub w13, w9, w10, w11
    cmn w13, #13
    b.ne halt
    ubfm w14, w10, #1, #2
    cmp x14, #2
    b.ne halt
    movz w15, #0x5678
    movk w15, #0x1234, lsl #16
    movz x16, #0x5678
    movk x16, #0x1234, lsl #16
    cmp x15, x16
    b.ne halt
    subs w17, w9, #3
    b.ne halt
    subs w18, w10, w9
    b.ls halt
    csel w19, w9, w10, hi
    csinc w20, w10, w9, ls
    cmp x19, #3
    b.ne halt
    cmp x20, #4
    b.ne halt
    mov x21, #1
    lsl x21, x21, #32
    cbz w21, 1f
    b halt
1:
    cbnz w18, 2f
    b halt
2:
