#!/bin/bash
set -euo pipefail
umask 077
stage=${1:?Каталог проверки окна показать-vz.sh}
boots=${2:-3}
[[ $boots == 2 || $boots == 3 ]] || exit 2
history=${3:-$stage}
app="$stage/История.app"
work=$(mktemp -d "$stage/повтор.XXXXXXXX")
unset FUMA_FUM_INBOX FUMA_FUM_GIT
codesign --verify --strict "$app"
for item in Цикл.Image Решение.Image Приём.fuma Источник.fuma Цикл.raw Цикл.sha256; do
    [[ ! -e "$app/Contents/Resources/$item" ]] || exit 1
done
verify_window() {
    local state=$1 log=$2 expected=$3
    local repo="$state/память.git"
    local key
    [[ $(grep -c '^FUMA:EVENT:' "$log") == 2 ]] || exit 1
    [[ $(grep -c '^FUMA:VERDICT:' "$log") == 2 ]] || exit 1
    key=$(sed -n 's/^FUMA:VERDICT://p' "$log" | tail -1)
    [[ ${#key} == 64 ]] || exit 1
    git -C "$repo" show-ref > "$work/refs"
    shasum -a 256 "$state/цикл.raw" > "$work/disk"
    "$app/Contents/MacOS/FUMA" --повторить-решение "$repo" "$key" > "$work/$expected"
    grep -qx "FUMA:REPLAY:$expected" "$work/$expected"
    [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$work/$expected") == "$boots" ]] || exit 1
    git -C "$repo" show-ref | cmp - "$work/refs"
    shasum -a 256 -c "$work/disk"
}
verify_window "$history/окно/завершённый" "$history/окно/1.log" ACCEPT
verify_window "$history/регрессия/данные/FUMA/ЦиклВыпуска" "$history/регрессия/out" REJECT
for pair in 'veto.out REJECT' 'log ACCEPT'; do
    cut="$history/регрессия/разрыв"
    repo="$cut/память.git"
    key=$(sed -n 's/^FUMA:SOURCE:EVENT://p' "$cut/${pair% *}")
    [[ ${#key} == 64 ]] || exit 1
    git -C "$repo" show-ref > "$work/source-refs"
    shasum -a 256 "$cut/цикл.raw" > "$work/source-disk"
    "$app/Contents/MacOS/FUMA" --повторить-источник "$repo" "$key" > "$work/source-${pair#* }"
    grep -qx "FUMA:REPLAY:${pair#* }" "$work/source-${pair#* }"
    [[ $(grep -c '^FUMA:VZ:PSCI:OFF' "$work/source-${pair#* }") == "$((boots-1))" ]] || exit 1
    git -C "$repo" show-ref | cmp - "$work/source-refs"
    shasum -a 256 -c "$work/source-disk"
done
