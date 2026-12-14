// x0 — сектор, x1 — буфер, w2 — длина. Ожидаем запись и отдельный FLUSH.
.LpageWrite:
    mov x25, x30
    adr x10, .Ldesc
    str x1, [x10, #16]
    str w2, [x10, #24]
    bl .LwriteSnapshotSector
    cbnz w0, .Lfailure
    ret x25
