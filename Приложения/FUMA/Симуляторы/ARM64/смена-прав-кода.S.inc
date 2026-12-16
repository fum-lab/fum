.LchangeCodeAccess:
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
    ret
