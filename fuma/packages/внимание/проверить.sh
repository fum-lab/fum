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

# Снимок имеет одного писателя. После каждого шага запускаются новые процессы.
graph="$out/публикация.fuma"
jq -es 'select(length==2) | .[0] + {"определения":[(.[1] | {
    "идентификатор":."идентификатор","версия":."версия",
    "вход":"массив","выход":"массив","граф":."шаги"[0]."аргументы"."граф"})]}' \
    "$here/опубликовать.fuma" "$here/отобрать.fuma" > "$graph"
out="$out/публикация"
bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
    "$modules" "$out" "$graph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
for kind in 1 2; do
    ref="[$kind,4120,7]"
    request="[17,$ref,5]"
    event="[0,$ref,1,71]"
    a="[8,17,$ref,1,71]"
    b="[9,17,$ref,4,72]"
    empty="[8,10,$request,[]]"
    first="[8,10,$request,[$a]]"
    full="[8,10,$request,[$a,$b]]"
    check "[$empty,8,$event]" "[1,$first]"
    check "[$first,8,$event]" "[4,$first]"
    check "[$first,8,[0,$ref,1,72]]" "[3,$first]"
    check "[$first,7,$event]" "[3,$first]"
    check "[$empty,9,$event]" "[3,$empty]"
    check "[$first,9,[1,$ref,1,71]]" "[0,$first]"
    check "[$first,9,[0,$ref,4,72]]" "[1,$full]"
    check "[$full,10,$event]" "[2,$full]"
    check "[$full,8,$event]" "[4,$full]"
    check "[$full,9,[0,$ref,4,73]]" "[3,$full]"
    check "[[8,8,$request,[]],8,$event]" "[2,[8,8,$request,[]]]"
    check "[[8,7,$request,[]],8,$event]" "[3,[8,7,$request,[]]]"
    check "[[8,8,$request,[$a]],8,$event]" "[3,[8,8,$request,[$a]]]"
    check "[[8,-9223372036854775808,$request,[]],8,$event]" "[3,[8,-9223372036854775808,$request,[]]]"
    check "[[9223372036854775806,9223372036854775807,$request,[]],9223372036854775806,$event]" \
        "[1,[9223372036854775806,9223372036854775807,$request,[[9223372036854775806,17,$ref,1,71]]]]"
    # В новый процесс передаём фактический снимок без преобразования чисел в Double.
    archive=$(mktemp -d "$out/история.XXXXXXXX")
    answer=$(step "[$empty,8,$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
    [[ $answer == "[1,$first]" ]] || exit 1
    snapshot=${answer#???}
    printf '%s\n' "${snapshot%?}" > "$archive/готово"
    ln "$archive/готово" "$archive/8"
    check "[$(cat "$archive/8"),9,[0,$ref,4,72]]" "[1,$full]"
    check "[$(cat "$archive/8"),8,$event]" "[4,$first]"
    printf '%s\n' "$full" > "$archive/другой"
    if ln "$archive/другой" "$archive/8" 2>/dev/null; then exit 1; fi
    cmp "$archive/8" <(printf '%s\n' "$first")
done
echo "FUMA: $cases проверок с публикацией"
