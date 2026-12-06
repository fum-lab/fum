def project_bytes($bounded):
    ".p2align 2
.LprojectBytes:
    cbz x0, .LinvalidBytes
    cmp x1, #8
    b.lo .LinvalidBytes
    ldr x2, [x0]
"
    + (if $bounded then "    cmp x2, #64
    b.hi .LinvalidBytes
" else "" end)
    + "    sub x1, x1, #8
    cmp x2, x1
    b.ne .LinvalidBytes
    add x0, x0, #8
    ret
.LinvalidBytes:
    mov x0, #0
    mov x1, #0
    ret";
