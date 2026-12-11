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

rows=$(jq -ce '
    . as $corpus | ."случаи"[] |
    {"имя": ."имя", "вход": ($corpus."основа" + ."добавить"),
     "до": $corpus."исходы"[."до"], "после": $corpus."исходы"[."после"]}
' "$package/границы-ожидания.json")
while IFS= read -r row; do
    check "$(jq -er '."имя"' <<< "$row")" "$(jq -ce '."вход"' <<< "$row")" \
        "$(jq -ceS '."до"' <<< "$row")" "$(jq -ceS '."после"' <<< "$row")"
done <<< "$rows"

shasum -a 256 "$scratch/прежнее.json" "$scratch/принятое.json" | awk '{print $1}'
