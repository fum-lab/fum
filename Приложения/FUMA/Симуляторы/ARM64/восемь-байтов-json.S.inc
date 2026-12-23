// Вход [x1, x2), выход x3. Используются x4–x9.
    // Декодируем восемь байтов JSON в регистр до единственной записи кода.
    mov x3, #0
    mov x4, #0
    mov w5, #91
    mov w6, #10
.Lbyte:
    cmp x1, x2
    b.hs .Lfailure
    ldrb w7, [x1], #1
    cmp w7, w5
    b.ne .Lfailure
    mov w8, #0
    mov x9, x1
.LdigitLoop:
    cmp x1, x2
    b.hs .Lfailure
    ldrb w7, [x1]
    sub w7, w7, #48
    cmp w7, #9
    b.hi .LbyteEnd
    madd w8, w8, w6, w7
    cmp w8, #255
    b.hi .Lfailure
    add x1, x1, #1
    b .LdigitLoop
.LbyteEnd:
    cmp x9, x1
    b.eq .Lfailure
    lsl x8, x8, x4
    orr x3, x3, x8
    add x4, x4, #8
    mov w5, #44
    cmp x4, #64
    b.ne .Lbyte
    ldrb w7, [x1], #1
    cmp w7, #93
    b.ne .Lfailure
    cmp x1, x2
    b.ne .Lfailure
