// RV64IM virt. Рецепт содержит поля, а гостевой UART выводит только собранные слова.
.section .text
.option norvc
.option norelax
#ifdef FUMA_RV64_JOURNAL_BLOCK
    jal ra, .Lread_journal
    lla a0, .Ljournal_buffer
    li a1, 4096
#else
    lla a0, .Ljournal
    lla a1, .Ljournal_end
    sub a1, a1, a0
#endif
    li a2, FUMA_AARCH64_ADDRESS
    li a3, FUMA_AARCH64_VERSION
    jal ra, .Lresolve
    mv s0, a0
    add s1, a0, a1
    jal ra, .Lcrc
    li t0, FUMA_AARCH64_RECIPE_CRC
    bne a0, t0, .Lfailure
    lla s2, .Loutput
    mv s3, s2
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu s4, 0(s0)
    addi s0, s0, 4
    beqz s4, .Lfailure
    li t0, 1024
    bgtu s4, t0, .Lfailure
    mv s5, s4
    mv s9, s0
    jal ra, .Lcollect_labels
    mv s0, s9
.Lword:
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu t1, 0(s0)
    addi s0, s0, 4
    bnez t1, .Lnot_label
    addi s0, s0, 4           // Маркер уже проверен первым проходом.
    j .Lword
.Lnot_label:
#ifdef FUMA_AARCH64_TEMPLATES
    li t0, 0x40000000
    beq t1, t0, .Lsemantic_word
#endif
    li s7, 0
    li s8, 0
    srli t0, t1, 31
    beqz t0, .Lfield_count
    slli t1, t1, 33
    srli t1, t1, 33
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu s8, 0(s0)
    beqz s8, .Lfailure
    li t0, 4
    bgtu s8, t0, .Lfailure
    addi s7, s0, 4
    slli t0, s8, 2
    add s0, s7, t0
    bgtu s0, s1, .Lfailure
.Lfield_count:
    beqz t1, .Lfailure
    li t2, 32
    bgtu t1, t2, .Lfailure
    li t3, 0                 // Собранное слово.
    li t4, 0                 // Занятые биты.
.Lfield:
    addi t0, s0, 12
    bgtu t0, s1, .Lfailure
    lwu a0, 0(s0)            // Смещение.
    lwu a1, 4(s0)            // Ширина.
    lwu a2, 8(s0)            // Значение без сдвига.
    addi s0, s0, 12
    srli a3, a1, 31
    beqz a3, .Lregister_field
    // Бит 31 означает переход. Бит 29 указывает на ссылку по имени метки.
    srli a3, a1, 29
    andi a3, a3, 1
    beqz a3, .Lbranch_index
    beqz a2, .Lfailure
    li a3, 1024
    bgtu a2, a3, .Lfailure
    slli a3, a2, 2
    lla a4, .Llabel_table
    add a4, a4, a3
    lwu a2, 0(a4)
    beqz a2, .Lfailure
    addi a2, a2, -1
.Lbranch_index:
    slli a1, a1, 35
    srli a1, a1, 35
    li a3, 14
    beq a1, a3, .Lbranch_width
    li a3, 19
    bne a1, a3, .Lfailure
.Lbranch_width:
    bgeu a2, s5, .Lfailure
    sub a3, s5, s4
    sub a2, a2, a3
    addi a3, a1, -1
    li a4, 1
    sll a3, a4, a3
    neg a4, a3
    blt a2, a4, .Lfailure
    bge a2, a3, .Lfailure
    slli a3, a3, 1
    addi a3, a3, -1
    and a2, a2, a3
    j .Ldirect_field
.Lregister_field:
    srli a3, a1, 30
    beqz a3, .Ldirect_field
    slli a1, a1, 34
    srli a1, a1, 34
    li a3, 5
    bne a1, a3, .Lfailure
    bgeu a2, s8, .Lfailure
    slli a3, a2, 2
    add a3, a3, s7
    lwu a2, 0(a3)
    li a3, 30
    bgtu a2, a3, .Lfailure
