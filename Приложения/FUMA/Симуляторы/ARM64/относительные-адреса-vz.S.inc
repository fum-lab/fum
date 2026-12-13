    // Образ PIE загружен VZ по адресу, который выбирает загрузчик.
    // x9 содержит фактическое начало образа.
    adrp x10, rela_begin
    add x10, x10, :lo12:rela_begin
    adrp x11, rela_end
    add x11, x11, :lo12:rela_end
1:  cmp x10, x11
    b.hs 2f
    ldp x12, x13, [x10], #16
    ldr x14, [x10], #8
    cmp x13, #1027
    b.ne .Lfailure
    add x14, x9, x14
    str x14, [x9, x12]
    b 1b
2:
