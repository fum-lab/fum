include "разобрать-форму";

[graph_shape] | first // error("Неподдерживаемая форма определения FUMA")
| select(."вид" == "граф-JSON.2") | ."граф"
| if ."переменные" == [] and ."результат" == ["путь", ["переменная", "вход"], "байты"] then
    ".p2align 2
.LprojectBytes:
    cbz x0, .LinvalidBytes
    cmp x1, #8
    b.lo .LinvalidBytes
    ldr x2, [x0]
    cmp x2, #64
    b.hi .LinvalidBytes
    sub x1, x1, #8
    cmp x2, x1
    b.ne .LinvalidBytes
    add x0, x0, #8
    ret
.LinvalidBytes:
    mov x0, #0
    mov x1, #0
    ret"
  else error("Выпуск ARM64 ожидает проекцию поля байты через путь") end
