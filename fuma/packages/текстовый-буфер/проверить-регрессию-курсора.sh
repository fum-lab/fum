#!/bin/bash
set -euo pipefail

if [[ $# != 2 && $# != 3 ]]; then
    echo 'Нужны абсолютные пути к ПроверкаТранслитерации и новому каталогу проверки и, при необходимости, прежнему графу' >&2
    exit 2
fi
runner=$1
scratch=$2
historical=${3:-}
mkdir -- "$scratch"
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
compare="$root/fuma/packages/сверка-результата-теста/определение.json"
compile="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"

jq 'map(tojson)' "$here/регрессия-курсора-входы.json" > "$scratch/входы.json"
jq -S . "$here/регрессия-курсора-ожидание.json" > "$scratch/ожидание.json"
"$runner" FUMA "$here/переход.json" "$scratch/входы.json" 1 |
    jq -S '[.["результаты"][] | if has("ошибка") then .["ошибка"] else
        .["наблюдение"]["результат"]["значение"] | fromjson end]' > "$scratch/интерпретатор.json"
bash "$compile" "$(dirname "$runner")" "$scratch/swift" "$here/переход.json"
"$scratch/swift/граф" < "$scratch/входы.json" |
    jq -S 'map(fromjson)' > "$scratch/скомпилировано.json"

compare_result() {
    local actual=$1 expected=$2
    jq -n --slurpfile expected "$scratch/ожидание.json" --slurpfile actual "$actual"         '[{"ожидание":$expected[0], "наблюдение":$actual[0]} | tojson]' > "$scratch/сверка.json"
    "$runner" FUMA "$compare" "$scratch/сверка.json" 1 |
        jq -e --argjson expected "$expected" '
            (.["результаты"][0]["наблюдение"]["результат"]["значение"] | fromjson) == $expected
        ' > /dev/null
}

for actual in "$scratch/интерпретатор.json" "$scratch/скомпилировано.json"; do
    if ! compare_result "$actual" 1; then
        diff -u "$scratch/ожидание.json" "$actual" || true
        exit 1
    fi
done
if [[ -n "$historical" ]]; then
    digest=$(shasum -a 256 < "$historical")
    [[ "${digest%% *}" == 41b403bde78c968f380c6d58271c2e7e7b6475be16dd4a9029af8b8fbcfcc2ea ]]
    "$runner" FUMA "$historical" "$scratch/входы.json" 1 |
        jq -S '[.["результаты"][] | if has("ошибка") then .["ошибка"] else
            .["наблюдение"]["результат"]["значение"] | fromjson end]' > "$scratch/прежний.json"
    compare_result "$scratch/прежний.json" 0
    jq -e '.[0]["память"]["конец"] == 3' "$scratch/прежний.json" >/dev/null
    diff -u "$scratch/ожидание.json" "$scratch/прежний.json" || [[ $? == 1 ]]
fi
# Прежний переход сохранял выделение следующей графемы после вставки.
jq '.[0]["память"]["конец"] = 3' "$scratch/интерпретатор.json" > "$scratch/подмена.json"
compare_result "$scratch/подмена.json" 0
printf '%s\n' 'FUMA и Swift: вставка, удаление и точный отказ совпали; прежняя граница выделения отклонена.'
