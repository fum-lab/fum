#!/bin/bash
set -euo pipefail

if [[ $# != 2 || $1 != /* || $2 != /* ]]; then
    echo 'Нужны абсолютные пути к ПроверкаТранслитерации и новому каталогу проверки' >&2
    exit 2
fi
runner=$1
scratch=$2
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
fixture="$here/доска.json"
pin=$(jq -er .git "$fixture")
morphology='Приложения/FUMA/Операторы/Лингвистика/Морфология'
mkdir -- "$scratch"
git -C "$root" show "$pin:$morphology/разбор.json" > "$scratch/разбор.json"
git -C "$root" show "$pin:$morphology/образец.json" > "$scratch/образец.json"
git -C "$root" show "$pin:fuma/packages/текстовый-буфер/разложить-строки.json" > "$scratch/штатный.json"

jq -e --slurpfile sample "$scratch/образец.json" '
    ($sample[0] | map({key:."заголовок",value:.}) | from_entries) as $data |
    ."версия" as $version |
    ."случаи" | map({"текст","ширина","продвижения","версия":$version,"данные":$data}|tojson)
' "$fixture" > "$scratch/морфология-вход.json"
jq -e '."случаи" | map({"ширина","продвижения",
    "пробелы":[."текст"|explode[]|. == 32]} | tojson)' \
    "$fixture" > "$scratch/штатный-вход.json"

run() {
    "$runner" FUMA "$scratch/$1.json" "$scratch/$2.json" 1 |
        jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]'
}
run штатный штатный-вход > "$scratch/штатный-ответ.json"
run разбор морфология-вход > "$scratch/морфология-ответ.json"

jq -e --slurpfile fixture "$fixture" '
    . == [$fixture[0]."случаи"[]."штатные-строки"]
' "$scratch/штатный-ответ.json" >/dev/null
jq -e --slurpfile fixture "$fixture" '
    map({
        "роли":[."разбор"."токены"[]."роль"],
        "связи":[."границы"."связи"[] | [."от",."до",."зависимое",."падеж"]],
        "запрещены":[."границы"."запрещены" | to_entries[] | select(.value) | .key],
        "строки":."раскладка"."строки",
        "переполнение":."раскладка"."переполнение"
    }) == ($fixture[0]."случаи" | map(del(."текст",."ширина",."продвижения",."штатные-строки")))
' "$scratch/морфология-ответ.json" >/dev/null
printf 'Проверены штатная раскладка и морфология на %s синтетических строках.\n' \
    "$(jq '."случаи" | length' "$fixture")"
