.text
.global _start
_start:
    andq $-16, %rsp
    call fuma_check_catalog
    testl %eax, %eax
    jne .Lbad
    call fuma_check_normalization
    testl %eax, %eax
    jne .Lbad
    call fuma_check_altered
    cmpl $1, %eax
    jne .Lbad
    mov $257, %eax
    mov $-100, %edi
    leaq .LjournalPath(%rip), %rsi
    xor %edx, %edx
    xor %r10d, %r10d
    syscall
    testq %rax, %rax
    js .Lbad
    mov %eax, %r12d
    leaq .Ljournal(%rip), %r13
    mov $FUMA_UCD_JOURNAL_BYTES, %r14d
.LreadJournal:
    xor %eax, %eax
    mov %r12d, %edi
    mov %r13, %rsi
    mov %r14, %rdx
    syscall
    testq %rax, %rax
    jle .Lbad
    addq %rax, %r13
    subq %rax, %r14
    jne .LreadJournal
    mov $3, %eax
    mov %r12d, %edi
    syscall
    test %eax, %eax
    jne .Lbad
    leaq .Ljournal(%rip), %rdi
    mov $FUMA_UCD_JOURNAL_BYTES, %esi
    leaq .LinitialQueries(%rip), %rdx
    mov .LinitialQueryCount(%rip), %rcx
    call fuma_check_ucd_journal
    cmp $2, %eax
    je .LbadCRC
    test %eax, %eax
    jne .Lbad
    leaq .Lok(%rip), %rsi
    mov $.LokEnd-.Lok, %edx
    jmp .Lreport
.LbadCRC:
    leaq .Lcrc(%rip), %rsi
    mov $.LcrcEnd-.Lcrc, %edx
    jmp .Lreport
.Lbad:
    leaq .Lno(%rip), %rsi
    mov $.LnoEnd-.Lno, %edx
.Lreport:
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $169, %eax
    mov $0xfee1dead, %edi
    mov $672274793, %esi
    mov $0x4321fedc, %edx
    xor %r10d, %r10d
    syscall
    ud2
.section .rodata
.Lok:
    .ascii "FUMA:LINUX:X86:OK\n"
.LokEnd:
.Lcrc:
    .ascii "FUMA:LINUX:X86:CRC\n"
.LcrcEnd:
.Lno:
    .ascii "FUMA:LINUX:X86:NO\n"
.LnoEnd:
.LjournalPath:
    .asciz "/journal.bin"
.p2align 3
#include FUMA_INITIAL_QUERIES

.bss
.p2align 4
.Ljournal:
    .zero FUMA_UCD_JOURNAL_BYTES
