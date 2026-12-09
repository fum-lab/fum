// Гость сверяет чтение и запись FPCR/FPSR на EL0 при CPACR_EL1.FPEN=11.
.arch armv8.5-a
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
    mrs x0, CPACR_EL1
    ubfx x0, x0, #20, #2
    cmp x0, #3
    b.ne halt
    adr x0, vectors
    msr VBAR_EL1, x0
    adr x0, first_access
    msr ELR_EL1, x0
    mov x0, #0x3c0
    msr SPSR_EL1, x0
    isb
    eret



.macro verify op, offset, value
    adr x0, data
    mov x1, #\value
    str x1, [x0, #\offset]
    \op
    ldr x2, [x0, #\offset]
#ifdef FUMA_BAD_BARRIER_ALIAS
    add x1, x1, #1
#endif
    cmp x2, x1
    b.ne halt
.endm
first_access:
    verify ssbb, 0, 42
    verify pssbb, 8, 77
    b report
report:
    svc #0
    b halt
#include "завершение-пробы-el0.S.inc"
halt:
    wfe
    b halt
.balign 2048
vectors:
    .space 0x400
    b trap
    .space 0x3fc
.balign 16
data:
    .space 48
end:
