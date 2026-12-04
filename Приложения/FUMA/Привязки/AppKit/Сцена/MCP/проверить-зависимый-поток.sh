#!/bin/bash
set -euo pipefail

scene=${BASH_SOURCE[0]%/*}
app="$PWD/.fum-sdk/app-modules-27/debug"
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-зависимого-потока"
program="$scene/зависимость-размера.jsonl"

/bin/bash "$scene/собрать-перевод-потока.sh" "$app/fum" "$app/fum-mcp" "$build/сцена" <"$program"

for size in 16,24 26,32; do
    width=${size%,*}
    height=${size#*,}
    input=$(jq -ce --arg w "$width" --arg h "$height" '
        if .id == "measure" then .["аргументы"]["1"]=$w | .["аргументы"]["2"]=$h else . end
    ' "$program")

    native=$(/bin/zsh -f "$scene/проверить.zsh" fum "$app/fum" поток-сцены <<<"$input")
    mcp=$(/bin/zsh -f "$scene/проверить.zsh" mcp "$app/fum-mcp" поток-сцены <<<"$input")
    swift=$(/bin/zsh -f "$scene/проверить.zsh" swift "$build/сцена" поток-сцены <<<"$input")
    if [[ $native != "$mcp" || $native != "$swift" ]]; then
        printf 'Разошлись ответы при размере %s\n' "$size" >&2
        exit 1
    fi
    jq -e --argjson w "$width" --argjson h "$height" '
        if .observe == [[10,20],[$w,$h]] and .measure == "@eventSize"
        then {"рамка":.observe,"ответов":length}
        else error("Не подтверждена рамка из результата измерения") end
    ' <<<"$native"
done
