#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* && -x $1 && -x $2 ]]
old=$1
new=$2
if cmp -s "$old" "$new"; then
    printf '%s\n' 'Для проверки обновления нужны две разные сборки fum' >&2
    exit 1
fi

package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
path=fuma/packages/диапазоны-fumos/определение.json
scratch=$(mktemp -d)
scratch=$(cd "$scratch" && pwd -P)
trap 'rm -rf -- "$scratch"' EXIT
archive="$scratch/архив"
mkdir -m 700 "$archive"
git -C "$root" show "e9f05b297f3df199cf60263abfed5f2cbd128f49:$path" > "$scratch/прежнее.json"
git -C "$root" show "4a0b79a5c4f8ab7295b0887d3d24dcb9bac65205:$path" > "$scratch/принятое.json"
printf '%s\n' '{"начало":[1,0],"aarch64":[0,3],"rv64":[0,5],"данные":[0,2],"верхняя-граница":[1,9]}' > "$scratch/вход.json"

"$old" --история-вызовов начать "$archive" "$root/fuma/packages/история-версий/переход.json" > /dev/null
for role in прежнее принятое; do
    "$old" --история-вызовов сохранить "$archive" "$scratch/$role.json" > /dev/null
    "$old" --история-вызовов вызвать "$archive" "$scratch/вход.json" > "$scratch/$role-ссылка.json"
    rm -- "$scratch/$role.json"
done
rm -- "$scratch/вход.json"

snapshot="$scratch/сегмент-до.fumobs"
cp "$archive/сегмент.fumobs" "$snapshot"
for role in прежнее принятое; do
    for action in повторить определение; do
        "$old" --история-вызовов "$action" "$archive" "$scratch/$role-ссылка.json" |
            jq -ceS . > "$scratch/$role-$action-до.json"
        "$new" --история-вызовов "$action" "$archive" "$scratch/$role-ссылка.json" |
            jq -ceS . > "$scratch/$role-$action-после.json"
        cmp "$scratch/$role-$action-до.json" "$scratch/$role-$action-после.json"
    done
done
cmp "$archive/сегмент.fumobs" "$snapshot"
if cmp -s "$scratch/прежнее-определение-после.json" "$scratch/принятое-определение-после.json"; then
    printf '%s\n' 'Повтор разрешил оба вызова в одно определение' >&2
    exit 1
fi

layout='{"статус":"принят","диапазоны":{"aarch64":{"начало":[1,0],"конец":[1,3]},"rv64":{"начало":[1,3],"конец":[1,8]},"данные":{"начало":[1,8],"конец":[1,10]}}}'
rejected='{"статус":"отказ","диапазоны":null}'
result() { jq -ceS '."результат"."значение" | fromjson' "$1"; }
[[ $(result "$scratch/прежнее-повторить-после.json") == "$(jq -ceS . <<< "$layout")" ]]
[[ $(result "$scratch/принятое-повторить-после.json") == "$(jq -ceS . <<< "$rejected")" ]]

# Новое действие после обновления. При равной верхней границе текущая версия принимает окно.
printf '%s\n' '{"начало":[1,0],"aarch64":[0,3],"rv64":[0,5],"данные":[0,2],"верхняя-граница":[1,10]}' > "$scratch/новый-вход.json"
"$new" --история-вызовов вызвать "$archive" "$scratch/новый-вход.json" > "$scratch/новая-ссылка.json"
"$new" --история-вызовов определение "$archive" "$scratch/новая-ссылка.json" |
    jq -ceS . | cmp "$scratch/принятое-определение-после.json" -
"$new" --история-вызовов повторить "$archive" "$scratch/новая-ссылка.json" > "$scratch/новый-ответ.json"
[[ $(result "$scratch/новый-ответ.json") == "$(jq -ceS . <<< "$layout")" ]]
for role in прежнее принятое; do
    "$new" --история-вызовов повторить "$archive" "$scratch/$role-ссылка.json" |
        jq -ceS . | cmp "$scratch/$role-повторить-до.json" -
done

printf '%s\n' 'Два архивных вызова и их определения совпали. Новый вызов подтвердился после обновления.'
shasum -a 256 "$old" "$new" "$snapshot"