.Ldirect_field:
    beqz a1, .Lfailure
    bgeu a0, t2, .Lfailure
    bgtu a1, t2, .Lfailure
    add a3, a0, a1
    bgtu a3, t2, .Lfailure
    srl a3, a2, a1
    bnez a3, .Lfailure
    li a3, 1
    sll a3, a3, a1
    addi a3, a3, -1
    sll a3, a3, a0
    and a4, t4, a3
    bnez a4, .Lfailure
    or t4, t4, a3
    sll a2, a2, a0
    or t3, t3, a2
    addi t1, t1, -1
    bnez t1, .Lfield
    li t0, 0xffffffff
    bne t4, t0, .Lfailure
.Lemit_word:
    sw t3, 0(s2)
    addi s2, s2, 4
    addi s4, s4, -1
    bnez s4, .Lword
    bne s0, s1, .Lfailure
    lla s2, .Loutput_end      // Неиспользуемый хвост страницы заполнен нулями.

    li t0, 0x10000000         // UART машины virt.
.Lbyte:
    lbu t1, 5(t0)
    andi t1, t1, 0x20
    beqz t1, .Lbyte
    lbu t1, 0(s3)
    sb t1, 0(t0)
    addi s3, s3, 1
    bne s3, s2, .Lbyte
    li t1, 0x5555
    j .Lfinish
.Lfailure:
    li t1, 0x13333
.Lfinish:
    li t0, 0x100000
    sw t1, 0(t0)
.Lhalt:
    wfi
    j .Lhalt

#ifdef FUMA_AARCH64_TEMPLATES
// Узлы образуют цепочку после 12 слов проверки входа.
// Ссылки 0–2 обозначают аргументы, остальные — уже вычисленные узлы.
.Lsemantic_word:
    addi t0, s0, 12
    bgtu t0, s1, .Lfailure
    lwu t1, 0(s0)
    lwu t2, 4(s0)
    lwu t3, 8(s0)
    mv s0, t0
    li t0, 6
    bgeu t1, t0, .Lfailure
    bltu s4, t0, .Lfailure
    sub t4, s5, s4
    addi t4, t4, -12
    li t0, 5
    bgeu t4, t0, .Lfailure
    addi t0, t4, 3
    bgeu t2, t0, .Lfailure
    bgeu t3, t0, .Lfailure

    // Аргументы остаются в x0–x2, результаты идут в x11–x14.
    sltiu t0, t2, 3
    xori t0, t0, 1
    slli t0, t0, 3
    add t2, t2, t0
    sltiu t0, t3, 3
    xori t0, t0, 1
    slli t0, t0, 3
    add t3, t3, t0
    addi t4, t4, 11
    li t0, 6
    bne s4, t0, .Lsemantic_destination
    li t4, 0
.Lsemantic_destination:
    lla t0, .Lsemantic_templates
    slli t1, t1, 2
    add t0, t0, t1
    lwu t1, 0(t0)
    slli t2, t2, 5
    slli t3, t3, 16
    or t3, t3, t2
    or t3, t3, t4
    or t3, t3, t1
    j .Lemit_word

.p2align 2
.Lsemantic_templates:
    .incbin FUMA_AARCH64_TEMPLATES
#endif

// Первый проход по рецепту. 0 отмечает маркер, затем идёт идентификатор метки.
.Lcollect_labels:
    li a0, 0
    lla a5, .Llabel_table
.Lscan_record:
    beq s0, s1, .Lscan_done
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu t1, 0(s0)
    addi s0, s0, 4
    bnez t1, .Lscan_word
    bgeu a0, s5, .Lfailure
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu t0, 0(s0)
    addi s0, s0, 4
    beqz t0, .Lfailure
    li t1, 1024
    bgtu t0, t1, .Lfailure
    slli t0, t0, 2
    add t0, t0, a5
    lwu t1, 0(t0)
    bnez t1, .Lfailure
    addi t1, a0, 1
    sw t1, 0(t0)
    j .Lscan_record
