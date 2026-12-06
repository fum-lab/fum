include "разобрать-форму";
include "объект-a64";

def number_prefix_map:
    select(."переменные"[0:2] == [
        {"имя":"байты","значение":["путь",["переменная","вход"],"байты"]},
        {"имя":"длина","значение":["путь",["переменная","вход"],"длина"]}
    ])
    | ."результат"
    | select(type == "array" and length == 4 and .[0] == "если"
        and .[1] == ["если",
          ["равно",["переменная","длина"],["длина",["переменная","байты"]]],
          ["меньше",["переменная","длина"],65],["ложь"]]
        and .[3] == ["массив"])
    | .[2]
    | select(type == "array" and length == 2 and .[0] == "префиксные-суммы")
    | .[1]
    | select(type == "array" and length == 4 and .[0:2] == ["отобразить",["переменная","байты"]]
        and (.[2] | type == "string" and length > 0));

def map_instruction:
    .[2] as $binding | .[3]
    | if . == ["переменная",$binding] then "    ldrb w9, [x0, x7]"
      elif type == "number" and . == floor and . >= 0 and . <= 255 then
        "    mov w9, #\(.)"
      else error("Неподдерживаемое тело отобразить для префиксов ARM64") end;

require_native_profile("ARM64")
| ([graph_shape | select(."вид" == "граф-JSON.2") | ."граф"
  | select(."переменные" | length == 2) | number_prefix_map] | first
  // error("Неподдерживаемая форма префиксов ARM64"))
| map_instruction as $load
| project_bytes(false) + "

.p2align 2
.LmapPrefixes:
    mov x5, x2
    mov x6, x30
    bl .LprojectBytes
    mov x30, x6
    cbz x0, .LinvalidBytes
    cbz x5, .LinvalidBytes
    cmp x1, x4
    b.ne .LemptyPrefixes
    cmp x1, #64
    b.hi .LemptyPrefixes
    add x2, x1, #1
    cmp x3, x2
    b.lo .LinvalidBytes
    str xzr, [x5]
    mov x7, #0
    mov x8, #0
.LscanPrefixes:
    cmp x7, x1
    b.eq .LdonePrefixes
" + $load + "
    add x8, x8, x9
    add x7, x7, #1
    str x8, [x5, x7, lsl #3]
    b .LscanPrefixes
.LdonePrefixes:
    mov x1, x2
    mov x0, x5
    ret
.LemptyPrefixes:
    mov x0, x5
    mov x1, #0
    ret"
