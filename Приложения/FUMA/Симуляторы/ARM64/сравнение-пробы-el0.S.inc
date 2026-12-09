.macro verify_result mismatch=0
    .if \mismatch
        b.eq halt
        b report
    .else
        b.ne halt
    .endif
.endm
