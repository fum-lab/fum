#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && -d $1 ]] || exit 64
codesign --verify --deep --strict "$1"
[[ $(plutil -extract FUMADefaultEditorRuntime raw "$1/Contents/Info.plist") == unix ]] || exit 64
mkdir "$2"
output=$(cd "$2" && pwd -P)
editor="$1/Contents/MacOS/fum-text-window"
mkdir "$output/"{leap,графемы,прокрутка,серия}

подтвердить(){
    local run=$1 marker=$2
    grep -Fx "$marker" "$output/$run.stdout" >/dev/null || {
        printf 'Нет квитанции %s. Журналы в %s\n' "$marker" "$output" >&2
        exit 65
    }
}

"$editor" --проверить-leap-fumos-unix --история "$output/leap" >"$output/leap.stdout" 2>"$output/leap.stderr"
подтвердить leap FUMA:UNIX:LEAP:OK
подтвердить leap FUMA:UNIX:LEAP:UTF8:257:OK
"$editor" --проверить-leap-fumos-unix --история "$output/leap" >"$output/повтор-leap.stdout" 2>"$output/повтор-leap.stderr"
подтвердить повтор-leap FUMA:UNIX:LEAP:REPLAY:257:OK
for run in INPUT REPLAY; do
    "$editor" --проверить-повтор-графем-fumos-unix --история "$output/графемы" \
        >"$output/$run.stdout" 2>"$output/$run.stderr"
    подтвердить "$run" "FUMA:UNIX:GRAPHEMES:45:$run:OK"
done

оконная_проба(){
    local run=$1 mode=$2 marker=$3 fixture="$output/$1/Fixture.app"
    ditto "$source_app" "$fixture"
    local id="fum.app.text-editor.unix-input.$(uuidgen | tr '[:upper:]' '[:lower:]')"
    plutil -replace CFBundleIdentifier -string "$id" "$fixture/Contents/Info.plist"
    codesign --force --sign - "$fixture"
    codesign --verify --deep --strict "$fixture"
    mkdir "$output/$run/history"
    open -n -W -a "$fixture" --stdout "$output/$run.stdout" --stderr "$output/$run.stderr" \
        --args "$mode" --история "$output/$run/history"
    подтвердить "$run" "$marker"
}
source_app=$1
оконная_проба прокрутка --проверить-прокрутку-в-окне-fumos-unix FUMA:UNIX:INPUT:SCROLL:PRESENT:OK

# Восстанавливаем именно ввод показанного окна в другом процессе.
history_dir="$output/прокрутка/history"
copy_dir="$output/копия"
"$editor" --скопировать-историю-fumos-unix "$history_dir" "$copy_dir"
diff -qr "$history_dir" "$copy_dir"
"$editor" --проверить-предел-полосы-fumos-unix --история "$copy_dir" \
    >"$output/повтор-полосы.stdout" 2>"$output/повтор-полосы.stderr"
подтвердить повтор-полосы 'FUMA:UNIX:INPUT:CAPACITY:REPLAY:OK 856'
diff -qr "$history_dir" "$copy_dir"

# Повреждаем только отпечаток последнего снимка в отдельной копии.
"$editor" --скопировать-историю-fumos-unix "$history_dir" "$output/подмена"
records=("$output/подмена"/ввод-*.fum)
last_record=${records[${#records[@]}-1]}
perl -0777 -i -pe '
    die unless length($_) == 1024 && ord(substr($_, 512+470, 1)) == 2;
    substr($_, 512+176, 1) ^= chr(1);
' "$last_record"
status_code=0
"$editor" --сверить-историю-fumos-unix --история "$output/подмена" --квитанция \
    >"$output/подмена.stdout" 2>"$output/подмена.stderr" || status_code=$?
[[ $status_code == 2 && ! -s "$output/подмена.stdout" ]]
grep -F "История FUMOS: запись ${#records[@]}," "$output/подмена.stderr" >/dev/null

оконная_проба серия --проверить-показ-серии-fumos-unix FUMA:UNIX:INPUT:192:PRESENT:OK
printf 'FUMA:UNIX:INPUT:SUITE:OK\n'
