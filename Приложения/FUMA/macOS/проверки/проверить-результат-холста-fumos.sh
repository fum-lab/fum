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
offer_png() {
    local payload=$1 hash
    hash=$(printf '%s' "$payload" | /usr/bin/base64 -D | shasum -a 256 | cut -d' ' -f1)
    jq -cn --arg payload "$payload" --arg address "sha256:$hash" '
      {"предложение":{"основание":1,"запрос":21,"ресурс":{"адрес":$address,"формат":"image/png"}},
       "байты":$payload}'
}

{
    offer 0 21 text/plain 'Первый результат'
    offer 1 20 text/plain 'Запоздалый результат'
    offer 0 21 text/plain 'Результат со старым основанием'
    offer 1 21 video/mp4 'Ресурс видео'
    offer 1 21 text/plain 'Ошибка адреса' sha256:0000
    offer_png 'eA=='
    offer_png 'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAEklEQVR4nGP4z8DAAMIM/4EAAB/uBfsL2WiLAAAAAElFTkSuQmCC'
    offer 2 21 text/plain $'Исправленный результат\n'
} > "$2/предложения.jsonl"

"$editor" --проверить-результат-fumos-unix --история "$2/history" \
    < "$2/предложения.jsonl" > "$2/квитанции.jsonl"
jq -se '. == [
    {"редакция":1},
    {"отказ":"устаревший-запрос"},
    {"отказ":"расхождение-редакции-холста"},
    {"отказ":"формат-не-предъявляется"},
    {"отказ":"расхождение-адреса-ресурса"},
    {"отказ":"отказ-кадра-metal"},
    {"редакция":2},
    {"редакция":3}
]' "$2/квитанции.jsonl" >/dev/null
"$editor" --сверить-историю-fumos-unix --история "$2/history" |
    cmp <(printf 'FUMA:UNIX:INPUT:HISTORY:OK 21\n') -
"$editor" --проверить-восстановление-холста-fumos-unix --история "$2/history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:RESTORE:OK\n') -
shopt -s nullglob
revisions=("$2/history"/холст-*.json)
graphs=("$2/history"/граф-холста-*.json)
[[ ${#revisions[@]} == 3 && ${#graphs[@]} == 1 ]]
cp -R "$2/history" "$2/png-history"
mv "$2/png-history/$(basename "${revisions[2]}")" "$2/после-png.json"
"$editor" --проверить-восстановление-изображения-fumos-unix --история "$2/png-history" |
    cmp <(printf 'FUMA:UNIX:CANVAS:PNG:RESTORE:OK\n') -
cp -R "$2/history" "$2/подмена"
entry="$2/подмена/$(basename "${revisions[0]}")"
jq '.["пакет"]["текст"] = "Подмена"' "$entry" > "$2/подмена.json"
mv "$2/подмена.json" "$entry"
outcome=0
"$editor" --проверить-восстановление-холста-fumos-unix --история "$2/подмена" \
    > "$2/подмена.stdout" 2> "$2/подмена.stderr" || outcome=$?
[[ $outcome == 2 && ! -s "$2/подмена.stdout" ]]
printf 'FUMA:UNIX:CANVAS:RESULT:OK\n'