.Lscan_word:
    bgeu a0, s5, .Lfailure
#ifdef FUMA_AARCH64_TEMPLATES
    // Позиции тела обязаны содержать узлы, остальные — прежние поля.
    addi t0, a0, -12
    addi t2, s5, -17
    sltu t0, t0, t2
    li t2, 0x40000000
    beqz t0, .Lscan_fields
    bne t1, t2, .Lfailure
    addi s0, s0, 12
    j .Lscan_advance
.Lscan_fields:
    beq t1, t2, .Lfailure
#endif
    srli t0, t1, 31
    beqz t0, .Lskip_fields
    slli t1, t1, 33
    srli t1, t1, 33
    addi t0, s0, 4
    bgtu t0, s1, .Lfailure
    lwu t0, 0(s0)
    beqz t0, .Lfailure
    li t2, 4
    bgtu t0, t2, .Lfailure
    slli t0, t0, 2
    addi s0, s0, 4
    add s0, s0, t0
.Lskip_fields:
    beqz t1, .Lfailure
    li t0, 32
    bgtu t1, t0, .Lfailure
    slli t0, t1, 3
    slli t1, t1, 2
    add t0, t0, t1
    add s0, s0, t0
.Lscan_advance:
    bgtu s0, s1, .Lfailure
    addi a0, a0, 1
    j .Lscan_record
.Lscan_done:
    bne a0, s5, .Lfailure
    ret

// a0: начало каталога, a1: длина, a2/a3: идентификатор и версия.
.Lresolve:
    li t0, 16
    bltu a1, t0, .Lfailure
    ld t0, 0(a0)
    li t1, 0x31304e524a4d5546  // FUMJRN01
    bne t0, t1, .Lfailure
    ld t0, 8(a0)
    addi t1, a1, -16
    srli t1, t1, 5
    bgtu t0, t1, .Lfailure
    slli t1, t0, 5
    addi t1, t1, 16          // Первый допустимый байт данных.
    addi t2, a0, 16
    li t3, 0                 // Нет выбранной записи.
.Lsearch:
    beqz t0, .Lfound
    ld t4, 0(t2)
    bne t4, a2, .Lnext_entry
    ld t4, 8(t2)
    bne t4, a3, .Lnext_entry
    bnez t3, .Lfailure
    ld t3, 16(t2)
    ld t5, 24(t2)
    bltu t3, t1, .Lfailure
    bgtu t3, a1, .Lfailure
    sub t4, a1, t3
    bgtu t5, t4, .Lfailure
    andi t4, t3, 3
    bnez t4, .Lfailure
.Lnext_entry:
    addi t2, t2, 32
    addi t0, t0, -1
    j .Lsearch
.Lfound:
    beqz t3, .Lfailure
    add a0, a0, t3
    mv a1, t5
    ret

// CRC32 (IEEE) проверяет байты выбранного рецепта до выдачи страницы.
.Lcrc:
    add t0, a0, a1
    li t1, 0xffffffff
    li t2, 0xedb88320
.Lcrc_byte:
    beq a0, t0, .Lcrc_done
    lbu t3, 0(a0)
    xor t1, t1, t3
    li t3, 8
.Lcrc_bit:
    andi t4, t1, 1
    srli t1, t1, 1
    beqz t4, .Lcrc_next
    xor t1, t1, t2
.Lcrc_next:
    addi t3, t3, -1
    bnez t3, .Lcrc_bit
    addi a0, a0, 1
    j .Lcrc_byte
.Lcrc_done:
    li t0, 0xffffffff
    xor a0, t1, t0
    ret

#ifdef FUMA_RV64_JOURNAL_BLOCK
#include "журнал-virtio-blk.S.inc"
#else
.p2align 3
.Ljournal:
    .incbin FUMA_AARCH64_JOURNAL
.Ljournal_end:
#endif
.p2align 2
.Loutput:
    .space 4096
.Loutput_end:
.p2align 2
.Llabel_table:
    .space 4100
