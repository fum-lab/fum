#!/bin/bash
# Сравнение исполняемых операций в графическом сеансе macOS.
set -euo pipefail
app="$PWD/.fum-sdk/app-modules-27/debug"
dir=Приложения/FUMA/Привязки/AppKit/Сцена/MCP
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-указателя"
[[ $# -le 1 && (${1:-} == "" || $1 == "-") ]] || exit 2
if [[ ${1:-} == "-" ]]; then
    program=$(cat)
else
    program=$(cat "$dir/указатель-metal.jsonl")
fi
mkdir -p "$build"
"$app/fum" --перевести-вызовы-в-swift <<<"$program" | cmp "$dir/указатель-перевод.swift" -
xcrun swiftc -module-name FUMAPointerMetal -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -target arm64-apple-macos27.3 -module-cache-path "$build/cache" "$dir/указатель-перевод.swift" -o "$build/указатель"
test_run() { /bin/zsh -f "$dir/проверить.zsh" "$1" "$2" поток-сцены <<<"$program"; }
native=$(test_run fum "$app/fum")
mcp=$(test_run mcp "$app/fum-mcp")
translated=$(test_run swift "$build/указатель")
[[ "$native" = "$mcp" && "$native" = "$translated" ]]
jq -e '.fill|type=="array" and length==2 and all(.[]; .>0)' <<<"$native"
printf '%s\n' "$native"
