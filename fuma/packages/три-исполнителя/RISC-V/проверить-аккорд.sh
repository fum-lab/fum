#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && ! -e $1 && ! -L $1 ]] || exit 2
own=$(cd "$(dirname "$0")" && pwd -P)
mkdir "$1"
output=$(cd "$1" && pwd -P)
buffer="$own/../../текстовый-буфер"

bash "$own/../подготовить-эталоны-клавиш.sh" "$buffer/эталоны-аккорда-переноса.json" |
    jq -cs . > "$output/аккорд.json"
jq -e 'if length == 17 and .[0]."ожидание"."вставка" == ""
    then .[0]."ожидание"."вставка" = "x" else error("Проверьте контрольный эталон") end' \
    "$output/аккорд.json" > "$output/контроль.json"

FUMA_RV64_OUTPUT="$output" bash "$own/проверить-выбор-кадра-ucd.sh" --граф \
    "$buffer/аккорд-переноса-строки.json" "$output/аккорд.json" "$output/контроль.json"
