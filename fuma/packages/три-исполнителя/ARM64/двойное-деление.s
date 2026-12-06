// @generated FUMA · три-исполнителя/переводчик.json
.text
.p2align 2
.globl _fum_arithmetic
_fum_arithmetic:
  movz x8, #0x4240
  movk x8, #0xf, lsl #16
  lsl x9, x8, #1
  add x10, x0, x8
  cmp x10, x9
  b.hi Lrange
  add x10, x1, x8
  cmp x10, x9
  b.hi Lrange
  add x10, x2, x8
  cmp x10, x9
  b.hi Lrange
  cbz x1, Lrange
  sdiv x13, x0, x1
  msub x14, x13, x1, x0
  cbnz x14, Lrange
  mov x11, x13
  cbz x2, Lrange
  sdiv x13, x11, x2
  msub x14, x13, x2, x11
  cbnz x14, Lrange
  mov x0, x13
  mov x1, #1
  ret
Lrange:
  mov x0, #0
  mov x1, #0
  ret
