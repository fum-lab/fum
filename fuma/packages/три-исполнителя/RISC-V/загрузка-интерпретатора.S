.section .boot,"ax"
.option norelax
.globl _start
_start:
    // Sv39. RAM видна по физическому адресу и через нижний адрес medlow.
    li t0, 0x87ffd000
    mv t1, t0
    li t2, 512
.Lclear:
    sd zero, 0(t1)
    addi t1, t1, 8
    addi t2, t2, -1
    bnez t2, .Lclear
    li t1, 0xcf
    sd t1, 0(t0)                // MMIO virt, VPN[2] = 0
    li t1, 0x200000cf
    sd t1, 16(t0)               // RAM, VPN[2] = 2
    sd t1, 8(t0)                // Та же RAM, VPN[2] = 1
    srli t0, t0, 12
    li t1, 0x8000000000000000
    or t0, t0, t1
    csrw satp, t0
    sfence.vma
    li t0, -1
    csrw pmpaddr0, t0
    li t0, 0x1f
    csrw pmpcfg0, t0
    li t0, 0x1800
    csrc mstatus, t0
    li t0, 0x6800                // MPP = S, FS = Dirty
    csrs mstatus, t0
    lla t0, .Lentry
    ld t0, 0(t0)
    csrw mepc, t0
    mret
.p2align 3
.Lentry:
    .dword .Lguest

.section .text.start,"ax"
.Lguest:
    li sp, 0x47ffd000           // Стек растёт вниз от страницы таблицы Sv39
    li a0, 0x47e00000
    li a1, 0x100000
    call fuma_guest_workspace
    lla a0, .Lvalid
    li a1, .Lvalid_end - .Lvalid
    call fuma_swift_parser_probe
    li t0, 42
    bne a0, t0, .Lfail

    li a0, 0x47e00000
    li a1, 0x100000
    call fuma_guest_workspace
    lla a0, .Linvalid
    li a1, .Linvalid_end - .Linvalid
    call fuma_swift_parser_probe
    li t0, -1
    bne a0, t0, .Lfail

    li a0, 0x47e00000
    li a1, 0x100000
    call fuma_guest_workspace
    lla a0, .Lgraph
    li a1, .Lgraph_end - .Lgraph
    call fuma_swift_graph_probe
    bnez a0, .Lfail

    li a0, 0x47e00000
    li a1, 0x100000
    call fuma_guest_workspace
    lla a0, .Linvalid_graph
    li a1, .Linvalid_graph_end - .Linvalid_graph
    call fuma_swift_graph_probe
    li t0, -1
    bne a0, t0, .Lfail

    li a0, 0x47e00000
    li a1, 0x100000
    call fuma_guest_workspace
    lla a0, .Lvalid
    li a1, .Lvalid_end - .Lvalid
    li a2, 0x47f00000
    li a3, 0
    li t0, 0x5a
    sb t0, 0(a2)
    call fuma_swift_json_roundtrip
    li t0, -3
    bne a0, t0, .Lfail
    li t0, 0x47f00000
    lbu t1, 0(t0)
    li t0, 0x5a
    bne t1, t0, .Lfail

    li a0, 0x47e00000
    li a1, 0x100000
    call fuma_guest_workspace
    lla a0, .Lvalid
    li a1, .Lvalid_end - .Lvalid
    li a2, 0x47f00000
    li a3, .Lcanonical_end - .Lcanonical
    call fuma_swift_json_roundtrip
    li a2, .Lcanonical_end - .Lcanonical
    bne a0, a2, .Lfail
    li a0, 0x47f00000
    lla a1, .Lcanonical
    call memcmp
    bnez a0, .Lfail
    li a0, 0
    tail fuma_guest_report
.Lfail:
    li a0, 1
    tail fuma_guest_report

.section .rodata
.Lvalid:
    .ascii "{\"значение\":42,\"текст\":\"\\uD83C\\uDF28\"}"
.Lvalid_end:
.Lcanonical:
    .ascii "{\"значение\":42,\"текст\":\"🌨\"}"
.Lcanonical_end:
.Linvalid:
    .ascii "{\"значение\":42,\"текст\":\"\\uD83C\"}"
.Linvalid_end:
.Lgraph:
    .ascii "{\"схема\":\"fuma.граф-JSON.1\",\"числа\":\"целые64-без-дробей\",\"переменные\":[{\"имя\":\"сумма\",\"значение\":[\"сложить\",19,23]}],\"результат\":[\"переменная\",\"сумма\"]}"
.Lgraph_end:
.Linvalid_graph:
    .ascii "{\"схема\":\"fuma.граф-JSON.1\",\"числа\":\"целые64-без-дробей\",\"переменные\":[{\"имя\":\"су\\u200Dмма\",\"значение\":42}],\"результат\":0}"
.Linvalid_graph_end:
