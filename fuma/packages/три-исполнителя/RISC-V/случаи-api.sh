#!/bin/bash
set -euo pipefail

repo=$1
probe=$2
output=$3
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

status=0
answer=$(head -n 1 "$output/api.jsonl" |
    "$probe" исполнить --определение "$repo/fuma/packages/три-исполнителя/переводчик.json" --вход текст 2>&1) || status=$?
[[ $status == 1 ]]
jq -e '."код" == "путь-JSON" and (has("результат") | not)' <<< "$answer" > /dev/null
printf '%s\n' 'API: общий переводчик графов отклонил исходный запрос без результата' >&2

# Промежуточный узел существующего графа вычисляет 0 + a, итог выбирает min(a, b).
# Ссылки остаются в штатном исполнителе API. В ABI гостя входят только ограниченные целые.
jq -e --slurpfile expected "$output/api-эталон.jsonl" '
    select(.id == "1")
    | [."аргументы"."1", ."аргументы"."2"] | map(
        strings | select(test("^-?(0|[1-9][0-9]{0,6})$")) | tonumber
        | select(-1000000 <= . and . <= 1000000))
    | select(length == 2)
    | {"вход": ([0] + .), "ответ": ($expected[] | select(.id == "1") | ."результат" | tonumber)}
' "$output/api.jsonl" | jq -es 'select(length == 1)'
