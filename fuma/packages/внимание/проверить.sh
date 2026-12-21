#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
source "$here/../горизонты/сверить-шаг.sh.inc"
graph="$here/отобрать.fuma"
modules=$1
out=$2
compile_graph() {
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$modules" "$out" "$graph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
}
bash "$here/перевести-отбор.sh" "$modules" "$out/отбор"
cmp "$out/отбор/ОтборВвода.swift" "$root/Приложения/FUMA/Packages/ИсторияВерсий/Sources/ИсторияВерсий/ОтборВвода.swift"
"$out/отбор/граф" "$graph" > "$out/отбор/замер"
grep -Fxq "Совпадений с эталоном 1024 из 1024 у каждого исполнителя" "$out/отбор/замер"
cat "$out/отбор/замер"
compile_graph
if [[ $(uname -sm) == "Darwin arm64" ]]; then
    bash "$here/проверить-путь.sh" "$modules" "$out/путь"
fi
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
# Вложенные адреса редактора и полный UUID субъекта.
owner="[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,17]"
selection="[2,[0,1,[0,1]],[2,[97,98]]]"
other="[2,[0,1,[0,1]],[2,[97,99]]]"
check "[[$owner,$selection,1],[80,81],[0,$selection,1,1]]" "[1,81,[80,$owner,$selection,1,1]]"
check "[[$owner,$selection,1],[80,81],[0,$other,1,1]]" "[0,80,[]]"

compile_stage() {
    graph="$out/$1.fuma"
    local deps=("$here/отобрать.fuma")
    if [[ $1 == использовать-резерв || $1 == направить-внимание ]]; then deps+=("$here/добавить.fuma"); fi
    if [[ $1 == направить-внимание ]]; then deps+=("$here/использовать-резерв.fuma"); fi
    if [[ $1 == согласовать ]]; then deps=("$here/подтвердить.fuma"); fi
    if [[ $1 != диапазон && $1 != согласовать ]]; then deps+=("$here/диапазон.fuma" "$here/ссылка.fuma"); fi
    if [[ $1 == пересмотреть-прогноз || $1 == продолжить-прогноз ]]; then deps=("$here/прогноз-встречи.fuma"); fi
    if [[ $1 == восстановить-прогноз ]]; then deps=("$here/прогноз-встречи.fuma" "$here/продолжить-прогноз.fuma"); fi
    local stage=$1
    if [[ $stage == опубликовать-прогноз ]]; then stage=следующий-снимок-прогноза; fi
    if [[ $1 == сверить-историю-прогноза || $1 == прогноз-из-диапазона || $1 == подтвердить-прогноз || $1 == согласовать-прогноз || $stage == следующий-снимок-прогноза ]]; then deps=("$here/прогноз-встречи.fuma" "$here/продолжить-прогноз.fuma" "$here/восстановить-прогноз.fuma"); fi
    if [[ $1 == прогноз-из-диапазона || $1 == подтвердить-прогноз || $1 == согласовать-прогноз || $stage == следующий-снимок-прогноза ]]; then deps+=("$here/сверить-историю-прогноза.fuma"); fi
    if [[ $1 == подтвердить-прогноз || $1 == согласовать-прогноз || $stage == следующий-снимок-прогноза ]]; then deps+=("$here/прогноз-из-диапазона.fuma" "$here/подтвердить.fuma"); fi
    if [[ $1 == согласовать-прогноз || $stage == следующий-снимок-прогноза ]]; then deps+=("$here/согласовать.fuma" "$here/подтвердить-прогноз.fuma"); fi
    if [[ $stage == следующий-снимок-прогноза ]]; then deps+=("$here/согласовать-прогноз.fuma"); fi
    if [[ $1 == опубликовать-прогноз ]]; then deps+=("$here/следующий-снимок-прогноза.fuma" "$here/отобрать.fuma" "$here/диапазон.fuma" "$here/ссылка.fuma" "$here/опубликовать.fuma"); fi
    if [[ $1 == принять-из-источника ]]; then deps=("$here/выбрать-чтение.fuma" "$here/обновить-окно.fuma" "$here/принять-наблюдение.fuma"); fi
    if [[ $1 == продолжить-различение ]]; then deps=("$here/восстановить-пару.fuma"); fi
    if [[ $1 == принять-наблюдение ]]; then deps=("$here/выбрать-чтение.fuma" "$here/обновить-окно.fuma"); fi
    if [[ $1 == обновить-окно ]]; then deps=("$here/выбрать-чтение.fuma"); fi
    if [[ $1 == сверить-резерв ]]; then deps=("$here/выделить.fuma"); fi
    if [[ $1 == сжать-разделение || $1 == итог-разделения || $1 == выбрать-разделение || $1 == порог-после-ответа || $1 == выбрать-пробу || $1 == итог-пробы || $1 == выбор-после-пробы || $1 == канал-после-пробы ]]; then
        deps=("$here/предел-обзора.fuma" "$here/допустить-пробу.fuma" "$here/сверить-прогнозы.fuma")
        if [[ $1 == сжать-разделение || $1 == итог-разделения || $1 == выбрать-разделение || $1 == порог-после-ответа ]]; then
            deps+=("$here/разделить-исходы.fuma" "$here/путь-разделения.fuma" "$here/выбрать-пробу.fuma")
        fi
        if [[ $1 == сжать-разделение || $1 == порог-после-ответа ]]; then deps+=("$here/выбрать-разделение.fuma"); fi
        if [[ $1 == итог-разделения ]]; then deps+=("$here/итог-пробы.fuma"); fi
        if [[ $1 == итог-пробы || $1 == выбор-после-пробы || $1 == канал-после-пробы ]]; then deps+=("$here/выбрать-пробу.fuma"); fi
        if [[ $1 == выбор-после-пробы || $1 == канал-после-пробы ]]; then deps+=("$here/итог-пробы.fuma"); fi
        if [[ $1 == канал-после-пробы ]]; then deps+=("$here/выбор-после-пробы.fuma" "$here/бит-внимания.fuma"); fi
    fi
    if [[ $1 == сжать-разделение ]]; then deps+=("$here/таблицы-разделения.fuma"); fi
    if [[ $1 == прочитать-разделение ]]; then deps=("$here/таблицы-разделения.fuma"); fi
    if [[ $1 == канал-разделения ]]; then deps=("$here/таблицы-разделения.fuma" "$here/прочитать-разделение.fuma" "$here/бит-внимания.fuma"); fi
    if [[ $1 == публикация-разделения ]]; then
        deps+=("$here/добавить.fuma" "$here/использовать-резерв.fuma" "$here/таблицы-разделения.fuma"
               "$here/прочитать-разделение.fuma" "$here/бит-внимания.fuma" "$here/канал-разделения.fuma")
    fi
    if [[ $1 == сверить-возврат ]]; then deps=("$here/сверить-прогнозы.fuma"); fi
    if [[ $1 == сверить-историю-возврата ]]; then deps=("$here/сверить-прогнозы.fuma" "$here/сверить-возврат.fuma"); fi
    if [[ $1 == продолжить-два-чтения ]]; then deps=("$here/план-двух-чтений.fuma"); fi
    jq -ces '.[0] + {"определения":(.[1:] | map({
        "идентификатор":."идентификатор","версия":."версия",
        "вход":"массив","выход":"массив","граф":."шаги"[0]."аргументы"."граф"}))}' \
        "$here/$1.fuma" "${deps[@]}" > "$graph"
    out="$out/$1"
    compile_graph
}
compile_stage опубликовать
publication_graph=$graph
publication_binary="$out/граф"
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

