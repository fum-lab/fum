#!/bin/bash
set -euo pipefail
app=${1:?путь к локальной FUMA.app}
rev=${2:?точная ревизия}
packer=$(cd -P "$(dirname "$0")/../script" && pwd)/собрать-архив-редактора.sh
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
archive="$work/Проверка FUMA.zip"
deny() {
    local code=0
    bash "$packer" "$1" "$2" "$archive" > "$work/out" 2> "$work/err" || code=$?
    [[ $code == 2 && ! -s "$work/out" && ! -e $archive ]]
}
wrong=0000000000000000000000000000000000000000
deny "$app" "$wrong"
grep -q 'Ревизия не совпадает' "$work/err"
ditto "$app" "$work/FUMA.app"
printf 'x' >> "$work/FUMA.app/Contents/MacOS/fum-text-window"
deny "$work/FUMA.app" "$rev"
grep -q 'Подпись пакета повреждена' "$work/err"
ln -s "$app" "$work/FUMA.app/link"
deny "$work/FUMA.app" "$rev"
grep -q 'ссылки' "$work/err"
bash "$packer" "$app" "$rev" "$archive"
mkdir "$work/получатель"
ditto -x -k "$archive" "$work/получатель"
copy="$work/получатель/FUMA.app"
codesign --verify --deep --strict "$copy"
diff -qr "$app" "$copy"
[[ -x $copy/Contents/MacOS/fum-text-window ]]
code=0
bash "$packer" "$app" "$rev" "$archive" 2> "$work/err" || code=$?
[[ $code == 2 ]]
unzip -tq "$archive"
