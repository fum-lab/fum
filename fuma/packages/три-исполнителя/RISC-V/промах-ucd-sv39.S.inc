    .equ ucd_virtual_page, 0xc0000000
    .equ ucd_ram_alias, 0x40000000

.LucdEnablePaging:
    // Свободная ветвь VPN[2] = 3. Таблицы и кадр лежат в RAM гостя.
    li t0, 0x47ffd000
    lla t1, .LucdLevel1
    li t2, ucd_ram_alias
    add t3, t1, t2
    srli t3, t3, 2
    ori t3, t3, 1
    sd t3, 24(t0)
    lla t3, .LucdLevel0
    add t3, t3, t2
    srli t3, t3, 2
    ori t3, t3, 1
    sd t3, 0(t1)
    lla t0, .LucdTrap
    csrw stvec, t0
    sfence.vma
    ret

    .globl fuma_fault_property_page
fuma_fault_property_page:
    lla t1, .LucdLevel0
    sd zero, 0(t1)
    li t0, ucd_virtual_page
    sfence.vma t0, zero
.LucdFaultLoad:
    lbu zero, 0(t0)
    mv a0, t0
    ret

    .p2align 2
.LucdTrap:
    csrr t1, scause
    li t2, 13
    bne t1, t2, .Lfailure
    csrr t1, stval
    li t2, ucd_virtual_page
    bne t1, t2, .Lfailure
    csrr t1, sepc
    lla t2, .LucdFaultLoad
    bne t1, t2, .Lfailure
    addi sp, sp, -16
    sd ra, 8(sp)
    lla a4, .LucdFrame
    call fuma_build_property_page
    bnez a0, .Lfailure
    ld ra, 8(sp)
    addi sp, sp, 16
    lla t1, .LucdLevel0
    lla t2, .LucdFrame
    li t3, ucd_ram_alias
    add t2, t2, t3
    srli t2, t2, 2
    ori t2, t2, 0x43 // A, R, V.
    sd t2, 0(t1)
    lla t1, .LucdFaultCount
    lw t2, 0(t1)
    addi t2, t2, 1
    sw t2, 0(t1)
    li t0, ucd_virtual_page
    sfence.vma t0, zero
    sret

    .globl fuma_try_property_disk_page
    .globl fuma_publish_property_disk_page
fuma_try_property_disk_page:
#ifdef FUMA_UCD_FRAME_CRC
    bnez a0, .LucdNoDiskFrame
    li t0, 3
    bne a1, t0, .LucdNoDiskFrame
    lla t0, .Lblock_available
    lhu t0, 2(t0)
    li t1, 1
    bne t0, t1, .LucdNoDiskFrame
    addi sp, sp, -16
    sd ra, 8(sp)
    call .Lread_ucd_frame
    beqz a0, .LucdDiskReturn
    li a1, 4096
    call .Lcrc
    li t0, FUMA_UCD_FRAME_CRC
    bne a0, t0, .LucdDiskCRCFailure
    lla a0, .LucdDiskFrame
    j .LucdDiskReturn
.LucdDiskCRCFailure:
    li a0, 0
.LucdDiskReturn:
    ld ra, 8(sp)
    addi sp, sp, 16
    ret
.LucdNoDiskFrame:
    li a0, 0
    ret
#endif
fuma_publish_property_disk_page:
    li a0, 0
    ret

    .pushsection .bss.ucd_frames,"aw",@nobits
    .p2align 12
.LucdLevel1:
    .zero 4096
.LucdLevel0:
    .zero 4096
.LucdFrame:
    .zero 4096
.LucdFaultCount:
    .zero 4
    .popsection
