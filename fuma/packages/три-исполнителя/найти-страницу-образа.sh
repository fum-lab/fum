#!/bin/bash
set -euo pipefail

[[ $# == 3 && $1 == /* && -d $1 ]] || exit 2
image=$1
profile=$2
page=$3
sha256() { shasum -a 256 < "$1" | cut -d' ' -f1; }

index=$(cat "$image/индекс")
[[ $index == "sha256:$(sha256 "$image/образ.json")" ]]
selection=$(jq -er --argjson profile "$profile" '
    select(."схема" == "fum.переносимый-образ.1")
    | [."варианты"[] | select(."адрес" == 4120 and ."профиль" == $profile)]
    | select(length == 1) | .[0] | [."страница", ."входы"[-1]] | @tsv
' "$image/образ.json")
IFS=$'\t' read -r page_sha inputs_sha <<< "$selection"
[[ $inputs_sha =~ ^sha256:[0-9a-f]{64}$ && $page_sha == "sha256:$(sha256 "$page")" &&
    $(wc -c < "$page") -eq 4096 ]] || {
    printf '%s\n' 'Страница или ссылка на эталоны не соответствует индексу' >&2
    exit 1
}
inputs="$image/$inputs_sha"
if [[ -d "$image/objects" ]]; then inputs="$image/objects/$inputs_sha"; fi
[[ $inputs_sha == "sha256:$(sha256 "$inputs")" ]]
rows=$(jq -er 'length | select(. >= 1 and . <= 2047)' "$inputs")
printf '%s\t%s\t%s\t%s\n' "$index" "$page_sha" "$rows" "$inputs"
