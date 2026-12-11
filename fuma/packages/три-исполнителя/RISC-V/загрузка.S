// Вход virt: один hart, PC на первом байте загруженного .text, стек не используется.
.section .text
.option norvc
.option norelax
#ifdef FUMA_RV64_GRAPH_MACHINE
.set table_offset, 8192
#else
.set table_offset, 1024
#endif
.set row_size, 40
.set uart_base, 0x10000000
.set uart_lsr, 5
.set uart_tx_ready, 0x20
.set finisher_base, 0x100000
.if FUMA_RV64_ROW_COUNT < 1 || FUMA_RV64_ROW_COUNT > 2047
    .error "RV64 table must contain 1..2047 rows"
.endif
    auipc s0, table_offset / 4096
    addi s0, s0, table_offset % 4096
    ld s1, 0(s0)
    addi t2, zero, FUMA_RV64_ROW_COUNT
    bne s1, t2, rv64_report_failure
    addi s0, s0, 8
.Lnext:
    ld a0, 0(s0)
    ld a1, 8(s0)
    ld a2, 16(s0)
    jal ra, .Lgraph
    ld t0, 24(s0)
    ld t1, 32(s0)
    bne a0, t0, rv64_report_failure
    bne a1, t1, rv64_report_failure
    addi s0, s0, row_size
    addi s1, s1, -1
    bnez s1, .Lnext
    li t1, 0x0a4b4f3a414d5546 // FUMA:OK\n
    li t4, 0x5555
    j rv64_report
rv64_report_failure:
    li t1, 0x0a4f4e3a414d5546 // FUMA:NO\n
    li t4, 0x13333
rv64_report:
    li t0, uart_base
.Lbyte:
    lbu t2, uart_lsr(t0)
    andi t2, t2, uart_tx_ready
    beqz t2, .Lbyte
    sb t1, 0(t0)
    srli t1, t1, 8
    bnez t1, .Lbyte
    li t0, finisher_base
    sw t4, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

.p2align 2
.Lgraph:
#ifdef FUMA_RV64_GRAPH_MACHINE
    .incbin FUMA_RV64_GRAPH_MACHINE
#else
#include FUMA_RV64_GRAPH
#endif
.org table_offset
.Ltable:
#include FUMA_RV64_CASES
.Ltable_end:
.if .Ltable_end - .Ltable != 8 + row_size * FUMA_RV64_ROW_COUNT
    .error "RV64 table size does not match the compiled row count"
.endif
