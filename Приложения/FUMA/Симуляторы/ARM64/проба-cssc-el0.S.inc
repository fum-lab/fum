// Продолжение разрешено только обработчиком исключения по адресу слова.
.macro reject_cssc word
    adr x19, 1f
1:
    .inst \word
    b halt
.endm

    reject_cssc 0x5ac0192b // CTZ W11, W9
    reject_cssc 0x5ac01d2b // CNT W11, W9
    reject_cssc 0x5ac0212b // ABS W11, W9
    reject_cssc 0xdac0192b // CTZ X11, X9
    reject_cssc 0xdac01d2b // CNT X11, X9
    reject_cssc 0xdac0212b // ABS X11, X9
