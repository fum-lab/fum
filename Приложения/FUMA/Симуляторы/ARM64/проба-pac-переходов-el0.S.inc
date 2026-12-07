.macro sign_target key, modifier, target, destination=x9
    adr \destination, \target
    mov x15, \destination
    .ifc \modifier, xzr
    paciz\key \destination
    .else
    paci\key \destination, \modifier
    .endif
    eor x15, x15, \destination
    orr x16, x16, x15
    msr NZCV, x12
.endm

.macro check_flags
    mrs x13, NZCV
    cmp x13, x12
    b.ne halt
.endm

.macro authenticated_branch instruction, key, modifier
    mov x30, #0x125
    sign_target \key, \modifier, 1f
    \instruction
    b halt
1:
    check_flags
    cmp x30, #0x125
    b.ne halt
.endm

.macro authenticated_call instruction, key, modifier
    sign_target \key, \modifier, 1f
    \instruction
2:
    b 3f
    b halt
1:
    check_flags
    adr x14, 2b
#if FUMA_REGISTER_EXPECTED_EC != 21
    add x14, x14, #4
#endif
    cmp x30, x14
    b.ne halt
    ret
3:
.endm

.macro authenticated_return instruction, key
    sign_target \key, sp, 1f, x30
    \instruction
    b halt
1:
    check_flags
.endm

    adr x10, first_access
    mov sp, x10
    mov x10, #0x135
    mov x12, #0xa0000000
    mov x16, #0
    authenticated_branch "braaz x9", a, xzr
    authenticated_branch "brabz x9", b, xzr
    authenticated_branch "braa x9, x10", a, x10
    authenticated_branch "brab x9, x10", b, x10
    authenticated_call "blraaz x9", a, xzr
    authenticated_call "blrabz x9", b, xzr
    authenticated_call "blraa x9, x10", a, x10
    authenticated_call "blrab x9, x10", b, x10
    authenticated_return retaa, a
    authenticated_return retab, b
    cbz x16, halt
    b report
