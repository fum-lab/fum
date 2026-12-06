include "разобрать-форму";
include "объект-a64";

require_native_profile("ARM64")
| [graph_shape] | first // error("Неподдерживаемая форма определения FUMA")
| select(."вид" == "граф-JSON.2") | ."граф"
| if ."переменные" == [] and ."результат" == ["путь", ["переменная", "вход"], "байты"] then
    project_bytes(true)
  else error("Выпуск ARM64 ожидает проекцию поля байты через путь") end
