#!/bin/bash
set -euo pipefail

if [[ $# != 2 ]]; then
    echo 'Нужны абсолютные пути к ПроверкаТранслитерации и новому каталогу проверки.' >&2
    exit 2
fi
runner=$1
scratch=$2
mkdir -- "$scratch"
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
compile="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
compare="$root/fuma/packages/сверка-результата-теста/проверить.sh"
check_graph() {
    local program=$1 inputs=$2 expected=$3 output=$4
    mkdir -- "$output"
    jq 'map(tojson)' "$inputs" > "$output/входы.json"
    "$runner" FUMA "$program" "$output/входы.json" 1 |
        jq -S '[.["результаты"][] | .["наблюдение"]["результат"]["значение"] | fromjson]' > "$output/интерпретатор.json"
    bash "$compile" "$(dirname "$runner")" "$output/swift" "$program"
    "$output/swift/граф" < "$output/входы.json" | jq -S 'map(fromjson)' > "$output/скомпилировано.json"
    for observation in интерпретатор скомпилировано; do
        bash "$compare" "$runner" "$expected" "$output/$observation.json" 1 "$output/сверка.json"
    done
}

check_graph "$here/интервал-отметок.json" "$here/входы-отметок.json" "$here/ожидание-отметок.json" "$scratch/интервал"
check_graph "$here/темп-ветви.json" "$here/входы-темпа.json" "$here/ожидание-темпа.json" "$scratch/темп"
printf '%s\n' 'Интервал и сводка темпа совпали с эталонами в FUMA и Swift.'
