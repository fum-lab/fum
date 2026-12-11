.text
.global _start
_start:
    andq $-16, %rsp
    leaq .Ltable(%rip), %r12
    movq (%r12), %r13
    cmpq $FUMA_ROW_COUNT, %r13
    jne .Lbad
    addq $8, %r12
.Lnext:
    movq 0(%r12), %rdi
    movq 8(%r12), %rsi
    movq 16(%r12), %rdx
    call .Lgraph
    cmpq 24(%r12), %rax
    jne .Lbad
    cmpq 32(%r12), %rdx
    jne .Lbad
    addq $40, %r12
    decq %r13
    jne .Lnext
    leaq .Lok(%rip), %rsi
    jmp .Lreport
.Lbad:
    leaq .Lno(%rip), %rsi
.Lreport:
    mov $1, %eax
    mov $1, %edi
    mov $.LokEnd-.Lok, %edx
    syscall
    mov $169, %eax
    mov $0xfee1dead, %edi
    mov $672274793, %esi
    mov $0x4321fedc, %edx
    xor %r10d, %r10d
    syscall
    ud2

.section .fuma.machine,"ax",@progbits
.balign 4096
.Lgraph:
    .incbin FUMA_GRAPH_MACHINE

.section .rodata
.Lok:
    .ascii "FUMA:LINUX:X86:IMAGE:OK\n"
.LokEnd:
.Lno:
    .ascii "FUMA:LINUX:X86:IMAGE:NO\n"
.p2align 3
.Ltable:
#include FUMA_CASES
.if FUMA_ROW_COUNT < 1 || FUMA_ROW_COUNT > 2047 || (. - .Ltable) != 8 + 40 * FUMA_ROW_COUNT
    .error "x86-64 fixture table does not match the compiled row count"
.endif
