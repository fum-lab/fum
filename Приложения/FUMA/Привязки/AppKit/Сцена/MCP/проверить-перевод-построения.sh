#!/bin/bash
set -euo pipefail

history=${1:?Укажите абсолютный каталог истории сцены}
version=${2:?Укажите UUID снимка построения}
[[ $# = 2 && $history = /* ]] || exit 2
app="$PWD/.fum-sdk/app-modules-27/debug"
check=Приложения/FUMA/Привязки/AppKit/Сцена/MCP/проверить.zsh
build="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-построения-сцены"

snapshot=$("$app/fum-mcp" --снимок-сцены "$history" "$version")
title=$(jq -er '.["программа"][] | select(."операция"=="AppKit.NSWindow.title(NSWindow,String) set")
   | .["аргументы"]["2"] | fromjson' <<<"$snapshot")
program=$(jq -ce '
  .["программа"] | to_entries[] | {id:("step-" + (.key | tostring))} + .value' <<<"$snapshot")
program+=$'\n{"id":"title","операция":"AppKit.NSWindow.title(NSWindow)","аргументы":{"1":"@window"}}'
program+=$'\n{"id":"disk","операция":"AppKit.NSView.frame(NSView)","аргументы":{"1":"@disk"}}'
program+=$'\n{"id":"value","операция":"AppKit.NSControl.doubleValue(NSControl)","аргументы":{"1":"@sliderControl"}}'

mkdir -p "$build"
"$app/fum" --перевести-вызовы-в-swift <<<"$program" |
    xcrun swiftc -module-name FUMASceneConstruction -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -target arm64-apple-macos27.3 -module-cache-path "$build/cache" -o "$build/построение" -
run() { /bin/zsh -f "$check" "$1" "$2" поток-сцены <<<"$program"; }
native=$(run fum "$app/fum")
mcp=$(run mcp "$app/fum-mcp")
translated=$(run swift "$build/построение")
[[ $native = "$mcp" && $native = "$translated" ]]
jq -e --arg title "$title" '
  select(length == 33 and .title == $title and .disk[1] == [40,40] and .value == 50)
  | {"ответов":length,"размер":.disk[1],"значение":.value}' <<<"$native"
