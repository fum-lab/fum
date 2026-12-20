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
if [[ -n ${FUMA_MENU_MODULES:-} ]]; then
    modules=$FUMA_MENU_MODULES
    "${compiler[@]}" -parse-as-library -I "$modules" "$modules/FUMStructuringOperatorMemory.o" "$modules/МодельГлифа.o" \
        "$checks/ПеревестиЖурнал.swift" -o "$build/read"
    "$build/read" "$root/fuma/packages/обратная-связь/продолжить-журнал.json" "$(dirname "$1")/итог.json" |
        cmp - "$source_dir/ПереводыЖурнала.swift"
    "${compiler[@]}" -D FUMA_MENU_GRAPHS -I "$modules" \
        "$modules/FUMStructuringOperatorMemory.o" "$modules/МодельГлифа.o" \
        "$source_dir/СравнениеЖурнала.swift" "$source_dir/ПросмотрСравнения.swift" \
        "$source_dir/ПримерЖурнала.swift" "$source_dir/ПереводыЖурнала.swift" "$checks/ПроверитьМенюСравнения.swift" -o "$build/menu"
    first=$(cd -P "$(dirname "$1")" && pwd)/$(basename "$1")
    second=$(cd -P "$(dirname "$2")" && pwd)/$(basename "$2")
    (cd "$root" && "$build/menu" "$first" "$second")
    "${compiler[@]}" -I "$modules" "$modules/FUMStructuringOperatorMemory.o" "$modules/МодельГлифа.o" \
        "$source_dir/СравнениеЖурнала.swift" "$source_dir/ПримерЖурнала.swift" "$source_dir/ПереводыЖурнала.swift" \
        "$checks/ПроверитьПримерЖурнала.swift" -o "$build/read"
    "$build/read" "$root/fuma/packages/обратная-связь" "$first"
fi
