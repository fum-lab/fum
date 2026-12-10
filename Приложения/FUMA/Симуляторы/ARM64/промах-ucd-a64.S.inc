    .equ page_address, 0x123456789000
    .set .Limage, _start

.LucdEnablePaging:
    stp x19, x30, [sp, #-16]!
    adrp x19, .LucdFrame
    add x19, x19, :lo12:.LucdFrame
    bl .LmapNormalRAM
    adr x9, .LucdVectors
    msr VBAR_EL1, x9
    isb
    ldp x19, x30, [sp], #16
    ret

    .global fuma_fault_property_page
fuma_fault_property_page:
    ldr x5, =page_address
    adr x9, .LpageL3
    ubfx x10, x5, #12, #9
    str xzr, [x9, x10, lsl #3]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
.LucdFaultLoad:
    ldr xzr, [x5]
    mov x0, x5
    ret

.LucdDataAbort:
    mrs x9, ESR_EL1
    ubfx x10, x9, #26, #6
    cmp x10, #0x25
    b.ne .Lfailure
    and x9, x9, #0x7f
    cmp x9, #7
    b.ne .Lfailure
    mrs x9, FAR_EL1
    cmp x9, x5
    b.ne .Lfailure
    mrs x9, ELR_EL1
    adr x10, .LucdFaultLoad
    cmp x9, x10
    b.ne .Lfailure
    stp x5, x30, [sp, #-16]!
    adrp x4, .LucdFrame
    add x4, x4, :lo12:.LucdFrame
    bl fuma_build_property_page
    cbnz w0, .Lfailure
    ldp x5, x30, [sp], #16
    adr x9, .LpageL3
    ubfx x10, x5, #12, #9
    adrp x11, .LucdFrame
    add x11, x11, :lo12:.LucdFrame
    orr x11, x11, #0x700
    orr x11, x11, #0x80
    orr x11, x11, #3 // Доступ EL1 только для чтения.
    orr x11, x11, #0x60000000000000 // Исполнение запрещено.
    str x11, [x9, x10, lsl #3]
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    eret

    .ltorg
    .balign 2048
.LucdVectors:
    .rept 2
    b .LucdDataAbort
    .balign 128
    .rept 3
    b .Lfailure
    .balign 128
    .endr
    .endr
    .rept 8
    b .Lfailure
    .balign 128
    .endr

#define FUMA_VZ_EVALUATOR
#define FUMA_VZ_PAGE_PROBE
#define FUMA_VZ_PAGE_PAGING
#include "ram-mmu.S.inc"
#undef FUMA_VZ_PAGE_PAGING
#undef FUMA_VZ_PAGE_PROBE
#undef FUMA_VZ_EVALUATOR

    .pushsection .bss.ucd_frame,"aw",@nobits
    .balign 4096
.LucdFrame:
    .zero 4096
    .popsection
