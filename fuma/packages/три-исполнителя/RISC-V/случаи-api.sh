#!/bin/bash
set -euo pipefail

repo=$1
output=$2
own=$(cd "$(dirname "$0")" && pwd -P)
sim="$repo/Приложения/FUMA/Симуляторы"
runtime="$repo/Приложения/FUMA/macOS/Sources/ИсполнениеОператора"
signature='Swift.min<Int>(Int,Int)'

jq -c --arg signature "$signature" '
    select((.id == "1" or .id == "2") and ."операция" == $signature)
' "$sim/linux-вход" > "$output/api.jsonl"
jq -cS 'select(.id == "1" or .id == "2")' "$sim/linux-эталон" > "$output/api-эталон.jsonl"
jq -es 'map(.id) == ["1", "2"]' "$output/api.jsonl" > /dev/null

flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors)
xcrun swiftc "${flags[@]}" -module-name fum \
    "$sim/main.swift" "$sim/ПривязкиAPI.swift" "$sim/Минимум.swift" \
    "$runtime/КаталогAPI.swift" "$runtime/ПотокНативныхВызовов.swift" -o "$output/fum"
"$output/fum" --перевести-вызовы-в-swift < "$output/api.jsonl" > "$output/перевод.swift"
xcrun swiftc "${flags[@]}" "$output/перевод.swift" -o "$output/перевод"

compare() {
    jq -cS 'del(."процесс")' | diff -u "$output/api-эталон.jsonl" -
}
"$output/fum" --поток-нативных-вызовов < "$output/api.jsonl" | compare >&2
"$output/перевод" < "$output/api.jsonl" | compare >&2
printf '%s\n' 'API: нативная привязка и перевод Swift совпали с двумя эталонами' >&2

jq -cn --arg signature "$signature" '
    {"id": "метаданные", "операция": "каталог-функций", "аргументы": {"префикс": $signature}}
' | "$output/fum" --поток-нативных-вызовов |
    jq -ce 'select(.id == "метаданные") | ."результат" | fromjson' > "$output/api-каталог.json"

jq -c --slurpfile catalog "$output/api-каталог.json" -f "$own/принять-api.jq" \
    "$output/api.jsonl" > "$output/api-форма.jsonl"
jq -es 'map(.id) == ["1", "2"]' "$output/api-форма.jsonl" > /dev/null
jq -ceS 'select(.id == "2")' "$output/api-форма.jsonl" |
    diff -u <(jq -ceS 'select(.id == "2")' "$output/api-эталон.jsonl") - >&2
printf '%s\n' 'API: неизвестная ссылка отклонена до построения графа' >&2

jq -ce 'select(.id == "1") | ."определение" | objects' \
    "$output/api-форма.jsonl" > "$output/api-граф.json"
jq -es --slurpfile expected "$output/api-эталон.jsonl" '
    [.[] | select(.id == "1")
        | {"вход": ."вход", "ответ": ($expected[] | select(.id == "1") | ."результат" | tonumber)}]
    | select(length == 1)
' "$output/api-форма.jsonl"
