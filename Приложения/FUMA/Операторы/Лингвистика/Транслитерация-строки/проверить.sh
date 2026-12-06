#!/bin/bash
set -euo pipefail

if [[ $# != 4 && $# != 5 ]]; then
    echo 'Нужны пути к LinguisticKit, ПроверкаТранслитерации, preobrazovatj-nazvaniya, рабочему каталогу и при необходимости каталогу модулей Swift' >&2
    exit 2
fi
dependency=$1
runner=$2
translator=$3
scratch=$4
modules=${5:-}
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../../../.." && pwd -P)
mkdir -p -- "$scratch"
node "$here/граф.mjs" > "$scratch/определение.json"
cmp "$scratch/определение.json" "$here/определение.json"

bash "$here/../Разбор-тестов/проверить.sh" "$dependency" "$runner" "$translator" "$scratch/разбор"
fixture="$here/../Разбор-тестов/ожидание.json"
jq '[."строки"[] | select(. != null) | .Cyrl | tojson]' "$scratch/разбор/разбор.json" > "$scratch/входы.json"
"$runner" FUMA "$here/определение.json" "$scratch/входы.json" 1 |
    jq -e '[."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]' > "$scratch/интерпретатор.json"

compare() {
    local actual=$1 changed=$2 expected_result=$3
    jq -n --slurpfile fixture "$fixture" --slurpfile actual "$actual" --argjson changed "$changed" '
        ($fixture[0] | map(.Latn) | if $changed then .[0] = "подмена" else . end) as $expected |
        [{"ожидание":$expected, "наблюдение":$actual[0]} | tojson]
    ' > "$scratch/сверка.json"
    "$runner" FUMA "$root/fuma/packages/сверка-результата-теста/определение.json" "$scratch/сверка.json" 1 |
        jq -e --argjson expected "$expected_result" '
            (."результаты"[0]."наблюдение"."результат"."значение" | fromjson) == $expected
        ' >/dev/null
}

compare "$scratch/интерпретатор.json" false 1
compare "$scratch/интерпретатор.json" true 0
jq -n '["", "🙂", ("а" * 128), ("а" * 129)] | map(tojson)' > "$scratch/границы.json"
"$runner" FUMA "$here/определение.json" "$scratch/границы.json" 1 |
    jq -e '[."результаты"[] | if has("ошибка") then ."ошибка" else
        (."наблюдение"."результат"."значение" | fromjson) end] ==
        ["",{"отказ":"графема вне профиля"},("a" * 128),"диапазон-JSON"]' >/dev/null

printf '%s\n' 'FUMA: 45 результатов совпали, подмена обнаружена, границы проверены.'

if [[ -n "$modules" ]]; then
    bash "$here/скомпилировать.sh" "$modules" "$scratch/компиляция" "$here/определение.json"
    executable="$scratch/компиляция/граф"
    "$executable" < "$scratch/входы.json" |
        jq -e 'map(fromjson)' > "$scratch/скомпилировано.json"
    compare "$scratch/скомпилировано.json" false 1
    compare "$scratch/скомпилировано.json" true 0
    "$executable" < "$scratch/границы.json" |
        jq -e 'map(fromjson) == ["",{"отказ":"графема вне профиля"},("a" * 128),"диапазон-JSON"]' >/dev/null
    printf '%s\n' 'Скомпилированный Swift: те же 45 результатов, подмена и границы проверены.'
fi
