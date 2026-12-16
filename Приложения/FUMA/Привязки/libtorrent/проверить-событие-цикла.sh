#!/bin/bash
set -euo pipefail
umask 077
check=${1:?Исполнитель проверки}
src=${2:?Каталог выпуска}
graph=${3:?Граф приёма}
work=$(mktemp -d "${4:?Каталог проверки}/events.XXXXXXXX")
repo="$work/store.git"
git init -q --bare "$repo"
record() {
    "$check" "$repo" event "$src/расходы.Image" "$src/meter-start.raw" "$graph" "$1"
}
first=$(record "$src/meter-six.raw")
second=$(record "$src/meter-six.raw")
wrong=$(record "$src/next-reference.raw")
[[ "$first" != "$second" ]]
git -C "$repo" show-ref > "$work/before"
for id in "$first" "$second"; do
    "$check" "$repo" replay "$id" "$src/vz" > "$work/$id"
    printf FUMIO1 | cmp - <(head -c 6 "$work/$id")
done
status=0
"$check" "$repo" replay "$wrong" "$src/vz" > "$work/divergence" || status=$?
[[ $status == 42 ]]
printf FUMIO1 | cmp - <(head -c 6 "$work/divergence")
git -C "$repo" show-ref | cmp - "$work/before"
for part in cycle-input cycle-graph cycle-event; do
    ref=$(git -C "$repo" for-each-ref --format='%(refname)' "refs/fumos/$part/v1" | head -1)
    if [[ $part == cycle-event ]]; then ref="refs/fumos/$part/v1/$first"; fi
    oid=$(git -C "$repo" rev-parse "$ref")
    git -C "$repo" update-ref -d "$ref" "$oid"
    status=0
    "$check" "$repo" replay "$first" "$src/vz" > "$work/missing" || status=$?
    [[ $status == 42 && ! -s "$work/missing" ]]
    git -C "$repo" update-ref "$ref" "$oid" ""
done
git -C "$repo" show-ref | cmp - "$work/before"
echo "$work"
