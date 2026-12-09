/* EL1 проверяет адрес через PAR_EL1 и два отказа доступа при PAN=1. */

.text
.Limage:
    b start
    .long 0
    .quad 0
    .quad .Lend-.Limage
    .quad 0xa
    .quad 0,0,0
    .long 0x644d5241
    .long 0
#define FUMA_VZ_PAGE_PROBE 1
.equ page_address, 0x123456789000
.equ page_index, (page_address >> 12) & 511
.arch armv8.5-a
.macro check_at mode
  at \mode, x21
  isb
  mrs x0, PAR_EL1
  tbnz x0, #0, halt
  ubfx x0, x0, #12, #36
  cmp x0, x22, lsr #12
  b.ne halt
.endm
start:
    mrs x0, CurrentEL
    cmp x0, #4
    b.ne halt
    msr DAIFSet, #15
    adr x19, page_first
    bl .LmapNormalRAM
    adr x20, .LpageL3
    add x20, x20, #(page_index * 8)
    ldr x21, =page_address
str xzr, [x20]
dsb ishst
tlbi vmalle1is
dsb ish
adr x22, page_first
orr x23, x22, #0x700
orr x23, x23, #0x40
orr x23, x23, #3
str x23, [x20]
dsb ishst
isb
msr pan, #0
isb
check_at s1e1r
check_at s1e1w
check_at s1e0r
check_at s1e0w
check_at s1e1rp
check_at s1e1wp
  at s1e1r, x21
  isb
  mrs x0, PAR_EL1
  lsr x0, x0, #56
  cmp x0, #0x44
  b.ne halt
  mrs x24, MAIR_EL1
  orr x25, x24, #0xff00
  msr MAIR_EL1, x25
  isb
  str xzr, [x20]
  dsb ishst
  tlbi vmalle1is
  dsb ish
  orr x25, x23, #4
  str x25, [x20]
  dsb ishst
  isb
  check_at s1e1r
  ldr x0, [x21]
  cmp x0, #7
  b.ne halt
  at s1e1r, x21
  isb
  mrs x0, PAR_EL1
  lsr x0, x0, #56
#ifdef FUMA_BAD_MAIR
  cmp x0, #0x44
#else
  cmp x0, #0xff
#endif
  b.ne halt
  str xzr, [x20]
  dsb ishst
  tlbi vmalle1is
  dsb ish
  msr MAIR_EL1, x24
  isb
  str x23, [x20]
  dsb ishst
  isb
  check_at s1e1r
  at s1e1r, x21
  isb
  mrs x0, PAR_EL1
  lsr x0, x0, #56
  cmp x0, #0x44
  b.ne halt
  msr pan, #1
  isb
  at s1e1rp, x21
  isb
  mrs x0, PAR_EL1
  tbz x0, #0, halt
  ubfx x0, x0, #1, #6
  cmp x0, #15
  b.ne halt
  at s1e1wp, x21
  isb
  mrs x0, PAR_EL1
  tbz x0, #0, halt
  ubfx x0, x0, #1, #6
#ifdef FUMA_BAD_AT_PERMISSION
  cmp x0, #14
#else
  cmp x0, #15
#endif
  b.ne halt
    movz x0, #8
    movk x0, #0x8400, lsl #16
    hvc #0
halt:
.Lfailure:
    wfe
    b halt
.ltorg
.balign 4096
page_first:
    .quad 7
    .space 4088
.LpageCommon:
    .quad 11
    .space 4088
#include "ram-mmu.S.inc"
.Lend:
