#if defined(FUMA_A64_SHEET_JOURNAL) || defined(FUMA_A64_UCD_DISK) || defined(FUMA_VZ_REPLAY_PAIR)
#define FUMA_BLK_BUFFER_BYTES 4096
#elif defined(FUMA_VZ_STREAM)
#ifdef FUMA_OBS_INPUT
#define FUMA_BLK_BUFFER_BYTES 4096
#else
#define FUMA_BLK_BUFFER_BYTES (4096 * FUMA_VZ_STREAM_PAGES)
#endif
#endif
#ifdef FUMA_SESSION_ARCHIVE
#if !defined(FUMA_SESSION_PAGE) || !defined(FUMA_TEST_PAGE_CACHED) || !defined(FUMA_VZ_PAGE_PAGING) || defined(FUMA_VZ_REQUEST_SECTOR)
#error "Expected session paging profile"
#endif
#define FUMA_ARCHIVE_HEADER 72
#endif
#ifndef FUMA_VZ_REQUEST_SECTOR
#define FUMA_VZ_REQUEST_SECTOR 0
#elif !defined(FUMA_VZ_EVALUATOR) || defined(FUMA_VZ_STATE_PROGRAM) || defined(FUMA_VZ_REPLAY_PAIR) || FUMA_VZ_REQUEST_SECTOR < 0 || FUMA_VZ_REQUEST_SECTOR > 65533
#error "Invalid single graph request sector"
#endif
#ifdef FUMA_VZ_STATE_PROGRAM
#ifndef FUMA_VZ_STATE_PAGES
#define FUMA_VZ_STATE_PAGES 1
#endif
// Один буфер чтения. Число байтов со статусом помещается в 16 бит.
#if FUMA_VZ_STATE_PAGES < 1 || FUMA_VZ_STATE_PAGES > 15
#error "FUMA_VZ_STATE_PAGES outside 1..15"
#endif
#if defined(FUMA_VZ_STATE_CAPACITY) && FUMA_VZ_STATE_PAGES != 1
#error "Paged VirtIO requires a single page buffer"
#endif
#if defined(FUMA_VZ_LOAD_PROGRAM) && (defined(FUMA_VZ_STATE_CAPACITY) || FUMA_VZ_STATE_PAGES != 1)
#error "Program loading requires one journal page before code"
#endif
#define FUMA_STATE_BYTES (FUMA_VZ_STATE_PAGES * 4096)
#define FUMA_STATE_SECTORS (FUMA_STATE_BYTES / 512)
#ifdef FUMA_CALL_STORE
#if !defined(FUMA_VZ_STATE_CAPACITY) || FUMA_CALL_SLOTS < 2 || FUMA_CALL_SLOTS > 5
#error "Call records and initial snapshot must leave a journal slot on page one"
#endif
#define FUMA_SNAPSHOT_OFFSET ((FUMA_CALL_SLOTS + 1) * 512)
#else
#define FUMA_SNAPSHOT_OFFSET 512
#endif
#define FUMA_JOURNAL_OFFSET (FUMA_SNAPSHOT_OFFSET + 512)
#endif
#if defined(FUMA_TIMER_SAVE) || defined(FUMA_VZ_PAGE_PROBE) || defined(FUMA_A64_UCD_DISK_WRITE) || (defined(FUMA_VZ_STREAM) && defined(FUMA_VZ_WRITE)) || defined(FUMA_VZ_INPUT_SNAPSHOT) || defined(FUMA_MEDIA_EDITOR)
#define FUMA_BLK_FLUSH_REQUIRED
#endif
// Один запрос VirtIO Block. Транспорт задаёт регистры, формат очереди общий.
.macro queue_address label, offset
    adr x10, \label
    str w10, [x9, #\offset]
    lsr x10, x10, #32
    str w10, [x9, #(\offset + 4)]
.endm

.macro block_features_low device_select, device_features, driver_select, driver_features
    str wzr, [x9, #\driver_select]
#ifdef FUMA_BLK_FLUSH_REQUIRED
    str wzr, [x9, #\device_select]
    ldr w11, [x9, #\device_features]
#ifdef FUMA_TEST_MASK_BLOCK_FLUSH
    bic w11, w11, #(1 << 9)
#endif
    tbnz w11, #5, .LblockError // VIRTIO_BLK_F_RO
    tbz w11, #9, .LblockError // VIRTIO_BLK_F_FLUSH
    mov w11, #(1 << 9)
    str w11, [x9, #\driver_features]
#else
    str wzr, [x9, #\driver_features]
#endif
.endm

.p2align 2
.LreadOperand:
#ifdef FUMA_VZ_BLOCK
    // PCI memory aperture in the checked VZ guest profile.
    mov x19, x9
    ldrh w10, [x19, #4]
    bic w10, w10, #7
    strh w10, [x19, #4]
    ldrb w10, [x15, #4]
#ifdef FUMA_A64_SHEET_DISPLAY
    cmp x6, #1
    b.ne .LblockNotifyBAR
#endif
#ifdef FUMA_VZ_GPU
    ldrb w11, [x8, #4]
#ifdef FUMA_A64_SHEET_DISPLAY
    b .LcheckNotifyBAR
.LblockNotifyBAR:
    ldrb w11, [x16, #4]
.LcheckNotifyBAR:
#endif
#else
    ldrb w11, [x16, #4]
#endif
    cmp w10, w11
    b.ne .LblockError
    cmp w10, #5
    b.hi .LblockError
    add x12, x19, w10, uxtw #2
    ldr w11, [x12, #0x10]
    tbnz w11, #0, .LblockError
    and w11, w11, #6
    cmp w11, #4
    b.ne .Lbar32
    cmp w10, #5
    b.eq .LblockError
    mov w11, #1
    str w11, [x12, #0x14]
    mov x11, #0x100000000
    b .LwriteBar
.Lbar32:
    mov w11, #0x50000000
.LwriteBar:
#if defined(FUMA_A64_SHEET_DISPLAY) || defined(FUMA_A64_HID_JOURNAL) || defined(FUMA_CYCLE_DIAGNOSTICS)
    // Два устройства получают непересекающиеся окна MMIO.
    add x11, x11, x6, lsl #21
#endif
    str w11, [x12, #0x10]
    ldr w10, [x12, #0x10]
    and w10, w10, #0xfffffff0
    cmp w10, w11
    b.ne .LblockError
    ldr w10, [x15, #12]
    cmp w10, #0x38
    b.lo .LblockError
    ldr w10, [x15, #8]
    add x9, x11, x10
#ifdef FUMA_VZ_STATE_CAPACITY
    // Профиль Apple VM размещает конфигурацию диска в том же BAR.
    ldrb w12, [x8, #4]
    ldrb w13, [x15, #4]
    cmp w12, w13
    b.ne .LblockError
    ldr w12, [x8, #12]
    cmp w12, #8
    b.lo .LblockError
    ldr w12, [x8, #8]
    add x8, x11, x12
#endif
#ifdef FUMA_VZ_GPU
#ifdef FUMA_A64_SHEET_DISPLAY
    cmp x6, #1
    b.ne .LconfigureBlock
#endif
    // База BAR нужна и после чтения возможностей в w11.
    mov x24, x11
    ldr w10, [x8, #12]
    cmp w10, #16
    b.lo .LblockError
    ldr w10, [x8, #8]
    add x8, x11, x10
    ldrh w10, [x19, #4]
    orr w10, w10, #2 // Memory Space Enable. Проба не использует DMA.
    strh w10, [x19, #4]
    dsb sy
    str wzr, [x9]
    ldr w11, [x9, #4]
    tbnz w11, #0, .LblockError // VIRTIO_GPU_F_VIRGL
    mov w10, #1
    str w10, [x9]
    ldr w11, [x9, #4]
    tbz w11, #0, .LblockError // VIRTIO_F_VERSION_1
    ldrb w10, [x9, #0x15]
    ldr w11, [x8, #8]
    ldr w12, [x8, #12]
    ldrb w13, [x9, #0x15]
    cmp w10, w13
    b.ne .LblockError
    cmp w11, #1
    b.ne .LblockError
    cmp w12, #FUMA_GPU_CAPSETS
    b.ne .LblockError
    b .LgpuDisplayInfo
#endif
#ifdef FUMA_A64_SHEET_DISPLAY
.LconfigureBlock:
#endif
    ldr w17, [x16, #16]
    ldr w18, [x16, #12]
    ldr w10, [x16, #8]
    add x16, x11, x10
    ldrh w10, [x19, #4]
    orr w10, w10, #6
    strh w10, [x19, #4]

    strb wzr, [x9, #0x14]
.LwaitResetPCI:
    ldrb w10, [x9, #0x14]
    cbnz w10, .LwaitResetPCI
    mov w10, #3
    strb w10, [x9, #0x14]
    mov w10, #1
    str w10, [x9]
    ldr w11, [x9, #4]
    tbz w11, #0, .LblockError
#ifdef FUMA_MEDIA_EDITOR
    cmp x6, #2
    b.ne .LmediaBlockFeatures
    str wzr, [x9, #8]
    str wzr, [x9, #0xc]
    b .LmediaFeaturesReady
.LmediaBlockFeatures:
#endif
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cbz x6, 1f
    str wzr, [x9, #8]
    str wzr, [x9, #0xc]
    b 2f
1:
#endif
    block_features_low 0, 4, 8, 0xc
#ifdef FUMA_CYCLE_DIAGNOSTICS
2:
#endif
#ifdef FUMA_MEDIA_EDITOR
.LmediaFeaturesReady:
#endif
    str w10, [x9, #8]
    str w10, [x9, #0xc]
    mov w10, #11
    strb w10, [x9, #0x14]
    ldrb w10, [x9, #0x14]
    tbz w10, #3, .LblockError
#ifdef FUMA_VZ_CONSOLE
#include "консоль-vz.S.inc"
#endif

    strh wzr, [x9, #0x16]
    ldrh w10, [x9, #0x18]
    cmp w10, #4
    b.lo .LblockError
    mov w10, #4
    strh w10, [x9, #0x18]
#ifdef FUMA_A64_HID_JOURNAL
    cmp x6, #2
    b.ne .LblockQueueAddress
    queue_address .LinputDesc, 0x20
    queue_address .LinputAvail, 0x28
    queue_address .LinputUsed, 0x30
    b .LpciQueueNotify
.LblockQueueAddress:
#endif
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cbz x6, 1f
    queue_address .LtxDesc, 0x20
    queue_address .LtxAvail, 0x28
    queue_address .LtxUsed, 0x30
    b 2f
1:
#endif
    queue_address .Ldesc, 0x20
    queue_address .Lavail, 0x28
    queue_address .Lused, 0x30
#ifdef FUMA_CYCLE_DIAGNOSTICS
2:
#endif
#ifdef FUMA_A64_HID_JOURNAL
.LpciQueueNotify:
#endif
    ldrh w10, [x9, #0x1e]
    mul x10, x10, x17
    tst x10, #1
    b.ne .LblockError
    add x11, x10, #2
    cmp x11, x18
    b.hi .LblockError
    add x16, x16, x10
#ifdef FUMA_CYCLE_DIAGNOSTICS
    cbnz x6, .LsendReserve
#endif
#else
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
    block_features_low 0x14, 0x10, 0x24, 0x20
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
#endif

#ifdef FUMA_A64_HID_JOURNAL
    cmp x6, #2
    b.eq .LinitInputQueue
#endif
    adr x10, .Ldesc
    adr x11, .Lrequest
    str x11, [x10]
    adr x11, .Lsector
    str x11, [x10, #16]
    adr x11, .LrequestStatus
    str x11, [x10, #32]
#ifdef FUMA_VZ_STATE_CAPACITY
    // capacity измеряется в секторах по 512 байт. Принимаем целые страницы.
    ldrb w12, [x9, #0x15]
    ldr w13, [x8]
    ldr w14, [x8, #4]
    ldrb w11, [x9, #0x15]
    cmp w11, w12
    b.ne .LblockError
    cbnz w14, .LblockError
    cbz w13, .LblockError
    tst w13, #7
    b.ne .LblockError
#ifdef FUMA_VZ_STREAM
    // Поток занимает устройство целиком. Не принимаем совпадение одного префикса.
#ifdef FUMA_OBS_INPUT
    cmp w13, #(FUMA_VZ_STREAM_PAGES * 8)
    adr x10, .LobsNotify
    str x16, [x10]
#else
    cmp w13, #(FUMA_BLK_BUFFER_BYTES / 512)
#endif
    b.eq .LstreamCapacityOK
    mov w0, #4
    ret
.LstreamCapacityOK:
#else
    mov w23, w13
#endif
#endif
    dmb sy
    mov w10, #1
#ifdef FUMA_VZ_BLOCK
    strh w10, [x9, #0x1c]
    mov w11, #15
    strb w11, [x9, #0x14]
#else
    str w10, [x9, #0x44]
    mov w11, #15
    str w11, [x9, #0x70]
#endif

#if defined(FUMA_VZ_WRITE) || defined(FUMA_TIMER_SAVE) || defined(FUMA_TIMER_REPLAY) || defined(FUMA_A64_UCD_DISK)
    mov x27, x9
    mov x28, x16
#endif
    mov x26, x30
    mov w12, #1
#ifdef FUMA_SESSION_PAGE
    mov w13, #2049
#elif defined(FUMA_VZ_PAGE_PAGING)
    mov w13, #1537
#elif defined(FUMA_VZ_PAGE_PROBE)
    mov w13, #(40 * 512 + 1)
#elif defined(FUMA_CYCLE_DISK)
// До семи каталогов перед первой страницей. Последняя страница занимает 104–111.
// Сектор 112 резервирует ещё один выпуск после двух обрывов.
#if defined(FUMA_SUB_EVOLVE) || defined(FUMA_SUB_INHERIT)
#define FUMA_CYCLE_READ_BYTES (152 * 512)
#elif defined(FUMA_SUB_DISK)
#define FUMA_CYCLE_READ_BYTES (136 * 512)
#elif defined(FUMA_TRANSLATOR_RECORD)
#define FUMA_CYCLE_READ_BYTES (124 * 512)
#else
#define FUMA_CYCLE_READ_BYTES (113 * 512)
#endif
    ldr w13, =(FUMA_CYCLE_READ_BYTES + 1)
#elif defined(FUMA_VZ_LOAD_PROGRAM)
    mov w13, #20481
#elif defined(FUMA_VZ_STATE_PROGRAM)
    adr x10, .Ldesc
    ldr w13, [x10, #24]
    add w13, w13, #1
#elif defined(FUMA_BLK_BUFFER_BYTES)
#if FUMA_BLK_BUFFER_BYTES > 65535
    mov w13, #((FUMA_BLK_BUFFER_BYTES + 1) & 65535)
    movk w13, #((FUMA_BLK_BUFFER_BYTES + 1) >> 16), lsl #16
#else
    mov w13, #(FUMA_BLK_BUFFER_BYTES + 1)
#endif
#elif defined(FUMA_VZ_EVALUATOR)
    mov w13, #1025
#else
    mov w13, #513
#endif
    bl .LsubmitBlock
    cbz w0, .LreadByte
    mov w0, #-1
    b .LreadDone
.LreadByte:
#ifdef FUMA_MEDIA_WINDOW
    adr x10, .Lsector
    ldrb w11, [x10]
    cmp w11, #49
    b.ne .Lfailure
    ldrb w20, [x10, #1]
    cmp w20, #12
    b.ne .Lfailure
    adr x10, .Ldesc
    mov w11, #16
    str w11, [x10, #8]
    mov w22, #0
.LpresentMedia:
    adr x10, .Lrequest
    mov w11, #4
    orr w11, w11, w22, lsl #8
    str w11, [x10, #8]
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    uxth w12, w12
    mov w13, #513
    bl .LsubmitBlock
    cbnz w0, .Lfailure
    adr x10, .LmediaTransitions
    ldrb w22, [x10, x22]
    cmp w22, w20
    b.lo .LpresentMedia
    b .Lfailure
.LmediaTransitions:
#include FUMA_MEDIA_TABLE
    .if (. - .LmediaTransitions) != 12
    .error "Неверная длина таблицы видеопереходов FUMA"
    .endif
#endif
#if !defined(FUMA_TIMER_SAVE) && !defined(FUMA_TIMER_REPLAY) && !defined(FUMA_VZ_GRAPH_RECORD) && !defined(FUMA_VZ_EVALUATOR) && !defined(FUMA_VZ_PAGE_PROBE) && !defined(FUMA_A64_SHEET_JOURNAL) && !defined(FUMA_VZ_STREAM) && !defined(FUMA_A64_UCD_DISK) && !defined(FUMA_VZ_INPUT_SNAPSHOT)
    adr x10, .Lsector
    ldrb w0, [x10]
#ifndef FUMA_VZ_SAVED_RESULT
    sub w0, w0, #48
    cmp w0, #9
    csinv w0, w0, wzr, ls
#endif
#endif
.LreadDone:
    ret x26

#ifdef FUMA_VZ_WRITE
.LwriteResult:
#ifndef FUMA_VZ_EVALUATOR
    adr x10, .Lsector
#ifdef FUMA_VZ_GRAPH_RECORD
    adr x11, .LresultMagic
    ldr x11, [x11]
    str x11, [x10]
    stp x0, x1, [x10, #8]
    mov x11, #24
#else
    strb w0, [x10]
    mov x11, #1
#endif
.LclearSector:
    strb wzr, [x10, x11]
    add x11, x11, #1
    cmp x11, #512
    b.lo .LclearSector
#endif
#ifdef FUMA_VZ_FDT
    ldp w11, w12, [x29]
    rev w11, w11
    movz w13, #0xfeed
    movk w13, #0xd00d, lsl #16
    cmp w11, w13
    b.ne .LblockError
    rev w12, w12
    cmp w12, #40
    b.lo .LblockError
    cmp w12, #16384
    b.hi .LblockError
    mov w11, #0
.LcopyFDT:
    ldrb w13, [x29, x11]
    strb w13, [x10, x11]
    add w11, w11, #1
    cmp w11, w12
    b.lo .LcopyFDT
#ifdef FUMA_VZ_FDT_RAM_RECEIPT
    mov w14, #16352
    cmp w12, w14
    b.hi .LblockError
    add x14, x10, #16384
    adr x15, .Limage
    ldr x16, [x15, #16]
    stp x15, x16, [x14, #-32]
    stp x29, x12, [x14, #-16]
#elif defined(FUMA_VZ_FDT_GIC_RECEIPT)
    mov w14, #16380
    cmp w12, w14
    b.hi .LblockError
    mov x15, #0x10000000 // Дистрибьютор GIC Apple VM
    ldr w16, [x15, #4] // GICD_TYPER
    str w16, [x10, x14]
#endif
    adr x10, .Ldesc
    mov w11, #16384
    str w11, [x10, #24]
#endif
#ifdef FUMA_VZ_CPU
    ldr x11, .LcpuRecordMagic
    str x11, [x10]
    mrs x11, CurrentEL
    mrs x12, MIDR_EL1
    stp x11, x12, [x10, #8]
    mrs x11, ID_AA64PFR0_EL1
    mrs x12, ID_AA64ISAR0_EL1
    stp x11, x12, [x10, #24]
    mrs x11, ID_AA64ISAR1_EL1
    mrs x12, ID_AA64MMFR0_EL1
    stp x11, x12, [x10, #40]
#ifdef FUMA_VZ_CPU_EXTENDED
#if defined(FUMA_CRC_FEATURE) || defined(FUMA_VZ_SIMD_SHIFT)
#error Расширенный профиль пересекается с областью результата пробы
#endif
    .set .LcpuRegisterOffset, 56
    .macro FUMA_CPU_REGISTER reg
    mrs x11, \reg
    str x11, [x10, #.LcpuRegisterOffset]
    .set .LcpuRegisterOffset, .LcpuRegisterOffset + 8
    .endm
#include "cpu-profile-extended.S.inc"
#ifdef FUMA_VZ_CPU_EXTRA_ID
#include "cpu-profile-extra-id.S.inc"
#ifdef FUMA_VZ_CPU_MORE_ID
#include FUMA_VZ_CPU_MORE_ID
#endif
#endif
#ifdef FUMA_VZ_CPU_CONTROL
    FUMA_CPU_REGISTER CNTKCTL_EL1
    FUMA_CPU_REGISTER CPACR_EL1
    FUMA_CPU_REGISTER SCTLR_EL1
#ifdef FUMA_VZ_CPU_CACHE_ID
    FUMA_CPU_REGISTER CLIDR_EL1
#ifdef FUMA_VZ_CPU_CTR
    FUMA_CPU_REGISTER CTR_EL0
#endif
#endif
#endif
    .if .LcpuRegisterOffset > 512
    .error "CPU profile exceeds one sector"
    .endif
    .purgem FUMA_CPU_REGISTER
#endif
#ifdef FUMA_CRC_FEATURE
    // ID_AA64ISAR0_EL1.CRC32 занимает биты [19:16].
    mrs x11, ID_AA64ISAR0_EL1
    ubfx x11, x11, #16, #4
    cmp x11, #FUMA_CRC_FEATURE
    b.ne .LblockError
    adr x11, .LcrcInput
    mov w12, #-1
    mov w13, #9
.LcrcLoop:
    ldrb w14, [x11], #1
#ifdef FUMA_CRC32B_WORD
    .inst FUMA_CRC32B_WORD
#else
    crc32b w12, w12, w14
#endif
    subs w13, w13, #1
    b.ne .LcrcLoop
    mvn w12, w12
    str w12, [x10, #56]
#endif
#ifdef FUMA_VZ_SIMD_SHIFT
    // Разрешаем AdvSIMD на EL1 и восстанавливаем настройки после пробы.
    mrs x12, CPACR_EL1
    orr x13, x12, #(3 << 20)
    msr CPACR_EL1, x13
    isb
    adr x11, .LshlInput
    ldr q1, [x11]
    shl v0.4s, v1.4s, #FUMA_VZ_SIMD_SHIFT
    umov x11, v0.d[0]
    umov x13, v0.d[1]
    stp x11, x13, [x10, #64]
    msr CPACR_EL1, x12
    isb
#endif
#endif
#endif
#if defined(FUMA_VZ_WRITE) || defined(FUMA_TIMER_SAVE)
.LwriteSector:
#ifdef FUMA_VZ_EVALUATOR
#ifdef FUMA_VZ_STATE_PROGRAM
    mov x0, x21
#else
    mov x0, #(FUMA_VZ_REQUEST_SECTOR + 2)
#endif
    adr x10, .Ldesc
    mov w11, #512
    str w11, [x10, #24]
#else
    mov x0, #1
#endif
#ifdef FUMA_MEDIA_EDITOR
.LwriteSnapshotPair:
    adr x10, .Ldesc
    mov w11, #1024
    str w11, [x10, #24]
    b .LwriteSnapshotRequest
#endif
.LwriteSnapshotSector:
#ifdef FUMA_A64_SHEET_JOURNAL
    adr x10, .Ldesc
    mov w11, #512
    str w11, [x10, #24]
#endif
.LwriteSnapshotRequest:
    mov x9, x27
    mov x16, x28
    adr x10, .Lrequest
    mov w11, #1
    str w11, [x10]
    str x0, [x10, #8]
    adr x10, .Ldesc
    strh w11, [x10, #28]
#ifdef FUMA_BLK_FLUSH_REQUIRED
    strh w11, [x10, #14] // Цепочка записи: заголовок, сектор, статус.
#endif
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    adr x10, .Lavail
    ldrh w12, [x10, #2]
    add w12, w12, #1
    uxth w12, w12
    mov w13, #1
#ifdef FUMA_BLK_FLUSH_REQUIRED
    mov x23, x30
    bl .LsubmitBlock
    mov x30, x23
    cbnz w0, .LblockError
#ifdef FUMA_VZ_INPUT_SNAPSHOT
    // Сброс требуется после последнего сектора.
    cmp x20, x21
    b.eq .LflushInputSnapshot
    ret
.LflushInputSnapshot:
#endif
    adr x10, .Lrequest
#ifdef FUMA_GUEST_TIMING
    adr x10, .LinputResponse
    isb
    mrs x11, cntvct_el0
    str x11, [x10, #472]
    // Стенд моделирует отказ до отправки FLUSH, только после успешной записи.
    ldrb w11, [x10, #506]
    cmp w11, #0xe2
    b.ne 9f
    mov w11, #0xe3
    strb w11, [x10, #506]
    b .LblockError
9:
    adr x10, .Lrequest
#endif
    mov w11, #4 // VIRTIO_BLK_T_FLUSH
    str w11, [x10]
    str xzr, [x10, #8]
    adr x10, .Ldesc
    mov w11, #2
    strh w11, [x10, #14] // Цепочка FLUSH: заголовок, статус.
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    add w12, w12, #1
    uxth w12, w12
    mov w13, #1
#endif
#endif

#ifdef FUMA_TIMER_REPLAY
.LreadPreviousTimerSector:
    adr x10, .Lrequest
    ldr x11, [x10, #8]
    cmp x11, #1
    b.ne .Lfailure
    mov x11, #2
    str x11, [x10, #8]
    adr x10, .Lavail
    strh wzr, [x10, #6] // Второй элемент кольца использует ту же цепочку дескрипторов.
    adr x10, .LrequestStatus
    mov w11, #255
    strb w11, [x10]
    mov x9, x27
#ifdef FUMA_VZ_BLOCK
    mov x16, x28
#endif
    mov w12, #2
    mov w13, #513
#endif

.macro submit_split_queue avail, used, status
    adr x11, \avail
    dmb sy
    strh w12, [x11, #2]
    dmb sy
#ifdef FUMA_VZ_BLOCK
    strh wzr, [x16]
#else
    str wzr, [x9, #0x50]
#endif
    adr x11, \used
.LwaitUsed\@:
    ldrh w10, [x11, #2]
    cmp w10, w12
    b.eq .LrequestUsed\@
    sub w0, w12, #1
    cmp w10, w0, uxth
    b.eq .LwaitUsed\@
    b .LblockError
.LrequestUsed\@:
    dmb sy
    sub w10, w12, #1
    and w10, w10, #3
    add x11, x11, w10, uxtw #3
    ldr w10, [x11, #4]
    cbnz w10, .LblockError
    ldr w10, [x11, #8]
    cmp w10, w13
    b.ne .LblockError
    adr x10, \status
    ldrb w0, [x10]
#if defined(FUMA_GUEST_TIMING) || defined(FUMA_TRANSLATOR_TEST_IOERR)
    // Имитируем IOERR только после настоящего успешного ответа на FLUSH.
    cbnz w0, 7f
    adr x11, .LrequestStatus
    cmp x10, x11
    b.ne 7f
    adr x10, .Lrequest
    ldr w11, [x10]
    cmp w11, #4
    b.ne 7f
#ifdef FUMA_TRANSLATOR_TEST_IOERR
    subs w20, w20, #1
    b.ne 7f
    mov w20, #-1
#else
    adr x10, .LinputResponse
    ldrb w11, [x10, #506]
    cmp w11, #0xe4
    b.ne 7f
    mov w11, #0xe5
    strb w11, [x10, #506]
#endif
    mov w0, #1
7:
#endif
#ifdef FUMA_SUB_IO
    cbz w0, .LcountCompleted
#endif
    ret
.endm

.LsubmitBlock:
#ifdef FUMA_AUTO_ADVANCE
    // После создания отображения каждый запрос обязан сохранить MMU.
    adrp x10, .LcodeL2
    ldr x10, [x10, :lo12:.LcodeL2]
    cbz x10, 9f
    mrs x10, SCTLR_EL1
    tst x10, #1
    b.eq .Lfailure
9:
#endif
    submit_split_queue .Lavail, .Lused, .LrequestStatus

#ifdef FUMA_SUB_IO
// Пять u16 в порядке чтения, записи, FLUSH, прочитанные и записанные секторы.
.balign 8
.LioReport:
    .ascii "FUMIO1"
.LioCounts:
    .zero 10
.LcountCompleted:
    adr x10, .Lrequest
    ldr w11, [x10]
    adr x10, .LioCounts
    cmp w11, #4
    b.eq 1f
    cmp w11, #1
    b.hi .Lfailure
    add x10, x10, x11, lsl #1
    adr x11, .Ldesc
    ldr w13, [x11, #24]
    tst w13, #511
    b.ne .Lfailure
    ldrh w11, [x10, #6]
    add w11, w11, w13, lsr #9
    cmp w11, #16, lsl #12
    b.hs .Lfailure
    strh w11, [x10, #6]
    b 2f
1:  add x10, x10, #4
2:  ldrh w11, [x10]
    add w11, w11, #1
    cmp w11, #16, lsl #12
    b.hs .Lfailure
    strh w11, [x10]
    ret
#endif

#ifdef FUMA_A64_HID_JOURNAL
.LsubmitInput:
    submit_split_queue .LinputAvail, .LinputUsed, .LinputStatus
#endif

#ifdef FUMA_CYCLE_DIAGNOSTICS
// Custom VirtIO подтверждает получение сообщения одним байтом.
.LdispatchTx:
#ifdef FUMA_AUTO_ADVANCE
    ldr x16, .LtxNotify
    cbnz x16, .LpublishTx
#endif
    b .LselectVirtioPCI
.LsendReserve:
    adr x10, .LtxDesc
    adr x11, .LtxMessage
    str x11, [x10]
    adr x11, .LtxAck
    str x11, [x10, #16]
    mov w11, #1
    dmb sy
    strh w11, [x9, #0x1c]
    mov w12, #15
    strb w12, [x9, #0x14]
#ifdef FUMA_AUTO_ADVANCE
    adr x10, .LtxNotify
    str x16, [x10]
    adr x10, .LtxPreparing
    ldr w11, [x10]
    str wzr, [x10]
    cbnz w11, .LtxConfigured
.LpublishTx:
    adrp x10, .LcodeL2
    ldr x10, [x10, :lo12:.LcodeL2]
    cbz x10, 8f
    mrs x10, SCTLR_EL1
    tst x10, #1
    b.eq .Lfailure
8:
    adr x10, .LtxAvail
    ldrh w13, [x10, #2]
    add w13, w13, #1
    dmb sy
    strh w13, [x10, #2]
#else
    mov w13, #1
#endif
    dsb sy
    strh wzr, [x16]
    adr x10, .LtxUsed
1:  ldrh w12, [x10, #2]
    cmp w12, w13
    b.eq 2f
    sub w11, w13, #1
    cmp w12, w11
    b.eq 1b
    b .Lfailure
2:  dmb sy
    sub w13, w13, #1
    and w13, w13, #3
    add x10, x10, x13, lsl #3
    ldr w12, [x10, #4]
    cbnz w12, .Lfailure
    ldr w12, [x10, #8]
    cmp w12, #1
    b.ne .Lfailure
    adr x10, .LtxAck
    ldrb w12, [x10]
#ifdef FUMA_AUTO_ADVANCE
    ldr w10, .LaskHistory
    cmp w10, #2
    b.eq .LhistoryReply
#endif
    cmp w12, #1
    b.ne .Lfailure
    b .Lstop
    .balign 16
.LtxDesc:
    .quad 0
    .long .LtxEnd - .LtxMessage
    .short 1, 1
    .quad 0
    .long 1
    .short 2, 0
    .zero 32
.LtxAvail:
#ifdef FUMA_AUTO_ADVANCE
    .short 1, 0
#else
    .short 1, 1
#endif
    .zero 12
.LtxUsed:
    .zero 40
.LtxMessage:
    .ascii "FUMA:RESERVE:99\n"
.LtxEnd:
.LtxAck: .byte 0
#ifdef FUMA_AUTO_ADVANCE
    .balign 8
.LtxNotify: .quad 0
.LtxPreparing: .word 0
#endif
    .balign 4
#endif
.LblockError:
    mov w0, #-1
    ret

#ifdef FUMA_VZ_CPU
    .balign 8
.LcpuRecordMagic:
#if defined(FUMA_VZ_CPU_CTR)
    .ascii "FUMAARM6"
#elif defined(FUMA_VZ_CPU_CACHE_ID)
    .ascii "FUMAARM5"
#elif defined(FUMA_VZ_CPU_CONTROL)
    .ascii "FUMAARM4"
#elif defined(FUMA_VZ_CPU_EXTRA_ID)
    .ascii "FUMAARM3"
#elif defined(FUMA_VZ_CPU_EXTENDED)
    .ascii "FUMAARM2"
#else
    .ascii "FUMAARM1"
#endif
#ifdef FUMA_VZ_SIMD_SHIFT
    .p2align 4
.LshlInput:
    .long 1, -1, 0x40000000, 0x80000000
#endif
#ifdef FUMA_CRC_FEATURE
.LcrcInput:
    .ascii "123456789"
    .balign 4
#endif
#endif
.LvirtioMagic:
    .long 0x74726976
.balign 16
.Ldesc:
    .quad 0
#ifdef FUMA_MEDIA_MP4
    .long .LmediaEnd - .Lrequest
#else
    .long 16
#endif
    .short 1, 1
    .quad 0
#ifdef FUMA_SESSION_PAGE
    .long 2048
#elif defined(FUMA_VZ_PAGE_PAGING)
    .long 1536
#elif defined(FUMA_VZ_PAGE_PROBE)
    .long 40 * 512
#elif defined(FUMA_CYCLE_DISK)
    .long FUMA_CYCLE_READ_BYTES
#elif defined(FUMA_VZ_LOAD_PROGRAM)
    .long 20480
#elif defined(FUMA_VZ_STATE_PROGRAM)
    .long FUMA_STATE_BYTES
#elif defined(FUMA_BLK_BUFFER_BYTES)
    .long FUMA_BLK_BUFFER_BYTES
#elif defined(FUMA_VZ_EVALUATOR)
    .long 1024
#else
    .long 512
#endif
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
#ifdef FUMA_SESSION_ARCHIVE
    .quad FUMA_ARCHIVE_HEADER
#elif defined(FUMA_METAL_PROBE_INPUT)
    .quad FUMA_METAL_PROBE_INPUT
#elif defined(FUMA_VZ_SAVED_RESULT) || defined(FUMA_TIMER_REPLAY) || defined(FUMA_TIMER_SAVE)
    .quad 1
#else
    .quad FUMA_VZ_REQUEST_SECTOR
#endif
#ifdef FUMA_MEDIA_MP4
    .incbin FUMA_MEDIA_MP4
.LmediaEnd:
    .balign 8
#endif
.Lsector:
#ifdef FUMA_VZ_FDT
    .zero 16384
#elif defined(FUMA_SESSION_PAGE)
    .zero 2048
#elif defined(FUMA_VZ_PAGE_PAGING)
    .zero 1536
#elif defined(FUMA_VZ_PAGE_PROBE)
    .zero 40 * 512
#elif defined(FUMA_CYCLE_DISK)
    .zero FUMA_CYCLE_READ_BYTES
#elif defined(FUMA_VZ_LOAD_PROGRAM)
    .zero 20480
#elif defined(FUMA_VZ_STATE_PROGRAM)
    .zero FUMA_STATE_BYTES
#ifdef FUMA_VZ_STATE_CAPACITY
    .zero FUMA_JOURNAL_OFFSET
#endif
#elif defined(FUMA_BLK_BUFFER_BYTES)
    .zero FUMA_BLK_BUFFER_BYTES
#elif defined(FUMA_VZ_EVALUATOR)
    .zero 1024
#else
    .zero 512
#endif
.LrequestStatus:
    .byte 0xff
