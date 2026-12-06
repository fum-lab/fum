// Одно тождественное отображение RAM для минимального гостя VZ.
// Устройства в этом профиле не отображаются.
    .p2align 2
.LmapNormalRAM:
    adrp x0, .LramTable
    add x0, x0, :lo12:.LramTable
    adr x1, .Limage
#ifdef FUMA_VZ_EVALUATOR
    adrp x2, image_end
    add x2, x2, :lo12:image_end
#else
    adr x2, .Lend
#endif
    sub x2, x2, #1
    lsr x1, x1, #30
    cmp x1, x2, lsr #30
    b.ne .Lfailure
    cmp x1, #512
    b.hs .Lfailure
    lsl x2, x1, #30
    // Дескриптор блока уровня 1: AF, Inner Shareable, AttrIndx 0.
    orr x2, x2, #0x700
    orr x2, x2, #1
    str x2, [x0, x1, lsl #3]
    msr TTBR0_EL1, x0
#ifdef FUMA_VZ_BLOCK_MMU
    mov x0, #0x44 // Normal Non-cacheable при передаче буферов между режимами.
#else
    mov x0, #255 // Normal Write-Back, Read/Write Allocate.
#endif
    msr MAIR_EL1, x0
    mrs x0, ID_AA64MMFR0_EL1
    and x0, x0, #0xf
    lsl x0, x0, #32 // IPS соответствует PARange.
    mov x1, #0x3519 // TTBR0: 39 бит, 4 КиБ, Inner Shareable, Write-Back.
    orr x0, x0, x1
    orr x0, x0, #0x800000 // TTBR1 отключён.
    msr TCR_EL1, x0
    dsb sy
    tlbi vmalle1
    dsb sy
    isb
    mrs x0, SCTLR_EL1
    orr x0, x0, #1
    orr x0, x0, #4
    orr x0, x0, #0x1000
    msr SCTLR_EL1, x0
    isb
    ret

    .balign 4096, 0
.LramTable:
    .space 4096, 0
