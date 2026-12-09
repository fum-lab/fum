// Гость сверяет результат двух кодировок BFC на EL0.
.text
image:
    b start
    .long 0
    .quad 0
    .quad end-image
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
#if defined(FUMA_PAC_BRANCH_EL0) || defined(FUMA_PAUTH_DATA_EL0)
    mov x0, #0x135
    msr APIAKeyLo_EL1, x0
    mov x0, #0x246
    msr APIAKeyHi_EL1, x0
    mov x0, #0x357
    msr APIBKeyLo_EL1, x0
    mov x0, #0x468
    msr APIBKeyHi_EL1, x0
#if defined(FUMA_PAUTH_DATA_EL0)
    mov x0, #0x579
    msr APDAKeyLo_EL1, x0
    mov x0, #0x68a
    msr APDAKeyHi_EL1, x0
    mov x0, #0x79b
    msr APDBKeyLo_EL1, x0
    mov x0, #0x8ac
    msr APDBKeyHi_EL1, x0
    mov x0, #0x9bd
    msr APGAKeyLo_EL1, x0
    mov x0, #0xace
    msr APGAKeyHi_EL1, x0
    adr x0, image
    msr SP_EL0, x0
#endif
    mrs x0, SCTLR_EL1
    orr x0, x0, #0xc0000000
#if defined(FUMA_PAUTH_DATA_EL0)
    orr x0, x0, #0x08000000
    orr x0, x0, #0x00002000
#endif
    msr SCTLR_EL1, x0
    isb
#endif
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret
first_access:
#if defined(FUMA_WORD_EL0)
#include "проба-32-битных-форм-el0.S.inc"
#elif defined(FUMA_LOGIC_EL0)
#include "проба-логических-форм-el0.S.inc"
#elif defined(FUMA_UNARY_EL0)
#include "проба-однооперандных-форм-el0.S.inc"
#elif defined(FUMA_BRANCH_EL0)
#include "проба-переходов-el0.S.inc"
#elif defined(FUMA_FLAGM_EL0)
#include "проба-flagm-el0.S.inc"
#elif defined(FUMA_PAUTH_DATA_EL0)
#include "проба-pauth-данных-el0.S.inc"
#elif defined(FUMA_ORDERED_MEMORY_EL0)
#include "проба-упорядоченной-памяти-el0.S.inc"
#elif defined(FUMA_EXTR_EL0)
#include "проба-extr-el0.S.inc"
#elif defined(FUMA_CRC_EL0)
#include "проба-crc-el0.S.inc"
#elif defined(FUMA_VARIABLE_SHIFT_EL0)
#include "проба-переменных-сдвигов-el0.S.inc"
#elif defined(FUMA_PC_ADDRESS_EL0)
#include "проба-адресов-pc-el0.S.inc"
#elif defined(FUMA_REGISTER_BRANCH_EL0)
#include "проба-регистровых-переходов-el0.S.inc"
#elif defined(FUMA_PAC_BRANCH_EL0)
#include "проба-pac-переходов-el0.S.inc"
#elif defined(FUMA_PAUTH_LR_REJECTION_EL0)
    adr x30, halt
    adr x9, halt
    adr x19, 1f
1:
    .inst 0xd65f0be9 // RETAASPPCR X9
    b halt
    adr x19, 2f
2:
    .inst 0xd65f0fe9 // RETABSPPCR X9
    b halt
    b report
#elif defined(FUMA_EXCEPTION_RETURN_REJECTION_EL0)
.macro check_exception_return word
    adr x19, 1f
1:
    .inst \word
    b halt
.endm
    check_exception_return 0xd69f03e0 // ERET
    check_exception_return 0xd69f0bff // ERETAA
    check_exception_return 0xd69f0fff // ERETAB
    check_exception_return 0xd6bf03e0 // DRPS
    b report
#elif defined(FUMA_TEV_REJECTION_EL0)
    adr x19, 1f
1:
    .inst 0xd6ff03e0 // TEXIT, op1 = 000.
    b halt
    b report
#elif defined(FUMA_HBC_REJECTION_EL0)
    adr x19, 1f
1:
    .inst 0x54000070 // BC.EQ: оба обычных исхода ведут в halt.
    b halt
    b report
    b halt
