#ifdef FUMA_REGISTER_CONTROL_EC
    // Сначала проверены класс SVC, исходный EL0 и точный адрес возврата.
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_REGISTER_CONTROL_EC
    b.eq halt
#endif
