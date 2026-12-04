#!/bin/bash
set -euo pipefail

history=${1:?Укажите абсолютный каталог истории сцены}
version=${2:?Укажите UUID принятого открытия сцены}
[[ $# = 2 && $history = /* ]] || exit 2
app="$PWD/.fum-sdk/app-modules-27/debug"
check=Приложения/FUMA/Привязки/AppKit/Сцена/MCP/проверить.zsh
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-потока-сцены"

exported=$("$app/fum-mcp" --поток-сцены "$history" "$version")
program=$(jq -ce '.["поток"][]' <<<"$exported")
expected=$(jq -ceS '.["ответы"] | map_values(fromjson)' <<<"$exported")

/bin/bash "${check%/*}/собрать-перевод-потока.sh" "$app/fum" "$app/fum-mcp" "$build/сцена" <<<"$program"

compare() {
    local actual
    actual=$(/bin/zsh -f "$check" "$1" "$2" поток-сцены <<<"$program" | jq -ceS .)
    if [[ $actual != "$expected" ]]; then
        printf '%s\n' "$1 отличается от подтверждённого открытия сцены" >&2
        printf '%s\n' "$expected" "$actual" "$program" | jq -cs '
            .[0] as $expected | .[1] as $actual | .[2:][] |
            select($actual[.id] != $expected[.id]) | {id, "операция": ."операция"}
        ' >&2
        return 1
    fi
}
compare fum "$app/fum"
compare mcp "$app/fum-mcp"
compare swift "$build/сцена"
jq -e --arg version "$version" '{"версия":$version,"ответов":length}' <<<"$expected"
