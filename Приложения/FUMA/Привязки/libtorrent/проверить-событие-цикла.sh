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
[[ "$first" != "$second" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
git -C "$repo" show-ref > "$work/before"
for id in "$first" "$second"; do
    "$check" "$repo" replay "$id" "$src/vz" > "$work/$id"
    printf FUMIO1 | cmp - <(head -c 6 "$work/$id")
done
status=0
"$check" "$repo" replay "$wrong" "$src/vz" > "$work/divergence" || status=$?
[[ $status == 42 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
printf FUMIO1 | cmp - <(head -c 6 "$work/divergence")
git -C "$repo" show-ref | cmp - "$work/before"
for part in cycle-input cycle-graph cycle-event; do
    ref=$(git -C "$repo" for-each-ref --format='%(refname)' "refs/fumos/$part/v1" | head -1)
    if [[ $part == cycle-event ]]; then ref="refs/fumos/$part/v1/$first"; fi
    oid=$(git -C "$repo" rev-parse "$ref")
    git -C "$repo" update-ref -d "$ref" "$oid"
    status=0
    "$check" "$repo" replay "$first" "$src/vz" > "$work/missing" || status=$?
    [[ $status == 42 && ! -s "$work/missing" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$repo" update-ref "$ref" "$oid" ""
done
git -C "$repo" show-ref | cmp - "$work/before"
"$check" "$repo" decision "$first" "$src/vz" "$src/решение-диска.Image" > "$work/decision"
key=$(sed -n 's/^FUMA:VERDICT://p' "$work/decision")
[[ ${#key} == 64 ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
git -C "$repo" show-ref > "$work/recorded"
"$check" "$repo" verify "$key" "$src/vz" > "$work/verified"
git -C "$repo" show-ref | cmp - "$work/recorded"
for part in cycle-verdict cycle-verifier; do
    ref=$(git -C "$repo" for-each-ref --format='%(refname)' "refs/fumos/$part/v1")
    oid=$(git -C "$repo" rev-parse "$ref")
    git -C "$repo" update-ref -d "$ref" "$oid"
    status=0
    "$check" "$repo" verify "$key" "$src/vz" > "$work/absent" || status=$?
    [[ $status == 42 && ! -s "$work/absent" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
    git -C "$repo" update-ref "$ref" "$oid" ""
done
"$check" "$repo" decision "$second" "$src/vz" "$src/решение-диска.Image" veto > "$work/veto"
veto=$(sed -n 's/^FUMA:VERDICT://p' "$work/veto")
[[ ${#veto} == 64 && "$veto" != "$key" ]] || { echo "Не выполнена проверка $LINENO" >&2; exit 1; }
git -C "$repo" show-ref > "$work/recorded"
"$check" "$repo" verify "$veto" "$src/vz" veto > "$work/refused"
git -C "$repo" show-ref | cmp - "$work/recorded"
echo "$work"
