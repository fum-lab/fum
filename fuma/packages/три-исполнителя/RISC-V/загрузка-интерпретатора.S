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
#ifdef FUMA_RV64_UCD_JOURNAL
    li t0, 2
    csrs mcounteren, t0
    li t0, 1 << 13
    csrs medeleg, t0
#endif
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
#ifdef FUMA_RV64_UCD_JOURNAL
#ifdef FUMA_RV64_UCD_JOURNAL_DISK
    call .Lread_journal
    lla s0, .Ljournal_buffer
    li s1, FUMA_UCD_JOURNAL_BYTES
#else
    lla s0, .Ljournal
    lla s1, .LjournalEnd
    sub s1, s1, s0
#endif
#include "проверить-источники-ucd.S.inc"
    call .LucdEnablePaging
    ld a0, 0(sp)
    ld a1, 8(sp)
    ld a2, 16(sp)
    ld a3, 24(sp)
    ld a4, 32(sp)
    ld a5, 40(sp)
    call fuma_check_graphemes
    bnez a0, .Lfailure
    lla t0, .LucdFaultCount
    lw t0, 0(t0)
    li t1, 36                 // 15 сверок кадра и 21 запрос из сегментации.
    bne t0, t1, .Lfailure
#ifdef FUMA_UCD_FRAME_CRC
    lla t0, .Lblock_available
    lhu t0, 2(t0)
    li t1, 2
    bne t0, t1, .Lfailure
    call fuma_property_disk_hits
    li t0, FUMA_UCD_FRAME_HITS
    bne a0, t0, .Lfailure
#endif
    mv a0, sp
    li a1, 0
    call fuma_check_normalization_journal
    addi sp, sp, 80
    tail fuma_guest_report
.Lfailure:
    li a0, 1
    tail fuma_guest_report
#include "промах-ucd-sv39.S.inc"
#include "разрешить-начальный-журнал.S.inc"
#ifdef FUMA_RV64_UCD_JOURNAL_DISK
#include "журнал-virtio-blk.S.inc"
#endif
    .section .rodata
.LucdResourceIDs:
    .byte 9, 10, 11, 1, 12
.LucdResourceIDsEnd:
    .p2align 3
#include FUMA_INITIAL_QUERIES
#ifndef FUMA_RV64_UCD_JOURNAL_DISK
.Ljournal:
    .incbin FUMA_INITIAL_JOURNAL
.LjournalEnd:
#endif
#elif defined(FUMA_RV64_LEAP_DISK)
    call .Lread_journal
    lla a0, .Ljournal_buffer
    mv a1, s6
    call fuma_replay_graph
    tail fuma_guest_report
.Lfailure:
    li a0, 1
    tail fuma_guest_report
#include "журнал-virtio-blk.S.inc"
#elif defined(FUMA_RV64_GRAPH_JSON)
    call fuma_check_graph
    tail fuma_guest_report
#else
    lla a0, fuma_workspace_end            // Живёт отдельно от сбрасываемой арены запросов
    li a1, 0x100000
    call fuma_guest_initialize
    beqz a0, .Lfail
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

#ifdef FUMA_GUEST_TRANSFER
    // Образ ограничен разметкой RV64 и помещается в 32-разрядную длину.
    addi sp, sp, -32
    lla a0, .Lsuffix
    lla a1, .Lfinal
    sub a1, a1, a0
    mv a2, sp
    call fuma_program_digest
    bnez a0, .Lfail
    mv a0, sp
    lla a1, .LsuffixDigest
    li a2, 32
    call memcmp
    addi sp, sp, 32
    bnez a0, .Lfail
#endif
    lla s0, .Lcases
    li s1, FUMA_GUEST_COUNT
.Levaluate:
    ld a0, 0(s0)
    lwu a1, 8(s0)
    lwu a3, 12(s0)
    lwu s2, 16(s0)
    lwu s3, 20(s0)
    addi a2, s0, 24
    add s4, a2, a3
    lla a4, fuma_workspace_begin
    lla a5, fuma_workspace_end
    sub a5, a5, a4
    li a6, 0x47f00000
    li a7, 0x10000
    // Вне Swift живут только позиция, счётчик и границы эталона.
    addi sp, sp, -48
    sd s0, 0(sp)
    sd s1, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd a6, 40(sp)
    lla t0, .LrequestStack
    sd sp, 0(t0)
    lla t0, fuma_guest_exhausted
    lla t1, .Lexhausted
    sd t1, 0(t0)
    call fuma_guest_evaluate
    j .Lreturned
.Lexhausted:
    lla t0, .LrequestStack
    ld sp, 0(t0)
    ld s0, 0(sp)
    ld s1, 8(sp)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld t0, 40(sp)
    lla t1, .LmemoryError
    lla t2, .LmemoryErrorEnd
.LcopyError:
    lbu t3, 0(t1)
    sb t3, 0(t0)
    addi t1, t1, 1
    addi t0, t0, 1
    bne t1, t2, .LcopyError
    li a0, 1
    slli a0, a0, 32
    ld t1, 40(sp)
    sub t0, t0, t1
    or a0, a0, t0
.Lreturned:
    lla t0, fuma_guest_exhausted
    sd zero, 0(t0)
    lla t0, .LrequestStack
    sd zero, 0(t0)
    addi sp, sp, 48
    srli t0, a0, 32
    bne t0, s2, .Lfail
    slli t0, a0, 32
    srli t0, t0, 32
    bne t0, s3, .Lfail
    li a0, 0x47f00000
    mv a1, s4
    mv a2, s3
    call memcmp
    bnez a0, .Lfail
#ifdef FUMA_GUEST_TRANSFER
    // Длина проверена по тому же эталону, которым задан размер окна.
    li t0, 1
    beq s1, t0, .LafterTransfer
    lla a0, .Ltransfer
#if FUMA_GUEST_COUNT == 3
    li t0, 2
    bne s1, t0, .LcopyTransfer
    lla a0, .LthirdInput
.LcopyTransfer:
#endif
    li a1, 0x47f00000
    mv a2, s3
    call memcpy
.LafterTransfer:
#endif
    add s0, s4, s3
    addi s0, s0, 7
    andi s0, s0, -8
    addi s1, s1, -1
    bnez s1, .Levaluate
    li a0, 0
    tail fuma_guest_report
.Lfail:
    li a0, 1
    tail fuma_guest_report

.section .rodata
.LmemoryError:
    .ascii "предел-памяти"
.LmemoryErrorEnd:
    .pushsection .bss,"aw",@nobits
    .balign 8
.LrequestStack: .space 8
    .popsection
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
.p2align 3
#ifdef FUMA_GUEST_TRANSFER
    .section .data.cases, "aw"
    .balign 8
#endif
.Lcases:
#include FUMA_GUEST_CASES
#endif
