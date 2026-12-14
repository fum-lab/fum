.LpageCopyChunks:
9:  ldp x3, x4, [x0], #16
    stp x3, x4, [x1], #16
    subs x2, x2, #1
    b.ne 9b
    ret
