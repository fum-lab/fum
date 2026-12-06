#!/bin/bash
set -euo pipefail

[[ $# == 2 ]] || { echo 'Нужны путь к ПроверкаТранслитерации и новый каталог проверки.' >&2; exit 2; }
runner=$1
scratch=$2
mkdir -- "$scratch"
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
program="$here/классифицировать-повтор-графем.json"
compile="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"

# Те же пять скаляров GB9c, которые закреплены в свидетеле перехода.
printf '%s' '{"текст":"\u1019\u1039\u1018\u102C\u1037"}' > "$scratch/вход-GB9c.json"
digest=$(shasum -a 256 < "$scratch/вход-GB9c.json" | cut -d ' ' -f1)
jq -n --arg hash "$digest" '
    def case($old; $target; $history; $interpreter; $swift; $rule; $decision; $common):
        {"вход":{
            "эталон":{"вход":$hash,"история":$old,"цель":$target},
            "правило":$rule,
            "история":{"вход":$hash,"ответ":$history},
            "интерпретатор":{"вход":$hash,"ответ":$interpreter},
            "swift":{"вход":$hash,"ответ":$swift}},
         "решение":$decision,"общийДефект":$common};
    [
      case(2;2;2;2;2;"без-изменения";"совпадение";false),
      case(3;2;3;2;2;"согласованное-изменение";"согласованное-изменение";false),
      case(2;2;3;2;2;"без-изменения";"прежняя-ошибка";false),
      case(2;2;2;3;2;"без-изменения";"регрессия";false),
      case(2;2;2;2;3;"без-изменения";"регрессия";false),
      case(2;2;2;3;3;"без-изменения";"регрессия";true),
      (case(3;2;3;2;2;"без-изменения";"скрытый-вход";false) | del(.["вход"].swift["вход"])),
      (case(2;2;3;2;3;"без-изменения";"скрытый-вход";false) | .["вход"]["история"]["вход"] = "другой"),
      (case(3;2;3;2;2;null;"неполное-правило";false) | del(.["вход"]["правило"])),
      case(3;2;3;2;2;"без-изменения";"неполное-правило";false)
    ]' > "$scratch/случаи.json"
jq -c '[.[]."вход" | tojson]' "$scratch/случаи.json" > "$scratch/вызовы.json"
jq -S '[.[] | {"решение","общийДефект","история":."вход"."история",
    "пересчёт":{"интерпретатор":."вход"."интерпретатор","swift":."вход".swift}}]' \
    "$scratch/случаи.json" > "$scratch/ожидания.json"

"$runner" FUMA "$program" "$scratch/вызовы.json" 1 |
    jq -eS '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]' > "$scratch/FUMA.json"
cmp "$scratch/ожидания.json" "$scratch/FUMA.json"
bash "$compile" "$(dirname "$runner")" "$scratch/swift" "$program"
"$scratch/swift/граф" < "$scratch/вызовы.json" | jq -eS 'map(fromjson)' > "$scratch/Swift.json"
cmp "$scratch/ожидания.json" "$scratch/Swift.json"
printf '%s\n' 'FUMA и Swift: 10 решений совпали с ожиданиями, история и пересчёт сохранены отдельно.'
