#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && -d $1 ]] || exit 2
image=$1
key=$2
index=$(shasum -a 256 < "$image/образ.json")
[[ $(cat "$image/индекс") == "sha256:${index%% *}" ]] || exit 1
digest=$(jq -er --arg key "$key" '
    select(."схема" == "fum.переносимый-образ.1")
    | ."ресурсы"[$key] | strings | select(test("^sha256:[a-f0-9]{64}$"))
' "$image/образ.json")
object="$image/objects/$digest"
observed=$(shasum -a 256 < "$object")
if [[ $digest != "sha256:${observed%% *}" ]]; then
    printf 'Ресурс %s не соответствует индексу\n' "$key" >&2
    exit 1
fi
printf '%s\n' "$object"