compile_stage добавить
# Писатель передаёт только курсор и содержимое запрошенной ячейки.
window="[$request,[8,9,10]"
check "$window,9,[],$event]" "[1,10,[9,17,$ref,1,71]]"
check "$window,8,$a,$event]" '[4,9,[]]'
check "$window,8,[],$event]" '[3,9,[]]'
check "$window,9,$a,$event]" '[3,9,[]]'
check "$window,10,[],$event]" '[3,9,[]]'
check "$window,8,$b,$event]" '[3,9,[]]'
check "$window,9,[],[1,$ref,1,71]]" '[0,9,[]]'
check "[$request,[8,10,10],10,[],$event]" '[2,10,[]]'
check "[$request,[8,10,10],8,$a,$event]" '[4,10,[]]'
check "$window,7,$a,$event]" '[3,9,[]]'
check "[$request,[8,11,10],8,$a,$event]" '[3,11,[]]'
for kind in 1 2; do
    archive=$(mktemp -d "$out/ячейки.XXXXXXXX")
    ref="[$kind,4120,7]"
    request="[17,$ref,5]"
    event="[0,$ref,1,9223372036854775807]"
    for ((i=80;i<96;i++)); do
        answer=$(step "[$request,[80,$i,96],$i,[],$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        record="[$i,17,$ref,1,9223372036854775807]"
        prefix="[1,$((i+1)),"
        [[ $answer == "$prefix$record]" ]] || exit 1
        payload=${answer#"$prefix"}
        tmp=$(mktemp "$archive/новая.XXXXXXXX")
        printf '%s\n' "${payload%?}" > "$tmp"
        ln "$tmp" "$archive/$i"
        unlink "$tmp"
        cases=$((cases+1))
    done
    for ((i=80;i<96;i++)); do
        check "[$request,[80,96,96],$i,$(cat "$archive/$i"),$event]" '[4,96,[]]'
    done
    if ln "$archive/95" "$archive/80" 2>/dev/null; then exit 1; fi
    cmp "$archive/80" <(printf '%s\n' "[80,17,$ref,1,9223372036854775807]")
done
echo "FUMA: $cases проверок с отдельными записями"

ref="[1,4120,7]"
event="[0,$ref,1,9223372036854775807]"
append_graph=$graph
append_out=$out
graph="$here/выделить.fuma"
out="$out/выделение"
compile_graph
check '[8,12,8,2,17]' '[1,10,[17,8,10]]'
check '[10,12,8,2,18]' '[3,10,[]]'
check '[10,12,10,2,18]' '[1,12,[18,10,12]]'
check '[12,12,12,1,18]' '[2,12,[]]'
check '[8,12,8,5,17]' '[2,8,[]]'
check '[8,12,9,1,17]' '[3,8,[]]'
check '[8,12,8,0,17]' '[3,8,[]]'
check '[8,12,8,-1,17]' '[3,8,[]]'
check '[8,12,8,1,0]' '[3,8,[]]'
check '[-1,12,-1,1,17]' '[3,-1,[]]'
check '[8,-9223372036854775808,8,1,17]' '[3,8,[]]'
check '[9223372036854775806,9223372036854775807,9223372036854775806,2,17]' '[2,9223372036854775806,[]]'
check '[9223372036854775806,9223372036854775807,9223372036854775806,1,17]' \
    '[1,9223372036854775807,[17,9223372036854775806,9223372036854775807]]'

# Два предложения на один свободный хвост. Публикуем в обоих порядках.
for winner in 17 18; do
    pool=$(mktemp -d "$out/резерв.XXXXXXXX")
    for writer in 17 18; do
        size=$((writer-15))
        proposal=$(step "[8,13,8,$size,$writer]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        [[ $proposal == "[1,$((8+size)),[$writer,8,$((8+size))]]" ]] || exit 1
        printf '%s\n' "$proposal" > "$pool/писатель-$writer"
    done
    loser=$((35-winner))
    ln "$pool/писатель-$winner" "$pool/8"
    if ln "$pool/писатель-$loser" "$pool/8" 2>/dev/null; then exit 1; fi
    cmp "$pool/писатель-$winner" "$pool/8"
    IFS=, read -r code next rest < "$pool/8"
    size=$((loser-15))
    check "[$next,13,8,$size,$loser]" "[3,$next,[]]"
    check "[$next,13,$next,$size,$loser]" "[1,13,[$loser,$next,13]]"
    (
        graph=$append_graph
        out=$append_out
        request="[$winner,$ref,5]"
        check "[$request,[8,8,$next],8,[],$event]" "[1,9,[8,$winner,$ref,1,9223372036854775807]]"
        check "[$request,[8,$next,$next],$next,[],$event]" "[2,$next,[]]"
    )
    cases=$((cases+2))
done
echo "FUMA: $cases проверок с выделением диапазонов"

compile_stage диапазон
for bit in 1 2 4 8; do
    query="[[17,[1,100,7,104],$bit],[80,82]"
    for span in 98,101 100,104 101,102 103,110 90,120; do
        ref="[1,${span%,*},7,${span#*,}]"
        check "$query,[0,$ref,$bit,71]]" "[1,81,[80,17,$ref,$bit,71]]"
    done
    for ref in '[1,98,7,100]' '[1,104,7,105]' '[1,100,8,104]' '[2,100,7,104]'; do
        check "$query,[0,$ref,$bit,71]]" '[0,80,[]]'
    done
    check "$query,[1,[1,100,7,101],$bit,71]]" '[0,80,[]]'
    check "$query,[0,[1,100,7,101],16,71]]" '[0,80,[]]'
    check "$query,[0,[1,100,7,100],$bit,71]]" '[3,80,[]]'
done
echo "FUMA: $cases проверок с диапазонами внимания"

sensor_graph=$graph
sensor_out=$out
graph="$here/регулятор.fuma"
out="$out/регулятор"
compile_graph
check '[50,[]]' '[]'
check '[50,[0,80,[]]]' '[]'
check '[50,[2,80,[]]]' '[]'
check '[50,[3,80,[]]]' '[]'
for bit in 2 4; do
    ref="[1,100,7,101]"
    level=48
    cursor=80
    for expected in 49 50 50; do
        sample=$(graph=$sensor_graph step "[[17,$ref,$bit],[$cursor,83],[0,$ref,$bit,$level]]" "$modules/FUMStructuringOperatorMemoryProbe" "$sensor_out/граф")
        [[ $sample == "[1,$((cursor+1)),[$cursor,17,$ref,$bit,$level]]" ]] || exit 1
        decision=$(step "[$level,$sample]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        [[ $decision == "[$expected]" ]] || exit 1
        level=${decision#?}
        level=${level%?}
        cursor=$((cursor+1))
        cases=$((cases+1))
    done
    for light in 49 51; do
        sample=$(graph=$sensor_graph step "[[17,$ref,$bit],[80,82],[0,$ref,$bit,$light]]" "$modules/FUMStructuringOperatorMemoryProbe" "$sensor_out/граф")
        check "[50,$sample]" "[$((100-light))]"
    done
done
echo "FUMA: $cases проверок с обратной связью"

compile_stage восстановить
ref='[1,100,7]'
request="[17,$ref,5]"
first="[80,17,$ref,1,9223372036854775807]"
second="[81,17,$ref,4,0]"
check "[$request,[80,80,82],[$first]]" '[1,81,81]'
check "[$request,[80,80,82],[]]" '[1,81,80]'
check "[$request,[81,80,82],[]]" '[1,82,80]'
check "[$request,[81,80,82],[$second]]" '[3,81,80]'
check "[$request,[81,81,82],[$second]]" '[1,82,82]'
check "[$request,[82,82,82],[]]" '[3,82,82]'
check "[$request,[80,81,82],[]]" '[3,80,81]'
check "[$request,[80,80,82],[$second]]" '[3,80,80]'
check "[$request,[80,80,82],[$first,$second]]" '[3,80,80]'
for bad in "80,18,$ref,1,71" "80,17,[1,100,8],1,71" "80,17,$ref,2,71" "80,17,$ref,1"; do
    check "[$request,[80,80,82],[[$bad]]]" '[3,80,80]'
done
echo "FUMA: $cases проверок восстановления"

# Останавливаем только созданный стендом процесс писателя.
for phase in до после; do
    store=$(mktemp -d "$out/прерывание.XXXXXXXX")
    printf '%s\n' "$first" > "$store/80"
    status=0
    bash -eu -c '
        printf "%s\n" "$3" > "$1/черновик"
        if [[ $2 == после ]]; then ln "$1/черновик" "$1/81"; fi
        kill -KILL "$$"
    ' writer "$store" "$phase" "$second" || status=$?
    [[ $status == 137 && -f $store/черновик ]] || exit 1
    cursor=80
    for i in 80 81; do
        cell='[]'
        if [[ -e $store/$i ]]; then
            [[ -f $store/$i && ! -L $store/$i ]] || exit 1
            cell="[$(cat "$store/$i")]"
        fi
        answer=$(step "[$request,[$i,$cursor,82],$cell]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        IFS=, read -r code next tail <<< "$answer"
        [[ $code == '[1' && $next == "$((i+1))" ]] || exit 1
        cursor=${tail%?}
    done
    event="[0,$ref,4,0]"
    if [[ $phase == до ]]; then
        [[ $cursor == 81 ]] || exit 1
        answer=$(graph=$append_graph step "[$request,[80,$cursor,82],81,[],$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$append_out/граф")
        [[ $answer == "[1,82,$second]" ]] || exit 1
        printf '%s\n' "$second" > "$store/повтор"
        ln "$store/повтор" "$store/81"
    else
        [[ $cursor == 82 ]] || exit 1
        answer=$(graph=$append_graph step "[$request,[80,$cursor,82],81,$(cat "$store/81"),$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$append_out/граф")
        [[ $answer == '[4,82,[]]' ]] || exit 1
    fi
    cmp "$store/80" <(printf '%s\n' "$first")
    cmp "$store/81" <(printf '%s\n' "$second")
    cases=$((cases+1))
done
echo "FUMA: $cases проверок с прерыванием писателя"

request='[17,[1,100,7,104],5]'
for ref in '[1,98,7,101]' '[1,103,7,108]' '[1,101,7,102]' '[1,99,7,105]'; do
    record="[80,17,$ref,4,9223372036854775807]"
    check "[$request,[80,80,82],[$record]]" '[1,81,81]'
    event="[0,$ref,4,9223372036854775807]"
    answer=$(graph=$append_graph step "[$request,[80,80,82],80,[],$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$append_out/граф")
    [[ $answer == "[1,81,$record]" ]] || exit 1
    answer=$(graph=$append_graph step "[$request,[80,81,82],80,$record,$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$append_out/граф")
    [[ $answer == '[4,81,[]]' ]] || exit 1
    cases=$((cases+2))
done
for ref in '[1,98,7,100]' '[1,104,7,108]' '[1,101,8,102]' '[2,101,7,102]' '[1,101,7]' '[1,101,7,101]'; do
    check "[$request,[80,80,82],[[80,17,$ref,4,71]]]" '[3,80,80]'
done
echo "FUMA: $cases проверок с восстановлением диапазонов"

scan_graph=$graph
scan_out=$out
request='[17,[1,100,7],5]'
archive=$(mktemp -d "$out/архив.XXXXXXXX")
printf '%s\n' "$first" > "$archive/80"
printf '%s\n' "$second" > "$archive/81"
digest() {
    local hex
    hex=$(shasum -a 256 | cut -c1-64) || exit 1
    [[ $hex =~ ^[0-9a-f]{64}$ ]] || exit 1
    printf '%s' "$hex" | od -An -v -tu1 | jq -cs '.'
}
header() { printf 'FUMA-1 %s 80 82\n' "$request"; }
trusted=$( { header; printf '%s\n' "$first" "$second"; } | digest)
printf '[82,%s]\n' "$trusted" > "$out/квитанция"
graph="$here/подтвердить.fuma"
out="$out/подтвердить"
compile_graph
read_archive() {
    local i cell raw answer code next tail cursor=80 hash
    for i in 80 81; do
        cell='[]'
        if [[ -e $archive/$i || -L $archive/$i ]]; then
            [[ -f $archive/$i && ! -L $archive/$i ]] || exit 1
            raw=$(cat "$archive/$i")
            cmp "$archive/$i" <(printf '%s\n' "$raw")
            cell="[$raw]"
        fi
        answer=$(graph=$scan_graph step "[$request,[$i,$cursor,82],$cell]" "$modules/FUMStructuringOperatorMemoryProbe" "$scan_out/граф")
        IFS=, read -r code next tail <<< "$answer"
        [[ $code == '[1' && $next == "$((i+1))" ]] || exit 1
        cursor=${tail%?}
    done
    hash=$( { header; for ((i=80;i<cursor;i++)); do cat "$archive/$i" || exit 1; done; } | digest)
    recovered="[$cursor,$hash]"
}
verify_archive() {
    read_archive
    check "[$(cat "$scan_out/квитанция"),$recovered]" "$1"
}
verify_archive '[1,82]'
request='[17,[1,100,7],7]'
verify_archive '[3]'
request='[17,[1,100,7],5]'
printf '%s\n' '[81,17,[1,100,7],4,1]' > "$archive/81"
verify_archive '[3]'
mv "$archive/81" "$archive/отложено"
verify_archive '[3]'
check "[[81,$trusted],[82,$trusted]]" '[3]'
check '[[82,[]],[82,[]]]' '[3]'
echo "FUMA: $cases проверок с квитанцией"

receipt_graph=$graph
receipt_out=$out
compile_stage согласовать
prefix=$( { header; printf '%s\n' "$first"; } | digest)
before="[81,$prefix]"
after="[82,$trusted]"
check "[$before,$after,$before]" '[0,81]'
check "[$before,$after,$after]" '[1,82]'
check "[$before,$after,[82,$prefix]]" '[3]'
check "[$before,$before,$before]" '[3]'
check "[$after,$before,$before]" '[3]'
check "[[80,$prefix],$after,$after]" '[3]'
for phase in до после; do
    archive=$(mktemp -d "$out/запись.XXXXXXXX")
    receiver=$(mktemp -d "$out/получатель.XXXXXXXX")
    printf '%s\n' "$first" > "$archive/80"
    printf '%s\n' "$before" > "$receiver/81"
    status=0
    bash -eu -c '
        printf "%s\n" "$3" > "$2/ожидание"
        printf "%s\n" "$4" > "$1/черновик"
        if [[ $5 == после ]]; then ln "$1/черновик" "$1/81"; fi
        kill -KILL "$$"
    ' writer "$archive" "$receiver" "$after" "$second" "$phase" || status=$?
    [[ $status == 137 && ! -e $receiver/82 ]] || exit 1
    pending=$(cat "$receiver/ожидание")
    confirmed=$(cat "$receiver/81")
    read_archive
    if [[ $phase == до ]]; then
        check "[$confirmed,$pending,$recovered]" '[0,81]'
        printf "%s\n" "[81,17,[1,100,7],4,1]" > "$archive/подмена"
        for draft in подмена черновик; do
            candidate=$( { header; cat "$archive/80" "$archive/$draft"; } | digest)
            expected="[3]"
            if [[ $draft == черновик ]]; then expected="[1,82]"; fi
            graph=$receipt_graph out=$receipt_out check "[$pending,[82,$candidate]]" "$expected"
            [[ ! -e $archive/81 ]] || exit 1
        done
        ln "$archive/черновик" "$archive/81"
        read_archive
    fi
    check "[$confirmed,$pending,$recovered]" '[1,82]'
    ln "$receiver/ожидание" "$receiver/82"
    graph=$receipt_graph out=$receipt_out check "[$(cat "$receiver/82"),$recovered]" '[1,82]'
    cmp "$archive/81" <(printf '%s\n' "$second")
done
echo "FUMA: $cases проверок с прерыванием до подтверждения"

# Общий пул на четыре наблюдателя. У каждого одна ячейка.
(
    graph="$here/выделить.fuma"
    out="$out/пул"
    compile_graph
    pool_graph=$graph
    pool_bin="$out/граф"
    compile_stage сверить-резерв
    cold_graph=$graph
    cold_bin="$out/граф"
    compile_stage использовать-резерв
    cursor=80
    for bit in 1 2 4 8; do
        writer=$((bit+16))
        next=$((cursor+1))
        reservation=$(graph=$pool_graph step "[$cursor,84,$cursor,1,$writer]" "$modules/FUMStructuringOperatorMemoryProbe" "$pool_bin")
        [[ $reservation == "[1,$next,[$writer,$cursor,$next]]" ]] || exit 1
        ref='[1,99,7,101]'
        target='[1,100,7,104]'
        query="[$writer,$target,$bit]"
        event="[0,$ref,$bit,71]"
        cell="[$cursor,$writer,$ref,$bit,71]"
        append_stage=$graph
        append_dir=$out
        graph=$cold_graph
        out=$(dirname "$cold_bin")
        receipt="[5,$query,$reservation]"
        pin="[5,$query,[$cursor,84,$cursor,1,$writer]]"
        printf "%s\n" "$receipt" > "$out/готово-$cursor"
        ln "$out/готово-$cursor" "$out/$cursor"
        check "[$pin,[6,$query,$reservation]]" "[]"
        check "[$pin,[5,[$writer,$target,15],$reservation]]" "[]"
        check "[$pin,[5,$query,[1,$next,[99,$cursor,$next]]]]" "[]"
        check "[$pin,[]]" "[]"
        check "[[5,$query,[$cursor,84,$cursor,0,$writer]],[5,$query,[3,$cursor,[]]]]" "[]"
        check "[[5,[99,$target,$bit],[$cursor,84,$cursor,1,$writer]],[5,[99,$target,$bit],$reservation]]" "[]"
        reservation=$(step "[$pin,$(cat "$out/$cursor")]" "$modules/FUMStructuringOperatorMemoryProbe" "$cold_bin")
        [[ $reservation == "[1,$next,[$writer,$cursor,$next]]" ]] || exit 1
        cases=$((cases+1))
        graph=$append_stage
        out=$append_dir
        check "[$reservation,[99,$target,$bit],$cursor,$cursor,[],$event]" "[3,$cursor,[]]"
        check "[$reservation,$query,$cursor,$cursor,[],[1,$ref,$bit,71]]" "[0,$cursor,[]]"
        check "[$reservation,$query,$cursor,$cursor,[],$event]" "[1,$next,$cell]"
        check "[$reservation,$query,$next,$next,[],$event]" "[2,$next,[]]"
        check "[$reservation,$query,$next,$cursor,$cell,$event]" "[4,$next,[]]"
        check "[$reservation,$query,$next,$cursor,$cell,[0,$ref,$bit,72]]" "[3,$next,[]]"
        cursor=$next
    done
    for invalid in "[2,84,[]]" "[3,83,[]]" "[1,84,[24,83,85]]" "[1,84,[24,84,84]]" "[1,84,[24,83]]"; do
        check "[$invalid,$query,83,83,[],$event]" "[3,83,[]]"
    done
    check "[$reservation,$query,82,82,[],$event]" "[3,82,[]]"
    check "[$reservation,$query,85,85,[],$event]" "[3,85,[]]"
    echo "FUMA: $cases проверок с общим пулом"
)
# Обе истории получают одинаковый второй сигнал.
(
    cases=0
    compile_stage использовать-резерв
    write_graph=$graph
    write_bin="$out/граф"
    compile_stage направить-внимание
    full_graph=$graph
    full_out=$out
    graph="$here/бит-внимания.fuma"
    out="$out/бит"
    compile_graph
    bit_graph=$graph
    bit_out=$out
    # Начало проверки потери контекста
    for damaged in "[[17,[],13],[50,4,8]]" "[[17,[1,100],13],[50,4,8]]" \
        "[[17,[1,100,7]],[50,4,8]]" "[[17,[1,100,7],13],[50,4]]" "[]" "[[17,[1,100,7],13]]"; do
        check "[1,$damaged,[$damaged,[1]]]" "[]"
        check "[0,$damaged,[17,[1,100,7],8]]" "[]"
    done
    point_context='[[17,[1,100,7],13],[50,4,8]]'
    range_context='[[17,[1,100,7,104],13],[50,4,8]]'
    check "[1,$range_context,[$point_context,[1]]]" '[]'
    check "[1,$point_context,[$range_context,[1]]]" '[]'
    check "[1,$point_context,[$point_context,[1]]]" '[17,[1,100,7],8]'
    for ref in '[1,100,7,100]' '[1,100,7,99]' '[1,-1,7,1]'; do
        damaged="[[17,$ref,13],[50,4,8]]"
        check "[1,$damaged,[$damaged,[1]]]" '[]'
        check "[0,$damaged,[17,$ref,8]]" '[]'
    done
    for ref in '[1,0,7,1]' '[1,9223372036854775806,7,9223372036854775807]'; do
        valid="[[17,$ref,13],[50,4,8]]"
        check "[1,$valid,[$valid,[0]]]" "[17,$ref,4]"
        check "[0,$valid,[17,$ref,4]]" '[0]'
    done
    # Конец проверки потери контекста
    graph=$full_graph
    out=$full_out
    reservation='[1,82,[17,80,82]]'
    for ref in '[1,100,7]' '[1,100,7,104]'; do
        query="[17,$ref,13]"
        signal="[0,$ref,8,90]"
        for value in 49 50 51; do
            event="[0,$ref,1,$value]"
            proposal=$(graph=$write_graph step "[$reservation,$query,80,80,[],$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$write_bin")
            [[ $proposal == "[1,81,[80,17,$ref,1,$value]]" ]] || exit 1
            dir=$(mktemp -d "$out/история.XXXXXXXX")
            printf '%s\n' "$proposal" > "$dir/готово"
            ln "$dir/готово" "$dir/80"
            saved=$(cat "$dir/80")
            input="[$reservation,$query,81,$event,$saved,[50,4,8]]"
            next_query=$(step "$input" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
            expected=8
            result="[1,82,[81,17,$ref,8,90]]"
            if [[ $value == 49 ]]; then expected=4; result='[0,81,[]]'; fi
            [[ $next_query == "[17,$ref,$expected]" ]] || exit 1
            graph=$write_graph out=$(dirname "$write_bin") check "[$reservation,$next_query,81,81,[],$signal]" "$result"
            check "[$reservation,$query,81,$event,$(cat "$dir/80"),[50,4,8]]" "$next_query"
            check "[$reservation,$query,81,[0,$ref,1,77],$saved,[50,4,8]]" '[]'
            check "[$reservation,$query,82,$event,$saved,[50,4,8]]" '[]'
            check "[$reservation,$query,81,$event,[],[50,4,8]]" '[]'
            check "[$reservation,$query,81,$event,[1,81,[80,17,$ref,1,77]],[50,4,8]]" "[]"
            check "[$reservation,$query,81,$event,$saved,[50,4]]" "[]"
            check "[$reservation,$query,81,$event,$saved,[50,-1,-1]]" "[]"
            check "[$reservation,$query,81,$event,$saved,[50,2,2]]" '[]'
            check "[$reservation,$query,81,$event,$saved,[50,0,0]]" "[17,$ref,0]"
            shifted=4
            if [[ $value == 51 ]]; then shifted=8; fi
            check "[$reservation,$query,81,$event,$saved,[51,4,8]]" "[17,$ref,$shifted]"
            graph=$bit_graph
            out=$bit_out
            context="[$query,[50,4,8]]"
            state=$(step "[0,$context,$next_query]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
            [[ $state == "[$((value>=50))]" ]] || exit 1
            restart=$(mktemp -d "$out/повтор.XXXXXXXX")
            printf "%s" "$state" > "$restart/бит"
            printf "%s" "$context" > "$restart/контекст"
            packet="[$(cat "$restart/контекст"),$(cat "$restart/бит")]"
            restored=$(step "[1,$context,$packet]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
            [[ $restored == "$next_query" ]] || exit 1
            graph=$write_graph out=$(dirname "$write_bin") check "[$reservation,$restored,81,81,[],$signal]" "$result"
            check "[1,[$query,[51,4,8]],$packet]" "[]"
            check "[1,[[18,$ref,13],[50,4,8]],$packet]" "[]"
            check "[1,$context,[$context,[2]]]" "[]"
            check "[1,$context,[$context,[]]]" "[]"
            check "[0,$context,[17,$ref,2]]" "[]"
            check "[0,[$query,[50,2,8]],[17,$ref,2]]" "[]"
            check "[0,[$query,[50,8,8]],[17,$ref,8]]" "[]"
            check "[2,$context,$packet]" "[]"
            graph=$full_graph
            out=$full_out
        done
    done
    # Меняем только сохранённый бит, каждый отбор начинается с того же курсора.
    for ref in '[1,100,7]' '[1,100,7,104]'; do
        context="[[17,$ref,13],[50,4,8]]"
        for bit in 0 1; do
            restored=$(graph=$bit_graph step "[1,$context,[$context,[$bit]]]" "$modules/FUMStructuringOperatorMemoryProbe" "$bit_out/граф")
            for channel in 1 4 8; do
                result='[0,81,[]]'
                case "$bit/$channel" in
                    0/4|1/8) result="[1,82,[81,17,$ref,$channel,90]]" ;;
                esac
                graph=$write_graph out=$(dirname "$write_bin") check "[$reservation,$restored,81,81,[],[0,$ref,$channel,90]]" "$result"
            done
        done
    done
    # Обратная проверка получает два прогноза и наблюдение без исходного бита.
    graph="$here/сверить-прогнозы.fuma"
    out="$bit_out/сверка"
    compile_graph
    for ref in '[1,100,7]' '[1,100,7,104]'; do
        for channel in 1 4 8; do
            signal="[0,$ref,$channel,90]"
            for mask in 4 8; do
                prediction=$(graph=$write_graph step "[$reservation,[17,$ref,$mask],81,81,[],$signal]" "$modules/FUMStructuringOperatorMemoryProbe" "$write_bin")
                if [[ $mask == 4 ]]; then left=$prediction; else right=$prediction; fi
            done
            skipped='[0,81,[]]'
            written="[1,82,[81,17,$ref,$channel,90]]"
            case $channel in
                1) skip_mask=3; write_mask=0 ;;
                4) skip_mask=2; write_mask=1 ;;
                8) skip_mask=1; write_mask=2 ;;
            esac
            check "[81,$left,$right,$skipped]" "[$skip_mask]"
            check "[81,$left,$right,$written]" "[$write_mask]"
            check "[81,$left,$right,[1,82,[81,17,$ref,$channel,91]]]" '[0]'
        done
    done
    echo "FUMA: $cases проверок с изменением внимания"
)
# Конец проверки резервов

# Цепь передачи. Таблица звена задаёт выходы для 0 и 1.
(
    cases=0
    graph="$here/бит-внимания.fuma"
    out="$out/код"
    compile_graph
    codec=$graph
    codec_dir=$out
    graph="$here/передать-бит.fuma"
    out="$out/передача"
    compile_graph
    context='[[17,[1,100,7],13],[50,4,8]]'
    for first in 00 01 10 11; do
        for second in 00 01 10 11; do
            for source in 0 1; do
                carrier="[$source,0,1]"
                zero=0
                one=1
                observed=$source
                dir=$(mktemp -d "$out/носитель.XXXXXXXX")
                for link in "$first" "$second"; do
                    input="[$carrier,[${link:0:1},${link:1:1}]]"
                    zero=${link:zero:1}
                    one=${link:one:1}
                    observed=${link:observed:1}
                    carrier=$(step "$input" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                    [[ $carrier == "[$observed,$zero,$one]" ]] || exit 1
                    cases=$((cases+1))
                    dir=$(mktemp -d "$dir/шаг.XXXXXXXX")
                    printf '%s' "$carrier" > "$dir/состояние"
                    carrier=$(cat "$dir/состояние")
                done
                code=$(step "[$carrier,[]]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                expected='[]'
                case "$first:$second" in
                    01:01|01:10|10:01|10:10)
                        [[ $code == "[$source]" ]] || exit 1
                        expected="[17,[1,100,7],$((4+4*source))]" ;;
                    *) [[ $code == '[]' ]] || exit 1 ;;
                esac
                graph=$codec out=$codec_dir check "[1,$context,[$context,$code]]" "$expected"
            done
        done
    done
    for invalid in '[[2,0,1],[]]' '[[0,1,1],[]]' '[[1,0,1],[0,2]]' '[[0,0,1],[1]]' '[[],[]]'; do
        check "$invalid" '[]'
    done
    echo "FUMA: $cases проверок передачи бита"
)

# Обзор по запросу и ответу
(
    graph="$here/предел-обзора.fuma"
    out="$out/обзор"
    cases=0
    compile_graph
    for open in 0 1; do
        for distance in 0 1 2 3 4 5; do
            for wait_cost in 0 1 2; do
                limit=$((4-open))
                expected=0
                if ((distance <= limit)); then expected=1; fi
                if ((2*distance+wait_cost <= limit)); then expected=2; fi
                check "[4,$distance,$wait_cost,$open]" "[$expected]"
            done
        done
    done
    check '[9223372036854775807,9223372036854775807,0,0]' '[1]'
    check '[9223372036854775807,4611686018427387903,1,0]' '[2]'
    check '[0,0,0,0]' '[2]'
    for invalid in '[]' '[4,1,0]' '[4,1,0,0,1]' '[-1,0,0,0]' '[1,-1,0,0]' '[1,0,-1,0]' '[1,0,0,2]'; do
        check "$invalid" '[]'
    done
    echo "FUMA: $cases проверок предела обзора"
)

# Вторая проба после одинаковых прогнозов
(
    cases=0
    compile_stage выбрать-пробу
    first='[7,10,10,10]'
    for open in 0 1; do
        for a in 0 1 2 3 4; do
            for b in 0 1 2 3 4; do
                paths=()
                expected='[]'
                id=8
                for state in "$a" "$b"; do
                    case $state in
                        0) paths+=("[$id,5,0,10,11]") ;;
                        1) paths+=("[$id,2,1,10,11]") ;;
                        2) paths+=("[$id,1,0,11,11]") ;;
                        3) paths+=("[$id,2,0,10,11]") ;;
                        4) paths+=("[$id,1,1,11,10]") ;;
                    esac
                    if [[ $expected == '[]' ]] && ((state == 4 || (state == 3 && open == 0))); then
                        expected="[$id]"
                    fi
                    id=$((id+1))
                done
                check "[$first,[4,$open],${paths[0]},${paths[1]}]" "$expected"
            done
        done
    done
    good='[9,1,1,10,11]'
    for prior in '[7,10,11,10]' '[7,10,11,11]' '[7,10,10,12]' '[7,10,10]' '[]'; do
        check "[$prior,[4,0],[8,1,0,1,2],$good]" '[]'
    done
    check "[$first,[4,0],[7,1,0,1,2],$good]" '[9]'
    check "[$first,[4,0],[9,1,0,1,2],$good]" '[]'
    check "[$first,[4,2],[8,1,0,1,2],$good]" '[]'
    check "[$first,[4,0],[],$good]" '[9]'
    check "[$first,[4],[8,1,0,1,2],$good]" '[]'
    check "[$first,[4,0],[8,-1,0,1,2],$good]" '[9]'
    check "[$first,[4,0],[8,1,-1,1,2],$good]" '[9]'
    check "[$first,[4,0],[8,1,0,1,2],$good,[]]" '[]'
    snapshot="$out/проба.json"
    echo "[$first,[4,1],[8,2,0,1,2],$good]" > "$snapshot"
    chosen=$(step "$(cat "$snapshot")" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
    [[ $chosen == "[9]" ]] || exit 1
    check "$(cat "$snapshot")" "$chosen"
    for observed in 10 11; do
        next=$(jq -c --argjson id "$chosen" --argjson value "$observed" '.[0]=[$id[0],.[3][3],.[3][4],$value] | .[2]=[8,1,0,1,2]' "$snapshot")
        check "$next" '[]'
    done
    echo "FUMA: $cases проверок второй пробы"
)

(
    cases=0
    compile_stage выбрать-разделение
    first='[2,1,1,1]'
    for ((left=0; left<16; left++)); do
        for ((right=0; right<16; right++)); do
            masks=()
            for ((i=0; i<4; i++)); do
                masks+=("$(( ((left>>i)&1) + 2*((right>>i)&1) ))")
            done
            expected='[3]'
            if ((left && right && !(left & right))); then expected='[1]'; fi
            check "[$first,[2,0],[1,1,0,${masks[0]},${masks[1]},${masks[2]},${masks[3]}],[3,1,0,1,2,0,0]]" "$expected"
        done
    done
    good='[3,1,0,1,2,0,0]'
    check "[$first,[2,0],[1,2,0,1,2,0,0],$good]" '[3]'
    check "[$first,[2,0],[3,1,0,3,3,0,0],$good]" '[]'
    check "[$first,[2,0],[2,1,0,1,2,0,0],$good]" '[3]'
    check "[$first,[2,0],[1,1,0,3,1,2,0],[]]" '[]'
    check "[$first,[2,0],[],$good,[]]" '[]'
    check "[[2,0,1,1],[2,0],[],$good]" '[]'
    check '[]' '[]'
    echo "Выбор разделения: $cases"
)
(
    cases=0
    compile_stage порог-после-ответа
    for state in 0 1 2 3; do
        first=$((state<2))
        snapshot="$out/ответ.json"
        echo "[[2,$first],[2,0]]" > "$snapshot"
        choice=$(step "$(cat "$snapshot")" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        [[ $choice == '[1]' || $choice == '[3]' ]] || exit 1
        threshold=${choice:1:1}
        second=$((state<threshold))
        ((2*(1-first)+1-second==state)) || exit 1
        check "$(cat "$snapshot")" "$choice"
        check "[[2,$first],[2,1]]" '[]'
        check "[[2,$first],[1,0]]" '[]'
        check "[[2,$first],[3,1]]" "$choice"
    done
    for bad in '[]' '[[1,0],[2,0]]' '[[2,2],[2,0]]' '[[2,-1],[2,0]]' '[[2],[2,0]]' '[[2,1],[]]' '[[2,1],[2,0],[]]'; do
        check "$bad" '[]'
    done
    for k in 1 2 3; do
        for j in 1 2 3; do
            seen=0
            for state in 0 1 2 3; do
                code=$((2*(state<k)+(state<j)))
                seen=$((seen | (1<<code)))
            done
            ((seen!=15)) || exit 1
        done
    done
    echo "Порог по ответу: $cases"
)

(
    cases=0
    compile_stage итог-разделения
    # Независимый перебор всех непустых непересекающихся множеств исходов.
    for ((a=1; a<16; a++)); do
        for ((b=1; b<16; b++)); do
            if ((a & b)); then continue; fi
            masks=()
            for ((i=0; i<4; i++)); do
                masks+=("$(( ((a>>i)&1) + 2*((b>>i)&1) ))")
            done
            candidate="[9,1,0,${masks[0]},${masks[1]},${masks[2]},${masks[3]}]"
            other='[8,1,0,3,1,2,0]'
            if ((a%2)); then paths="$candidate,$other"; else paths="$other,$candidate"; fi
            plan="[[7,4,4,4],[2,0],$paths]"
            check "[82,$plan,[]]" '[3,[82,9]]'
            printf '%s\n' "$plan" > "$out/план.json"
            for ((i=0; i<4; i++)); do
                check "[82,$(cat "$out/план.json"),[82,9,$i]]" "[${masks[i]},[82,9]]"
            done
        done
    done
    plan='[[7,4,4,4],[2,0],[8,1,0,2,1,0,0],[9,1,0,1,2,0,0]]'
    check "[82,$plan,[82,8,0]]" '[2,[82,8]]'
    for bad in '[81,8,0]' '[82,9,0]' '[82,8,-1]' '[82,8,4]' '[82,8,9223372036854775807]' '[8,0]' '[82,8,0,1]'; do
        check "[82,$plan,$bad]" '[]'
    done
    check "[-1,$plan,[]]" '[]'
    check '[82,[[7,4,4,4],[1,0],[8,1,0,2,1,0,0],[]],[82,8,0]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[8,1,0,3,1,2,0],[]],[82,8,1]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[8,1,0,1,2,0,0],[]],[]]' '[3,[82,8]]'
    check '[82,[[7,4,4,4],[2,0],[],[]],[]]' '[3,[]]'
    check '[82,[],[]]' '[]'
    check '[]' '[]'
    check "[83,$plan,[82,8,0]]" "[]"
    check "[83,$plan,[83,8,0]]" "[2,[83,8]]"
    echo "Итог разделения: $cases"
)

(
    cases=0
    compile_stage сжать-разделение
    encoder=$out; encoder_graph=$graph
    out=${out%/*}
    compile_stage прочитать-разделение
    decoder=$out; decoder_graph=$graph
    out=${out%/*}
    compile_stage итог-разделения
    full=$out; full_graph=$graph
    probe="$modules/FUMStructuringOperatorMemoryProbe"
    count=0
    for i in 0 1 2; do
      for j in 0 1 2; do
        for k in 0 1 2; do
          for l in 0 1 2; do
            digits="$i$j$k$l"
            [[ $digits == *1* && $digits == *2* ]] || continue
            path9="[9,1,0,$i,$j,$k,$l]"
            if ((count%2)); then paths="[],$path9"; else paths="$path9,[]"; fi
            plan="[[7,4,4,4],[2,0],$paths]"
            saved=$(graph=$encoder_graph step "[82,$plan]" "$probe" "$encoder/граф")
            [[ $saved == "[82,9,$count]" ]] || exit 1
            printf '%s\n' "$saved" > "$decoder/запись.json"
            out=$decoder; graph=$decoder_graph
            for index in 0 1 2 3; do
                reply="[82,9,$index]"
                expected=$(graph=$full_graph step "[82,$plan,$reply]" "$probe" "$full/граф")
                [[ $expected == "[${digits:$index:1},[82,9]]" ]] || exit 1
                check "[$(cat "$decoder/запись.json"),$reply]" "$expected"
            done
            count=$((count+1))
          done
        done
      done
    done
    ((count==50)) || exit 1
    for code in -1 {50..63} 64 9223372036854775807; do
        check "[[82,9,$code],[82,9,0]]" '[]'
    done
    for reply in '[83,9,0]' '[82,8,1]' '[82,9,4]' '[82,9,-1]' '[82,9]' '[82,9,1,0]'; do
        check "[[82,9,0],$reply]" '[]'
    done
    check '[[82,9,0],[]]' '[3,[82,9]]'
    check '[[-1,9,0],[]]' '[]'
    check '[[82,-1,0],[]]' '[]'
    check '[[82,9],[]]' '[]'
    check '[]' '[]'
    out=$encoder; graph=$encoder_graph
    check "[-1,$plan]" '[]'
    check '[82,[[7,4,4,4],[1,0],[9,1,0,1,2,0,0],[]]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[9,1,0,1,2,3,0],[]]]' '[]'
    check '[82,[[7,4,4,4],[2,0],[8,1,0,1,2,3,0],[9,1,0,0,0,1,2]]]' '[82,9,0]'
    check '[]' '[]'
    echo "Код разделения: $count таблиц, $cases сверок"
)

# Итог двух проб по сохранённому плану
(
    cases=0
    compile_stage итог-пробы
    # Старый ответ без адреса запроса не должен приниматься.
    check '[[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]],[9,11]]' '[]'
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    printf '%s\n' "$plan" > "$out/план.json"
    check "[81,$plan,[]]" '[3,[81,9]]'
    for pair in '11 1' '10 2' '0 0'; do
        read -r value mask <<< "$pair"
        check "[81,$(cat "$out/план.json"),[81,9,$value]]" "[$mask,[81,9]]"
    done
    for bad in '[8,1]' '[9]' '[81,9,11,10]' '[7,10]'; do
        check "[81,$plan,$bad]" '[]'
    done
    for a in -1 0 1; do
        for b in -1 0 1; do
            for value in -1 0 1 2; do
                mask=0
                if [[ $value == "$a" ]]; then mask=1; fi
                if [[ $value == "$b" ]]; then mask=$((mask+2)); fi
                check "[81,[[7,$a,$b,$value],[0,0],[],[]],[]]" "[$mask,[]]"
                if [[ $a != "$b" ]]; then
                    check "[81,[[7,0,0,0],[4,0],[8,2,0,$a,$b],[]],[81,8,$value]]" "[$mask,[81,8]]"
                fi
            done
        done
    done
    check '[81,[[7,1,1,1],[4,1],[8,2,0,1,2],[]],[]]' '[3,[]]'
    check '[81,[[7,1,1,1],[4,1],[8,2,0,1,2],[]],[81,8,1]]' '[]'
    check '[81,[[7,1,2,1],[4,0],[8,1,0,1,2],[]],[81,8,2]]' '[]'
    check '[81,[[7,1,2],[4,0],[],[]],[]]' '[]'
    check '[81,[[-1,1,2,1],[4,0],[],[]],[]]' '[]'
    check '[81,[],[]]' '[]'
    check '[]' '[]'
    changed=$(jq -c '.[1][1]=0' "$out/план.json")
    check "[81,$changed,[81,9,11]]" '[]'
    check "[81,$changed,[81,8,2]]" '[2,[81,8]]'
    check '[81,[[7,0,0,0],[2,0],[],[9,1,0,9007199254740992,9007199254740993]],[81,9,9007199254740993]]' '[2,[81,9]]'
    check '[81,[[7,0,0,0],[2,0],[9,1,0,0,1],[9,1,0,1,0]],[81,9,0]]' '[]'
    # Один и тот же план и узел при двух разных запросах.
    printf '%s\n' '[81,9,11]' > "$out/старый.json"
    old_reply=$(cat "$out/старый.json")
    check "[81,$plan,$old_reply]" '[1,[81,9]]'
    printf '[82,%s]\n' "$plan" > "$out/запрос.json"
    current=$(cat "$out/запрос.json")
    check "${current%]},[]]" '[3,[82,9]]'
    check "${current%]},$old_reply]" '[]'
    check "${current%]},[82,9,11]]" '[1,[82,9]]'
    check "[82,$plan,[83,9,11]]" '[]'
    check "[82,$plan,[9,11]]" '[]'
    check "[82,$plan,[82,8,11]]" '[]'
    check "[-1,$plan,[-1,9,11]]" '[]'
    check "[0,$plan,[0,9,10]]" '[2,[0,9]]'
    check "[9007199254740993,$plan,[9007199254740992,9,11]]" '[]'
    echo "FUMA: $cases проверок итога двух проб"
)

(
    cases=0
    # Различение источника при одинаковом содержимом ответа.
    graph="$here/сверить-прогнозы.fuma"
    out="$out/источник"
    compile_graph
    check "[81,90,90,90]" "[3]"
    check "[81,[90,0],[90,1],[90,0]]" "[1]"
    check "[81,[90,0],[90,1],[90,1]]" "[2]"
    check "[81,[90,0],[90,1],[90,2]]" "[0]"
    echo "FUMA: $cases проверки источника"
    cases=0
    graph="$here/ориентация-тройки.fuma"
    out="$out/ориентация"
    compile_graph
    # Проверка ориентации
    check '[0,0]' '[0,0]'
    check '[5,0]' '[5,25]'
    check '[4,3]' '[4,25]'
    check '[0,5]' '[0,25]'
    check '[-4,3]' '[-4,25]'
    check '[-5,0]' '[-5,25]'
    check '[0,-5]' '[0,25]'
    # Конец ориентации
    echo "FUMA: $cases проверок ориентации тройки"
)

(
    cases=0
    graph="$here/плоскость-и-время.fuma"
    out="$out/сигнатура"
    compile_graph
    # Проверка сигнатуры
    check '[2,5,0]' '[0,25,25]'
    check '[3,5,0]' '[1,25,25]'
    check '[5,5,0]' '[3,25,25]'
    check '[4,5,0]' '[2,25,25]'
    check '[4,4,3]' '[2,7,25]'
    check '[4,3,3]' '[2,0,18]'
    check '[4,3,4]' '[2,-7,25]'
    check '[4,0,5]' '[2,-25,25]'
    check '[4,-4,3]' '[2,7,25]'
    check '[4,-5,0]' '[2,25,25]'
    # Конец сигнатуры
    echo "FUMA: $cases проверок сигнатуры"
)

# Возврат на одной оси
(
    graph="$here/бит-внимания.fuma"
    codec_dir="$out/код-петли"
    (out="$codec_dir"; compile_graph)
    graph="$here/петля-на-прямой.fuma"
    out="$out/петля"
    compile_graph
    cases=0
    for bit in 0 1; do
        opposite=$((1-bit))
        check "[[0,0,$bit],0]" "[[1,1,$bit],[0,2,$bit]]"
        first=$(step "[[0,0,$bit],1]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        [[ $first == "[[1,1,$bit],[0,2,$opposite]]" ]] || exit 1
        printf '%s\n' "$first" | jq -c '.[1]' > "$out/возврат-$bit"
        check "[$(cat "$out/возврат-$bit"),1]" "[[1,3,$opposite],[0,4,$bit]]"
        context="[[17,[1,100,7],13],[50,4,8]]"
        expected_mask=$((8-4*bit))
        returned=$(jq -c '[.[2]]' "$out/возврат-$bit")
        graph="$here/бит-внимания.fuma" out="$codec_dir" check "[1,$context,[$context,$returned]]" "[17,[1,100,7],$expected_mask]"
    done
    check '[[1,2,0],1]' '[]'
    check '[[0,2,2],1]' '[]'
    check '[[0,2,0],2]' '[]'
    check '[[0,-1,0],1]' '[]'
    check '[[0,2],1]' '[]'
    check '[[0,9223372036854775806,0],1]' '[]'
    echo "FUMA: $cases сверок и два возврата на одной оси"
    # Два оборота. В журнале остаются только ответы узла.
    archive=$(mktemp -d "$out/ответы.XXXXXXXX")
    for mode in 00 01 10 11; do
        record="$archive/$mode.jsonl"
        tagged="$archive/история-$mode.jsonl"
        step "[[0,0,0],${mode:0:1}]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф" |
            jq -ce --argjson id "7$mode" '[$id,.[1]]' > "$tagged"
        prior=$(jq -ce --argjson id "7$mode" 'select(.[0] == $id) | .[1]' "$tagged")
        step "[$prior,${mode:1:1}]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф" |
            jq -ce --argjson id "7$mode" '[$id,.[1]]' >> "$tagged"
        jq -ce '.[1]' "$tagged" > "$record"
        case $mode in
            00) expected='[[0,2,0],[0,4,0]]' ;;
            01) expected='[[0,2,0],[0,4,1]]' ;;
            10) expected='[[0,2,1],[0,4,1]]' ;;
            11) expected='[[0,2,1],[0,4,0]]' ;;
        esac
        [[ $(jq -cs . "$record") == "$expected" ]] || exit 1
    done
    compile_stage сверить-возврат
    cases=0
    for pair in "00 11" "01 10"; do
        left="$archive/${pair% *}.jsonl"
        right="$archive/${pair#* }.jsonl"
        last=$(tail -1 "$left")
        check "[4,$last,$(tail -1 "$right"),$last]" '[3]'
        a=$(head -1 "$left")
        b=$(head -1 "$right")
        check "[2,$a,$b,$a]" '[1]'
        check "[2,$a,$b,$b]" '[2]'
        check "[2,$a,$b,$last]" "[]"
        check "[2,$a,$last,$last]" "[]"
        check "[2,$a,$b,[0,2,2]]" "[]"
        check "[2,$a,$b,[1,2,0]]" "[]"
    done
    check "[2,[0,4,0],[0,2,1],[0,2,1]]" "[]"
    check "[2,[0,2,0],[0,2,0],[0,2,1]]" "[0]"
    check "[-1,[0,-1,0],[0,-1,1],[0,-1,0]]" "[]"
    check "[]" "[]"
    echo "FUMA: четыре истории и $cases сверок после повторного чтения"
    compile_stage сверить-историю-возврата
    cases=0
    first=$(tail -1 "$archive/история-00.jsonl")
    second=$(tail -1 "$archive/история-11.jsonl")
    [[ $first == '[700,[0,4,0]]' && $second == '[711,[0,4,0]]' ]] || exit 1
    for owner in 700 711; do
        query="[$owner,4,[0,4,0],[0,4,1]"
        own=$first
        other=$second
        if [[ $owner == 711 ]]; then own=$second; other=$first; fi
        check "$query,$own]" '[1]'
        check "$query,$other]" '[]'
        check "$query,[0,4,0]]" '[]'
        check "$query,[$owner,[0,2,0]]]" '[]'
        check "$query,[$owner,[0,4,1]]]" '[2]'
        check "$query,[$owner,[0,4,0],1]]" '[]'
    done
    check '[9007199254740993,4,[0,4,0],[0,4,1],[9007199254740992,[0,4,0]]]' '[]'
    check '[-1,4,[0,4,0],[0,4,1],[-1,[0,4,0]]]' '[]'
    check '[0,4,[0,4,0],[0,4,0],[0,[0,4,0]]]' '[3]'
    check '[0,4,[0,4,1],[0,4,1],[0,[0,4,0]]]' '[0]'
    check '[]' '[]'
    echo "FUMA: $cases проверок принадлежности возврата"
)

(
    cases=0
    graph="$here/два-наблюдения.fuma"
    out="$out/два-наблюдения"
    compile_graph
    # Проверка двух наблюдений
    for a in 0 1 2 3; do
        for b in 0 1 2 3; do
            for budget in 0 1 2 3 4 5 6; do
                timing=0
                if (( a <= budget && b <= budget )); then timing=2; fi
                if (( a + b <= budget )); then timing=3; fi
                check "[$budget,$a,$b,7,7,7]" "[$timing,1]"
            done
        done
    done
    check '[4,2,2,7,7,8]' '[3,0]'
    check '[2,2,2,7,8,7]' '[2,0]'
    check '[1,2,2,7,8,8]' '[0,0]'
    check '[4,2,2,7,8,8]' '[3,0]'
    check '[9223372036854775807,9223372036854775807,1,7,7,7]' '[2,1]'
    check '[9223372036854775807,1,9223372036854775806,7,7,7]' '[3,1]'
    check '[4,2,2,9007199254740993,9007199254740992,9007199254740993]' '[3,0]'
    check '[]' '[]'
    check '[4,2,2,7,7]' '[]'
    check '[4,2,2,7,7,7,7]' '[]'
    for i in 0 1 2 3 4 5; do
        check "$(jq -cn --argjson i "$i" '[4,2,2,7,7,7] | .[$i] = -1')" '[]'
    done
    # Конец двух наблюдений
    echo "FUMA: $cases проверок двух наблюдений"
)

# Необходимость выбора второго чтения
(
    graph="$here/бит-внимания.fuma"
    out="$out/два-чтения"
    compile_graph
    context='[[17,[1,100,7],13],[50,4,8]]'
    # Номер строки — три бита в порядке адрес, левый, правый.
    oracle=00110101
    samples=0
    for row in 000 001 010 011 100 101 110 111; do
        address=${row:0:1}
        query=$(step "[1,$context,[$context,[$address]]]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        case $query in
            '[17,[1,100,7],4]') answer=${row:1:1} ;;
            '[17,[1,100,7],8]') answer=${row:2:1} ;;
            *) exit 1 ;;
        esac
        [[ $answer == "${oracle:samples:1}" ]] || exit 1
        samples=$((samples+1))
    done
    fixed=0
    exact=0
    for i in 0 1 2; do
        for j in 0 1 2; do
            for k in 0 1 2; do
                seen=()
                index=0
                conflict=0
                for row in 000 001 010 011 100 101 110 111; do
                    first=${row:i:1}
                    next=$((first ? k : j))
                    key=$((2 * first + ${row:next:1}))
                    expected=${oracle:index:1}
                    if [[ -n ${seen[$key]-} && ${seen[$key]-} != "$expected" ]]; then conflict=1; fi
                    seen[$key]=$expected
                    index=$((index+1))
                done
                if [[ $j == "$k" ]]; then
                    [[ $conflict == 1 ]] || exit 1
                    fixed=$((fixed+1))
                fi
                if [[ $conflict == 0 ]]; then
                    [[ $i$j$k == 012 ]] || exit 1
                    exact=$((exact+1))
                fi
            done
        done
    done
    [[ $exact == 1 && $fixed == 9 && $samples == 8 ]] || exit 1
    echo "FUMA: $samples ответов, $fixed фиксированных пар с противоречием, точных деревьев $exact из 27"
)

# Различимость смены правила
(
    graph="$here/бит-внимания.fuma"
    out="$out/смена-правила"
    compile_graph
    base='[17,[1,100,7],13]'
    direct="[$base,[50,4,8]]"
    reverse="[$base,[50,8,4]]"
    cases=0
    for bit in 0 1; do
        if [[ $bit == 0 ]]; then left=4; right=8; else left=8; right=4; fi
        check "[1,$direct,[$direct,[$bit]]]" "[17,[1,100,7],$left]"
        check "[1,$reverse,[$reverse,[$bit]]]" "[17,[1,100,7],$right]"
        check "[1,$direct,[$direct,[$((1-bit))]]]" "[17,[1,100,7],$right]"
        check "[1,$direct,[$reverse,[$bit]]]" '[]'
        check "[1,$reverse,[$direct,[$bit]]]" '[]'
    done
    echo "FUMA: $cases сверок при смене правила и наблюдения"
)

# Выбор после адресной пробы
(
    compile_stage выбор-после-пробы
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    cases=0
    for value in 11 10; do
        record="[81,$plan,[81,9,$value]]"
        printf '%s\n' "$record" > "$out/проба.json"
        saved=$(cat "$out/проба.json")
        for bit in 0 1; do
            expected=$bit
            if [[ $value == 10 ]]; then expected=$((1-bit)); fi
            check "[$record,$saved,$bit]" "[$expected]"
        done
        for other in 11 10; do
            if [[ $other != "$value" ]]; then check "[$record,[81,$plan,[81,9,$other]],0]" '[]'; fi
        done
        check "[$record,$saved,2]" '[]'
    done
    for reply in '[]' '[81,9,0]' '[82,9,11]' '[81,8,11]'; do
        record="[81,$plan,$reply]"
        check "[$record,$record,0]" '[]'
    done
    check '[]' '[]'
    record='[81,[[7,1,2,1],[0,0],[],[]],[]]'
    check "[$record,$record,0]" '[]'
    echo "FUMA: $cases проверок выбора после пробы"
)

# Канал после адресной пробы
(
    compile_stage канал-после-пробы
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    context='[[17,[1,100,7],13],[50,4,8]]'
    cases=0
    for pair in '11 0 4' '11 1 8' '10 0 8' '10 1 4'; do
        read -r value bit mask <<< "$pair"
        record="[81,$plan,[81,9,$value]]"
        original="[$record,$context,$bit]"
        printf '%s\n' "$original" > "$out/канал.json"
        saved=$(cat "$out/канал.json")
        check "[$original,$saved]" "[17,[1,100,7],$mask]"
        for altered in "${saved/100/101}" "${saved/50,4,8/50,8,4}" "${saved/17,/18,}" \
            "[$record,$context,$((1-bit))]" "[[81,$plan,[81,9,$((21-value))]],$context,$bit]"; do
            check "[$original,$altered]" '[]'
        done
    done
    for bad in "[$record,[],0]" "[$record,$context,2]" "[[81,$plan,[]],$context,0]" '[]'; do
        check "[$bad,$bad]" '[]'
    done
    check '[]' '[]'
    echo "FUMA: $cases проверок канала после пробы"
)

(
    compile_stage канал-разделения
    cases=0
    context='[[17,[1,100,7],13],[50,4,8]]'
    code=0
    for i in 0 1 2; do
      for j in 0 1 2; do
        for k in 0 1 2; do
          for l in 0 1 2; do
            digits="$i$j$k$l"
            [[ $digits == *1* && $digits == *2* ]] || continue
            for index in 0 1 2 3; do
                for bit in 0 1; do
                    expected='[]'
                    case ${digits:$index:1} in
                        1) expected="[17,[1,100,7],$((4<<bit))]" ;;
                        2) expected="[17,[1,100,7],$((8>>bit))]" ;;
                    esac
                    original="[[[82,9,$code],[82,9,$index]],$context,$bit]"
                    printf '%s\n' "$original" > "$out/канал.json"
                    check "[$original,$(cat "$out/канал.json")]" "$expected"
                done
            done
            code=$((code+1))
          done
        done
      done
    done
    ((code==50)) || exit 1
    original="[[[82,9,0],[82,9,2]],$context,0]"
    for altered in "${original/9,0/9,1}" "${original/9,2/9,3}" "${original/100/101}" \
        "${original/50,4,8/50,8,4}" "[[[82,9,0],[82,9,2]],$context,1]"; do
        check "[$original,$altered]" '[]'
    done
    for bad in "[[[82,9,0],[]],$context,0]" "[[[82,9,0],[81,9,2]],$context,0]" \
        "[[[82,9,0],[82,8,2]],$context,0]" "[[[82,9,0],[82,9,2]],$context,2]" \
        "[[[82,9,50],[82,9,2]],$context,0]" '[[[82,9,0],[82,9,2]],[],0]' '[]'; do
        check "[$bad,$bad]" '[]'
    done
    check '[]' '[]'
    channel_graph=$graph
    channel_bin="$out/граф"
    compile_stage использовать-резерв
    for index in 2 3; do
        original="[[[82,9,0],[82,9,$index]],$context,0]"
        printf '%s\n' "$original" > "$out/копия.json"
        query=$(graph=$channel_graph step "[$original,$(cat "$out/копия.json")]" "$modules/FUMStructuringOperatorMemoryProbe" "$channel_bin")
        expected='[0,81,[]]'
        if ((index==3)); then expected='[1,82,[81,17,[1,100,7],8,90]]'; fi
        check "[[1,82,[17,80,82]],$query,81,81,[],[0,[1,100,7],8,90]]" "$expected"
        check "[[1,82,[18,80,82]],$query,81,81,[],[0,[1,100,7],8,90]]" '[3,81,[]]'
    done
    echo "Канал разделения: $cases"
)

(
    cases=0
    compile_stage публикация-разделения
    probe="$modules/FUMStructuringOperatorMemoryProbe"
    dir=$(mktemp -d "$out/журнал.XXXXXXXX")
    ref='[1,100,7]'
    trace='[[82,9,0],[82,9,3]]'
    channel="[$trace,[[17,$ref,13],[50,4,8]],0]"
    pin="[$channel,[1,84,[17,80,84]],81,[0,$ref,8,90]]"
    printf '%s\n' "$pin" > "$dir/план"
    request="[$pin,$(cat "$dir/план"),[]]"
    entry="[$trace,[81,17,$ref,8,90]]"
    proposal=$(step "$request" "$probe" "$out/граф")
    [[ $proposal == "[1,82,$entry]" ]] || exit 1
    # Писатель завершает работу сразу после исключительной публикации.
    (
        printf '%s\n' "$proposal" | jq -ce '.[2]' > "$dir/готово"
        link "$dir/готово" "$dir/81"
    )
    [[ -f $dir/81 ]] || exit 1
    other="${pin//82,9/83,9}"
    rival=$(step "[$other,$other,[]]" "$probe" "$out/граф")
    printf "%s\n" "$rival" | jq -ce ".[2]" > "$dir/конкурент"
    if link "$dir/конкурент" "$dir/81" 2>/dev/null; then exit 1; fi
    saved=$(cat "$dir/81")
    [[ $saved == "$entry" ]] || exit 1
    for pass in 1 2; do
        check "[$pin,$(cat "$dir/план"),[$(cat "$dir/81")]]" '[4,82,[]]'
    done
    [[ ! -e $dir/82 ]] || exit 1
    for bad in '[]' "${saved/90/91}" "${saved/81,17/82,17}" "${saved/82,9,0/83,9,0}" "${saved/9,3/9,2}"; do
        check "[$pin,$pin,[$bad]]" '[]'
    done
    check "[$pin,$pin,[$saved,$saved]]" '[]'
    check "[$pin,${pin/90/91},[]]" '[]'
    # Второй запрос даёт то же событие, но первым занял адрес в другой истории.
    mkdir "$dir/гонка"
    printf '%s\n' "$rival" | jq -ce '.[2]' > "$dir/гонка/готово"
    link "$dir/гонка/готово" "$dir/гонка/81"
    if link "$dir/готово" "$dir/гонка/81" 2>/dev/null; then exit 1; fi
    winner=$(cat "$dir/гонка/81")
    [[ $winner == "${entry//82,9/83,9}" ]] || exit 1
    check "[$pin,$pin,[$winner]]" '[]'
    check "[$other,$other,[$winner]]" '[4,82,[]]'
    [[ ! -e $dir/гонка/82 ]] || exit 1
    check "[$other,$other,[$saved]]" '[]'
    for blocked in "${pin/9,3/9,2}" "${pin/17,80/18,80}" "${pin/9,3/9,0}"; do
        check "[$blocked,$blocked,[]]" '[]'
    done
    check '[]' '[]'
    check '[[],[],[]]' '[]'
    # Каталог на месте ячейки не должен принять файл под вложенным именем.
    mkdir -p "$dir/занято/81"
    if link "$dir/готово" "$dir/занято/81" 2>/dev/null; then
        echo "Каталог принят за адрес ячейки" >&2
        exit 1
    fi
    [[ ! -e $dir/занято/81/готово ]] || exit 1
    ln -s "$dir/занято/81" "$dir/ссылка"
    if link "$dir/готово" "$dir/ссылка" 2>/dev/null; then exit 1; fi
    [[ ! -e $dir/занято/81/готово ]] || exit 1

    # Оба писателя подготовили разные запросы до попытки занять один адрес.
    # Только процесс, опубликовавший запись, завершает себя через SIGKILL.
    writer_script='
        dir=$1
        id=$2
        printf "%s\n" "$3" > "$dir/черновик-$id"
        if [[ $id == до ]]; then kill -KILL "$$"; exit 90; fi
        : > "$dir/готов-$id"
        for ((n=0; n<500; n++)); do
            if [[ -f $dir/готов-82 && -f $dir/готов-83 ]]; then
                if link "$dir/черновик-$id" "$dir/81" 2>"$dir/ошибка-$id"; then
                    kill -KILL "$$"
                    exit 91
                fi
                [[ -f $dir/81 ]] || exit 92
                exit 17
            fi
            sleep 0.01
        done
        exit 93'
    before=$(mktemp -d "$dir/до.XXXXXXXX")
    status=0
    bash -eu -c "$writer_script" writer "$before" до "$entry" || status=$?
    [[ $status == 137 && -f $before/черновик-до && ! -e $before/81 ]] || exit 1
    retry=$(step "$request" "$probe" "$out/граф")
    [[ $retry == "$proposal" ]] || exit 1
    printf '%s\n' "$retry" | jq -ce '.[2]' > "$before/повтор"
    link "$before/повтор" "$before/81"
    check "[$pin,$pin,[$(cat "$before/81")]]" '[4,82,[]]'
    [[ ! -e $before/82 ]] || exit 1
    check "[$pin,${pin/]],81,/]],82,},[]]" '[]'
    for round in 1 2 3 4; do
        race=$(mktemp -d "$dir/спор.XXXXXXXX")
        bash -eu -c "$writer_script" writer "$race" 82 "$entry" &
        pid82=$!
        bash -eu -c "$writer_script" writer "$race" 83 "$winner" &
        pid83=$!
        status82=0
        status83=0
        wait "$pid82" || status82=$?
        wait "$pid83" || status83=$?
        case "$status82,$status83" in
            137,17) owner=$pin; loser=$other; source_file="$race/черновик-82" ;;
            17,137) owner=$other; loser=$pin; source_file="$race/черновик-83" ;;
            *) echo "Неожиданные коды писателей $status82,$status83" >&2; exit 1 ;;
        esac
        [[ $source_file -ef $race/81 ]] || exit 1
        value=$(cat "$race/81")
        check "[$owner,$owner,[$value]]" '[4,82,[]]'
        check "[$loser,$loser,[$value]]" '[]'
        check "[$owner,$owner,[$(cat "$race/81")]]" '[4,82,[]]'
        [[ ! -e $race/82 ]] || exit 1
    done
    echo "Публикация разделения: $cases"
)

# Дилемма передачи
(
    compile_stage итог-пробы
    cases=0
    plan='[[7,10,10,10],[4,1],[8,2,0,1,2],[9,1,1,11,10]]'
    for pair in '0 0 0 0' '1 0 -1 3' '0 1 3 -1' '1 1 2 2'; do
        read -r a b first second <<< "$pair"
        [[ $((3*b-a)) == "$first" && $((3*a-b)) == "$second" ]] || exit 1
        for delivered in 0 1; do
            reply='[]'
            expected='[3,[81,9]]'
            if (( a && delivered )); then reply='[81,9,11]'; expected='[1,[81,9]]'; fi
            check "[81,$plan,$reply]" "$expected"
        done
    done
    echo "FUMA: $cases наблюдений при четырёх исходах обмена"
)

# Цена различения партнёров
(
    # При δ = 1/2 после первого раунда сумма весов всех будущих раундов равна единице.
    # После первого ответа тип известен. Продолжение оптимально у всех стратегий.
    for pair in '0 0 0' '1 3 4' '2 7 8' '3 12 12'; do
        read -r reciprocal blind informed <<< "$pair"
        refuse=$((3*reciprocal))
        offer=$((4*reciprocal-(3-reciprocal)))
        best=$refuse
        if (( offer > best )); then best=$offer; fi
        [[ $best == "$blind" && $((4*reciprocal)) == "$informed" ]] || exit 1
    done
)

# Прогноз по четырём встречам
(
    graph="$here/прогноз-встречи.fuma"
    out="$out/прогноз-встречи"
    compile_graph
    cases=0
    for a in 0 1; do
        for b in 0 1; do
            for c in 0 1; do
                for d in 0 1; do
                    changes=$(( (a!=b) + (b!=c) + (c!=d) ))
                    expected=$(( changes >= 2 ? 1-d : d ))
                    check "[$a,$b,$c,$d]" "[$expected]"
                done
            done
        done
    done
    for bad in '[]' '[0,1,0]' '[0,1,0,1,0]' '[2,0,0,0]' '[0,-1,0,0]' '[0,0,2,0]' '[0,0,0,-1]'; do
        check "$bad" '[]'
    done
    echo "FUMA: $cases проверки прогноза по четырём встречам"
)

# Одинаковая частота, разные переходы
(
    graph="$here/прогноз-встречи.fuma"
    for series in 01010101 00110011; do
        hits=0
        for i in 0 1 2 3; do
            window="[${series:i:1},${series:i+1:1},${series:i+2:1},${series:i+3:1}]"
            predicted=$(step "$window" "$modules/FUMStructuringOperatorMemoryProbe" "$out/прогноз-встречи/граф")
            if [[ $predicted == "[${series:i+4:1}]" ]]; then hits=$((hits+1)); fi
        done
        case "$series" in
            01010101) [[ $hits == 4 ]] || exit 1 ;;
            00110011) [[ $hits == 0 ]] || exit 1 ;;
        esac
        echo "FUMA: $series — $hits совпадений из 4"
    done
)

# Сверка прогноза по пятой встрече
(
    compile_stage пересмотреть-прогноз
    cases=0
    for series in 010101010 001100110; do
        for i in 0 1 2 3; do
            check "[${series:i:1},${series:i+1:1},${series:i+2:1},${series:i+3:1},${series:i+4:1}]" "[${series:i+5:1}]"
        done
    done
    check '[0,0,0,0,1]' '[1]'
    check '[]' '[]'
    check '[1,1,1,1,2]' '[]'
    check '[2,1,1,1,1]' '[]'
    echo "FUMA: $cases проверок пересмотра прогноза"
)

# Общий ход и относительные направления
(
    for n in 2 3 4 5; do
        count=0
        for ((code=0; code<3**n; code++)); do
            sum=0
            cross=0
            spread=0
            for ((i=0; i<n; i++)); do
                v[i]=$((code / (3**i) % 3 - 1))
                sum=$((sum+v[i]))
                for ((j=0; j<i; j++)); do
                    cross=$((cross+2*v[i]*v[j]))
                    spread=$((spread+(v[i]-v[j])**2))
                done
            done
            [[ $((n*cross)) == "$(((n-1)*sum*sum-spread))" ]] || exit 1
            if (( sum == 0 && spread > 0 )); then (( cross < 0 )) || exit 1; fi
            count=$((count+1))
        done
        echo "Каналов $n, проверено $count векторов"
    done
)

# Минимум памяти прогноза
(
    graph="$here/прогноз-встречи.fuma"
    for ((i=0; i<16; i++)); do
        window="[$((i/8)),$((i/4%2)),$((i/2%2)),$((i%2))]"
        signatures[i]=$(step "$window" "$modules/FUMStructuringOperatorMemoryProbe" "$out/прогноз-встречи/граф")
    done
    # На полном кубе обязательный бит меняет ответ при одиночном перевороте.
    universal_read() {
        local mask=$1 value=$2 i bit constant=1 common=$((15 ^ $1))
        for ((i=0; i<16; i++)); do
            (( (i & mask) == value )) || continue
            [[ ${signatures[i]} == "${signatures[value]}" ]] || constant=0
            for bit in 1 2 4 8; do
                if [[ ${signatures[i]} == "${signatures[i^bit]}" ]]; then
                    common=$((common & ~bit))
                fi
            done
        done
        (( constant )) && return 0
        for bit in 1 2 4 8; do
            (( common & bit )) || continue
            universal_read "$((mask | bit))" "$value" &&
                universal_read "$((mask | bit))" "$((value | bit))" && return 0
        done
        return 1
    }
    check_mask() {
        local i=$1 mask=$2 j
        sufficient=1
        for ((j=0; j<16; j++)); do
            if (( ((i^j)&mask) == 0 )) && [[ ${signatures[i]} != "${signatures[j]}" ]]; then
                sufficient=0
                break
            fi
        done
    }
    (
        # Три независимых бита, старший четвёртый бит игнорируется.
        signatures=(A A B D E C B C A A B D E C B C)
        for ((i=0; i<16; i++)); do
            least=15
            for ((mask=0; mask<16; mask++)); do
                check_mask "$i" "$mask"
                if (( sufficient )); then least=$((least & mask)); fi
            done
            check_mask "$i" "$least"
            (( sufficient )) || exit 1
        done
        if universal_read 0 0; then exit 1; else [[ $? == 1 ]] || exit 1; fi
        echo "Три бита: локальные минимумы единственны, общего первого чтения нет"
    )
    # Для 0010 две достаточные маски имеют недостаточное пересечение.
    for ((j=0; j<16; j++)); do
        if (( (j & 7) == 2 || (j & 10) == 2 )); then
            [[ ${signatures[j]} == "${signatures[2]}" ]] || exit 1
        fi
    done
    [[ ${signatures[2]} != "${signatures[14]}" ]] || exit 1
    if universal_read 0 0; then exit 1; else [[ $? == 1 ]] || exit 1; fi
    # Каждый из шести первых блоков определяет дополнение до четырёх битов.
    check_pairs() {
        local expected=$1 mask i total hits=0
        for mask in 12 3 10 5 9 6; do
            total=0
            for ((i=0; i<16; i++)); do
                check_mask "$i" "$mask"
                if (( sufficient != (expected != 0 && mask == 10 && ((i>>3 ^ i>>1) & 1)) )); then
                    echo "Ошибка блочного чтения для окна $i и маски $mask" >&2
                    exit 1
                fi
                hits=$((hits + sufficient))
                total=$((total + 2 - sufficient))
            done
            echo "Маска $mask, чтений блоков на 16 окон $total"
        done
        [[ $hits == "$expected" ]] || exit 1
    }
    # Две истории различаются только средним битом семибитной строки.
    check_delay() {
        local i k left right expected
        local counts=(0 0 0 0 0)
        for ((i=0; i<128; i++)); do
            (( i & 8 )) && continue
            for ((k=0; k<4; k++)); do
                left=$(( (i >> (3-k)) & 15 ))
                right=$(( left ^ (1 << k) ))
                [[ ${signatures[left]} == "${signatures[right]}" ]] || break
            done
            if (( ((i>>6 ^ i>>4) & 1) == 0 )); then expected=0
            elif (( (i>>6 ^ i>>2) & 1 )); then expected=1
            elif (( (i>>2 ^ i) & 1 )); then expected=3
            else expected=4
            fi
            [[ $k == "$expected" ]] || { echo "Ошибка срока чтения $i, $k" >&2; exit 1; }
            counts[k]=$((counts[k]+1))
        done
        [[ ${counts[*]} == "32 16 0 8 8" ]] || exit 1
        echo "Первое различие через 0, 1, 2, 3 шага или никогда: ${counts[*]}"
    }
    # Строим ответы для всех строк, расширяя их справа на бит.
    check_joint_skips() {
        local gap i size single joint
        local -a stream
        local singles=(0 4 0 16 0 64) pairs=(0 0 0 0 0 64)
        stream=("${signatures[@]}")
        for ((gap=-2; gap<=5; gap++)); do
            size=$((1 << (7+gap)))
            for ((i=size-1; i>=0; i--)); do
                stream[i]="${stream[i>>1]}:${signatures[i&15]}"
            done
            (( gap > 0 )) || continue
            if (( gap == 1 )); then
                # В 00110000 меняем четвёртый и пятый биты.
                for i in 48 32 56; do
                    [[ ${stream[i]} == '[1]:[1]:[0]:[0]:[0]' ]] || exit 1
                done
                [[ ${stream[40]} == '[1]:[0]:[1]:[1]:[0]' ]] || exit 1
            fi
            single=0
            joint=0
            for ((i=0; i<size; i++)); do
                [[ ${stream[i]} == "${stream[i^8]}" ]] || continue
                [[ ${stream[i]} == "${stream[i^(8<<gap)]}" ]] || continue
                single=$((single+1))
                if [[ ${stream[i]} == "${stream[i^8^(8<<gap)]}" ]]; then
                    joint=$((joint+1))
                fi
            done
            echo "Расстояние $gap, по отдельности $single, совместно $joint"
            [[ $single == "${singles[gap]}" && $joint == "${pairs[gap]}" ]] || exit 1
        done
        # В 001000010000 меняем позиции 4 и 9 независимо.
        for i in 536 784 792; do
            [[ ${stream[i]} == "${stream[528]}" ]] || exit 1
        done
    }
    check_joint_skips
    # Троичная цифра 2 обозначает непрочитанный бит. Цена чтения 12*16.
    check_online_cost() {
        local -a potential=(0 -2 9 0 -2 9 12 4 20 -2 0 9 -2 0 9 4 12 20 6 6 15 6 6 15 18 18 27)
        local -a cost actions
        local state p digit mask bits best sum candidate s action_code
        for ((state=0; state<81; state++)); do
            mask=0
            bits=0
            best=10000
            action_code=2
            for p in 27 9 3 1; do
                digit=$((state / p % 3))
                mask=$((2*mask + (digit != 2)))
                bits=$((2*bits + (digit == 1)))
                if (( digit == 2 )); then
                    sum=$((cost[state-2*p] + cost[state-p]))
                    (( sum % 2 == 0 )) || exit 1
                    candidate=$((192 + sum/2))
                    if (( candidate < best )); then
                        best=$candidate
                        actions[state]=$action_code
                    fi
                fi
                action_code=$((action_code+1))
            done
            check_mask "$bits" "$mask"
            if (( sufficient && 16*potential[state%27] <= best )); then
                best=$((16*potential[state%27]))
                actions[state]=${signatures[bits]:1:1}
            fi
            (( best < 10000 )) || exit 1
            cost[state]=$best
        done
        for ((s=0; s<27; s++)); do
            (( cost[3*s+2] == 16*(11+potential[s]) )) || {
                echo "Нарушена граница цены чтения для состояния $s" >&2
                exit 1
            }
        done
        (
            graph="$here/выбрать-чтение.fuma"
            out="$out/выбрать-чтение"
            compile_graph
            local -a decisions
            local chooser=$graph chooser_bin="$out/граф" rejected
            apply_window() {
                local result receipt='[]'
                if (( reply >= 2 )); then receipt="[$source_ref,$start,$address,$1]"; fi
                result=$(step "[$source_ref,[$start,$input,$reply],$receipt]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                [[ $result =~ ^\[[012],[012],[012],[012]\]$ ]] || exit 1
                window=("${result:1:1}" "${result:3:1}" "${result:5:1}" "${result:7:1}")
            }
            check_stream() {
                local source=$1 mode=$2 start index reply pos address full=0 reads=0 skipped=0
                local -a window=(2 2 2 2) seen
                for ((start=0; start+3<${#source}; start++)); do
                    while :; do
                        index=$((27*window[0]+9*window[1]+3*window[2]+window[3]))
                        reply=${decisions[index]}
                        if [[ $mode == live ]]; then
                            input="[${window[0]},${window[1]},${window[2]},${window[3]}]"
                            got=$(graph="$chooser" step "$input" "$modules/FUMStructuringOperatorMemoryProbe" "$chooser_bin")
                            [[ $got == "[$reply]" ]] || exit 1
                            reply=${got:1:1}
                        fi
                        (( reply < 2 )) && break
                        pos=$((reply-2))
                        address=$((start+pos))
                        [[ ${window[pos]} == 2 && -z ${seen[address]-} ]] || exit 1
                        seen[address]=1
                        if [[ $mode == live ]]; then
                            apply_window "${source:address:1}"
                            [[ ${window[pos]} == "${source:address:1}" ]] || exit 1
                        else
                            window[pos]=${source:address:1}
                        fi
                        reads=$((reads+1))
                    done
                    # Полное окно доступно только контрольной проверке.
                    full=$((2#${source:start:4}))
                    [[ ${signatures[full]} == "[$reply]" ]] || exit 1
                    if [[ ${window[0]} == 2 ]]; then skipped=$((skipped+1)); fi
                    if [[ $mode == live ]]; then
                        apply_window -1
                    else
                        window=("${window[1]}" "${window[2]}" "${window[3]}" 2)
                    fi
                done
                if [[ $mode == live ]]; then
                    echo "Поток FUMA: $start ответов, $reads чтений, $skipped окончательных пропусков"
                    [[ $start == 29 && $reads == 26 && $skipped == 5 ]] || exit 1
                else
                    total_reads=$((total_reads+reads))
                    total_skips=$((total_skips+skipped))
                    index=$((9*window[0]+3*window[1]+window[2]))
                    final_sum=$((final_sum+potential[index]))
                fi
            }
            local action input got
            for ((state=0; state<81; state++)); do
                input="[$((state/27)),$((state/9%3)),$((state/3%3)),$((state%3))]"
                got=$(step "$input" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                decisions[state]=${got:1:1}
                [[ $got == "[${actions[state]}]" ]] || {
                    echo "Окно $input, получено $got вместо [${actions[state]}]" >&2
                    exit 1
                }
            done
            cases=0
            for input in '[]' '[0,0,0]' '[2,2,2,2,2]' '[-1,0,0,0]' '[0,3,0,0]' '[0,0,[],0]' '[0,0,0,3]'; do
                check "$input" '[]'
            done
            rejected=$cases
            compile_stage обновить-окно
            cases=0
            check '[[0,0,0,2],5,1]' '[0,0,0,1]'
            check '[[0,0,1,2],1,-1]' '[0,1,2,2]'
            for input in '[]' '[[0,0,0,2],4,1]' '[[0,0,0,2],5,2]' '[[0,0,1,2],0,-1]' '[[0,0,1,2],1,0]' '[[0,0,3,2],1,-1]'; do
                check "$input" '[]'
            done
            local -a digits expected_window
            local code bit
            for ((state=0; state<81; state++)); do
                digits=($((state/27)) $((state/9%3)) $((state/3%3)) $((state%3)))
                input="[${digits[0]},${digits[1]},${digits[2]},${digits[3]}]"
                code=${actions[state]}
                if (( code < 2 )); then
                    check "[$input,$code,-1]" "[${digits[1]},${digits[2]},${digits[3]},2]"
                else
                    for bit in 0 1; do
                        expected_window=("${digits[@]}")
                        expected_window[code-2]=$bit
                        check "[$input,$code,$bit]" "[${expected_window[0]},${expected_window[1]},${expected_window[2]},${expected_window[3]}]"
                    done
                fi
            done
            local transitions=$cases
            compile_stage принять-наблюдение
            cases=0
            check '[0,[0,0,0,2],5,[0,3,1]]' '[0,0,0,1]'
            check '[1,[0,0,0,2],5,[1,4,0]]' '[0,0,0,0]'
            check '[1,[0,0,1,2],1,[]]' '[0,1,2,2]'
            check '[9223372036854775804,[0,0,0,2],5,[9223372036854775804,9223372036854775807,1]]' '[0,0,0,1]'
            for input in '[1,[0,0,0,2],5,[0,3,1]]' '[1,[0,0,0,2],5,[1,3,1]]' \
                '[1,[0,0,0,2],5,[0,4,1]]' '[1,[0,0,0,2],4,[1,3,1]]' \
                '[1,[0,0,0,2],5,[]]' '[1,[0,0,1,2],1,[1,1,0]]' \
                '[-1,[0,0,0,2],5,[-1,2,1]]' '[9223372036854775805,[0,0,1,2],1,[]]' \
                '[1,[0,0,0,2],5,[1,4,2]]' '[1,[0,0,0,2],5,[1,4,1,0]]' '[]'; do
                check "$input" '[]'
            done
            local addressed=$cases source_ref='[1,4120,7]'
            compile_stage принять-из-источника
            cases=0
            local ref other expected
            for ref in '[1,4120,7]' '[2,4120,7]' '[1,4121,7]' '[1,4120,8]'; do
                for other in '[1,4120,7]' '[2,4120,7]' '[1,4121,7]' '[1,4120,8]'; do
                    expected='[]'
                    if [[ $ref == "$other" ]]; then expected='[0,0,0,1]'; fi
                    check "[$ref,[1,[0,0,0,2],5],[$other,1,4,1]]" "$expected"
                done
            done
            for ref in '[]' '[1,2]' '[1,2,3,4]' '[0,2,3]' '[1,-1,7]' '[1,2,-1]'; do
                check "[$ref,[1,[0,0,0,2],5],[$ref,1,4,1]]" '[]'
            done
            check '[[1,0,0],[0,[0,0,1,2],1],[]]' '[0,1,2,2]'
            check '[[1,0,0],[0,[0,0,0,2],5],[0,3,1]]' '[]'
            check '[[1,0,0],[0,[0,0,0,2],5],[[1,0,0],0,4,1]]' '[]'
            check_stream 00100001000010000100001101010110 live
            local final_sum=0 total_reads=0 total_skips=0 word bit stream_bits
            for ((word=0; word<1024; word++)); do
                stream_bits=
                for ((bit=9; bit>=0; bit--)); do
                    stream_bits=$stream_bits$((word>>bit & 1))
                done
                check_stream "$stream_bits" cached
            done
            echo "Таблица FUMA: 1024 потока, $total_reads чтений, $total_skips окончательных пропусков"
            [[ $total_reads == 8512 && $total_skips == 1056 ]] || exit 1
            echo "Сумма конечных потенциалов: $final_sum"
            (( 12*total_reads + final_sum == 1024*(7*11+potential[26]) )) || exit 1
            echo "FUMA: 81 оптимальное решение и $rejected отказов, $transitions проверок перехода, $addressed проверок адреса, $cases проверок источника"
        )
        echo "Проверено 81 окно, 27 равенств Беллмана, цена 11/12"
    }
    (
        graph="$here/разнести-источники.fuma"
        out="$out/разнести-источники"
        compile_graph
        cases=0
        check '[3,8,8,8,8,8,8]' '[3]'
        check '[1,2,4,2,2,4,2]' '[]'
        check '[19,50,50,39,50,39,39]' '[3]'
        check '[4611686018427387904,9223372036854775807,9223372036854775807,9223372036854775807,9223372036854775807,9223372036854775807,9223372036854775807]' '[]'
        for bad in '[]' '[3,8,8,8,8,8]' '[3,8,8,8,8,8,8,8]' '[-1,8,8,8,8,8,8]' '[0,8,8,8,8,8,8]'; do
            check "$bad" '[]'
        done
        for ((k=0; k<6; k++)); do
            bounds=(8 8 8 8 8 8)
            bounds[k]=6
            check "[3,$(IFS=,; echo "${bounds[*]}")]" '[]'
        done
        echo "Граница размерности: $cases проверок"
    )
    (
        graph="$here/вместимость-обзора.fuma"
        out="$out/вместимость-обзора"
        compile_graph
        cases=0
        check '[6,12,1]' '[3,3]'
        check '[6,14,1]' '[3,3]'
        check '[6,15,1]' '[3,0]'
        check '[6,14,0]' '[3,0]'
        check '[6,15,0]' '[3,0]'
        check '[4611686018427387903,9223372036854775807,1]' '[3,3]'
        for bad in '[]' '[6,12]' '[6,12,2]' '[6,11,1]' '[6,16,1]' '[0,0,1]' '[-1,4,1]' '[6,-1,1]' '[4611686018427387904,9223372036854775807,1]'; do
            check "$bad" '[]'
        done
        echo "Вместимость обзора: $cases проверок"
    )
    (
        graph="$here/восстановить-пару.fuma"
        out="$out/восстановить-пару"
        compile_graph
        cases=0
        for a in 0 1 2; do
            for b in 0 1 2; do
                for c in 0 1 2; do
                    expected='[]'
                    matches=0
                    for word in 000 011 101 110; do
                        [[ $a == 2 || $a == "${word:0:1}" ]] || continue
                        [[ $b == 2 || $b == "${word:1:1}" ]] || continue
                        [[ $c == 2 || $c == "${word:2:1}" ]] || continue
                        matches=$((matches+1))
                        expected="[${word:0:1},${word:1:1}]"
                    done
                    if (( matches != 1 )); then expected='[]'; fi
                    check "[$a,$b,$c]" "$expected"
                done
            done
        done
        for bad in '[]' '[0,1]' '[0,0,0,0]' '[3,1,1]' '[0,-1,1]' '[0,0,3]'; do
            check "$bad" '[]'
        done
        echo "Два сигнала после стирания: $cases проверок"
    )
    (
        graph="$here/размерность-метки.fuma"
        out="$out/размерность-метки"
        compile_graph
        cases=0
        for ((s=1; s<=12; s++)); do
            for ((e=0; e<=s; e++)); do
                if (( 9*e < s )); then expected='[1]'
                elif (( 2*e < s )); then expected='[2]'
                elif (( 3*e < 2*s )); then expected='[3]'
                else expected='[0]'
                fi
                check "[$s,$e]" "$expected"
            done
        done
        check '[9223372036854775807,6148914691236517204]' '[3]'
        check '[9223372036854775807,6148914691236517205]' '[0]'
        for bad in '[]' '[0,0]' '[-1,0]' '[1,-1]' '[1,0,0]'; do
            check "$bad" '[]'
        done
        echo "Размерность метки: $cases проверок"
    )
    (
        compile_stage продолжить-различение
        cases=0
        for word in 000 011 101 110; do
            for z in 0 1; do
                y=${word:1:1}
                change=$((y ^ z))
                for lost in 0 1 2 3; do
                    record=("${word:0:1}" "$y" "${word:2:1}")
                    if (( lost < 3 )); then record[lost]=2; fi
                    check "[[${record[0]},${record[1]},${record[2]}],$z]" "[${word:2:1},$change,[$y,$z,$change]]"
                done
            done
        done
        for bad in '[]' '[[0,0,1],0]' '[[2,2,1],1]' '[[0,1,1],2]' '[[0,0,0],-1]' '[[0,0,0],0,0]'; do
            check "$bad" '[]'
        done
        saved=$(step '[[0,2,1],1]' "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        [[ $saved == '[1,0,[1,1,0]]' ]] || exit 1
        check "[$(printf '%s' "$saved" | jq -ce '.[2]'),0]" '[0,1,[1,0,1]]'
        echo "Продолжение различения: $cases проверок"
    )
    (
        graph="$here/совместное-чтение.fuma"
        out="$out/совместное-чтение"
        compile_graph
        cases=0
        for ((p=0; p<=10; p++)); do
            for ((q=0; q<=10; q++)); do
                expected='[]'
                if (( (p-5)*(p-5)+(q-5)*(q-5) <= 25 )); then
                    lo=11
                    hi=-1
                    for ((both=0; both<=10; both++)); do
                        (( p>=both && q>=both && 10-p-q+both>=0 )) || continue
                        if (( both < lo )); then lo=$both; fi
                        hi=$both
                    done
                    expected="[$lo,$hi]"
                fi
                check "[$p,$q]" "$expected"
            done
        done
        for bad in '[]' '[5]' '[5,5,5]' '[-1,5]' '[5,11]'; do check "$bad" '[]'; done
        local_axis_pair() {
            local graph="$here/переключить-каналы.fuma"
            step "$1" "$modules/FUMStructuringOperatorMemoryProbe" "$out/переключение/граф"
        }
        (
            graph="$here/переключить-каналы.fuma"
            out="$out/переключение"
            compile_graph
            cases=0
            check '[1,1]' '[8,9]'
            check '[-1,1]' '[2,1]'
            check '[1,-1]' '[8,1]'
            check '[-1,-1]' '[2,9]'
            for bad in '[]' '[0,1]' '[1,0]' '[2,1]' '[1,1,1]'; do check "$bad" '[]'; done
            echo "Переключение каналов: $cases проверок"
        )
        for seed in '[1,1]' '[-1,1]' '[1,-1]' '[-1,-1]'; do
            pair=$(local_axis_pair "$seed")
            result=$(step "$pair" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
            case $pair in
                '[8,9]') lower=$(jq -er '.[0]' <<< "$result");;
                '[2,1]') lower=$((lower+$(jq -er '.[0]' <<< "$result")));;
                '[8,1]') upper=$(jq -er '.[1]' <<< "$result");;
                '[2,9]') upper=$((upper+$(jq -er '.[1]' <<< "$result")));;
            esac
        done
        (( lower == 7 && upper == 3 )) || exit 1
        echo "Совместное чтение: $cases проверок, границы $lower/20 и $upper/20"
    )
    (
        graph="$here/ослабить-чтение.fuma"
        out="$out/ослабить-чтение"
        compile_graph
        cases=0
        for ((a=0; a<=5; a++)); do
            for ((b=0; b<=5; b++)); do
                expected='[]'
                if (( a*a+b*b <= 25 )); then expected='[25,25,25,25]'; fi
                check "[$a,$b,0,0]" "$expected"
            done
        done
        for ((u=-5; u<=5; u++)); do
            for ((v=-5; v<=5; v++)); do
                result=$(step "[3,4,$u,$v]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                if (( u*u+v*v > 25 )); then
                    [[ $result == '[]' ]] || exit 1
                else
                    [[ $result =~ ^\[([0-9]+),([0-9]+),([0-9]+),([0-9]+)\]$ ]] || exit 1
                    pp=${BASH_REMATCH[1]} pm=${BASH_REMATCH[2]} mp=${BASH_REMATCH[3]} mm=${BASH_REMATCH[4]}
                    (( pp+pm+mp+mm == 100 && pp+pm == 50+6*u && pp+mp == 50+8*v && pp+mm == 50 )) || exit 1
                fi
                cases=$((cases+1))
            done
        done
        for bad in '[]' '[3,4,0]' '[-1,0,0,0]' '[0,6,0,0]' '[0,0,9223372036854775807,0]'; do check "$bad" '[]'; done
        echo "Ослабление чтения: $cases проверок"
    )
    (
        graph="$here/три-канала.fuma"
        out="$out/три-канала"
        compile_graph
        cases=0
        states=0
        zeros=()
        lo=()
        hi=()
        for ((mask=0; mask<16; mask++)); do lo[mask]=36; hi[mask]=0; done
        for ((u=-3; u<=3; u++)); do
          for ((v=-3; v<=3; v++)); do
            for ((w=-3; w<=3; w++)); do
                result=$(step "[$u,$v,$w]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                if (( u*u+v*v+w*w >9 )); then
                    [[ $result == '[]' ]] || exit 1
                else
                    [[ $result =~ ^\[([0-9]+),([0-9]+),([0-9]+),([0-9]+)\]$ ]] || exit 1
                    pp=${BASH_REMATCH[1]} pm=${BASH_REMATCH[2]} mp=${BASH_REMATCH[3]} mm=${BASH_REMATCH[4]}
                    (( pp+pm+mp+mm==36 && pp+pm==18+2*u && pp+mp==18+4*v && pp+mm==18+4*w )) || exit 1
                    weights=("$pp" "$pm" "$mp" "$mm")
                    for ((bit=0; bit<4; bit++)); do
                        if ((weights[bit]==0)); then zeros+=("$pp $pm $mp $mm"); fi
                    done
                    for ((mask=0; mask<16; mask++)); do
                        mass=0
                        for ((bit=0; bit<4; bit++)); do
                            if ((mask & (1<<bit))); then mass=$((mass+weights[bit])); fi
                        done
                        if ((mass<lo[mask])); then lo[mask]=$mass; fi
                        if ((mass>hi[mask])); then hi[mask]=$mass; fi
                    done
                    states=$((states+1))
                fi
                cases=$((cases+1))
            done
          done
        done
        for bad in '[]' '[0,0]' '[0,0,0,0]' '[9223372036854775807,0,0]'; do check "$bad" '[]'; done
        ((states==123)) || exit 1
        for ((mask=0; mask<16; mask++)); do
            (( hi[mask]-lo[mask]<=24 )) || exit 1
        done
        ((lo[5]==6 && hi[5]==30 && lo[9]==6 && hi[9]==30)) || exit 1
        (( ${#zeros[@]}==4 )) || exit 1
        best=0
        for first in "${zeros[@]}"; do
            read -r -a left <<< "$first"
            for second in "${zeros[@]}"; do
                read -r -a right <<< "$second"
                certain=0
                for ((bit=0; bit<4; bit++)); do
                    if ((left[bit]==0 || right[bit]==0)); then
                        certain=$((certain+left[bit]+right[bit]))
                    fi
                done
                if ((certain>best)); then best=$certain; fi
            done
        done
        ((best==32)) || exit 1
        echo "Двоичный выбор: $states состояний, 16 масок"
        echo "Три канала: $cases"
    )
    (
        graph="$here/границы-чтения.fuma"
        out="$out/границы-чтения"
        compile_graph
        cases=0
        # Строки таблиц задают максимальный второй коэффициент при первом 0…5.
        square=(5 4 3 2 1 0)
        disk=(5 4 4 4 3 0)
        for ((a=0; a<=5; a++)); do
            for ((b=0; b<=5; b++)); do
                check "[$a,$b]" "[$((b<=square[a])),$((b<=disk[a])),1]"
            done
        done
        for bad in '[]' '[1]' '[1,2,3]' '[-1,0]' '[0,6]' '[9223372036854775807,0]' '[0,-9223372036854775808]'; do
            check "$bad" '[]'
        done
        echo "Границы чтения: $cases"
    )
    (
        graph="$here/оборот-настройки.fuma"
        out="$out/оборот-настройки"
        compile_graph
        cases=0
        check '[5,5]' '[10,0,10,10]'
        check '[5,-5]' '[0,10,10,-10]'
        check '[-5,5]' '[0,-10,-10,10]'
        check '[-5,-5]' '[-10,0,-10,-10]'
        for ((u=-5; u<=5; u++)); do
            for ((v=-5; v<=5; v++)); do
                result=$(step "[$u,$v]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                [[ $result =~ ^\[(-?[0-9]+),(-?[0-9]+),(-?[0-9]+),(-?[0-9]+)\]$ ]] || exit 1
                a=${BASH_REMATCH[1]} b=${BASH_REMATCH[2]} x1=${BASH_REMATCH[3]} y1=${BASH_REMATCH[4]}
                (( (a<0?-a:a)+(b<0?-b:b)<=10 && a+b==2*u && a-b==2*v && x1==2*u && y1==2*v )) || exit 1
                cases=$((cases+1))
            done
        done
        for bad in '[]' '[0]' '[0,0,0]' '[6,0]' '[0,-6]' '[-9223372036854775808,0]' '[0,9223372036854775807]'; do
            check "$bad" '[]'
        done
        echo "Оборот настройки: $cases"
    )
    (
        graph="$here/разделить-исходы.fuma"
        out="$out/разделить-исходы"
        compile_graph
        cases=0
        # Независимо перебираем два множества ответов, включая пустые.
        for ((left=0; left<16; left++)); do
            for ((right=0; right<16; right++)); do
                masks=()
                for ((i=0; i<4; i++)); do
                    masks+=("$(( ((left>>i)&1) + 2*((right>>i)&1) ))")
                done
                if ((left==0 || right==0)); then
                    expected='[]'
                elif ((left & right)); then
                    expected='[0]'
                else
                    expected='[1]'
                fi
                check "[${masks[0]},${masks[1]},${masks[2]},${masks[3]}]" "$expected"
            done
        done
        for bad in '[]' '[1,2,0]' '[1,2,0,0,0]' '[1,2,-1,0]' '[4,1,2,3]' '[1,2,0,9223372036854775807]'; do
            check "$bad" '[]'
        done
        echo "Разделение исходов: $cases"
    )
    (
        graph="$here/знаки-каналов.fuma"
        out="$out/знаки-каналов"
        compile_graph
        cases=0
        masks=0
        complete=0
        choices=()
        for n in 3 7; do
            rows=()
            for ((seed=0; seed<=n; seed++)); do
                result=$(step "[$n,$seed]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
                row=0
                expected='['
                for ((col=1; col<=n; col++)); do
                    x=$((seed & col))
                    parity=0
                    while ((x)); do parity=$((1-parity)); x=$((x & (x-1))); done
                    row=$((2*row+parity))
                    expected="$expected$((1-2*parity)),"
                done
                [[ $result == "${expected%,}]" ]] || exit 1
                rows+=("$row")
            done
            # Считаем число различимых строк для каждой маски чтения.
            full=(0 0 0 0 0 0 0 0)
            for ((mask=0; mask<(1<<n); mask++)); do
                seen=()
                for row in "${rows[@]}"; do seen[row & mask]=1; done
                size=0
                bits=$mask
                while ((bits)); do size=$((size+1)); bits=$((bits & (bits-1))); done
                # В строке старший бит соответствует первому каналу.
                if ((n==7 && size==3)); then
                    sum=0
                    for ((j=1; j<=n; j++)); do
                        if ((mask & (1<<(n-j)))); then sum=$((sum ^ j)); fi
                    done
                    (( ${#seen[@]} == (sum==0 ? 4 : 8) )) || exit 1
                fi
                # Первый канал, увеличивающий число различимых строк.
                next=0
                for ((j=1; j<=n; j++)); do
                    expanded=$((mask | (1<<(n-j))))
                    distinct=()
                    for row in "${rows[@]}"; do distinct[row & expanded]=1; done
                    if (( ${#distinct[@]} > ${#seen[@]} )); then
                        (( ${#distinct[@]} == 2*${#seen[@]} )) || exit 1
                        next=$j
                        break
                    fi
                done
                if ((next==0)); then (( ${#seen[@]} == n+1 )) || exit 1; fi
                choices+=("$n,$mask,$next")
                masks=$((masks+1))
                if (( ${#seen[@]} == n+1 )); then
                    full[size]=$((full[size]+1))
                    complete=$((complete+1))
                fi
            done
            if ((n==3)); then
                [[ ${full[*]} == "0 0 3 1 0 0 0 0" ]] || exit 1
            else
                [[ ${full[*]} == "0 0 0 28 35 21 7 1" ]] || exit 1
            fi
            for ((i=0; i<n; i++)); do
                seen=()
                for row in "${rows[@]}"; do
                    value=$(( (row & ((1<<i)-1)) | ((row>>(i+1))<<i) ))
                    seen[value]=1
                done
                (( ${#seen[@]} == n+1 )) || exit 1
                if ((n==3)); then (( ${#seen[@]} == 1<<(n-1) )) || exit 1; else (( ${#seen[@]} < 1<<(n-1) )) || exit 1; fi
                for ((j=0; j<i; j++)); do
                    freq=(0 0 0 0)
                    for row in "${rows[@]}"; do
                        pair=$((2*((row>>i)&1)+((row>>j)&1)))
                        freq[pair]=$((freq[pair]+1))
                    done
                    for count in "${freq[@]}"; do ((4*count==n+1)) || exit 1; done
                done
            done
        done
        for bad in '[]' '[3]' '[3,-1]' '[3,4]' '[7,8]' '[5,0]' '[7,0,1]' '[7,9223372036854775807]'; do check "$bad" '[]'; done
        echo "Знаки каналов: 12 строк, 24 пары, 10 стираний, $cases отказов, $masks масок, $complete полных"
        graph="$here/следующий-знак.fuma"
        out="$out/выбор"
        compile_graph
        cases=0
        for choice in "${choices[@]}"; do
            check "[${choice%,*}]" "[${choice##*,}]"
        done
        for bad in '[]' '[7]' '[3,8]' '[7,-1]' '[7,128]' '[4,0]' '[3,0,1]' '[3,9223372036854775807]'; do
            check "$bad" '[]'
        done
        echo "Следующий знак: проверено $cases"
    )
    (
        graph="$here/план-двух-чтений.fuma"
        out="$out/план-двух-чтений"
        compile_graph
        cases=0
        plans=()
        counts=(0 0 0)
        # Перебираем вопросы по ответам четырёх состояний, без таблицы разбиений.
        for ((pool=0; pool<128; pool++)); do
            best=0
            for ((first=1; first<=7; first++)); do
                ((pool & (1<<(first-1)))) || continue
                choices=(0 0)
                for ((second=1; second<=7; second++)); do
                    ((pool & (1<<(second-1)))) || continue
                    good=(1 1)
                    for ((a=0; a<4; a++)); do
                        for ((b=0; b<a; b++)); do
                            branch=$(((first>>a)&1))
                            if ((branch==((first>>b)&1) && ((second>>a)&1)==((second>>b)&1))); then
                                good[branch]=0
                            fi
                        done
                    done
                    for branch in 0 1; do
                        if ((good[branch] && !choices[branch])); then choices[branch]=$second; fi
                    done
                    if ((good[0] && good[1])); then choices=("$second" "$second"); break; fi
                done
                if ((choices[0] && choices[1])); then
                    best=$((1+(choices[0]==choices[1])))
                    expected="[$first,${choices[0]},${choices[1]}]"
                    if ((best==2)); then break; fi
                fi
            done
            if ((best==0)); then expected='[0]'; fi
            counts[best]=$((counts[best]+1))
            check "[$pool]" "$expected"
            plans[pool]=$expected
        done
        [[ ${counts[*]} == "37 27 64" ]] || exit 1
        for bad in '[]' '[0,1]' '[-1]' '[128]' '[9223372036854775807]'; do check "$bad" '[]'; done
        echo "План двух чтений: ${counts[*]}, проверено $cases"
        compile_stage продолжить-два-чтения
        cases=0
        for ((pool=0; pool<128; pool++)); do
            if [[ ${plans[pool]} == '[0]' ]]; then
                check "[$pool,3,0]" '[]'
                continue
            fi
            plan=${plans[pool]}
            first=${plan:1:1}
            for bit in 0 1; do
                second=${plan:$((3+2*bit)):1}
                states=(-1 -1)
                for state in 0 1 2 3; do
                    if (((first>>state & 1)==bit)); then
                        states[(second>>state)&1]=$state
                    fi
                done
                ((states[0]>=0 && states[1]>=0)) || exit 1
                check "[$pool,$first,$bit]" "[$second,${states[0]},${states[1]}]"
            done
        done
        for bad in '[]' '[13,3]' '[13,3,0,1]' '[13,3,2]' '[13,3,-1]' '[13,1,1]' '[127,5,0]' '[128,3,0]' '[-1,3,0]'; do
            check "$bad" '[]'
        done
        echo "Продолжение двух чтений: проверено $cases"
    )
    check_online_cost
    check_delay
    check_pairs 8
    for expected in 2 8 12 12; do
        count=$(printf '%s\n' "${signatures[@]}" | LC_ALL=C sort -u | awk 'END {print NR}')
        [[ $count == "$expected" ]] || exit 1
        for ((i=0; i<16; i++)); do
            next[i]="${signatures[i]}:${signatures[2*i%16]}:${signatures[2*i%16+1]}"
        done
        signatures=("${next[@]}")
    done
    for ((i=0; i<16; i++)); do
        required=7
        if (( (i>>2 & 1) != (i & 1) )); then required=15; fi
        for ((mask=0; mask<16; mask++)); do
            check_mask "$i" "$mask"
            if (( sufficient != ((mask & required) == required) )); then
                echo "Ошибка границы чтения для окна $i и маски $mask" >&2
                exit 1
            fi
        done
    done
    check_pairs 0
    universal_read 0 0 || exit 1
    echo "FUMA: универсальное чтение возможно только для продолжения из двух проверенных задач"
    echo "FUMA: проверены 256 сочетаний окна и маски чтения"
    echo "FUMA: 16 историй, 12 различимых состояний прогноза"
)

# Переход минимальной памяти
(
    compile_stage продолжить-прогноз
    cases=0
    table=0111101100100001
    for ((i=0; i<16; i++)); do
        b=$((i/4%2)); c=$((i/2%2)); d=$((i%2))
        state="[$b,$c,$d,${table:i:1}]"
        for bit in 0 1; do
            j=$((2*i%16+bit))
            check "[$state,$bit]" "[$c,$d,$bit,${table:j:1}]"
        done
    done
    for bad in '[0,0,0,1]' '[0,1,0,0]' '[1,0,1,1]' '[1,1,1,0]' '[1,0,1,2]' '[0,0,2,0]' '[]'; do
        check "[$bad,0]" '[]'
    done
    check '[[0,0,0,0],2]' '[]'
    check '[]' '[]'
    state="[0,0,0,0]"
    for bit in 1 1 0 0; do
        printf "%s\n" "$state" > "$out/состояние.json"
        state=$(step "[$(cat "$out/состояние.json"),$bit]" "$modules/FUMStructuringOperatorMemoryProbe" "$out/граф")
        [[ $state != "[]" ]] || exit 1
    done
    [[ $state == "[1,0,0,0]" ]] || exit 1
    echo "FUMA: $cases проверок перехода минимальной памяти"
)

# Повтор перехода при восстановлении
(
    compile_stage восстановить-прогноз
    cases=0
    table=0111101100100001
    for ((i=0; i<16; i++)); do
        previous="[$((i/8)), $((i/4%2)), $((i/2%2)), ${table:i/2:1}]"
        trusted="[$previous,$((i%2))]"
        b=$((i/4%2)); c=$((i/2%2)); d=$((i%2))
        printf '[%s,%s,%s,%s]\n' "$b" "$c" "$d" "${table:i:1}" > "$out/копия.json"
        saved=$(cat "$out/копия.json")
        for bit in 0 1; do
            j=$((2*i%16+bit))
            check "[$trusted,$saved,$bit]" "[$c,$d,$bit,${table:j:1}]"
        done
        # При разных крайних битах оба старых прогноза допустимы.
        if [[ $b != "$d" ]]; then
            check "[$trusted,[$b,$c,$d,$((1-${table:i:1}))],0]" '[]'
        fi
    done
    check '[[[0,0,0,0],0],[1,1,1,1],1]' '[]'
    check '[[[0,0,0,1],0],[0,0,0,0],1]' '[]'
    check '[[[0,0,0,0],0],[0,0,0,0],2]' '[]'
    check '[[],[],0]' '[]'
    check '[]' '[]'
    echo "FUMA: $cases проверок восстановления прогноза"
)

# Прогноз из адресной записи
(
    compile_stage сверить-историю-прогноза
    cases=0
    transition='[[0,0,0,0],1]'
    anchor="[7,42,$transition]"
    state='[0,0,1,1]'
    printf '[%s,%s]\n' "$anchor" "$state" > "$out/снимок.json"
    snapshot=$(cat "$out/снимок.json")
    check "[$anchor,$snapshot,0]" '[0,1,0,1]'
    check "[$anchor,$snapshot,1]" '[0,1,1,1]'
    for foreign in "[8,42,$transition]" "[7,41,$transition]" "[7,43,$transition]"; do
        check "[$foreign,[$foreign,$state],0]" "[0,1,0,1]"
        check "[$anchor,[$foreign,$state],0]" "[]"
    done
    alternate="[7,42,[[0,0,0,0],0]]"
    pair="[$alternate,[0,0,0,0]]"
    check "[$alternate,$pair,0]" "[0,0,0,0]"
    check "[$anchor,$pair,0]" "[]"
    check "[$anchor,[$anchor,[0,0,1,0]],0]" '[]'
    for invalid in "[-1,42,$transition]" "[7,-1,$transition]" '[7,42]' '[]'; do
        check "[$invalid,[$invalid,$state],0]" '[]'
    done
    check "[$anchor,$snapshot,2]" '[]'
    check '[]' '[]'
    echo "FUMA: $cases проверок истории прогноза"
)

# Прогноз из опубликованного диапазона
(
    publisher=$publication_graph
    binary=$publication_binary
    compile_stage прогноз-из-диапазона
    forecast_digest() { printf "FUMA-PROGNOZ-1 %s %s\n" "$1" "$2" | digest; }
    range_graph=$graph; range_out=$out
    compile_stage подтвердить-прогноз
    confirmed_graph=$graph; confirmed_out=$out
    compile_stage согласовать-прогноз
    recovery_graph=$graph; recovery_out=$out
    compile_stage следующий-снимок-прогноза
    advance_graph=$graph; advance_out=$out
    compile_stage опубликовать-прогноз
    joint_graph=$graph; joint_out=$out
    graph=$range_graph; out=$range_out
    cases=0
    for kind in 1 2; do
        ref="[$kind,4120,7]"
        request="[17,$ref,1]"
        snapshot="[8,15,$request,[]]"
        for address in 8 9 10 11 12 13; do
            bit=$((address == 12))
            result=$(graph=$publisher step "[$snapshot,$address,[0,$ref,1,$bit]]" "$modules/FUMStructuringOperatorMemoryProbe" "$binary")
            snapshot=$(printf '%s' "$result" | jq -ce 'select(.[0]==1)|.[1]')
            if (( address >= 12 )); then
                fingerprint=$(forecast_digest 7 "$snapshot")
                printf "[%s,%s]\n" "$((address+1))" "$fingerprint" > "$confirmed_out/$kind-$address.receipt"
            fi
            printf '%s\n' "$snapshot" > "$out/$kind-$address.json"
        done
        early=$(cat "$out/$kind-11.json")
        middle=$(cat "$out/$kind-12.json")
        full=$(cat "$out/$kind-13.json")
        first="[[7,12,[[0,0,0,0],1]],[0,0,1,1]]"
        last="[[7,13,[[0,0,1,1],0]],[0,1,0,1]]"
        check "[7,$request,$middle,$first,0]" '[0,1,0,1]'
        check "[7,$request,$full,$last,1]" '[1,0,1,0]'
        check "[7,$request,$full,$first,0]" '[]'
        check "[7,$request,$early,$first,0]" '[]'
        check "[8,$request,$full,$last,1]" '[]'
        check "[7,[17,[$kind,4120,8],1],$full,$last,1]" '[]'
        check "[7,$request,${full/8,15/8,13},$last,1]" '[]'
        for change in ".[3][1][0]=42" ".[3][4][1]=18" ".[3][3][2][2]=8" ".[3][5][3]=4" ".[3][2][4]=2"; do
            damaged=$(printf "%s" "$full" | jq -ce "$change")
            check "[7,$request,$damaged,$last,1]" "[]"
        done
        # Старый согласованный снимок и изменение за пределами окна.
        prefix=$(printf '%s' "$full" | jq -ce '.[3][0][4]=1')
        check "[7,$request,$prefix,$last,1]" '[1,0,1,0]'
        graph=$confirmed_graph
        old=$(cat "$confirmed_out/$kind-12.receipt")
        current=$(cat "$confirmed_out/$kind-13.receipt")
        verify_forecast() {
            local measured
            measured=$(forecast_digest 7 "$2") || exit 1
            out=$confirmed_out check "[$1,$measured,[7,$request,$2,$3,1]]" "$4"
        }
        verify_forecast "$current" "$full" "$last" '[1,0,1,0]'
        verify_forecast "$old" "$middle" "$first" '[0,1,1,1]'
        verify_forecast "$current" "$middle" "$first" '[]'
        verify_forecast "$old" "$full" "$last" '[]'
        verify_forecast "$current" "$prefix" "$last" '[]'
        verify_forecast "${current/14,/13,}" "$full" "$last" '[]'
        verify_forecast '[14,[]]' "$full" "$last" '[]'
        out=$confirmed_out check '[]' '[]'
        graph=$recovery_graph
        for phase in до после; do
            receiver=$(mktemp -d "$recovery_out/получатель.XXXXXXXX")
            store_dir=$(mktemp -d "$range_out/публикация.XXXXXXXX")
            printf '%s\n' "$old" > "$receiver/13"
            printf '%s\n' "$middle" > "$store_dir/13"
            status=0
            bash -eu -c '
                printf "%s\n" "$3" > "$1/ожидание"
                printf "%s\n" "$4" > "$2/черновик"
                if [[ $5 == после ]]; then ln "$2/черновик" "$2/14"; fi
                kill -KILL "$$"
            ' writer "$receiver" "$store_dir" "$current" "$full" "$phase" || status=$?
            [[ $status == 137 && ! -e $receiver/14 ]] || exit 1
            base=$(cat "$receiver/13")
            pending=$(cat "$receiver/ожидание")
            cursor=13
            if [[ -f $store_dir/14 ]]; then cursor=14; fi
            restored=$(cat "$store_dir/$cursor")
            observed="[$cursor,$(forecast_digest 7 "$restored")]"
            if [[ $phase == до ]]; then
                out=$recovery_out check "[$base,$pending,$observed,[7,$request,$restored,$first,1]]" '[0]'
            else
                out=$recovery_out check "[$base,$pending,$observed,[7,$request,$restored,$last,1]]" '[1,[1,0,1,0]]'
                out=$recovery_out check "[$base,$pending,$observed,[7,$request,$restored,$first,1]]" '[3]'
                operation="$base,$pending,$observed,[7,$request,$restored,$last,1]"
                out=$recovery_out check "[$operation,[]]" '[1,[1,0,1,0]]'
                status=0
                bash -eu -c 'ln "$1/ожидание" "$1/14"; kill -KILL "$$"' receiver "$receiver" || status=$?
                [[ $status == 137 && -f $receiver/14 ]] || exit 1
                base=$(cat "$receiver/13")
                pending=$(cat "$receiver/ожидание")
                restored=$(cat "$store_dir/14")
                observed="[14,$(forecast_digest 7 "$restored")]"
                operation="$base,$pending,$observed,[7,$request,$restored,$last,1]"
                committed=$(cat "$receiver/14")
                out=$recovery_out check "[$operation,[$committed]]" '[4,[1,0,1,0]]'
                out=$recovery_out check "[$operation,[$base]]" '[3]'
                out=$recovery_out check "[$operation,[[]]]" '[3]'
                out=$recovery_out check "[$operation,[$committed,$committed]]" '[3]'
                out=$recovery_out check "[$base,$pending,$base,[7,$request,$middle,$first,1],[$committed]]" '[3]'
                out=$recovery_out check "[$base,$pending,$observed,[7,$request,$restored,$first,1],[$committed]]" '[3]'
                cmp "$receiver/14" "$confirmed_out/$kind-13.receipt"
                replay=$(step "[$operation,[$committed]]" "$modules/FUMStructuringOperatorMemoryProbe" "$recovery_out/граф")
                expected='[[7,14,[[0,1,0,1],1]],[1,0,1,0]]'
                graph=$advance_graph out=$advance_out check "[${last/7,13/8,13},1,$replay]" "[]"
                graph=$advance_graph out=$advance_out check "[$operation,[]]" "$expected"
                graph=$advance_graph out=$advance_out check "[$operation,[$base]]" "[]"
                graph=$advance_graph out=$advance_out check "[$base,$pending,$observed,[7,$request,$restored,${last/7,13/8,13},1],[$committed]]" "[]"
                graph=$advance_graph out=$advance_out check "[$base,$pending,$observed,[7,$request,$restored,${last/7,13/7,12},1],[$committed]]" "[]"
                graph=$advance_graph out=$advance_out check "[$last,1,[1,[1,0,1,0]]]" "[]"
                for denied in '[0]' '[3]' '[4,[0,0,0,0]]' '[1,[]]'; do
                    graph=$advance_graph out=$advance_out check "[$last,1,$denied]" '[]'
                done
                graph=$advance_graph out=$advance_out check "[${last/7,13/7,9223372036854775806},1,$replay]" '[]'
                next_snapshot=$(graph=$advance_graph step "[$operation,[$committed]]" "$modules/FUMStructuringOperatorMemoryProbe" "$advance_out/граф")
                [[ $next_snapshot == "$expected" ]] || exit 1
                event="[0,$ref,1,1]"
                next_address=$(printf '%s' "$next_snapshot" | jq -er '.[0][1]')
                publication=$(graph=$publisher step "[$restored,$next_address,$event]" "$modules/FUMStructuringOperatorMemoryProbe" "$binary")
                extended=$(printf '%s' "$publication" | jq -ce 'select(.[0]==1)|.[1]')
                zero_range=$(printf "%s" "$extended" | jq -ce ".[3][-1][4]=0")
                zero_snapshot="[[7,14,[[0,1,0,1],0]],[1,0,0,1]]"
                graph=$joint_graph out=$joint_out check "[$base,$pending,$observed,[7,$request,$restored,$last,0],[$committed]]" "[$zero_snapshot,$zero_range]"
                joint=$(graph=$joint_graph step "[$operation,[$committed]]" "$modules/FUMStructuringOperatorMemoryProbe" "$joint_out/граф")
                [[ $joint == "[$next_snapshot,$extended]" ]] || exit 1
                graph=$joint_graph out=$joint_out check "[$operation,[$committed],$event]" "[]"
                graph=$joint_graph out=$joint_out check "[$operation,[$base]]" "[]"
                graph=$joint_graph out=$joint_out check "[$operation,[]]" "$joint"
                next_snapshot=$(printf "%s" "$joint" | jq -ce ".[0]")
                extended=$(printf "%s" "$joint" | jq -ce ".[1]")
                graph=$publisher out=${binary%/*} check "[$extended,$next_address,$event]" "[4,$extended]"
                graph=$publisher out=${binary%/*} check "[$extended,15,$event]" "[2,$extended]"
                next_receipt="[15,$(forecast_digest 7 "$extended")]"
                printf '%s\n' "$extended" > "$store_dir/15"
                printf '%s\n' "$next_snapshot" > "$store_dir/прогноз"
                fresh=$(cat "$store_dir/15")
                resumed=$(cat "$store_dir/прогноз")
                measured="[15,$(forecast_digest 7 "$fresh")]"
                out=$recovery_out check "[$committed,$next_receipt,$measured,[7,$request,$fresh,$resumed,0],[]]" '[1,[0,1,0,1]]'
                graph=$advance_graph out=$advance_out check "[$committed,$next_receipt,$measured,[7,$request,$fresh,$resumed,0],[]]" "[]"
                graph=$joint_graph out=$joint_out check "[$committed,$next_receipt,$measured,[7,$request,$fresh,$resumed,0],[]]" "[]"
                out=$recovery_out check "[$committed,$next_receipt,$measured,[7,$request,$fresh,$last,0],[]]" '[3]'
                cmp "$receiver/14" "$confirmed_out/$kind-13.receipt"
                graph=$confirmed_graph verify_forecast "$(cat "$receiver/14")" "$middle" "$first" '[]'
            fi
            out=$recovery_out check "[$base,$pending,[14,$(forecast_digest 7 "$prefix")],[7,$request,$prefix,$last,1]]" '[3]'
        done
        out=$recovery_out check "[$current,$old,$old,[7,$request,$middle,$first,1]]" "[3]"
        out=$recovery_out check "[${old/13,/12,},$current,$current,[7,$request,$full,$last,1]]" "[3]"
        out=$recovery_out check "[$old,$current,$current,[7,$request,$middle,$first,1]]" "[3]"
        out=$recovery_out check '[]' '[3]'
        graph=$range_graph
    done
    echo "FUMA: $cases проверок прогноза по опубликованным записям и квитанциям"
)
