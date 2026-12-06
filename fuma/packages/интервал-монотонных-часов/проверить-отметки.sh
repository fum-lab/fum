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
program="$here/интервал-отметок.json"
expected="$here/ожидание-отметок.json"
jq 'map(tojson)' "$here/входы-отметок.json" > "$scratch/входы.json"
"$runner" FUMA "$program" "$scratch/входы.json" 1 |
    jq -S '[.["результаты"][] | .["наблюдение"]["результат"]["значение"] | fromjson]' > "$scratch/интерпретатор.json"
bash "$compile" "$(dirname "$runner")" "$scratch/swift" "$program"
"$scratch/swift/граф" < "$scratch/входы.json" | jq -S 'map(fromjson)' > "$scratch/скомпилировано.json"
for observation in интерпретатор скомпилировано; do
    bash "$compare" "$runner" "$expected" "$scratch/$observation.json" 1 "$scratch/сверка.json"
done
printf '%s\n' 'Отметки времени: 12 ответов совпали с эталоном в FUMA и Swift.'
