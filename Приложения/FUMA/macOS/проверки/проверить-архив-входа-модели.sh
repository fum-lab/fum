#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 64
codesign --verify --deep --strict "$1"
editor="$1/Contents/MacOS/fum-text-window"
mkdir -m 700 "$2"
output=$(cd "$2" && pwd -P)
history="$output/история"
mkdir -m 700 "$history"
run_editor() {
    "$editor" --проверить-рисунок-агента-fumos-unix --история "$1"
}
run_editor "$history" > "$output/первый.stdout"
record=холст-00000000000000000001.json
hash=$(jq -er '."квитанцияМодели" | select(."профиль" == 2) | ."sha256Входа" | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")' "$history/$record")
resource="ресурс-холста-$hash"
printf '%s\n' "$hash" | cmp <(shasum -a 256 "$history/$resource" | cut -d' ' -f1) -
jq -e '.messages | any(.role == "user" and .content == "Draw a white rectangle")' "$history/$resource" >/dev/null
shasum -a 256 "$history/$record" "$history/$resource" > "$output/до.sha256"
run_editor "$history" > "$output/повтор.stdout"
shasum -a 256 "$history/$record" "$history/$resource" | cmp - "$output/до.sha256"
cmp "$output/первый.stdout" "$output/повтор.stdout"

expect_refusal() {
    local variant=$1 rc=0
    run_editor "$output/$variant" > "$output/$variant.stdout" 2> "$output/$variant.stderr" || rc=$?
    [[ $rc == 2 && ! -s $output/$variant.stdout ]]
}
cp -R "$history" "$output/отсутствие"
rm "$output/отсутствие/$resource"
expect_refusal отсутствие

cp -R "$history" "$output/подмена-байтов"
printf '\n' >> "$output/подмена-байтов/$resource"
expect_refusal подмена-байтов

cp -R "$history" "$output/чужой-запрос"
jq -c '.messages |= map(if .role == "user" then .content = "altered" else . end)' \
    "$history/$resource" > "$output/чужой-запрос/изменённый-вход"
changed=$(shasum -a 256 "$output/чужой-запрос/изменённый-вход" | cut -d' ' -f1)
mv "$output/чужой-запрос/изменённый-вход" "$output/чужой-запрос/ресурс-холста-$changed"
jq --arg hash "sha256:$changed" '."квитанцияМодели"."sha256Входа" = $hash' \
    "$history/$record" > "$output/чужой-запрос/$record"
expect_refusal чужой-запрос

cp -R "$history" "$output/прежний-профиль"
rm "$output/прежний-профиль/$resource"
jq '."квитанцияМодели"."профиль" = 1' "$history/$record" > "$output/прежний-профиль/$record"
run_editor "$output/прежний-профиль" > "$output/прежний-профиль.stdout"
cmp "$output/первый.stdout" "$output/прежний-профиль.stdout"
printf 'FUMA:UNIX:CANVAS:MODEL-INPUT-ARCHIVE:OK\n'
