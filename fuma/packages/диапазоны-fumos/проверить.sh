#!/bin/bash
set -euo pipefail

[[ $# == 1 && -x $1 ]]
probe=$1
package=$(cd "$(dirname "$0")" && pwd -P)
count=0
examples=$(jq -ce '.[]' "$package/примеры.json")

while IFS= read -r example; do
    input=$(jq -ce '."вход"' <<< "$example")
    expected=$(jq -ceS '."ожидание"' <<< "$example")
    actual=$(printf '%s' "$input" |
        "$probe" исполнить --определение "$package/определение.json" --вход текст |
        jq -ceS '."результат"."значение" | fromjson')
    if [[ $actual != "$expected" ]]; then
        printf 'Вход: %s\nОжидалось: %s\nПолучено: %s\n' "$input" "$expected" "$actual" >&2
        exit 1
    fi
    count=$((count + 1))
done <<< "$examples"

[[ $count -gt 0 ]]
printf 'Совпали все %s примеров расчёта диапазонов FUMOS\n' "$count"
