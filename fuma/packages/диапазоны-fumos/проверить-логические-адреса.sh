#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && -x $1 ]] || exit 2
probe=$1
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd -P)
profile="$repo/Приложения/FUMA/Симуляторы/ARM64/рецепты-страницы.json"
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT

sha() { shasum -a 256 < "$1" | cut -d' ' -f1; }
graph=$(jq -er '."рецепты"[0]."граф"' "$profile")
local_sha=$(jq -er '."рецепты"[0]."страницаSHA256"' "$profile")
remote_sha=$(jq -er '."рецепты"[1]."страницаSHA256"' "$profile")
[[ $local_sha != "$remote_sha" ]]
mkdir -p "$temp/local/$(dirname "$graph")" "$temp/remote/$(dirname "$graph")" "$temp/cache"
cp "$repo/$graph" "$temp/local/$graph"
cp "$repo/$graph" "$temp/remote/$graph"
cp "$profile" "$temp/local/profile.json"
jq '."рецепты" = [."рецепты"[1] | ."адресРезультата" = 4120]' "$profile" > "$temp/remote/profile.json"
jq -n --arg local "$(sha "$temp/local/profile.json")" --arg remote "$(sha "$temp/remote/profile.json")" '
    {"схема":"fum.пространства-страниц.1","пространства":{
        "0":{"корень":"local","профиль":"profile.json","sha256":$local},
        "7":{"корень":"remote","профиль":"profile.json","sha256":$remote}}}
' > "$temp/map.json"
map_sha=$(sha "$temp/map.json")
remote='{"пространство":"0000000000000007","смещение":"0000000000001018"}'
unknown='{"пространство":"0000000000000008","смещение":"0000000000001018"}'

check() {
    jq -e --argjson address "$1" --arg sha "$2" --argjson count "$3" '
        ."адресРезультата" == $address and ."страницаSHA256" == $sha and ."вычислений" == $count
    ' >/dev/null
}

read_logical() {
    "$probe" восстановить-логическую-страницу "$temp" "$temp/map.json" "$map_sha" "$temp/cache" "$1"
}

"$probe" восстановить-страницу "$temp/local" "$temp/local/profile.json" "$(sha "$temp/local/profile.json")" \
    "$temp/cache" 4120 | check 4120 "$local_sha" 8
cp "$temp/cache/4120.bin" "$temp/before.bin"

# Кэш, созданный старой командой, читается новым маршрутом и после открытия другого узла.
rm "$temp/local/$graph"
read_logical 4120 | check 4120 "$local_sha" 0
read_logical "$remote" | check "$remote" "$remote_sha" 8
rm "$temp/remote/$graph"
read_logical "$remote" | check "$remote" "$remote_sha" 0
read_logical 4120 | check 4120 "$local_sha" 0
cmp "$temp/cache/4120.bin" "$temp/before.bin"
[[ $(sha "$temp/cache/пространство-7/4120.bin") == "$remote_sha" ]]

if read_logical "$unknown" > "$temp/refusal" 2> "$temp/error"; then exit 1; fi
[[ ! -s "$temp/refusal" && ! -e "$temp/cache/пространство-8" ]]
grep -Fx 'error: неизвестноеПространство(8)' "$temp/error" >/dev/null
printf '\n' >> "$temp/map.json"
if read_logical 4120 > "$temp/refusal" 2> "$temp/error"; then exit 1; fi
[[ ! -s "$temp/refusal" ]]
grep -Fx 'error: невернаяКартаПространств' "$temp/error" >/dev/null
cmp "$temp/cache/4120.bin" "$temp/before.bin"
[[ $(sha "$temp/cache/пространство-7/4120.bin") == "$remote_sha" ]]
printf 'Старый кэш прочитан без пересчёта, пространства разделены, два отказа прошли\n'
