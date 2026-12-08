// Последовательность запросов к одному виртуальному окну и физическому кадру.
.LpageReplayNext:
    adr x10, .LpageReplayIndex
    ldr w11, [x10]
    cmp w11, #2
    b.eq .LpageReplayDone
    add w12, w11, #1
    str w12, [x10]
    adr x13, .Lsector
    add x14, x13, #48
    ldr x14, [x14, x11, lsl #3]
    str x14, [x13, #32]

    ldr x0, =page_address
    adr x10, .LpageL3
    ubfx x11, x0, #12, #9
    add x10, x10, x11, lsl #3
    str xzr, [x10]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    at S1E1R, x0
    isb
    mrs x11, PAR_EL1
    tbz x11, #0, .Lfailure

    // Прежние байты в кадре не могут удовлетворить следующее чтение.
    mov x10, #page_bytes
    mov x11, #0xaaaaaaaaaaaaaaaa
.LpageReplayPoison:
    subs x10, x10, #8
    str x11, [x19, x10]
    b.ne .LpageReplayPoison
    adr x10, .LpageFaultCount
    str wzr, [x10]
    adr x10, .LpageLazyState
    str wzr, [x10]
    b .LpageFaultLoad
.LpageReplayDone:
    ret

    .balign 4
.LpageReplayIndex:
    .word 0
