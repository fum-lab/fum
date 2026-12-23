#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
modules=$1
out=$2
graph="$root/fuma/packages/обратная-связь/операция-страницы.fuma"
source "$root/fuma/packages/горизонты/сверить-шаг.sh.inc"
verify() {
    local actual
    actual=$(step "$1" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
    [[ $actual == "$2" ]] || { echo "Расхождение операции страницы $1" >&2; exit 1; }
}
if [[ $# == 2 ]]; then
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" "$modules" "$out" "$graph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
    count=0
    while IFS=$'\t' read -r input expected; do
        verify "$input" "$expected"
        count=$((count+1))
    done < "${graph%.fuma}.tsv"
    [[ $count == 6 ]]
elif [[ $# == 6 ]]; then
    words() {
        /usr/bin/perl -0777 -ne 'die unless length==4096; print "[",join(",",unpack("q<*",$_)),"]"' "$1"
    }
    before=$(words "$5")
    after=$(words "$6")
    verify "[$3,$4,$before]" "$after"
else
    exit 2
fi
