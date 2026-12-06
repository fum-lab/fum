#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

if [[ $# != 1 || $1 != /* ]]; then
    echo 'Нужен существующий абсолютный каталог архива вне Git' >&2
    exit 2
fi
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
manifest="$here/релиз.json"
dataset=$(cd -- "$1" && pwd -P)
if git -C "$dataset" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo 'Для сырого дампа требуется каталог вне Git' >&2
    exit 2
fi
cd -- "$dataset"
origin=$(jq -er '."основание"' "$manifest")
archive=$(jq -er '."архив"' "$manifest")
index=$(jq -er '."индекс"' "$manifest")
index_sha1=$(jq -er '."sha1-индекса"' "$manifest")
if [[ ! -s "$index" ]]; then
    curl -fsSL --connect-timeout 15 --max-time 900 --continue-at - \
        "$origin$index" -o "$index.download"
    printf '%s  %s\n' "$index_sha1" "$index.download" | shasum -c >&2
    mv -- "$index.download" "$index"
fi
printf '%s  %s\n' "$index_sha1" "$index" | shasum -c >&2

jq -r '."страницы"[] | [."заголовок", ."страница", ."ревизия", ."от-байта", ."по-байт", .sha256] | @tsv' "$manifest" |
while IFS=$'\t' read -r title page revision start end digest; do
    part="stream-$start-$end.bz2"
    size=$((end-start+1))
    if [[ ! -s "$part" ]]; then
        curl -fsSL --connect-timeout 15 --max-time 90 --max-filesize "$size" \
            --range "$start-$end" --dump-header "$part.headers" "$origin$archive" -o "$part.download"
        rg -qi "^content-range: bytes $start-$end/[0-9]+" "$part.headers"
        test "$(wc -c < "$part.download" | tr -d ' ')" = "$size"
        printf '%s  %s\n' "$digest" "$part.download" | shasum -a 256 -c >&2
        mv -- "$part.download" "$part"
    fi
    printf '%s  %s\n' "$digest" "$part" | shasum -a 256 -c >&2
    read_xml() {
        { printf '<pages>'; bzcat "$part"; printf '</pages>'; } |
            xmllint --nonet --xpath "string($1)" -
    }
    node="/pages/page[ns=0 and id=$page]"
    test "$(read_xml "$node/title")" = "$title"
    test "$(read_xml "$node/revision/id")" = "$revision"
    read_xml "$node/revision/text" |
        jq -Rsc --arg title "$title" --argjson page "$page" --argjson revision "$revision" '
            if length > 0 then {"заголовок":$title,"страница":$page,"ревизия":$revision,"текст":.}
            else error("Пустая редакция") end'
done | jq -s 'map(tojson)'
