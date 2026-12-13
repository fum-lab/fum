#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /*.app && $2 == /* && ! -e $2 && ! -L $2 ]] || exit 64
codesign --verify --deep --strict "$1"
mkdir "$2"
output=$(cd "$2" && pwd -P)
fixture="$output/Fixture.app"
history="$output/история"
mkdir "$history"
ditto "$1" "$fixture"
plist="$fixture/Contents/Info.plist"
[[ $(plutil -extract FUMADefaultEditorRuntime raw "$plist") == unix ]] || exit 64
id="fum.app.text-editor.drawing-check.$(uuidgen | tr '[:upper:]' '[:lower:]')"
plutil -replace CFBundleIdentifier -string "$id" "$plist"

прогнать(){
    local run=$1
    codesign --force --sign - "$fixture"
    codesign --verify --deep --strict "$fixture"
    /usr/bin/time -p -o "$output/$run.time" open -n -W -a "$fixture" \
        --stdout "$output/$run.stdout" --stderr "$output/$run.stderr" \
        --args --проверить-рисунок-codex-в-окне --история "$history"
    printf 'FUMA:UNIX:CANVAS:DRAW:PRESENT:OK\n' | cmp - "$output/$run.stdout"
}

отпечаток(){
    local records=("$history"/холст-*.json)
    [[ ${#records[@]} == 1 && -f ${records[0]} ]]
    shasum -a 256 "${records[0]}"
}

прогнать показ
отпечаток > "$output/показ.sha256"
stub="$output/запрет-codex"
cat > "$stub" <<'STUB'
#!/bin/bash
set -eu
printf 'запуск\n' >> "${0%/*}/лишний-вызов"
exit 65
STUB
chmod +x "$stub"
plutil -replace FUMACodexExecutable -string "$stub" "$plist"
plutil -replace CFBundleIdentifier -string "$id.replay" "$plist"
прогнать восстановление
[[ ! -e "$output/лишний-вызов" ]]
отпечаток | cmp - "$output/показ.sha256"
cat "$output/показ.time" "$output/восстановление.time"
printf 'FUMA:UNIX:CANVAS:DRAW:REPLAY:OK\n'
