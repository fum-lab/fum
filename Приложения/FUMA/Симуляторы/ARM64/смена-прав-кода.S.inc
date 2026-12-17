#ifdef FUMA_FETCH_LOAD
.pushsection .bss.probe, "aw", %nobits
.balign 64
.LmappingBusy: .space 4
.popsection
// Общий захват без ожидания. Повторный вход из исключения не должен зависнуть.
.LtryMappingLock:
    stp x10, x11, [sp, #-16]!
    adrp x10, .LmappingBusy
    add x10, x10, :lo12:.LmappingBusy
    ldaxr w9, [x10]
    cbnz w9, 1f
    mov w11, #1
    stxr w9, w11, [x10]
    b 2f
1:  clrex
2:  ldp x10, x11, [sp], #16
    ret
.LreleaseMappingLock:
    adrp x9, .LmappingBusy
    add x9, x9, :lo12:.LmappingBusy
    stlr wzr, [x9]
    mov w9, wzr
    ret
#endif
.LchangeCodeAccess:
#ifdef FUMA_FETCH_LOAD
    str x30, [sp, #-16]!
    bl .LtryChangeCodeAccess
    ldr x30, [sp], #16
    cbnz w9, .LbadBankGrant
    ret
.LtryChangeCodeAccess:
    str x30, [sp, #-16]!
    bl .LtryMappingLock
    ldr x30, [sp], #16
    cbz w9, 1f
    ret
1:
#endif
    // Сначала снимаем прежнее отображение, затем устанавливаем новое.
    str xzr, [x17]
    dsb ishst
    lsr x9, x20, #12
    tlbi vaae1is, x9
    dsb ish
    isb
    str x14, [x17]
    dsb ishst
    isb
#ifdef FUMA_FETCH_LOAD
    b .LreleaseMappingLock
#else
    ret
#endif
