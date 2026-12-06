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
program="$here/обновить-графемную-семантику.json"
source="$here/счёт-графем-до-перехода.json"
bounded=fuma-unicode-17.0.0-блочный
stream=fuma-unicode-17.0.0-потоковый
bash "$compile" "$(dirname "$runner")" "$scratch/swift" "$program"

run_transition() {
    local source=$1 target=$2 hash=$3 name=$4
    local output="$scratch/$name"
    jq -n --slurpfile source "$source" --arg target "$target" --arg hash "$hash" '
        [{"программа":$source[0],"цель":$target,"sha256Источника":$hash} | tojson]
    ' > "$output-вход.json"
    "$runner" FUMA "$program" "$output-вход.json" 1 |
        jq -eS '.["результаты"][0]["наблюдение"]["результат"]["значение"] | fromjson' > "$output-FUMA.json"
    "$scratch/swift/граф" < "$output-вход.json" |
        jq -eS '.[0] | fromjson' > "$output-Swift.json"
    cmp "$output-FUMA.json" "$output-Swift.json"
}

check_revision() {
    local source=$1 target=$2 hash=$3 name=$4 rule=$5 revision=$6
    jq -nS --slurpfile source "$source" --arg target "$target" --arg hash "$hash"         --arg rule "$rule" --argjson revision "$revision" '
        $source[0] as $old |
        {"программа":{
          "схема":"fum.программа-графемной-семантики.1",
          "семантика":$target,
          "определение":($old["определение"] | .["версия"] = $revision),
          "происхождение":{
            "sha256Источника":$hash,"исходнаяСемантика":$old["семантика"],"целеваяСемантика":$target,
            "исходнаяВерсия":($revision - 1),"правило":$rule,"преобразование":"обновить-графемную-семантику@1"
          }
        }}
    ' > "$scratch/$name-ожидание.json"
    bash "$compare" "$runner" "$scratch/$name-ожидание.json" "$scratch/$name-FUMA.json" 1 "$scratch/сверка.json"
}

hash_file() { shasum -a 256 < "$1" | cut -d ' ' -f1; }
source_hash=$(hash_file "$source")
run_transition "$source" "$bounded" "$source_hash" блочный
check_revision "$source" "$bounded" "$source_hash" блочный системный-в-блочный 8

jq -eS '.["программа"]' "$scratch/блочный-FUMA.json" > "$scratch/версия-8.json"
bounded_hash=$(hash_file "$scratch/версия-8.json")
run_transition "$scratch/версия-8.json" "$stream" "$bounded_hash" потоковый
check_revision "$scratch/версия-8.json" "$stream" "$bounded_hash" потоковый блочный-в-потоковый 9

jq -eS '.["программа"]' "$scratch/потоковый-FUMA.json" > "$scratch/версия-9.json"
run_transition "$scratch/версия-9.json" "$stream" "$(hash_file "$scratch/версия-9.json")" повтор
cmp "$scratch/потоковый-FUMA.json" "$scratch/повтор-FUMA.json"
run_transition "$source" "$stream" "$source_hash" пропуск-ревизии
jq -e '. == {"отказ":"нет-правила"}' "$scratch/пропуск-ревизии-FUMA.json" >/dev/null
run_transition "$source" "$bounded" '' потерянный-отпечаток
jq -e '. == {"отказ":"отпечаток"}' "$scratch/потерянный-отпечаток-FUMA.json" >/dev/null
jq '.["семантика"] = "неизвестная"' "$source" > "$scratch/неизвестная.json"
run_transition "$scratch/неизвестная.json" "$bounded" "$(hash_file "$scratch/неизвестная.json")" неизвестный-источник
jq -e '. == {"отказ":"нет-правила"}' "$scratch/неизвестный-источник-FUMA.json" >/dev/null
[[ "$(hash_file "$source")" == "$source_hash" ]]
printf '%s\n' 'FUMA и Swift: две миграции, идемпотентный повтор и три отказа совпали.'
