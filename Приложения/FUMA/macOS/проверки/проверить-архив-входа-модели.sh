#!/bin/bash
set -euo pipefail

[[ $# == 2 || ( $# == 3 && $3 == --codex ) ]] || exit 64
[[ $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 64
codesign --verify --deep --strict "$1"
editor="$1/Contents/MacOS/fum-text-window"
mkdir -m 700 "$2"
output=$(cd "$2" && pwd -P)
history="$output/история"
mkdir -m 700 "$history"
run_editor() {
    "$editor" "${2:---проверить-рисунок-агента-fumos-unix}" --история "$1"
}
expected='Draw a white rectangle'
if [[ ${3:-} == --codex ]]; then
    expected='Narisuj belyj pryamougoljnik ot (100,100) do (600,400) na chyornom fone.'
    run_editor "$history" --проверить-рисунок-codex > "$output/первый.stdout"
    replay="$output/Replay.app"
    ditto "$1" "$replay"
    sentinel="$output/запрет-codex"
    cat > "$sentinel" <<'STUB'
#!/bin/bash
set -eu
printf 'запуск\n' >> "${0%/*}/лишний-вызов"
exit 65
STUB
    chmod +x "$sentinel"
    plutil -replace FUMACodexExecutable -string "$sentinel" "$replay/Contents/Info.plist"
    codesign --force --sign - "$replay"
    codesign --verify --deep --strict "$replay"
    editor="$replay/Contents/MacOS/fum-text-window"
else
    run_editor "$history" > "$output/первый.stdout"
fi
printf 'FUMA:UNIX:CANVAS:DRAW:OK\n' | cmp - "$output/первый.stdout"
record=холст-00000000000000000001.json
hash=$(jq -er '."квитанцияМодели" | select(."профиль" == 2) | ."sha256Входа" | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")' "$history/$record")
resource="ресурс-холста-$hash"
printf '%s\n' "$hash" | cmp <(shasum -a 256 "$history/$resource" | cut -d' ' -f1) -
jq -e --arg expected "$expected" '.messages | any(.role == "user" and .content == $expected)' "$history/$resource" >/dev/null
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
if [[ ${3:-} == --codex ]]; then
    rounds="$output/два-запроса"
    mkdir -m 700 "$rounds"
    "$1/Contents/MacOS/fum-text-window" --проверить-агента-fumos-unix --история "$rounds" > "$output/два-запроса.stdout"
    printf 'FUMA:UNIX:CANVAS:CODEX:OK\n' | cmp - "$output/два-запроса.stdout"
    jq -es 'length == 2 and
        all(.[]; ."квитанцияМодели"."профиль" == 2) and
        ([.[]."квитанцияМодели"."sha256Входа"] | unique | length) == 2' "$rounds"/холст-*.json >/dev/null
    for record in "$rounds"/холст-*.json; do
        digest=$(jq -er '."квитанцияМодели"."sha256Входа" | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")' "$record")
        printf '%s\n' "$digest" | cmp <(shasum -a 256 "$rounds/ресурс-холста-$digest" | cut -d' ' -f1) -
    done
    shasum -a 256 "$rounds"/холст-*.json "$rounds"/ресурс-холста-* > "$output/два-запроса.sha256"
    "$editor" --проверить-восстановление-агента-fumos-unix --история "$rounds" > "$output/повтор-двух.stdout"
    cmp "$output/два-запроса.stdout" "$output/повтор-двух.stdout"
    shasum -a 256 "$rounds"/холст-*.json "$rounds"/ресурс-холста-* | cmp - "$output/два-запроса.sha256"
fi
[[ ! -e $output/лишний-вызов ]]
printf 'FUMA:UNIX:CANVAS:MODEL-INPUT-ARCHIVE:OK\n'
