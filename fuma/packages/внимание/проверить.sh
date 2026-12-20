#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
source "$here/../горизонты/сверить-шаг.sh.inc"
graph="$here/отобрать.fuma"
modules=$1
out=$2
bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
    "$modules" "$out" "$graph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
cases=0
check() {
    local result
    result=$(step "$1" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
    [[ $result == "$2" ]] || { echo "Для $1 получено $result вместо $2" >&2; exit 1; }
    cases=$((cases+1))
}
for kind in 1 2; do
    ref="[$kind,4120,7]"
    request="[17,$ref,5]"
    check "[$request,[8,10],[0,$ref,1,71]]" "[1,9,[8,17,$ref,1,71]]"
    check "[$request,[9,10],[0,$ref,4,72]]" "[1,10,[9,17,$ref,4,72]]"
    check "[$request,[10,10],[0,$ref,4,73]]" '[2,10,[]]'
    check "[$request,[8,10],[0,$ref,2,71]]" '[0,8,[]]'
    check "[$request,[8,10],[0,$ref,2]]" '[0,8,[]]'
    check "[$request,[8,10],[0,$ref,0,71]]" '[0,8,[]]'
    check "[$request,[8,10],[0,$ref,-9223372036854775808,71]]" '[0,8,[]]'
    check "[[17,$ref,-1],[8,10],[0,$ref,1,71]]" '[3,8,[]]'
    check "[$request,[-1,10],[0,$ref,1,71]]" '[3,-1,[]]'
    check "[[18,$ref,1],[9,10],[0,$ref,1,71]]" "[1,10,[9,18,$ref,1,71]]"
    check "[$request,[8,10],[0,[],1,71]]" '[0,8,[]]'
    check "[$request,[8,10],[0,$ref,3,71]]" '[0,8,[]]'
    check "[$request,[8,10],[1,$ref,1,71]]" '[0,8,[]]'
    check "[$request,[8,10],[0,[$kind,4120,8],1,71]]" '[0,8,[]]'
    check "[$request,[8,10],[0,[$kind,4121,7],1,71]]" '[0,8,[]]'
    check "[$request,[8,10],[0,[$((3-kind)),4120,7],1,71]]" '[0,8,[]]'
    check "[[17,$ref,0],[8,10],[0,$ref,1,71]]" '[0,8,[]]'
    check "[$request,[8,7],[0,$ref,1,71]]" '[3,8,[]]'
    check "[$request,[9223372036854775807,9223372036854775807],[0,$ref,1,71]]" '[2,9223372036854775807,[]]'
done
echo "FUMA: $cases проверок внимания"
