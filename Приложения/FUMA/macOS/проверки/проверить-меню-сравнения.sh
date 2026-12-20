#!/bin/bash
set -euo pipefail

checks=$(cd -P "$(dirname "$0")" && pwd)
source_dir="$checks/../Sources/FUMTextWindow"
[[ $# == 2 && -f $1 && -f $2 ]] || {
    echo 'Укажите отчёты пример.json для встроенного запуска и сравнения -17 41 false false.' >&2
    exit 2
}
root=$(cd -P "$checks/../../../.." && pwd)
mkdir -p "$root/.build"
build=$(mktemp -d "$root/.build/fuma-menu.XXXXXXXX")
trap 'rm -f -- "$build/read" "$build/menu"; rmdir "$build"' EXIT
compiler=(swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors)
"${compiler[@]}" "$source_dir/СравнениеЖурнала.swift" \
    "$checks/ПроверитьСравнениеЖурнала.swift" -o "$build/read"
"$build/read" "$1" "$2"
"${compiler[@]}" "$source_dir/СравнениеЖурнала.swift" "$source_dir/ПросмотрСравнения.swift" \
    "$checks/ПроверитьМенюСравнения.swift" -o "$build/menu"
"$build/menu" "$1" "$2"
