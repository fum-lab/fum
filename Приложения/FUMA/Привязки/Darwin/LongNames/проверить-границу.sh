#!/bin/bash
# Запуск из корня FUM после сборки перевода Darwin/LongNames.
set -euo pipefail
export LC_ALL=C
fum=${1:?Укажите путь к fum}
compiled=${2:?Укажите путь к переводу Darwin/LongNames}
dir=Приложения/FUMA/Привязки/Darwin/LongNames
input="$dir/проверка.jsonl"
expected=$(jq -sc . "$dir/ожидание.jsonl")
first=$(head -n 1 "$input")
tail_rows=$(tail -n +2 "$input")
[[ ${#first} -lt 4096 && -x "$fum" && -x "$compiled" ]]
printf -v padded '%-4096s' "$first"
[[ ${#padded} -eq 4096 ]]

# Сохраняем LF отдельно, поскольку подстановка команды удаляет конечные LF.
valid="$padded"$'\n'"$tail_rows"$'\n'
oversize="$padded "$'\n'"$tail_rows"$'\n'
truncated=${valid%$'\n'}

run() {
    local input_bytes=$1
    shift
    status=0
    # Метка сохраняет конечные LF при захвате stdout и отделяется до проверки.
    output=$(
        code=0
        "$@" < <(printf '%s' "$input_bytes") || code=$?
        printf '.'
        exit "$code"
    ) || status=$?
    output=${output%.}
}

check_rows() {
    local want=$1
    jq -se --argjson want "$want" '
        (length > 0) and (all(.[]; (."процесс" | type == "number" and . > 0))) and
        ([.[] | ."процесс"] | unique | length == 1) and
        (map(del(."процесс")) == $want)
    ' <<< "$output" >/dev/null
}

run "$valid" "$fum" --поток-нативных-вызовов
[[ $status -eq 0 ]]
check_rows "$expected"
run "$valid" "$compiled"
[[ $status -eq 0 ]]
check_rows "$expected"
printf '%s' "$valid" | "$fum" --перевести-вызовы-в-swift | cmp - "$dir/перевод.swift"

run "$oversize" "$fum" --поток-нативных-вызовов
[[ $status -eq 0 ]]
check_rows "$(jq -c '.[0] = {"ошибка":"превышен-размер"}' <<< "$expected")"
run "$truncated" "$fum" --поток-нативных-вызовов
[[ $status -eq 0 ]]
check_rows "$(jq -c '.[-1] = {"ошибка":"незавершённый-запрос"}' <<< "$expected")"

for bad in "$oversize" "$truncated"; do
    run "$bad" "$fum" --перевести-вызовы-в-swift
    [[ $status -ne 0 && -z "$output" ]]
done
run "$oversize" "$compiled"
[[ $status -eq 2 && -z "$output" ]]
run "$truncated" "$compiled"
[[ $status -eq 2 ]]
check_rows "$(jq -c '.[:-1]' <<< "$expected")"

printf '%s\n' 'Проверены 4096 и 4097 байт до LF и обрыв последней строки.'
