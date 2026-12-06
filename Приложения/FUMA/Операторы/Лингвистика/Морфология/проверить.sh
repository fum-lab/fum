#!/bin/bash
set -euo pipefail
if [[ $# != 3 ]]; then
    echo 'Нужны каталог дампа вне Git, ПроверкаТранслитерации и рабочий каталог проверки' >&2
    exit 2
fi
dataset=$(cd -- "$1" && pwd -P)
runner=$2
scratch=$3
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
mkdir -p -- "$scratch"
operator="$root/fuma/packages/сверка-результата-теста/определение.json"
layout="$root/fuma/packages/текстовый-буфер/разложить-строки.json"

run() {
    "$runner" FUMA "$1" "$2" 1 |
        jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]'
}
compare() {
    jq -n --slurpfile expected "$1" --slurpfile actual "$2" '
        [{"ожидание":$expected[0], "наблюдение":$actual[0]} | tojson]
    ' > "$scratch/сверка.json"
    run "$operator" "$scratch/сверка.json" |
        jq -e --argjson expected "$3" '. == [$expected]' >/dev/null
}

for graph in импорт разбор; do
    test "$(wc -c < "$here/$graph.json")" -le 65536
    node "$here/$graph.mjs" | cmp - "$here/$graph.json"
done
bash "$here/страницы.sh" "$dataset" > "$dataset/выбранные-страницы.json"
run "$here/импорт.json" "$dataset/выбранные-страницы.json" > "$scratch/морфология-викисловаря.json"
compare "$here/образец.json" "$scratch/морфология-викисловаря.json" 1

# Штатная раскладка с маской мягких переносов разрывает эту группу на
# позиции 7. Эта позиция лежит внутри защищённого диапазона [0, 12).
jq -n '[{"ширина":7, "продвижения":[range(12)|1], "пробелы":[range(12)|false]} | tojson]' > "$scratch/исходный-разрыв.json"
run "$layout" "$scratch/исходный-разрыв.json" | jq -e '. == [[[0,7],[7,12]]]' >/dev/null

jq --slurpfile records "$scratch/морфология-викисловаря.json" '
    ($records[0] | map({key:."заголовок",value:.}) | from_entries) as $data |
    map(. as $case | ."текст" as $text |
        ({"текст":$text,"ширина":."ширина","версия":"ruwiktionary-20261201",
          "продвижения":[$text|explode[]|1],"данные":$data} + ($case."изменения" // {})) |
          tojson)
' "$here/случаи.json" > "$scratch/входы.json"
run "$here/разбор.json" "$scratch/входы.json" > "$scratch/разбор-и-раскладка.json"
jq 'map(if has("отказ") then . else
    {"роли":[."разбор"."токены"[]."роль"], "корни":."синтаксис"."корни",
     "связи":[."границы"."связи"[] | [."от",."до",."зависимое",."падеж"]],
     "запрещены":[."границы"."запрещены"|to_entries[] | select(.value) | .key],
     "строки":."раскладка"."строки","переполнение":."раскладка"."переполнение"}
    end)' "$scratch/разбор-и-раскладка.json" > "$scratch/границы-и-строки.json"
jq 'map(."ожидание")' "$here/случаи.json" > "$scratch/ожидания.json"
compare "$scratch/ожидания.json" "$scratch/границы-и-строки.json" 1
jq '.[0]."роли"[0] = "наречие"' "$scratch/ожидания.json" > "$scratch/подмена.json"
compare "$scratch/подмена.json" "$scratch/границы-и-строки.json" 0

jq -e 'all(.[] | select(has("синтаксис"));
    ([."синтаксис"."дуги"[] | select(."отношение" == "управление") | [."главное",."зависимое",."падеж"]] ==
     [."границы"."связи"[] | [."от",."зависимое",."падеж"]]) and
    (."синтаксис"."узлы" == [."разбор"."токены"[]."от"]))' "$scratch/разбор-и-раскладка.json" >/dev/null
jq -e --slurpfile cases "$here/случаи.json" '
    length == ($cases[0] | length) and
    (to_entries | all(.[]; .key as $i |
        if $cases[0][$i] | has("синтаксис") then
            .value."синтаксис" == $cases[0][$i]."синтаксис"
        else true end))
' "$scratch/разбор-и-раскладка.json" >/dev/null
printf 'Проверены редакции Викисловаря (%s), случаи композиции (%s), исходный разрыв и подмена роли.\n' \
  "$(jq length "$here/образец.json")" "$(jq length "$here/случаи.json")"
