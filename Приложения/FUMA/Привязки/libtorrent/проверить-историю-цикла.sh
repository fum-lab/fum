#!/bin/bash
set -euo pipefail
umask 077
check=${1:?Исполнитель проверки}
first=${2:?Исходный образ}
second=${3:?Другой образ}
work=$(mktemp -d "${4:?Каталог опыта}/binding.XXXXXXXX")
repo="$work/store.git"
git init -q --bare "$repo"
one=$("$check" "$repo" save "$first")
two=$("$check" "$repo" save "$second")
[[ "$one" != "$two" && "$one" == "$("$check" "$repo" save "$first")" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
"$check" "$repo" read "$one" "$work/old"
"$check" "$repo" read "$two" "$work/new"
cmp "$work/old" "$first"
cmp "$work/new" "$second"
digest=$(shasum -a 256 "$first" | cut -c1-64)
digest2=$(shasum -a 256 "$second" | cut -c1-64)
ref=$(git -C "$repo" for-each-ref --format='%(refname)' refs/fumos/cycle-code/v1 | grep "/$digest$")
other=$(git -C "$repo" rev-parse "${ref%/*}/$digest2")
reject() {
    local status=0
    "$check" "$repo" read "$one" "$work/rejected" || status=$?
    [[ $status == 42 && ! -e "$work/rejected" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
}
event=$(git -C "$repo" for-each-ref --format='%(refname)' refs/fumos/cycle-result/v1 | grep "/$one$")
original=$(git -C "$repo" rev-parse "$event")
replacement=$(git -C "$repo" rev-parse "${event%/*}/$two")
git -C "$repo" update-ref "$event" "$replacement" "$original"
reject
git -C "$repo" update-ref -d "$event" "$replacement"
reject
git -C "$repo" update-ref "$event" "$original" ""
git -C "$repo" update-ref "$ref" "$other"
reject
git -C "$repo" update-ref -d "$ref" "$other"
reject
echo "$work"
