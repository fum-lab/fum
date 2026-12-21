#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
mkdir -p "$2"
graph="$2/исходник.fuma"
cp "$here/отобрать.fuma" "$graph"
bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
    "$1" "$2" "$graph" "$here/сравнить-отбор.swift"
{
    sed 's/^func выполнитьГраф(/func выполнитьОтборВвода(/' "$2/Граф.swift"
    echo 'let исходникОтбораВвода = ###"""'
    cat "$graph"
    printf '\n"""###\n'
} > "$2/ОтборВвода.swift"
