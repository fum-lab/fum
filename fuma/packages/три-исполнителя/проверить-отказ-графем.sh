#!/bin/bash
set -euo pipefail

graphs=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$graphs/../../.." && pwd -P)
arm="$repo/Приложения/FUMA/Симуляторы/ARM64"
source="$repo/fuma/packages/правила-unicode/счёт-графем-до-перехода.json"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

reject() {
    local target=$1 gate=$2 input=$3 status=0
    jq -e -L "$graphs" -L "$arm" -f "$gate" "$input" \
        > "$scratch/выход" 2> "$scratch/отказ" || status=$?
    [[ $status == 1 && ! -s "$scratch/выход" ]]
    jq -e --arg target "$target" \
        '. == {"код":("неподдерживаемая-форма-" + $target),"причина":"графемный-профиль"}' \
        "$scratch/отказ" >/dev/null
}

jq -e '."определение"' "$source" > "$scratch/счёт.json"
jq -n --slurpfile p "$source" '{"программа":$p[0]}' > "$scratch/оболочка.json"
for operation in найти-графемы заменить-графемы заменить-графемы-с-правкой; do
    jq --arg operation "$operation" '
        (."шаги"[0]."аргументы"."граф"."результат") =
            (if $operation == "найти-графемы" then [$operation, "а", "а", 0, 1]
            else [$operation, "а", 0, 1, "б"] end)
    ' "$scratch/счёт.json" > "$scratch/$operation.json"
done
jq '
    ."шаги"[0]."аргументы"."граф" as $graph
    | ."определения" = [{"идентификатор":"счёт","версия":1,"вход":"строка","выход":"целое","граф":$graph}]
    | ."шаги"[0]."аргументы"."граф"."результат" =
        ["вызвать","пример-счёта-графем","счёт",1,["переменная","вход"]]
' "$scratch/счёт.json" > "$scratch/вложенный.json"

for input in "$source" "$scratch/"*.json; do
    reject ARM64 "$graphs/ARM64/проверить-форму.jq" "$input"
    reject ARM64 "$arm/выпустить-поле-объекта-a64.jq" "$input"
    reject ARM64 "$arm/выпустить-префиксы-a64.jq" "$input"
    reject RV64 "$graphs/RISC-V/проверить-форму.jq" "$input"
done

jq '."идентификатор" = "число-графем"' "$graphs/ARM64/минимум.json" > "$scratch/арифметика.json"
jq -e -L "$graphs" -f "$graphs/ARM64/проверить-форму.jq" "$scratch/арифметика.json" >/dev/null
jq -e -L "$graphs" -f "$graphs/RISC-V/проверить-форму.jq" "$scratch/арифметика.json" >/dev/null
printf '%s\n' 'ARM64 и RV64: 28 адресных отказов без машинного вывода, арифметика сохранена.'
