    // Виртуальный таймер PPI 27 будит WFI, пока гость ждёт событие окна.
    msr DAIFSet, #2
    mov x10, #0x10010000
    ldr w11, [x10, #0x14]
    bic w11, w11, #2
    str w11, [x10, #0x14]
1:  ldr w11, [x10, #0x14]
    tbnz w11, #2, 1b
    add x10, x10, #0x10000
    mov w11, #(1 << 27)
    str w11, [x10, #0x80]
    str w11, [x10, #0x100]
    mov x10, #0x10000000
    mov w11, #0x12
    str w11, [x10]
2:  ldr w11, [x10]
    tbnz w11, #31, 2b
    mrs x11, ICC_SRE_EL1
    orr x11, x11, #1
    msr ICC_SRE_EL1, x11
    isb
    mov x11, #0xff
    msr ICC_PMR_EL1, x11
    mov x11, #1
    msr ICC_IGRPEN1_EL1, x11
    isb
    adrp x10, .LwindowStackEnd
    add x10,x10,:lo12:.LwindowStackEnd
    mov sp,x10
    mov x0,x9
    mov x1,x16
    mov w2,w17
    mov w3,w18
    bl console_main
    cbnz w0,.Lfailure
    b .Lstop
