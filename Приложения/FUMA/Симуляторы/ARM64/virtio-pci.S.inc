// Поиск устройства VZ и его возможностей PCI.
#ifdef FUMA_A64_HID_JOURNAL
    mov x6, #2 // Сначала ищем Custom VirtIO input.
#elif defined(FUMA_A64_SHEET_DISPLAY)
    mov x6, #0 // Первый проход выбирает VirtIO Block.
#endif
#ifdef FUMA_CYCLE_DIAGNOSTICS
    mov x6, #0
#endif
.LselectVirtioPCI:
    mov x9, #0x40000000
    mov w10, #32
    movz w11, #0x1af4
    movk w11, #FUMA_EXPECTED_PCI, lsl #16
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cbz x6, .LscanPCI
    movk w11, #0x107f, lsl #16
#endif
#ifdef FUMA_A64_SHEET_DISPLAY
    mov w7, w11
    movk w7, #0x1050, lsl #16
    cmp x6, #1
    csel w11, w7, w11, eq
#endif
#ifdef FUMA_A64_HID_JOURNAL
    mov w7, w11
    movk w7, #0x107f, lsl #16
    cmp x6, #2
    csel w11, w7, w11, eq
#endif
.LscanPCI:
    ldr w12, [x9]
    cmp w12, w11
    b.eq .LpciFound
    add x9, x9, #0x8000
    subs w10, w10, #1
    b.ne .LscanPCI
#ifdef FUMA_A64_HID_JOURNAL
    cmp x6, #2
    b.ne .Lfailure
    mov x6, #0 // Без Custom VirtIO повторяем отчёты с диска.
    b .LselectVirtioPCI
#endif
    b .Lfailure
.LpciFound:

#if defined(FUMA_EXPECTED_PCI_CAPS) || defined(FUMA_VZ_BLOCK)
    // Conventional PCI capabilities. A bounded walk rejects malformed links and cycles.
    ldrh w10, [x9, #6]
    tbz w10, #4, .Lfailure
    ldrb w10, [x9, #0x34]
    mov w11, #48
    mov w13, #0
    mov x15, #0
    mov x16, #0
    mov x8, #0
.LscanCaps:
    cbz w10, .LcheckCaps
    cmp w10, #0x40
    b.lo .Lfailure
    tst w10, #3
    b.ne .Lfailure
    add x12, x9, x10
    ldrb w10, [x12, #1]
    ldrb w14, [x12]
    cmp w14, #9
    b.ne .LnextCap
    ldrb w14, [x12, #3]
    cmp w14, #1
    b.eq .LcommonCap
#if defined(FUMA_VZ_GPU) || defined(FUMA_VZ_STATE_CAPACITY)
    cmp w14, #4
    b.eq .LdeviceCap
#endif
    cmp w14, #2
    b.ne .LnextCap
    ldrb w14, [x12, #2]
    cmp w14, #20
    b.lo .Lfailure
    mov x16, x12
    orr w13, w13, #2
    b .LnextCap
.LcommonCap:
    ldrb w14, [x12, #2]
    cmp w14, #16
    b.lo .Lfailure
    mov x15, x12
    orr w13, w13, #1
#if defined(FUMA_VZ_GPU) || defined(FUMA_VZ_STATE_CAPACITY)
    b .LnextCap
.LdeviceCap:
    ldrb w14, [x12, #2]
    cmp w14, #16
    b.lo .Lfailure
    mov x8, x12
    orr w13, w13, #4
#endif
.LnextCap:
    subs w11, w11, #1
    b.ne .LscanCaps
    cbnz w10, .Lfailure
.LcheckCaps:
#ifndef FUMA_EXPECTED_PCI_CAPS
#ifdef FUMA_VZ_STATE_CAPACITY
#define FUMA_EXPECTED_PCI_CAPS 7
#else
#define FUMA_EXPECTED_PCI_CAPS 3
#endif
#endif
#ifdef FUMA_A64_SHEET_DISPLAY
    cmp x6, #1
    b.ne .LcheckBlockCaps
    cmp w13, #7
    b.ne .Lfailure
    bl .LreadOperand
    cbnz w0, .Lfailure
#ifdef FUMA_A64_HID_JOURNAL
    adr x10, .LinputCommon
    ldr x10, [x10]
    cbz x10, .Lstop // Повтор с диска работает без устройства ввода.
    ldrb w11, [x10, #0x14]
    cmp w11, #15
    b.ne .Lfailure
#ifdef FUMA_A64_MIXED_JOURNAL
    b .LcontinueWindowSession
#endif
#endif
    b .Lstop
.LcheckBlockCaps:
    and w13, w13, #3
#endif
    cmp w13, #FUMA_EXPECTED_PCI_CAPS
    b.ne .Lfailure
#endif
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cbz x6, 1f
    bl .LreadOperand
    b .Lfailure
1:
#endif
