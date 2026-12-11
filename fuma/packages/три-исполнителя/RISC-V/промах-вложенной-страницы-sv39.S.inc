    .equ nested_virtual_page, 0xc0000000
    .equ nested_page_tables, 0x81200000
    .equ nested_frame, 0x81000000

.Lstart_sv39:
    // Три очищенные таблицы. Ветвь RAM отображается листом в 1 ГиБ.
    li t0, nested_page_tables
    li t1, 1536
.Lclear_tables:
    sd zero, 0(t0)
    addi t0, t0, 8
    addi t1, t1, -1
    bnez t1, .Lclear_tables
    li t0, nested_page_tables
    li t1, 0x200000cf // 0x80000000, V/R/W/X/A/D.
    sd t1, 16(t0)
    li t1, 0x20480401 // Таблица уровня 1 для VPN[2] = 3.
    sd t1, 24(t0)
    li t0, nested_page_tables + 4096
    li t1, 0x20480801 // Таблица уровня 0.
    sd t1, 0(t0)

    li t0, -1
    csrw pmpaddr0, t0
    li t0, 0x1f
    csrw pmpcfg0, t0
    csrw medeleg, zero
    lla t0, .Lnested_trap
    csrw mtvec, t0
    li s11, 0
    li t0, 0x8000000000081200 // Sv39, PPN корневой таблицы.
    csrw satp, t0
    sfence.vma
    lla t0, .Lnested_supervisor
    csrw mepc, t0
    li t0, 0x1800
    csrc mstatus, t0
    li t0, 0x800
    csrs mstatus, t0 // MPP = S.
    mret

.Lnested_supervisor:
    li t0, nested_virtual_page
.Lnested_load:
    lbu a0, 0(t0)
    lbu a1, 0(t0)
    ecall

.Lnested_trap:
    csrr t0, mcause
    li t1, 9
    beq t0, t1, .Lnested_finish
    li t1, 13
    bne t0, t1, .Lreject
    bnez s11, .Lreject
    csrr t0, mtval
    li t1, nested_virtual_page
    bne t0, t1, .Lreject
    csrr t0, mepc
    lla t1, .Lnested_load
    bne t0, t1, .Lreject
    jal ra, .Lbuild_nested
    // Публикуем только проверенный кадр, доступный на чтение из S.
    li t0, nested_page_tables + 8192
    li t1, (nested_frame >> 2) | 0x43
    sd t1, 0(t0)
    li s11, 1
    li t0, nested_virtual_page
    sfence.vma t0, zero
    mret

.Lnested_finish:
    li t0, 1
    bne s11, t0, .Lreject
    li t0, nested_frame
    lbu t1, 0(t0)
    bne a0, t1, .Lreject
    bne a1, t1, .Lreject
    j .Lreport
