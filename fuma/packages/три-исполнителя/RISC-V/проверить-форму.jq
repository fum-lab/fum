include "разобрать-форму";

def refuse($reason):
    {"код":"неподдерживаемая-форма-RV64","причина":$reason} | tojson + "\n" | halt_error(1);

def reference($names):
    . as $ref | any($names[]; $ref == ["переменная", .]);

def binary($ops; $names):
    select(type == "array" and length == 3)
    | .[0] as $op
    | select(($ops | index($op)) != null and (.[1] | reference($names)) and (.[2] | reference($names)));

def supported_result($ops; $names):
    if type == "array" and length == 4 and .[0] == "если" then
        [.[1] | binary(["меньше", "равно"]; $names)] != [] and
        (.[2:4] == [1, 0] or all(.[2:4][]; reference($names)))
    else [binary($ops; $names)] != [] end;

["сложить","вычесть","умножить","побитовое-и","побитовое-или","побитовое-исключающее-или",
 "разделить-точно","разделить-неотрицательные-вниз"] as $binary
| require_native_profile("RV64")
| [graph_shape] | first
| if . == null then refuse("оболочка-определения")
  elif ."вид" != "граф-JSON.1" then refuse(."вид")
  else ."граф"
    | if [."переменные"[] | if type == "object" then ."имя" else null end] != ["а","б","в","узел"]
      then refuse("узлы-арифметического-ABI")
      elif [."переменные"[3]."значение" | binary($binary; ["а","б","в"])] == []
      then refuse("промежуточная-операция")
      elif (."результат" | supported_result($binary; ["а","б","в","узел"]) | not)
      then refuse("итоговое-выражение")
      else true end
  end
