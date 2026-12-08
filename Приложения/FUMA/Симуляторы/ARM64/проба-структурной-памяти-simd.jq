def bytes: map(tostring) | join(",");

"first_access:",
(to_entries[] | .key as $i | .value as $case
 | ($case.memory | length) as $size
 | "    adr x3, buffer\($i)+16+(\($case.baseStart // 0))",
   "    adr x4, registers\($i)",
   ($case.registerNumbers | to_entries[]
    | if $case.read then "    movi v\(.value).16b, #255"
      else "    ldr q\(.value), [x4,#\(.key*16)]" end),
   "    .inst 0x\($case.word)",
   "    adr x5, buffer\($i)+16+(\($case.baseStart // 0))+\($case.baseDelta)",
   "    cmp x3, x5",
   "    b.ne halt",
   (if $case.read then
      "    adr x6, observed",
      ($case.registerNumbers | to_entries[] | "    str q\(.value), [x6,#\(.key*16)]"),
      "    mov x7, #\($case.registers | length*16)",
      "    bl compare_bytes"
    else empty end),
   "    adr x6, buffer\($i)",
   "    adr x4, memory\($i)",
   "    mov x7, #\(32+$size)",
   "    bl compare_bytes"),
"    b report
compare_bytes:
    ldrb w8, [x6], #1
    ldrb w9, [x4], #1
    cmp w8, w9
    b.ne halt
    subs x7, x7, #1
    b.ne compare_bytes
    ret",
(to_entries[] | .key as $i | .value as $case
 | [range(16) | 165] as $guard
 | (if $case.read then $case.memory else [$case.memory[] | 255] end) as $buffer
 | "    .balign 16",
   "buffer\($i): .byte \($guard+$buffer+$guard | bytes)",
   "memory\($i): .byte \($guard+$case.memory+$guard | bytes)",
   "    .balign 16",
   "registers\($i): .byte \([$case.registers[][]] | bytes)"),
"    .balign 16
observed: .space 64"
