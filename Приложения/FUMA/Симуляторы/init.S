// Linux ARM64. PID 1 запускает единственный процесс и выключает виртуальную машину.
#include <asm/unistd.h>
.global _start
_start:
    mov x19, sp
    adr x0, proc
    adr x1, proc
    add x2, x0, #1
    mov x3, #0
    mov x4, #0
    mov x8, #__NR_mount
    svc #0
    cbnz x0, fail
    mov x0, #17 // SIGCHLD
    mov x1, #0
    mov x2, #0
    mov x3, #0
    mov x4, #0
    mov x8, #__NR_clone
    svc #0
    tbnz x0, #63, fail
    cbz x0, child
    sub sp, sp, #16
    mov x1, sp
    mov x2, #0
    mov x3, #0
    mov x8, #__NR_wait4
    svc #0
    cmp x0, #0
    b.le fail
    ldr w0, [sp]
    cbnz w0, fail
    adr x1, success
    b done
fail:
    adr x1, failure
done:
    mov x0, #1
    mov x2, #8
    mov x8, #__NR_write
    svc #0
    ldr w0, =0xfee1dead
    ldr w1, =0x28121969
    ldr w2, =0x4321fedc
    mov x3, #0
    mov x8, #__NR_reboot
    svc #0
    b abort
child:
#ifndef FUMA_LIVE_CONSOLE
    mov x0, #0
    mov x8, #__NR_close
    svc #0
    mov x0, #-100
    adr x1, input
    mov x2, #0
    mov x3, #0
    mov x8, #__NR_openat
    svc #0
    cbnz x0, abort
#endif
    adr x0, program
    add x1, x19, #8
    str x0, [x1]
    mov x2, #0
    mov x8, #__NR_execve
    svc #0
abort:
    mov x0, #127
    mov x8, #__NR_exit
    svc #0
proc: .asciz "/proc"
input: .asciz "/input"
program: .asciz "/program"
success: .ascii "FUMA:OK\n"
failure: .ascii "FUMA:NO\n"
