#!/bin/bash
set -euo pipefail

if [[ $# != 3 && $# != 6 ]]; then
    echo 'Нужны пути к ПроверкаТранслитерации, JSON записи и новому каталогу. Для проверки архива добавьте бинарник окна, архив и UUID сеанса.' >&2
    exit 2
fi
runner=$1
recording=$2
scratch=$3
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
compare="$root/fuma/packages/сверка-результата-теста/определение.json"
expected="$here/регрессия-эффектов-ожидание.json"
mkdir -- "$scratch"

compare_recording() {
    local actual=$1 accepted=$2
    jq -n --slurpfile expected "$expected" --slurpfile actual "$actual"         '[{"ожидание":$expected[0], "наблюдение":$actual[0]} | tojson]' > "$scratch/сверка.json"
    "$runner" FUMA "$compare" "$scratch/сверка.json" 1 |
        jq -e --argjson accepted "$accepted" '
            (.["результаты"][0]["наблюдение"]["результат"]["значение"] | fromjson) == $accepted
        ' >/dev/null
}

compare_recording "$recording" 1
jq '.[0:1] + .[2:]' "$recording" > "$scratch/пропуск.json"
jq '. + [.[-1]]' "$recording" > "$scratch/лишняя-квитанция.json"
jq '.[0:2] + .[4:] + .[2:4]' "$recording" > "$scratch/перестановка.json"
jq '.[1]["версия"] += 1' "$recording" > "$scratch/чужая-версия.json"
for mutation in пропуск лишняя-квитанция перестановка чужая-версия; do
    compare_recording "$scratch/$mutation.json" 0
done

if [[ $# == 6 ]]; then
    "$4" --предъявления-истории "$5" "$6" |
        jq -e '
            map(select(.["сцена"]["времяВвода"] != null) |
                {"событие":.["сцена"]["времяВвода"]["событие"],
                 "кадр":.["кадр"], "версия":.["версия"]["номер"],
                 "фаза": (if .["сцена"]["полученаКвитанция"] != null and .["времяMetalСекунды"] > 0
                          then "квитанция"
                          elif .["сцена"]["полученаКвитанция"] == null and .["времяMetalСекунды"] == 0 and .["подготовлено"] == true
                          then "запрос"
                          else error("несогласованная квитанция") end)})
        ' > "$scratch/наблюдение-архива.json"
    compare_recording "$scratch/наблюдение-архива.json" 1
fi
printf '%s\n' 'FUMA сверила три пары запросов и квитанций и отвергла четыре подмены.'
