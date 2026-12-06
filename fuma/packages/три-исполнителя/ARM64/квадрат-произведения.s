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
  mul x11, x2, x0
  movz x12, #62259
  movk x12, #46340, lsl #16
  cmp x11, x12
  b.gt Lrange
  neg x12, x12
  cmp x11, x12
  b.lt Lrange
  mul x0, x11, x11
  mov x1, #1
  ret
Lrange:
  mov x0, #0
  mov x1, #0
  ret
