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
    leaq .Lok(%rip), %rsi
    jmp .Lreport
.Lbad:
    leaq .Lno(%rip), %rsi
.Lreport:
    mov $1, %eax
    mov $1, %edi
    mov $18, %edx
    syscall
    mov $169, %eax
    mov $0xfee1dead, %edi
    mov $672274793, %esi
    mov $0x4321fedc, %edx
    xor %r10d, %r10d
    syscall
    ud2
.Lok:
    .ascii "FUMA:LINUX:X86:OK\n"
.Lno:
    .ascii "FUMA:LINUX:X86:NO\n"
