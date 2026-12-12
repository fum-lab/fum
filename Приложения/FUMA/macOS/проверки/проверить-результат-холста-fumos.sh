#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 ]] || exit 2
editor="$1/Contents/MacOS/fum-text-window"
[[ -x $editor ]] || exit 2
mkdir -p "$2/history"

offer() {
    local base=$1 request=$2 format=$3 text=$4 address=${5:-}
    if [[ -z $address ]]; then
        address="sha256:$(printf '%s' "$text" | shasum -a 256 | cut -d' ' -f1)"
    fi
    jq -cn --argjson base "$base" --argjson request "$request" --arg format "$format" \
      --arg text "$text" --arg address "$address" '
       {
        "предложение":{"основание":$base,"запрос":$request,"ресурс":{"адрес":$address,"формат":$format}},
        "текст":$text}'
}
{
    offer 0 21 text/plain 'Первый результат'
    offer 1 20 text/plain 'Запоздалый результат'
    offer 0 21 text/plain 'Результат со старым основанием'
    offer 1 21 image/png 'Ресурс изображения'
    offer 1 21 text/plain 'Ошибка адреса' sha256:0000
    offer 1 21 text/plain $'Исправленный результат\n'
} > "$2/предложения.jsonl"

"$editor" --проверить-результат-fumos-unix --история "$2/history" \
    < "$2/предложения.jsonl" > "$2/квитанции.jsonl"
jq -se '. == [
    {"редакция":1},
    {"отказ":"устаревший-запрос"},
    {"отказ":"расхождение-редакции-холста"},
    {"отказ":"формат-не-предъявляется"},
    {"отказ":"расхождение-адреса-ресурса"},
    {"редакция":2}
]' "$2/квитанции.jsonl" >/dev/null
"$editor" --сверить-историю-fumos-unix --история "$2/history" |
    cmp <(printf 'FUMA:UNIX:INPUT:HISTORY:OK 21\n') -
printf 'FUMA:UNIX:CANVAS:RESULT:OK\n'
