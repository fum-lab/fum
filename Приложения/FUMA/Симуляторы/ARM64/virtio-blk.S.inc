// QEMU virt: один запрос чтения первого сектора через современный VirtIO MMIO.
.macro queue_address label, offset
    adr x10, \label
    str w10, [x9, #\offset]
    lsr x10, x10, #32
    str w10, [x9, #(\offset + 4)]
.endm

.p2align 2
.LreadOperand:
    mov x9, #0x0a000000
    mov w10, #32
.LfindBlock:
    ldr w11, [x9, #8]
    cmp w11, #2
    b.eq .LinitBlock
    add x9, x9, #0x200
    subs w10, w10, #1
    b.ne .LfindBlock
    b .LblockError

.LinitBlock:
    ldr w10, [x9]
    ldr w11, .LvirtioMagic
    cmp w10, w11
    b.ne .LblockError
    ldr w10, [x9, #4]
    cmp w10, #2
    b.ne .LblockError

    // ACKNOWLEDGE | DRIVER, затем согласование VIRTIO_F_VERSION_1.
    str wzr, [x9, #0x70]
.LwaitReset:
    ldr w10, [x9, #0x70]
    cbnz w10, .LwaitReset
    mov w10, #3
    str w10, [x9, #0x70]
    mov w10, #1
    str w10, [x9, #0x14]
    ldr w11, [x9, #0x10]
    tbz w11, #0, .LblockError
    str wzr, [x9, #0x24]
    str wzr, [x9, #0x20]
    str w10, [x9, #0x24]
    str w10, [x9, #0x20]
    mov w10, #11
    str w10, [x9, #0x70]
    ldr w11, [x9, #0x70]
    tbz w11, #3, .LblockError

    str wzr, [x9, #0x30]
    ldr w10, [x9, #0x34]
    cmp w10, #4
    b.lo .LblockError
    mov w10, #4
    str w10, [x9, #0x38]
    queue_address .Ldesc, 0x80
    queue_address .Lavail, 0x90
    queue_address .Lused, 0xa0

    adr x10, .Ldesc
    adr x11, .Lrequest
    str x11, [x10]
    adr x11, .Lsector
    str x11, [x10, #16]
    adr x11, .LrequestStatus
    str x11, [x10, #32]
    dmb sy
    mov w10, #1
    str w10, [x9, #0x44]
    mov w11, #15
    str w11, [x9, #0x70]

    adr x11, .Lavail
    strh w10, [x11, #2]
    dmb sy
    str wzr, [x9, #0x50]
    adr x11, .Lused
.LwaitUsed:
    ldrh w10, [x11, #2]
    cbz w10, .LwaitUsed
    dmb sy
    cmp w10, #1
    b.ne .LblockError
    ldr w10, [x11, #4]
    cbnz w10, .LblockError
    ldr w10, [x11, #8]
    cmp w10, #513
    b.ne .LblockError
    adr x10, .LrequestStatus
    ldrb w10, [x10]
    cbnz w10, .LblockError
    adr x10, .Lsector
    ldrb w0, [x10]
    sub w0, w0, #48
    cmp w0, #9
    b.hi .LblockError
    ret

.LblockError:
    mov w0, #-1
    ret

.LvirtioMagic:
    .long 0x74726976
.balign 16
.Ldesc:
    .quad 0
    .long 16
    .short 1, 1
    .quad 0
    .long 512
    .short 3, 2
    .quad 0
    .long 1
    .short 2, 0
    .zero 16
.Lavail:
    .zero 14
.balign 4
.Lused:
    .zero 38
.balign 8
.Lrequest:
    .long 0, 0
    .quad 0
.Lsector:
    .zero 512
.LrequestStatus:
    .byte 0xff
