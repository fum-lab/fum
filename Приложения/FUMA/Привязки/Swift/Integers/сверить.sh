#!/bin/bash
# Запуск из корня FUM на arm64 macOS с собранными fum и фум-привязки.
set -euo pipefail
[[ $# == 2 && -x "$1" && -x "$2" ]] || exit 2
fum=$1
gen=$2
base=Приложения/FUMA/Привязки
swift=$base/Swift
dir=$swift/Integers

"$gen" --проверка-целых входы | cmp "$dir/проверка.jsonl" -
"$gen" --проверка-целых ожидания | cmp "$dir/ожидание.jsonl" -
bash "$base/проверить-перевод.sh" "$fum" Swift Integers >&2
bash "$base/проверить-перевод.sh" "$fum" Swift >&2
bash "$base/проверить-перевод.sh" "$fum" Swift FullWidth >&2
"$gen" --проверка-точных-целых входы | cmp "$swift/Exact/проверка.jsonl" -
"$gen" --проверка-точных-целых ожидания | cmp "$swift/Exact/ожидание.jsonl" -
bash "$base/проверить-перевод.sh" "$fum" Swift Exact >&2
"$gen" --проверка-преобразований входы | cmp "$swift/Conversions/проверка.jsonl" -
"$gen" --проверка-преобразований ожидания | cmp "$swift/Conversions/ожидание.jsonl" -
bash "$base/проверить-перевод.sh" "$fum" Swift Conversions >&2
"$gen" --проверка-разбора входы | cmp "$swift/Radix/проверка.jsonl" -
"$gen" --проверка-разбора ожидания | cmp "$swift/Radix/ожидание.jsonl" -
bash "$base/проверить-перевод.sh" "$fum" Swift Radix >&2
division=$(bash "$swift/FullWidth/сверить-отказы.sh" "$fum")
bash "$base/сверить-эффекты.sh" "$fum" --основание целое-фиксированной-разрядности |
  jq -e --slurpfile scalar "$dir/проверка.jsonl" --slurpfile scalarExpected "$dir/ожидание.jsonl" \
    --slurpfile overflow "$swift/проверка.jsonl" --slurpfile overflowExpected "$swift/ожидание.jsonl" \
    --slurpfile wide "$swift/FullWidth/проверка.jsonl" --slurpfile wideExpected "$swift/FullWidth/ожидание.jsonl" \
    --slurpfile exact "$swift/Exact/проверка.jsonl" --slurpfile exactExpected "$swift/Exact/ожидание.jsonl" \
    --slurpfile triples "$swift/Conversions/проверка.jsonl" --slurpfile tripleExpected "$swift/Conversions/ожидание.jsonl" \
    --slurpfile radix "$swift/Radix/проверка.jsonl" --slurpfile radixExpected "$swift/Radix/ожидание.jsonl" \
    -f "$dir/покрытие.jq" |
  jq -e --argjson division "$division" '. + {"деление": $division}'