#elif defined(FUMA_LITERAL_UNPRIV_EL0)
#include "проба-литералов-и-ldtr-el0.S.inc"
#elif defined(FUMA_PAIR_MEMORY_EL0)
#include "проба-парной-памяти-el0.S.inc"
#elif defined(FUMA_OFFSET_MEMORY_EL0)
#include "проба-смещений-el0.S.inc"
#elif defined(FUMA_INDEXED_MEMORY_EL0)
#include "проба-индексации-el0.S.inc"
#elif defined(FUMA_MEMORY_EL0)
#include "проба-памяти-el0.S.inc"
#elif defined(FUMA_MULDIV_EL0)
#include "проба-умножения-и-деления-el0.S.inc"
#elif defined(FUMA_CONDITIONAL_EL0)
#include "проба-условных-форм-el0.S.inc"
#elif defined(FUMA_BITFIELD_EL0)
#include "проба-битовых-полей-el0.S.inc"
#elif defined(FUMA_ADD_SHIFT_EL0)
#include "проба-арифметики-со-сдвигом-el0.S.inc"
#elif defined(FUMA_STACK_EL0)
#include "проба-стека-el0.S.inc"
#elif defined(FUMA_CARRY_EL0)
#include "проба-переноса-el0.S.inc"
#elif defined(FUMA_CSSC_EL0)
#include "проба-cssc-el0.S.inc"
#elif defined(FUMA_CHKFEAT_EL0)
    mov x16, #0
    chkfeat x16
    cbnz x16, halt
    mov x16, #1
    chkfeat x16
    cmp x16, #1
    b.ne halt
    mov x16, #-1
    chkfeat x16
    cmn x16, #1
    b.ne halt
#else
    mov w3, #-1
    bfc w3, #8, #4
    mov w2, #-1
    bic w2, w2, #0xf00
    cmp x3, x2
    b.ne halt
    mov x3, #-1
    bfc x3, #40, #8
    mov x2, #-1
    bic x2, x2, #0x0000ff0000000000
    cmp x3, x2
    b.ne halt
#endif
report:
    svc #0
    b halt
trap:
    mrs x0, ESR_EL1
    lsr x0, x0, #26
#if defined(FUMA_CSSC_EL0) || defined(FUMA_HBC_REJECTION_EL0) || defined(FUMA_PAUTH_LR_REJECTION_EL0) || defined(FUMA_TEV_REJECTION_EL0) || defined(FUMA_EXCEPTION_RETURN_REJECTION_EL0)
    mrs x2, ELR_EL1
    cmp x2, x19
    b.ne 1f
    cmp x0, #FUMA_REGISTER_EXPECTED_EC
    b.ne halt
    mrs x1, SPSR_EL1
    tst x1, #0x1f
    b.ne halt
    add x2, x2, #8
    msr ELR_EL1, x2
    eret
1:
#endif
#if defined(FUMA_WORD_EL0) || defined(FUMA_LOGIC_EL0) || defined(FUMA_UNARY_EL0) || defined(FUMA_CSSC_EL0) || defined(FUMA_CARRY_EL0) || defined(FUMA_STACK_EL0) || defined(FUMA_ADD_SHIFT_EL0) || defined(FUMA_BITFIELD_EL0) || defined(FUMA_CONDITIONAL_EL0) || defined(FUMA_MULDIV_EL0) || defined(FUMA_MEMORY_EL0) || defined(FUMA_INDEXED_MEMORY_EL0) || defined(FUMA_OFFSET_MEMORY_EL0) || defined(FUMA_PAIR_MEMORY_EL0) || defined(FUMA_LITERAL_UNPRIV_EL0) || defined(FUMA_BRANCH_EL0) || defined(FUMA_HBC_REJECTION_EL0) || defined(FUMA_PAUTH_LR_REJECTION_EL0) || defined(FUMA_TEV_REJECTION_EL0) || defined(FUMA_EXCEPTION_RETURN_REJECTION_EL0)
    cmp x0, #21
#else
    cmp x0, #FUMA_REGISTER_EXPECTED_EC
#endif
    b.ne halt
    mrs x0, SPSR_EL1
    tst x0, #0x1f
    b.ne halt
    mrs x0, ELR_EL1
    adr x1, report
    add x1, x1, #4
    cmp x0, x1
    b.ne halt
#ifdef FUMA_REGISTER_CONTROL_EC
    // Сначала проверены класс SVC, исходный EL0 и точный адрес возврата.
    mrs x0, ESR_EL1
    lsr x0, x0, #26
    cmp x0, #FUMA_REGISTER_CONTROL_EC
    b.eq halt
#endif
passed:
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
end:
