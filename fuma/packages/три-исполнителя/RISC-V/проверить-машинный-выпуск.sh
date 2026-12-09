#!/bin/bash
set -euo pipefail

own=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$own/../../../.." && pwd -P)
build="$repo/.fum-sdk"
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
mkdir -p "$build"
output=$(mktemp -d "$build/rv64-машинный-выпуск.XXXXXXXX")
trap 'rm -rf -- "$output"' EXIT

printf '%s\n' 'ret' > "$output/граф.S"
printf '%s\n' '.quad 1' > "$output/усечённая.S"
status=0
rejected=$("$llvm/clang" --target=riscv64-none-elf -march=rv64im -mabi=lp64 -mno-relax \
    "-DFUMA_RV64_GRAPH=\"$output/граф.S\"" "-DFUMA_RV64_CASES=\"$output/усечённая.S\"" \
    -DFUMA_RV64_ROW_COUNT=1 -c "$own/загрузка.S" -o "$output/ошибка.o" 2>&1) || status=$?
[[ $status != 0 && $rejected == *'RV64 table size does not match the compiled row count'* &&
   ! -e "$output/ошибка.o" ]]
printf '%s\n' 'RV64: усечённая таблица отклонена ассемблером'

printf '%s\n' '[{"вход":[19,0,-7],"ответ":-7}]' > "$output/случаи.json"
fuma=$(bash "$own/сверить.sh" --граф-без-qemu "$own/../ARM64/минимум.json" "$output/случаи.json")
host_api=$(bash "$own/сверить.sh" --api-без-qemu)
printf '%s\n%s\n' "$fuma" "$host_api"
digest=${fuma##*SHA-256 }
[[ $digest =~ ^[0-9a-f]{64}$ && $digest == "${host_api##*SHA-256 }" ]]

reject_form() {
    local graph=$1 reason=$2 status=0 rejected
    rejected=$(bash "$own/сверить.sh" --граф-без-qemu "$graph" "$output/случаи.json" 2>&1) || status=$?
    [[ $status == 1 && $rejected != *SHA-256* && $rejected != *'"код":"путь-JSON"'* ]]
    grep -Fx "{\"код\":\"неподдерживаемая-форма-RV64\",\"причина\":\"$reason\"}" <<< "$rejected"
}

head -n 1 "$repo/Приложения/FUMA/Симуляторы/linux-вход" > "$output/api.json"
reject_form "$output/api.json" оболочка-определения

utf8="$repo/fuma/packages/строки-fumos/определение.json"
arm="$repo/Приложения/FUMA/Симуляторы/ARM64"
jq -e '."шаги"[0]."аргументы"."граф" |= (
    ."результат" = (."переменные"[] | select(."имя" == "байты") | ."значение")
    | ."переменные" = [])' "$utf8" > "$output/проекция.json"
jq -e '."шаги"[0]."аргументы"."граф" |= (
    ."результат" = (."переменные"[] | select(."имя" == "номера") | ."значение")
    | ."переменные" |= .[0:2])' "$utf8" > "$output/префиксы.json"
jq -er -L "$own/.." -L "$arm" -f "$arm/выпустить-поле-объекта-a64.jq" "$output/проекция.json" > "$output/проекция.S"
jq -er -L "$own/.." -L "$arm" -f "$arm/выпустить-префиксы-a64.jq" "$output/префиксы.json" > "$output/префиксы.S"
[[ -s $output/проекция.S && -s $output/префиксы.S ]]
for graph in "$utf8" "$output/проекция.json" "$output/префиксы.json"; do
    reject_form "$graph" граф-JSON.2
done
jq '."шаги"[0]."аргументы"."граф"."результат"[2] = 2' "$own/../ARM64/меньше.json" > "$output/иной-результат.json"
reject_form "$output/иной-результат.json" итоговое-выражение
printf '%s\n' 'FUMA: ARM64 выпустил проекцию и префиксы; RV64 отклонил их до выпуска'

# Для каждого префикса ответ задан независимо от машинного выпуска.
expected_prefix=(15 105 108 111 5)
for count in 1 2 3 4 5; do
    jq --argjson count "$count" '."шаги"[0]."аргументы"."граф" |= (
        if $count < 5 then ."результат" = ."переменные"[$count + 2]."значение"
            | ."переменные" = ."переменные"[:($count + 2)]
        else . end)' "$own/../ARM64/цепочка-пяти.json" > "$output/цепочка-$count.json"
    jq -n --argjson answer "${expected_prefix[count-1]}" \
        '[{"вход":[3,5,7],"ответ":$answer}]' > "$output/случаи.json"
    bash "$own/сверить.sh" --граф-без-qemu "$output/цепочка-$count.json" "$output/случаи.json"
done

reject_chain() {
    local mutation=$1 reason=$2
    jq '."шаги"[0]."аргументы"."граф" |= ('"$mutation"')' \
        "$output/цепочка-5.json" > "$output/недопустимая-цепочка.json"
    reject_form "$output/недопустимая-цепочка.json" "$reason"
}

reject_chain '."переменные"[3]."значение"[1][1] = "второй"' узлы-арифметического-ABI
reject_chain '."переменные"[6]."имя" = "вход" | ."результат" = ["побитовое-и",["переменная","а"],["переменная","б"]]' арифметический-шаблон
reject_chain '."переменные"[0]."значение"[2] = -2000000' арифметический-шаблон
reject_chain '."переменные" += [{"имя":"лишний","значение":."результат"}] | ."результат" = ["сложить",["переменная","лишний"],["переменная","а"]]' узлы-арифметического-ABI
