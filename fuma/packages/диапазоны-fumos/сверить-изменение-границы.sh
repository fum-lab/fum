#!/bin/bash
set -euo pipefail

[[ $# == 1 && $1 == /* && -x $1 ]]
probe=$1
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
path=fuma/packages/диапазоны-fumos/определение.json
before=e9f05b297f3df199cf60263abfed5f2cbd128f49
accepted=4a0b79a5c4f8ab7295b0887d3d24dcb9bac65205
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

git -C "$root" show "$before:$path" > "$scratch/прежнее.json"
git -C "$root" show "$accepted:$path" > "$scratch/принятое.json"

run() {
    "$probe" исполнить --определение "$1" --вход текст |
        jq -ceS '."результат"."значение" | fromjson'
}

# 2^32 + 3 + 5 + 2 = 2^32 + 10. Указанные полуинтервалы
# высчитаны сложением длин, независимо от графа и его примеров.
layout='{"статус":"принят","диапазоны":{"aarch64":{"начало":[1,0],"конец":[1,3]},"rv64":{"начало":[1,3],"конец":[1,8]},"данные":{"начало":[1,8],"конец":[1,10]}}}'
rejected='{"статус":"отказ","диапазоны":null}'
layout=$(jq -ceS . <<< "$layout")
rejected=$(jq -ceS . <<< "$rejected")
base='{"начало":[1,0],"aarch64":[0,3],"rv64":[0,5],"данные":[0,2]}'

check() {
    local name=$1 input=$2 expectedOld=$3 expectedNew=$4 old new
    old=$(run "$scratch/прежнее.json" <<< "$input")
    new=$(run "$scratch/принятое.json" <<< "$input")
    if [[ $old != "$expectedOld" || $new != "$expectedNew" ]]; then
        printf '%s\nОжидалось до: %s\nПолучено до: %s\nОжидалось после: %s\nПолучено после: %s\n' \
            "$name" "$expectedOld" "$old" "$expectedNew" "$new" >&2
        return 1
    fi
    printf '%s: %s → %s\n' "$name" "$(jq -r '."статус"' <<< "$old")" "$(jq -r '."статус"' <<< "$new")"
}

check 'нет границы' "$base" "$layout" "$layout"
check 'точное совпадение' "$(jq -c '. + {"верхняя-граница":[1,10]}' <<< "$base")" "$layout" "$layout"
check 'не хватает одного байта' "$(jq -c '. + {"верхняя-граница":[1,9]}' <<< "$base")" "$layout" "$rejected"
check 'верхняя половина меньше' "$(jq -c '. + {"верхняя-граница":[0,4294967295]}' <<< "$base")" "$layout" "$rejected"
check 'есть байт запаса' "$(jq -c '. + {"верхняя-граница":[1,11]}' <<< "$base")" "$layout" "$layout"
check 'нулевая длина' "$(jq -c '."данные"=[0,0]' <<< "$base")" "$rejected" "$rejected"

shasum -a 256 "$scratch/прежнее.json" "$scratch/принятое.json" | awk '{print $1}'
