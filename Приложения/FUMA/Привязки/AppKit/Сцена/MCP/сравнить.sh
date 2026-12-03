#!/bin/bash
# Запускайте из корня FUM. Четвёртый аргумент без-показа исключает показ окон.
set -euo pipefail
fum=${1:?Абсолютный путь к fum}
server=${2:?Абсолютный путь к fum-mcp}
generator=${3:?Абсолютный путь к фум-привязки}
[[ ($# == 3 || $# == 4) && "$fum" = /* && "$server" = /* && "$generator" = /* ]] || exit 2
[[ $(sw_vers -productVersion) == 27.3 && $(uname -m) == arm64 ]] || exit 2
dir=Приложения/FUMA/Привязки/AppKit/Сцена/MCP
work="$PWD/.fum-sdk/arm64-apple-macos27.3/проверка-сцены"
variant=${4:-показ}
case "$variant" in
  показ)
    name=перевод
    program=$(cat "$dir/вызовы.jsonl")
    expected=$(cat "$dir/ответы.json") ;;
  без-показа)
    name=без-показа
    program=$(jq -cs -f "$dir/без-показа.jq" "$dir/вызовы.jsonl")
    expected=$(jq -S 'del(.show,.display1,.display2) | .visible1=false | .visible2=false' "$dir/ответы.json") ;;
  *) exit 2 ;;
esac
mkdir -p "$work"
"$generator" --сцена-appkit | cmp Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиСцены.swift -
"$fum" --перевести-вызовы-в-swift <<<"$program" | cmp "$dir/$name.swift" -
xcrun swiftc -module-name FUMAScene -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -target arm64-apple-macos27.3 -module-cache-path "$work/cache" "$dir/$name.swift" -o "$work/$name"
bash "$dir/проверить-границы.sh" "$server"
for mode in fum mcp swift; do
  case "$mode" in
    fum) exe="$fum" ;;
    mcp) exe="$server" ;;
    swift) exe="$work/$name" ;;
  esac
  /bin/zsh -f "$dir/проверить.zsh" "$mode" "$exe" "$variant" | cmp <(printf '%s\n' "$expected") -
  echo "$mode — все ответы совпали"
done
