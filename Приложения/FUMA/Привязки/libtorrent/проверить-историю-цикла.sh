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
[[ "$one" != "$two" && "$one" == "$("$check" "$repo" save "$first")" ]]
"$check" "$repo" read "$one" "$work/old"
"$check" "$repo" read "$two" "$work/new"
cmp "$work/old" "$first"
cmp "$work/new" "$second"
ref=$(git -C "$repo" for-each-ref --format='%(refname)' refs/fumos/cycle-code/v1 | grep "/$one$")
other=$(git -C "$repo" rev-parse "${ref%/*}/$two")
git -C "$repo" update-ref "$ref" "$other"
reject() {
    local status=0
    "$check" "$repo" read "$one" "$work/rejected" || status=$?
    [[ $status == 42 && ! -e "$work/rejected" ]]
}
reject
git -C "$repo" update-ref -d "$ref" "$other"
reject
echo "$work"
