#!/bin/bash
set -euo pipefail
umask 077
source_dir=$(cd "$(dirname "$0")" && pwd -P)
repo=$(cd "$source_dir/../../../.." && pwd -P)
source "$source_dir/сборка-цикла.sh"
if [[ ! -f ${FUMA_SWIFTC:-} || ! -x ${FUMA_SWIFTC:-} ]]; then
    echo 'Укажите в FUMA_SWIFTC исполняемый файл swiftc из комплекта Embedded Swift' >&2
    exit 2
fi
begin_cycle_build "${1:?Каталог сборки}"
# Bash 3.2 при ошибке unset может передать в EXIT ноль. Успех разрешён только в конце.
trap 'finish_cycle_build "${?/#0/1}"' EXIT
echo "$output"
package="$repo/Прототипы/память-структурирующих-операторов"
swift build --package-path "$package" --scratch-path "$output/modules" --jobs 3 \
    --product FUMStructuringOperatorMemoryProbe > "$output/swift-build.log"
# Проверяем байты гостя, добавляя только оболочку определения оператора.
wrap_graph() {
    local name=$1 definition="$output/operator-$1.fuma"
    {
        printf '%s' '{"схема":"fum.определение-оператора.2","идентификатор":"сектор-кода","версия":1,"правила":[],"определения":[],"шаги":[{"идентификатор":"адрес","оператор":"вычислить-JSON","аргументы":{"граф":'
        cat "$output/$name.fuma"
        printf '%s\n' '}}]}'
    } > "$definition"
    compile_graph "swift-$name" "$definition"
}
check_slot_program() {
    local scratch="$output/swift-$1" definition="$output/operator-$1.fuma"
    wrap_graph "$1"
    printf '0\n1\n2\n3\n' | "$scratch/граф" "$definition" > "$scratch/values"
    shift
    printf '%s\n' "$@" | cmp - "$scratch/values"
}
compile_graph() {
    if [[ $1 != mappings && $1 != build-budget ]]; then check_cycle_budget 64 || return 1; fi
    local reuse=()
    if [[ $1 != mappings ]]; then reuse=("$output/mappings"); fi
    register_cycle_graph "$output/$1"
    bash "$repo/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$output/modules/debug" "$output/$1" "$2" "$repo/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift" ${reuse[@]+"${reuse[@]}"}
}
# Выбор кандидата по CRC32 не заменяет проверку кода перед выдачей RX.
fetch_rule="$repo/fuma/packages/обратная-связь/выбрать-транслятор-страницы.fuma"
alias_rule="$repo/fuma/packages/обратная-связь/проверить-отображения-кода.fuma"
compile_graph mappings "$alias_rule"
budget_rule="$repo/fuma/packages/обратная-связь/допустить-сборку.fuma"
compile_graph build-budget "$budget_rule"
cut -f2 "${budget_rule%.fuma}.tsv" | "$output/build-budget/граф" "$budget_rule" > "$output/build-budget/values"
cut -f1 "${budget_rule%.fuma}.tsv" | cmp - "$output/build-budget/values"
if FUMA_CYCLE_LIMIT_MIB=1 compile_graph refused-budget "$budget_rule" 2>"$output/budget.err"; then exit 1; fi
grep -q "Недостаточно места" "$output/budget.err"
[[ ! -e "$output/refused-budget" ]] || exit 1
printf '%s\n' '[1,1,0]' '[1,2,1]' '[1,2,0]' '[0,1,0]' '[1,1,1]' '[1,0,0]' '[1,513,1]' '[1,134217728,0]' | "$output/mappings/граф" "$alias_rule" |cmp - <(printf '%s\n' 1 0 1 0 0 0 0 1)
plutil -extract шаги.0.аргументы.граф json -o "$output/mappings.raw" "$alias_rule"
compile_graph fetch-selector "$fetch_rule"
[[ ! -e "$output/fetch-selector/перевод" ]] || exit 1
selector="$repo/fuma/packages/обратная-связь/выбрать-интерпретатор-сеанса"
compile_graph session-selector "$selector.fuma"
cut -f1 "$selector.tsv" | "$output/session-selector/граф" "$selector.fuma" > "$output/session-selector/values"
cut -f2 "$selector.tsv" | cmp - "$output/session-selector/values"
placement="$repo/fuma/packages/обратная-связь/разместить-решение-сеанса"
compile_graph session-placement "$placement.fuma"
cut -f1 "$placement.tsv" | "$output/session-placement/граф" "$placement.fuma" > "$output/session-placement/values"
cut -f2 "$placement.tsv" | cmp - "$output/session-placement/values"
bank_rule="$repo/fuma/packages/обратная-связь/секторы-банка-журнала"
compile_graph journal-bank "$bank_rule.fuma"
cut -f1 "$bank_rule.tsv" | "$output/journal-bank/граф" "$bank_rule.fuma" графы > "$output/journal-bank/values"
cut -f2 "$bank_rule.tsv" | cmp - "$output/journal-bank/values"
header_rule="$repo/fuma/packages/обратная-связь/заголовок-банка-журнала"
compile_graph journal-header "$header_rule.fuma"
cut -f1 "$header_rule.tsv" | "$output/journal-header/граф" "$header_rule.fuma" графы > "$output/journal-header/values"
cut -f2 "$header_rule.tsv" | cmp - "$output/journal-header/values"
for invalid in '[134217727,0]' '[68719476736,0]' '[134217728,-1]' '[134217728,4294967296]' '[134217728]' '[134217728,0,0]'; do
    if printf '%s\n' "$invalid" | "$output/journal-header/граф" "$header_rule.fuma" графы >/dev/null 2>&1; then exit 1; fi
    if "$output/modules/debug/FUMStructuringOperatorMemoryProbe" исполнить --определение "$header_rule.fuma" --вход текст <<< "$invalid" >/dev/null 2>&1; then exit 1; fi
done
for bad in '[134217727,1,134217729]' '[134217728,0,134217729]' '[134217728,35,134217769]' '[134217728,1,68719476737]' '[134217728,1]'; do
    if printf '%s\n' "$bad" | "$output/session-placement/граф" "$placement.fuma" > /dev/null 2>&1; then exit 1; fi
    if "$output/modules/debug/FUMStructuringOperatorMemoryProbe" исполнить --определение "$placement.fuma" --вход текст <<< "$bad" > /dev/null 2>&1; then exit 1; fi
done
fetch_graph="$output/fetch-selector/граф"
# 4294967296 обозначает отсутствие исторической версии, ноль является допустимой CRC.
printf '%s\n' '[17,17,17]' '[17,18,17]' '[17,18,19]' '[17,18,4294967296]' \
    '[4294967295,0,4294967295]' '[0,0,4294967296]' '[0,1,4294967296]' |
    "$fetch_graph" "$fetch_rule" | cmp - <(printf '%s\n' 1 2 0 0 2 1 0)
for malformed in '[7,7,9,11]' '[7,7]' '[-1,0,0]' '[0,4294967296,0]' '[0,0,4294967297]'; do
    if "$fetch_graph" "$fetch_rule" <<< "$malformed" > "$output/fetch.out" 2> "$output/fetch.err"; then exit 1; fi
    [[ ! -s "$output/fetch.out" ]]
    grep -Fq 'ОшибкаИсполнения' "$output/fetch.err"
done
page_rule_file="$repo/fuma/packages/обратная-связь/страницы-программы.fuma"
page_test_file="$repo/fuma/packages/обратная-связь/проверить-страницы-программы.fuma"
split_rule_file="$repo/fuma/packages/обратная-связь/разделить-страницы.fuma"
join_rule_file="$repo/fuma/packages/обратная-связь/связать-заявку-программы.fuma"
compile_graph page-join "$join_rule_file"
compile_graph page-split "$split_rule_file"
compile_graph page-plan "$page_rule_file"
compile_graph page-test "$page_test_file"
page_cases() {
    local inputs answers
    inputs=$("$output/page-test/граф" "$page_test_file" граф <<< 0)
    [[ $inputs =~ ^\[[0-9,]+\]$ ]] || return 1
    printf '%s\n' "${inputs:1:${#inputs}-2}" | tr ',' '\n' > "$output/page.inputs"
    "$output/page-plan/граф" "$page_rule_file" < "$output/page.inputs" > "$output/page.answers"
    # Родитель имеет четыре страницы, одну обязан оставить себе.
    sed 's/.*/[4,&]/' "$output/page.answers" > "$output/split.inputs"
    "$output/page-split/граф" "$split_rule_file" < "$output/split.inputs" > "$output/split.answers"
    answers="[$(paste -sd, "$output/page.answers")],[$(paste -sd, "$output/split.answers")]"
    [[ $("$output/page-test/граф" "$page_test_file" граф <<< "[$answers]") == 1 ]] || return 1
    plutil -extract шаги.0.аргументы.граф json -o "$output/pagePlan.fuma" "$page_rule_file"
    plutil -extract шаги.0.аргументы.граф json -o "$output/pageSplit.fuma" "$split_rule_file"
    printf '[%s,%s]\n' "$(tr -d '\n' < "$output/pagePlan.fuma")" "$(tr -d '\n' < "$output/pageSplit.fuma")" |
        "$output/page-join/граф" "$join_rule_file" граф > "$output/pageGrant.fuma"
    wrap_graph pageGrant
    local quota series="" check="$repo/fuma/packages/обратная-связь/проверить-продолжение-программы.fuma"
    compile_graph extension-test "$check"
    plutil -extract шаги.0.аргументы.граф json -o "$output/extensionRule.fuma" "$repo/fuma/packages/обратная-связь/продолжение-программы.fuma"
    printf '[%s,%s]\n' "$(tr -d '\n' < "$output/pagePlan.fuma")" "$(tr -d '\n' < "$output/extensionRule.fuma")" |
        "$output/page-join/граф" "$join_rule_file" граф > "$output/extensionPlan.fuma"
    wrap_graph extensionPlan
    for quota in 3 4 2; do
        sed "s/.*/[$quota,&]/" "$output/page.inputs" > "$output/extension.inputs"
        "$output/swift-extensionPlan/граф" "$output/operator-extensionPlan.fuma" < "$output/extension.inputs" > "$output/extension.answers"
        series="$series,[$(paste -sd, "$output/extension.answers")]"
        emit_page_cases extensionPlan extension
    done
    [[ $("$output/extension-test/граф" "$check" <<< "[${series#,}]") == 1 ]] || return 1
    sed 's/.*/[4,&]/' "$output/page.inputs" > "$output/grant.inputs"
    "$output/swift-pageGrant/граф" "$output/operator-pageGrant.fuma" < "$output/grant.inputs" > "$output/grant.answers"
    cmp "$output/split.answers" "$output/grant.answers"
    # При неизменных 8192 байтах запрос равен трём страницам.
    printf '%s\n' '[0,8192]' '[3,8192]' '[5,8192]' '[66,8192]' > "$output/budget.inputs"
    "$output/swift-pageGrant/граф" "$output/operator-pageGrant.fuma" < "$output/budget.inputs" > "$output/budget.answers"
    cmp "$output/budget.answers" <(printf '0\n0\n2\n63\n')
    emit_page_cases pageGrant budget
    emit_page_cases pageGrant grant
    emit_page_cases pagePlan page
    emit_page_cases pageSplit split
}
emit_page_cases() {
    local size input answer
    size=$(wc -c < "$output/$1.fuma")
    while read -r input && read -r answer <&3; do
        [[ $answer =~ ^[0-9]+$ ]] || return 1
        case "$2" in
            page) [[ $input =~ ^[0-9]+$ ]] || return 1 ;;
            split|grant|budget|extension) [[ $input =~ ^\[[0-9]+,[0-9]+\]$ ]] || return 1 ;;
            *) return 1 ;;
        esac
        printf '    .quad .L%s\n    .word %d, %d, 0, %d\n    .ascii "%s%s"\n    .balign 8\n' "$1" "$size" "${#input}" "${#answer}" "$input" "$answer"
        count=$((count+1))
    done < "$output/$2.inputs" 3< "$output/$2.answers"
}
check_slot_selection() {
    local program="$repo/fuma/packages/обратная-связь/маска-приёмки-секторов.fuma"
    local source proposal
    check_slot_program slots 0 1 16 17
    check_slot_program занято 0 0 16 17
    compile_graph slot-admission "$program"
    for proposal in slot-regression candidate; do
        for source in занято slots; do
            printf '[[%s],[%s]]\n' "$(paste -sd, "$output/swift-$source/values")" \
                "$(paste -sd, "$output/swift-$proposal/values")"
        done
    done > "$output/slot-admission.inputs"
    "$output/slot-admission/граф" "$program" графы < "$output/slot-admission.inputs" > "$output/slot-admission.values"
    printf '0\n1\n2\n3\n' | cmp - "$output/slot-admission.values"
    "$output/swift-choice/граф" "$output/operator-choice.fuma" < "$output/slot-admission.values" |
        cmp - "$output/swift-choice/values"
}
llvm_bin=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
graph="$repo/fuma/packages/обратная-связь/выпустить-сумму-arm64.fuma"
source "$source_dir/профиль-интерпретатора.sh.inc"
if [[ -n ${FUMA_METRICS_STAGE:-} ]]; then (
    stage="$FUMA_METRICS_STAGE"
    # Отдельная линковка проверки сохраняет исходное ядро цикла.
    parent="$output"
    output="$parent/mask"
    mkdir "$output"
    sed 's|"$shared/ВычислительГостя.swift"|& "$source_dir/ПроверкаМаскиГостя.swift"|' "$parent/core.sh" > "$output/core.sh"
    source "$output/core.sh"
    guest_args+=(-Dfuma_guest_evaluate=fuma_guest_mask_test)
    export LC_ALL=C
    "$stage/font" --порции "$stage/metrics.json" "$stage/metrics.input" > "$output/font.inputs"
    "$stage/metrics/граф" "$stage/metrics.fuma" графы < "$output/font.inputs" > "$output/font.answers"
    plutil -extract шаги.0.аргументы.граф json -o "$output/font.graph" "$stage/metrics.fuma"
    # При перенумерации меняются адреса и индексы, сохраняются ширина и левый вынос.
    for table in "$stage/metrics.json" "$output/font.answers"; do
        grep -Eo '"(вынос|ширина)":-?[0-9]+' "$table" > "$output/${table##*/}.values"
    done
    [[ $(wc -l < "$output/font.answers.values") -eq 382 ]] || exit 1
    cmp "$output/metrics.json.values" "$output/font.answers.values"
    cases="$output/font.S"
    count=0
    size=$(wc -c < "$output/font.graph")
    while IFS= read -r line && IFS= read -r answer <&3; do
        printf '    .quad .LfontGraph\n    .word %d, %d, 0, %d\n' "$size" "${#line}" "${#answer}"
        printf '%s%s' "$line" "$answer" > "$output/font.case$count"
        printf '    .incbin "%s/font.case%d"\n    .balign 8\n' "$output" "$count"
        count=$((count+1))
    done < "$output/font.inputs" 3< "$output/font.answers" > "$cases"
    [[ $count == 24 ]] || exit 1
    plutil -extract шаги.0.аргументы.граф json -o "$output/blend.graph" "$stage/blend.fuma"
    size=$(wc -c < "$output/blend.graph")
    while IFS= read -r line && IFS= read -r answer <&3; do
        [[ $line =~ ^[][0-9,]+$ && $answer =~ ^[][0-9,]+$ ]] || exit 1
        printf '    .quad .LblendGraph\n    .word %d, %d, 0, %d\n' "$size" "${#line}" "${#answer}"
        printf '    .ascii "%s%s"\n    .balign 8\n' "$line" "$answer"
        count=$((count+1))
    done < "$stage/line.answer.inputs" 3< "$stage/blend.answers" >> "$cases"
    [[ $count == 544 ]] || exit 1
    plutil -extract шаги.0.аргументы.граф json -o "$output/line.graph" "$stage/line.fuma"
    graph_size=$(wc -c < "$output/line.graph")
    input_size=$(wc -c < "$stage/line.input")
    glyph_size=$(wc -c < "$stage/line.answer.glyphs")
    [[ $graph_size -lt 65536 && $input_size -lt 65536 && $glyph_size -eq 20800 ]] || exit 1
    printf '    .quad .LblendGraph\n    .word %d, %d, 0, 64000\n' "$size" "$((5+graph_size+input_size+glyph_size))" >> "$cases"
    printf '    .byte 254\n    .short %d,%d\n' "$graph_size" "$input_size" >> "$cases"
    printf '    .incbin "%s/line.graph"\n    .incbin "%s/line.input"\n' "$output" "$stage" >> "$cases"
    printf '    .incbin "%s/line.answer.glyphs"\n    .incbin "%s/line.answer.mask"\n    .balign 8\n' "$stage" "$stage" >> "$cases"
    count=$((count+1))
    # Две маски в одной позиции. В первом столбце сохраняется 200, во втором появляется 255.
    {
        printf '    .quad .LblendGraph\n    .word %d, 3205, 0, 64000\n' "$size"
        printf '    .byte 255,4,0,200\n    .zero 1599\n    .byte 4,0,8,255\n    .zero 1598\n'
        printf '    .byte 200,255\n    .zero 63998\n    .balign 8\n'
    } >> "$cases"
    count=$((count+1))
    {
        printf '    .quad .LlineGraph\n    .word %d, %d, 0, %d\n' "$(wc -c < "$output/line.graph")" \
            "$(wc -c < "$stage/line.input")" "$(wc -c < "$stage/line.answer")"
        printf '    .incbin "%s/line.input"\n    .incbin "%s/line.answer"\n' "$stage" "$stage"
        printf '    .balign 8\n.LlineGraph:\n    .incbin "%s/line.graph"\n' "$output"
    } >> "$cases"
    count=$((count+1))
    printf '.LblendGraph:\n    .incbin "%s/blend.graph"\n' "$output" >> "$cases"
    printf '.LfontGraph:\n    .incbin "%s/font.graph"\n' "$output" >> "$cases"
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_GUEST_COUNT=$count" \
        "-DFUMA_GUEST_CASES=\"$cases\"" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$parent/link.sh"
    "$parent/vz" --проверить-arm64 "$image" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    echo "Apple VM: метрики 191 позиции в 24 порциях, позиции строки и 520 рядов масок, полоса 64000 байт"
); fi
# Проверяем графы диска в общем интерпретаторе Apple VM до опытов с записью.
# Регистрация в дочерней оболочке не изменяет список родителя.
register_cycle_graph "$output/extension-test"
for disk_graph in extensionPlan reconcile release pageGrant baseGrant; do register_cycle_graph "$output/swift-$disk_graph"; done
(
    cases="$output/disk-cases.S"
    count=0
    disk_matrix() {
        local name=$1 first=$2 program="$output/$1.fuma" size row col input answer
        plutil -extract шаги.0.аргументы.граф json -o "$program" "$(dirname "$graph")/$3.fuma"
        wrap_graph "$name"
        size=$(wc -c < "$program")
        for ((row=first; row<=3; row++)); do
            for ((col=0; col<=3; col++)); do
                input="[$row,$col]"
                answer=$("$output/swift-$name/граф" "$output/operator-$name.fuma" <<< "$input")
                [[ $answer =~ ^[0-4]$ ]]
                printf '    .quad .L%s\n    .word %d, 5, 0, 1\n    .ascii "%s%s"\n    .balign 8\n' "$name" "$size" "$input" "$answer"
                count=$((count+1))
            done
        done
    }
    {
        disk_matrix reconcile 0 согласовать-диск-с-историей
        disk_matrix release 1 принять-диск-гостя
        plutil -extract шаги.0.аргументы.граф json -o "$output/slotMask.fuma" "$(dirname "$graph")/маска-приёмки-секторов.fuma"
        size=$(wc -c < "$output/slotMask.fuma")
        for proposal in '0,1,16,16' '0,1,16,17'; do
            for original in '0,0,16,17' '0,1,16,17'; do
                input="[[$original],[$proposal]]"
                printf '    .quad .LslotMask\n    .word %d, %d, 0, 1\n    .ascii "%s%d"\n    .balign 8\n' "$size" "${#input}" "$input" "$((count-28))"
                count=$((count+1))
            done
        done
        page_cases
        cp "$(dirname "$graph")/проверить-базу-выпуска.fuma" "$output/baseGrant.fuma"
        wrap_graph baseGrant
        size=$(wc -c < "$output/baseGrant.fuma")
        for input in 0 4096 4294967296 9223372036854775791; do
            answer=$("$output/swift-baseGrant/граф" "$output/operator-baseGrant.fuma" граф <<< "$input")
            [[ $answer == "[$((input+8)),[1,2,3,4,5,6,7,8]]" ]]
            printf '    .quad .LbaseGrant\n    .word %d, %d, 0, %d\n    .ascii "%s%s"\n    .balign 8\n' "$size" "${#input}" "${#answer}" "$input" "$answer"
            count=$((count+1))
        done
        printf '%s\n' -1 9223372036854775792 | "$output/swift-baseGrant/граф" "$output/operator-baseGrant.fuma" отказ-диапазона |
            cmp - <(printf 'диапазон-JSON\nдиапазон-JSON\n')
        for sample in запросы-страницы окно-запросов бюджет-окон допустить-сборку переход-окон; do
            case "$sample" in
                запросы-страницы) name=requests ;;
                окно-запросов) name=requestWindow ;;
                бюджет-окон) name=windowBudget ;;
                допустить-сборку) name=buildBudget ;;
                переход-окон) name=windowStep ;;
            esac
            if [[ $sample == переход-окон ]]; then
                bash "$(dirname "$graph")/собрать-переход-окон.sh" "$output/modules/debug/FUMStructuringOperatorMemoryProbe" > "$output/$name.fuma"
            else
                plutil -extract шаги.0.аргументы.граф json -o "$output/$name.fuma" "$(dirname "$graph")/$sample.fuma"
            fi
            size=$(wc -c < "$output/$name.fuma")
            while read -r answer input; do
                printf '%s' "$input" > "$output/request-$count.json"
                printf '    .quad .L%s\n    .word %d, %d, 0, %d\n    .incbin "%s/request-%d.json"\n    .ascii "%s"\n    .balign 8\n' \
                    "$name" "$size" "${#input}" "${#answer}" "$output" "$count" "$answer"
                count=$((count+1))
            done < "$(dirname "$graph")/$sample.tsv"
        done
        for name in reconcile release slotMask extensionPlan pagePlan pageSplit pageGrant baseGrant requests requestWindow windowBudget buildBudget windowStep; do
            printf '.L%s:\n    .incbin "%s/%s.fuma"\n' "$name" "$output" "$name"
        done
    } > "$cases"
    [[ $count == 134 ]]
    [[ $(grep -cE '^[[:space:]]*\.quad[[:space:]]+\.L' "$cases") == "$count" ]]
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_GUEST_COUNT=$count" \
        "-DFUMA_GUEST_CASES=\"$cases\"" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    cp "$image" "$output/приём-диска.Image"
    "$output/vz" --проверить-arm64 "$output/приём-диска.Image" | cmp <(printf 'FUMA:VZ:PSCI:OFF\n') -
    echo "Apple VM: проверены решения графов диска на $count входах"
    # Отдельный образ принимает фактический запрос через VirtIO.
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    cp "$image" "$output/решение-диска.Image"
    source "$source_dir/проверить-снимок-окон.sh.inc"
    # Привязка загрузочного профиля к байтам графа до подготовки диска.
    sha="$repo/Зависимости/libgit2/src/util/hash/rfc6234"
    plutil -extract шаги.0.аргументы.граф json -o "$output/selector.json" "$selector.fuma"
    selector_digest=$(shasum -a 256 < "$output/selector.json" | cut -d' ' -f1 | sed 's/../0x&,/g')
    "$llvm_bin/clang" "${flags[@]}" -I "$sha" "-DFUMA_SELECTOR_DIGEST=$selector_digest" -c "$source_dir/отпечаток-программы.c" -o "$output/selector-hash.o"
    "$llvm_bin/clang" "${flags[@]}" -I "$sha" -c "$sha/sha224-256.c" -o "$output/selector-sha.o"
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -DFUMA_VZ_REQUEST_SECTOR=59 -Dfuma_guest_evaluate=fuma_check_selector -c "$source_dir/загрузка.S" -o "$output/selector-boot.o"
    "${fuma_elf_link[@]}" -r "$output/selector-boot.o" "$output/selector-hash.o" "$output/selector-sha.o" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    cp "$image" "$output/выбор-сеанса.Image"
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -DFUMA_VZ_REPLAY_PAIR -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    cp "$image" "$output/пара-графов.Image"
    plutil -extract шаги.0.аргументы.граф json -o "$output/итог.fuma" "$(dirname "$graph")/итог-повтора.fuma"
    bash "$source_dir/проверить-пару-графов.sh" "$output/vz" "$output/пара-графов.Image" "$output/release.fuma" "$output/итог.fuma" "$output" "$output/pageGrant.fuma" "$(dirname "$graph")"
)
bind_rule="$repo/fuma/packages/обратная-связь/привязать-сумму.fuma"
compile_graph bind "$bind_rule"
plutil -extract шаги.0.аргументы.граф json -o "$output/sum-template.fuma" "$graph"
for n in 63 64; do
    printf '[%s,%d]\n' "$(tr -d '\n' < "$output/sum-template.fuma")" "$n" |
        "$output/bind/граф" "$bind_rule" граф > "$output/add$n.fuma"
    wrap_graph "add$n"
    if [[ $n == 63 ]]; then words='0,252,0,17'; else words='0,0,1,17'; fi
    printf '8200\n12296\n' | "$output/swift-add$n/граф" "$output/operator-add$n.fuma" графы |
        cmp - <(printf '[%d,[%s,192,3,95,214]]\n' 8200 "$words" 12296 "$words")
done
(
    parent="$output"
    output="$parent/load-program"
    mkdir "$output"
    sed 's|"$shared/ВычислительГостя.swift"|& "$source_dir/ЗагрузкаПрограммыГостя.swift"|' "$parent/core.sh" > "$output/core.sh"
    source "$output/core.sh"
    "${FUMA_CONSTRUCTOR:-$repo/.build/release/fum-konstruktor}" выпустить-план \
        "$repo/fuma/packages/обратная-связь/добавить-резерв-выдачи.fuma" > "$output/reserve.op"
    plutil -extract шаги.0.аргументы.граф json -o "$output/reserve.fuma" "$output/reserve.op"
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" -DFUMA_VZ_LOAD_PROGRAM -Dfuma_guest_transition=fuma_guest_load_program \
        "-DFUMA_VZ_RESERVE_PROGRAM=\"$output/reserve.fuma\"" \
        "-DFUMA_VZ_STATE_PROGRAM=\"$parent/pageGrant.fuma\"" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    sha="$repo/Зависимости/libgit2/src/util/hash/rfc6234"
    "$llvm_bin/clang" "${flags[@]}" -I "$sha" -c "$source_dir/отпечаток-программы.c" -o "$output/hash.o"
    "$llvm_bin/clang" "${flags[@]}" -c "$sha/sha224-256.c" -o "$output/sha256.o"
    "${fuma_elf_link[@]}" -r "$output/vz-evaluator-core.o" "$output/hash.o" "$output/sha256.o" -o "$output/linked.o"
    mv "$output/linked.o" "$output/vz-evaluator-core.o"
    source "$parent/link.sh"
    bash "$source_dir/проверить-загрузку-заявки.sh" "$parent/vz" "$image" "$source_dir/проба-загрузки.fuma" "$output" "$repo/fuma/packages/обратная-связь/проверить-базу-выпуска.fuma"
    bash "$source_dir/проверить-исполнение-заявки.sh" "$parent/vz" "$image" "$parent"
)
next="$(dirname "$graph")/следующая-сумма.fuma"
optimizer="$(dirname "$graph")/упростить-поле-транслятора.fuma"
choice_check="$(dirname "$graph")/проверить-выбор-транслятора.fuma"
page_check="$(dirname "$graph")/проверить-страницу-транслятора.fuma"
page_rule="$(dirname "$graph")/замена-поля-add.json"
derive_rule="$(dirname "$graph")/вывести-правило-остатка.fuma"
recover="$(dirname "$graph")/восстановить-публикацию.fuma"
slots="$(dirname "$graph")/сектор-кода.fuma"
permit="$(dirname "$graph")/допуск-страницы.fuma"
# Упаковываем только исполняемые графы. Обёртки операторов остаются на хосте.
split="$(dirname "$graph")/разделить-страницы.fuma"
policy="$(dirname "$graph")/следующая-заявка.fuma"
repair="$(dirname "$graph")/исправить-сектор.fuma"
builder_definition="$(dirname "$graph")/выпустить-выбор-сектора.fuma"
builder="$builder_definition"
selector="$(dirname "$graph")/источник-кода.fuma"
copy_graph="$(dirname "$graph")/следующая-копия.fuma"
goal_graph="$(dirname "$graph")/цель-копирования.fuma"
choice="$(dirname "$graph")/принять-выбор-сектора.fuma"
reserve="$(dirname "$graph")/резерв-выпуска.fuma"
subgraph="$(dirname "$graph")/вывести-вычитание-arm64.fuma"
subnext="$(dirname "$graph")/следующая-разность.fuma"
subdecision="$(dirname "$graph")/восстановить-вычитание.fuma"
subsector="$(dirname "$graph")/сектор-поколения.fuma"
substep="$(dirname "$graph")/сократить-вычитание.fuma"
subrepair="$(dirname "$graph")/проверить-пробу-вычитания.fuma"
subfix="$(dirname "$graph")/исправить-шаг-вычитания.fuma"
for name in graph subfix subrepair substep subsector subdecision subgraph subnext derive_rule page_check choice_check optimizer next recover slots permit split policy repair builder selector copy_graph goal_graph choice reserve; do
    plutil -extract шаги.0.аргументы.граф json -o "$output/$name.fuma" "${!name}"
    printf -v "$name" '%s' "$output/$name.fuma"
done
choice_size=$(wc -c < "$choice" | tr -d ' ')
[[ $choice_size -le 256 && $(wc -c < "$slots") -le 256 ]]
cp "$choice" "$output/choice.bin"
truncate -s 256 "$output/choice.bin"
choice_crc=$(gzip -cn < "$output/choice.bin" | tail -c8 | od -An -tu4 -N4 | tr -d '[:space:]')
copy_size=$(wc -c < "$copy_graph" | tr -d ' ')
[[ $copy_size -gt 0 && $copy_size -le 1536 ]]
copy_crc=$(gzip -cn < "$copy_graph" | tail -c8 | od -An -tu4 -N4 | tr -d '[:space:]')
goal_size=$(wc -c < "$goal_graph" | tr -d ' ')
[[ $goal_size -gt 0 && $((copy_size+goal_size)) -le 1536 ]]
cat "$copy_graph" "$goal_graph" > "$output/copy.seed"
truncate -s 1536 "$output/copy.seed"
seed_crc=$(gzip -cn < "$output/copy.seed" | tail -c8 | od -An -tu4 -N4 | tr -d '[:space:]')
# Страницы разделены на диске, в памяти образуют один диапазон.
capacity_rule="$repo/fuma/packages/обратная-связь/вместимость-программы.fuma"
compile_graph frameCapacity "$capacity_rule"
request_extension() {
    "$output/swift-extensionPlan/граф" "$output/operator-extensionPlan.fuma" <<< "[$1,$2]"
}
pack_program() {
    local pending="$output/packing" quota=$((4294967295 / 4096)) bytes pages capacity
    local frame="$pending/program.frame"
    mkdir -p "$pending" || return 1
    cat "$graph" "$next" "$recover" "$slots" "$permit" "$split" "$policy" "$repair" "$builder" "$selector" "$output/choice.bin" "$reserve" "$output/slotMask.fuma" > "$frame" || return 1
    bytes=$(wc -c < "$frame" | tr -d ' ') || return 1
    pages=$(request_extension "$quota" "$bytes") || return 1
    [[ $pages =~ ^[1-9][0-9]*$ ]] || return 1
    capacity=$("$output/frameCapacity/граф" "$capacity_rule" граф <<< "[$bytes,$pages]") || return 1
    [[ $capacity =~ ^[1-9][0-9]*$ ]] || return 1
    truncate -s "$capacity" "$frame" || return 1
    head -c 4096 "$frame" > "$pending/program.page" || return 1
    dd if="$frame" bs=4096 skip=1 count=1 2>/dev/null > "$pending/delegation.page" || return 1
    dd if="$frame" bs=4096 skip=2 2>/dev/null > "$pending/extension.pages" || return 1
    cp "$pending/extension.pages" "$pending/deep.pages" || return 1
    printf '\020' >> "$pending/deep.pages" || return 1
    printf '\040' >> "$pending/extension.pages" || return 1
    [[ $(wc -c < "$pending/extension.pages") -eq $((4096 * pages)) ]] || return 1
    local generation
    generation=$(mktemp -d "$output/generation.XXXXXXXX") || return 1
    mv "$pending" "$generation/files" || return 1
    packed="$generation/files"
    extension_pages=$pages
    disk_bytes=$((1048576 + 4096 * pages))
}
check_short_grant() (
    local old_pages=$extension_pages old_bytes=$disk_bytes file grant
    local files=(program.frame program.page delegation.page extension.pages deep.pages)
    local prior="$output/prior"
    mkdir "$prior"
    for file in "${files[@]}"; do cp "$packed/$file" "$prior/$file"; done
    # Меняем и данные, и длину. Ошибочная выдача не должна затронуть принятую сборку.
    graph="$prior/oversize"
    truncate -s 16384 "$graph"
    request_extension() { printf "%s\n" "$grant"; }
    for grant in 1 2; do
        if pack_program; then exit 1; fi
        [[ $(wc -c < "$output/packing/program.frame") -gt 16383 ]]
        [[ $old_pages == "$extension_pages" && $old_bytes == "$disk_bytes" ]]
        for file in "${files[@]}"; do cmp "$prior/$file" "$packed/$file"; done
    done
    local accepted=$packed
    grant=5
    mv() { command mv "$@" || return 1; return 1; }
    if pack_program; then exit 1; fi
    [[ ! -e "$output/packing" && $packed == "$accepted" ]]
    [[ $old_pages == "$extension_pages" && $old_bytes == "$disk_bytes" ]]
    for file in "${files[@]}"; do cmp "$prior/$file" "$packed/$file"; done
    echo 'Отказы при нехватке страниц и после переноса сохранили пять файлов и размер диска'
)
reference_copy() {
    local chain=$1 generation=$2 sector
        sector=$((16+8*generation))
        dd if="$chain" bs=512 skip=64 count=8 2>/dev/null |
            dd of="$chain" bs=512 seek="$((32+sector))" conv=notrunc 2>/dev/null
        {
            printf "\\$(printf '%03o' "$generation")\\000\\000\\000\\$(printf '%03o' "$sector")\\000\\000\\000"
            dd if="$chain" bs=4 skip=$((34*128+2)) count=3 2>/dev/null
            dd if="$chain" bs=4 skip=$(((32+generation)*128-1)) count=1 2>/dev/null
        } > "$output/header"
        truncate -s 508 "$output/header"
        {
            cat "$output/header"
            gzip -cn < "$output/header" | tail -c8 | head -c4
        } | dd of="$chain" bs=512 seek="$((32+generation))" conv=notrunc 2>/dev/null
}
sed 's/,63\]/,62]/' "$optimizer" > "$output/bad-mask.fuma"
sed 's/,"d"\],1\]\]\],256/,"d"],2]]],256/' "$derive_rule" > "$output/bad-derive.fuma"
if cmp -s "$derive_rule" "$output/bad-derive.fuma"; then exit 1; fi
sed "s/, 63]/, 62]/" "$page_rule" > "$output/bad-rule.json"
if cmp -s "$page_rule" "$output/bad-rule.json"; then exit 1; fi
if cmp -s "$optimizer" "$output/bad-mask.fuma"; then exit 1; fi
build_cycle_image() {
    check_cycle_budget 64 || return 1
    local name=$1
    shift
    if [[ $name == исправление-диск ]] && (( ${#diagnostic[@]} )); then
        "${FUMA_CONSTRUCTOR:-$repo/.build/release/fum-konstruktor}" выпустить-план \
            "$repo/fuma/packages/сверка-результата-теста/причина-отказа-банка.fuma" > "$output/bank.op"
        plutil -extract шаги.0.аргументы.граф json -o "$output/bank.fuma" "$output/bank.op"
        set -- "$@" "-DFUMA_BANK_REPORT=\"$output/bank.fuma\""
    fi
    "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
        "${guest_args[@]}" ${extra[@]+"${extra[@]}"} -DFUMA_VZ_EVALUATOR_SUITE "$@" \
        "$control" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
    source "$output/link.sh"
    mv "$image" "$output/$name.Image"
}

definition="$repo/fuma/packages/обратная-связь"
compile_graph specialize "$definition/вывести-вычитание-arm64.fuma"
"$output/specialize/граф" "$definition/вывести-вычитание-arm64.fuma" граф < "$graph" > "$output/sub.json"
sub_size=$(wc -c < "$output/sub.json" | tr -d ' ')
[[ $sub_size -gt 1 && $sub_size -lt 4096 ]]
cp "$output/sub.json" "$output/sub.page"
truncate -s 4096 "$output/sub.page"

for expected in начало обрыв-начало обрыв-диск диск пауза-диск выбор-диск откат-диск разность-диск перенос-диск шаг-начало отказ1-начало отказ2-начало отказ4-начало отказ8-начало отказ16-начало отказ32-начало авто-начало группы-начало отказ-начало отказ-диск резерв-диск исправление-диск пропуск запрет глубина сумма12 разность12 регрессия12 10 11 расхождение; do
    if [[ $expected == отказ-начало ]]; then
        sed 's/0,1,16,17/0,0,16,17/' "$slots" > "$output/занято.fuma"
        slots="$output/занято.fuma"
    fi
    if [[ $expected == начало || $expected == отказ-начало ]]; then
        pack_program
        if [[ $expected == начало ]]; then check_short_grant; fi
        deep_crc=$(cat "$packed/program.page" "$packed/delegation.page" "$packed/deep.pages" | gzip -cn | tail -c 8 | od -An -tu4 -N4 | tr -d '[:space:]')
        crc=$(cat "$packed/program.page" "$packed/delegation.page" "$packed/extension.pages" | gzip -cn | tail -c 8 | od -An -tu4 -N4 | tr -d '[:space:]')
    fi
    extra=()
    cycle_next="$next"
    control=-DFUMA_CYCLE_EXPECTED="$expected"
    if [[ $expected == *диск || $expected == *начало ]]; then
        if [[ $expected == разность-диск ]]; then
            extra+=(-DFUMA_SUB_DISK "-DFUMA_SUB_SECTOR=\"$subsector\"" "-DFUMA_SUB_DECISION=\"$subdecision\"" -DFUMA_SUBTRACT -DFUMA_WIDE_SUM "-DFUMA_OPTIMIZER=\"$subgraph\"" "-DFUMA_SUB_NEXT=\"$subnext\"")
        fi
        if [[ $expected == пауза-диск || $expected == выбор-диск || $expected == откат-диск ]]; then
            selected_optimizer="$optimizer"
            selected_rule="$page_rule"
            selected_derive="$derive_rule"
            rejected=0
            if [[ $expected == откат-диск ]]; then
                selected_optimizer="$output/bad-mask.fuma"
                selected_rule="$output/bad-rule.json"
                selected_derive="$output/bad-derive.fuma"
                rejected=1
                extra+=(-DFUMA_EXPECT_REJECTION)
            fi
            legacy_crc=$(gzip -cn < "$selected_optimizer" | tail -c8 | od -An -tu4 -N4 | tr -d "[:space:]")
            legacy_rule_crc=$({ printf "["; cat "$selected_rule"; printf ","; cat "$page_check"; } | gzip -cn | tail -c8 | od -An -tu4 -N4 | tr -d "[:space:]")
            extra+=(-DFUMA_TRANSLATOR_RECORD "-DFUMA_DERIVE_RULE=\"$selected_derive\"" "-DFUMA_PAGE_CHECK=\"$page_check\"" "-DFUMA_CHOICE_CHECK=\"$choice_check\"" -DFUMA_LEGACY_RULE_CRC="$legacy_rule_crc" -DFUMA_LEGACY_OPTIMIZER_CRC="$legacy_crc")
            if [[ $expected == пауза-диск ]]; then extra+=(-DFUMA_BREAK_AFTER_CHOICE); fi
        fi
        if [[ $expected == группы-начало ]]; then extra+=(-DFUMA_GROUP_16); fi
        extra+=("-DFUMA_SELECTOR_SIZE=$(wc -c < "$selector" | tr -d ' ')" "-DFUMA_BUILDER_SIZE=$(wc -c < "$builder" | tr -d ' ')" "-DFUMA_REPAIR_SIZE=$(wc -c < "$repair" | tr -d ' ')" "-DFUMA_DEEP_CRC=$deep_crc" "-DFUMA_POLICY_SIZE=$(wc -c < "$policy" | tr -d ' ')" "-DFUMA_SPLIT_SIZE=$(wc -c < "$split" | tr -d ' ')" "-DFUMA_PERMIT_SIZE=$(wc -c < "$permit" | tr -d ' ')" "-DFUMA_SLOT_SIZE=$(wc -c < "$slots" | tr -d ' ')" "-DFUMA_RECOVERY_SIZE=$(wc -c < "$recover" | tr -d ' ')" "-DFUMA_PROGRAM_CRC=$crc" "-DFUMA_TRANSLATOR_SIZE=$(wc -c < "$graph" | tr -d ' ')" "-DFUMA_NEXT_SIZE=$(wc -c < "$next" | tr -d ' ')")
        if [[ $expected == *начало ]]; then extra+=("-DFUMA_SLOT_MASK=\"$output/slotMask.fuma\"" "-DFUMA_PERMIT=\"$permit\"" "-DFUMA_RESERVE=\"$reserve\"" "-DFUMA_CHOICE=\"$output/choice.bin\"" "-DFUMA_SELECTOR=\"$selector\"" "-DFUMA_BUILDER=\"$builder\"" "-DFUMA_REPAIR=\"$repair\"" "-DFUMA_SLOTS=\"$slots\"" -DFUMA_SEED_PROGRAM "-DFUMA_RECOVERY=\"$recover\""); fi
        if [[ $expected == обрыв-* ]]; then extra+=(-DFUMA_BREAK_AFTER_DATA); fi
        if [[ $expected == шаг-начало ]]; then extra+=(-DFUMA_TEST_STEP); fi
        if [[ $expected == отказ[0-9]*-начало ]]; then
            reason=${expected#отказ}
            extra+=("-DFUMA_EXPECT_SEED_REJECTION=${reason%-начало}")
        fi
        if [[ $expected == авто-начало || $expected == шаг-начало || $expected == отказ[0-9]*-начало ]]; then extra+=("-DFUMA_AUTO_SEED=\"$output/copy.seed\""); fi
        extra+=("-DFUMA_SLOT_MASK_SIZE=$(wc -c < "$output/slotMask.fuma" | tr -d ' ')")
        extra+=("-DFUMA_RESERVE_SIZE=$(wc -c < "$reserve" | tr -d ' ')" "-DFUMA_CHOICE_SIZE=$choice_size" "-DFUMA_CHOICE_CRC=$choice_crc")
        extra+=("-DFUMA_GOAL_SIZE=$goal_size" "-DFUMA_COPY_SEED_CRC=$seed_crc")
        extra+=("-DFUMA_MIRROR_SIZE=$copy_size" "-DFUMA_MIRROR_CRC=$copy_crc")
        if [[ $expected == перенос-диск ]]; then extra+=(-DFUMA_TEST_LAST_CATALOG); fi
        if [[ $expected == резерв-диск ]]; then extra+=(-DFUMA_PROBE_RESERVE); fi
        if [[ $expected == отказ-диск ]]; then extra+=(-DFUMA_EXPECT_OCCUPIED); fi
        control=-DFUMA_CYCLE_EXPECTED=10
        extra+=(${diagnostic[@]+"${diagnostic[@]}"} -DFUMA_CYCLE_DISK -DFUMA_BLK_FLUSH_REQUIRED)
    elif [[ $expected == разность12 ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        cycle_next="$subnext"
        extra+=(-DFUMA_WIDE_SUM -DFUMA_SUBTRACT "-DFUMA_OPTIMIZER=\"$subgraph\"")
    elif [[ $expected == регрессия12 ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        extra+=(-DFUMA_WIDE_SUM -DFUMA_EXPECT_REJECTION "-DFUMA_OPTIMIZER=\"$output/bad-mask.fuma\"")
    elif [[ $expected == сумма12 ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        extra+=(-DFUMA_WIDE_SUM "-DFUMA_OPTIMIZER=\"$optimizer\"")
    elif [[ $expected == глубина ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        extra+=(-DFUMA_GROUP_16)
    elif [[ $expected == запрет ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        sed 's/],0,4]/],4,4]/' "$permit" > "$output/veto.fuma"
        extra+=(-DFUMA_EXPECT_VETO)
    elif [[ $expected == пропуск ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        extra+=(-DFUMA_SKIP_PAGE)
    elif [[ $expected == расхождение ]]; then
        control=-DFUMA_CYCLE_EXPECTED=10
        guest_args+=(-DFUMA_BAD_LAST_COMPARE)
    fi
    # Восстанавливающий образ собирается без путей к графам.
    if [[ $expected != *диск ]]; then
        extra+=("-DFUMA_POLICY=\"$policy\"" "-DFUMA_SPLIT=\"$split\"" "-DFUMA_CYCLE_GRAPH=\"$graph\"" "-DFUMA_NEXT_SUM=\"$cycle_next\"")
    fi
    if [[ $expected == запрет ]]; then
        extra+=("-DFUMA_PERMIT=\"$output/veto.fuma\"")
    elif [[ $expected != *начало && $expected != *диск ]]; then
        extra+=("-DFUMA_PERMIT=\"$permit\"")
    fi
    build_cycle_image "$expected"
    if [[ $expected == исправление-диск ]]; then
        build_cycle_image двойной-отказ -DFUMA_EXPECT_SLOT_REFUSAL
    fi
    if [[ $expected == разность-диск ]]; then
        selected="$output/$expected.raw"
        cp "$output/выбор-диск.raw" "$selected"
        cp "$selected" "$output/expected-sub.raw"
        dd if="$output/sub.page" of="$output/expected-sub.raw" bs=512 seek=128 conv=notrunc 2>/dev/null
        {
            printf SUB1
            gzip -cn < "$output/sub.json" | tail -c4
            gzip -cn < "$output/sub.page" | tail -c8 | head -c4
            printf '\000\000\000\000'
            dd if="$selected" bs=512 skip=3 count=1 2>/dev/null | head -c16
            dd if=/dev/zero bs=479 count=1 2>/dev/null
            printf '\245'
        } > "$output/sub.record"
        dd if="$output/sub.record" of="$output/expected-sub.raw" bs=512 seek=127 conv=notrunc 2>/dev/null
        build_cycle_image восстановить-разность -DFUMA_NO_REOPTIMIZE
        build_cycle_image улучшить-разность -DFUMA_NO_REOPTIMIZE "-DFUMA_SUB_EVOLVE=\"$optimizer\""
        build_cycle_image отклонить-разность -DFUMA_NO_REOPTIMIZE -DFUMA_EXPECT_REJECTION "-DFUMA_SUB_EVOLVE=\"$output/bad-mask.fuma\""
        build_cycle_image наследовать-разность -DFUMA_NO_REOPTIMIZE -DFUMA_SUB_INHERIT
        for profile in разность-диск восстановить-разность отклонить-разность; do
            "$output/vz" --проверить-arm64 "$output/$profile.Image" "$selected" --запись > "$output/$profile.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$profile.out"
            cmp "$output/expected-sub.raw" "$selected"
        done
        inherited="$output/inherited.raw"
        cp "$selected" "$inherited"
        # Повтор того же образа, затем контроль с ошибочным и отсутствующим оптимизатором.
        build_cycle_image проверить-наследование -DFUMA_NO_REOPTIMIZE "-DFUMA_SUB_EVOLVE=\"$output/bad-mask.fuma\""
        boot=0
        for profile in улучшить-разность улучшить-разность проверить-наследование наследовать-разность; do
            boot=$((boot+1))
            "$output/vz" --проверить-arm64 "$output/$profile.Image" "$inherited" --запись > "$output/sub-boot-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/sub-boot-$boot.out"
            if ((boot == 1)); then
                dd if="$inherited" bs=512 skip=144 count=8 2>/dev/null | tr -d '\000' > "$output/inherited.json"
                test -s "$output/inherited.json"
                cp "$output/inherited.json" "$output/child.page"
                truncate -s 4096 "$output/child.page"
                cp "$selected" "$output/after-publish.raw"
                dd if="$output/child.page" of="$output/after-publish.raw" bs=512 seek=144 conv=notrunc 2>/dev/null
                cp "$output/after-publish.raw" "$output/child-partial.raw"
                {
                    printf SUB2
                    gzip -cn < "$output/inherited.json" | tail -c4
                    gzip -cn < "$output/child.page" | tail -c8 | head -c4
                    head -c32 "$output/sub.record" | tail -c20
                    head -c12 "$output/sub.record" | tail -c8
                    dd if=/dev/zero bs=471 count=1 2>/dev/null
                    printf '\245'
                } | dd of="$output/after-publish.raw" bs=512 seek=143 conv=notrunc 2>/dev/null
            fi
            cmp "$output/after-publish.raw" "$inherited"
        done
        "$output/vz" --проверить-arm64 "$output/улучшить-разность.Image" "$output/child-partial.raw" --запись > "$output/child-resume.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/child-resume.out"
        cmp "$inherited" "$output/child-partial.raw"
        build_cycle_image цикл-разности "-DFUMA_SUB_EVOLVE=\"$optimizer\""
        chain="$output/sub-chain.raw"
        cp "$output/выбор-диск.raw" "$chain"
        boot=0
        for reference in "$selected" "$inherited" "$inherited"; do
            boot=$((boot+1))
            "$output/vz" --проверить-arm64 "$output/цикл-разности.Image" "$chain" --запись > "$output/chain-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/chain-$boot.out"
            cmp "$reference" "$chain"
        done
        build_cycle_image обрыв-разности -DFUMA_BREAK_AFTER_DATA
        partial="$output/sub-partial.raw"
        cp "$output/выбор-диск.raw" "$partial"
        "$output/vz" --проверить-arm64 "$output/обрыв-разности.Image" "$partial" --запись > "$output/sub-break.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/sub-break.out"
        cp "$output/выбор-диск.raw" "$output/legacy-sub.raw"
        dd if="$output/sub.page" of="$output/legacy-sub.raw" bs=512 seek=128 conv=notrunc 2>/dev/null
        cmp "$partial" "$output/legacy-sub.raw"
        for cut in 1 511 512 513 "$sub_size" 4096 4097 4127 4607; do
            cp "$output/выбор-диск.raw" "$partial"
            head -c "$((cut<4096 ? cut : 4096))" "$output/sub.page" | dd of="$partial" bs=512 seek=128 conv=notrunc 2>/dev/null
            if ((cut>4096)); then
                head -c "$((cut-4096))" "$output/sub.record" | dd of="$partial" bs=512 seek=127 conv=notrunc 2>/dev/null
            fi
            "$output/vz" --проверить-arm64 "$output/$expected.Image" "$partial" --запись > "$output/sub-resume.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/sub-resume.out"
            cmp "$selected" "$partial"
        done
        size_rule="$definition/допуск-сокращения.fuma"
        compile_graph admission "$size_rule"
        printf '%s\n' '[2,3]' '[3,3]' '[4,3]' '[0,3]' '[1,3]' '[2,4097]' '[4095,4096]' |
            "$output/admission/граф" "$size_rule" графы | cmp - <(printf '1\n2\n29\n29\n29\n29\n1\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/admission.fuma" "$size_rule"
        extra+=("-DFUMA_SUB_ADMISSION=\"$output/admission.fuma\"")
        extra+=("-DFUMA_SUB_FIX=\"$subfix\"" "-DFUMA_SUB_REPAIR=\"$subrepair\"")
        build_cycle_image развитие "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$substep\""
        extended="$output/extended.raw"
        cp "$inherited" "$extended"
        cp "$output/inherited.json" "$output/next-sub.json"
        previous=143
        cp "$output/выбор-диск.raw" "$chain"
        for reference in "$selected" "$inherited"; do
            "$output/vz" --проверить-arm64 "$output/развитие.Image" "$chain" --запись > "$output/start-step.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/start-step.out"
            cmp "$reference" "$chain"
        done
        compile_graph sub-step "$definition/сократить-вычитание.fuma"
        step_sub() {
            "$output/sub-step/граф" "$definition/сократить-вычитание.fuma" граф
        }
        # Проверяем сохранение обеих форм ADD по каноническому выводу графа.
        step_sub < "$graph" > "$output/unchanged-add.json"
        grep -Fq '["если",["переменная","слева"],2,1]' "$output/unchanged-add.json"
        for generation in 3 4; do
            sector=$((previous+16))
            step_sub < "$output/next-sub.json" > "$output/shorter.json"
            cp "$output/shorter.json" "$output/sub-$generation.json"
            test "$(wc -c < "$output/shorter.json")" -lt "$(wc -c < "$output/next-sub.json")"
            mv "$output/shorter.json" "$output/next-sub.json"
            cp "$output/next-sub.json" "$output/next.page"
            truncate -s 4096 "$output/next.page"
            {
                printf SUBN
                gzip -cn < "$output/next-sub.json" | tail -c4
                gzip -cn < "$output/next.page" | tail -c8 | head -c4
                printf "\\$(printf '%03o' "$(((sector-111)/16))")\000\000\000"
                dd if="$extended" bs=512 skip=3 count=1 2>/dev/null | head -c16
                dd if="$extended" bs=512 skip="$previous" count=1 2>/dev/null | head -c12 | tail -c8
                dd if=/dev/zero bs=471 count=1 2>/dev/null
                printf '\245'
                cat "$output/next.page"
            } | dd of="$extended" bs=512 seek="$sector" conv=notrunc 2>/dev/null
            previous=$sector
            "$output/vz" --проверить-arm64 "$output/развитие.Image" "$chain" --запись > "$output/step-$generation.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/step-$generation.out"
            cmp "$extended" "$chain"
        done
        sed 's/"результат":\["переменная","результат"\]/"результат":["переменная","слева"]/' "$output/sub-3.json" > "$output/live.json"
        if cmp -s "$output/live.json" "$output/sub-3.json"; then exit 1; fi
        step_sub < "$output/live.json" | cmp - "$output/live.json"
        # Дополнительная зависимость глубоко в выражении удерживает узел.
        sed 's/\["переменная","форма"\]/["если",["переменная","слева"],["переменная","форма"],["ложь"]]/' "$output/sub-3.json" > "$output/nested.json"
        if cmp -s "$output/nested.json" "$output/sub-3.json"; then exit 1; fi
        step_sub < "$output/nested.json" | cmp - "$output/nested.json"
        # Переименование независимого узла не мешает удалению.
        for variant in sub-3 sub-4; do
            sed 's/"верх"/"частное"/g' "$output/$variant.json" > "$output/renamed-$variant.json"
        done
        step_sub < "$output/renamed-sub-3.json" | cmp - "$output/renamed-sub-4.json"
        # Оставляем четыре узла формы SUB и добавляем независимые до предела графа.
        for variant in sub-3 sub-4; do
            sed 's/"имя":"форма"},.*$/"имя":"форма"}],"результат":["переменная","форма"],"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей"}/' "$output/$variant.json" > "$output/base-$variant.json"
            if cmp -s "$output/base-$variant.json" "$output/$variant.json"; then exit 1; fi
        done
        prefix=''
        for ((n=0; n<=60; n++)); do
            for variant in sub-3 sub-4; do
                sed 's/^\({"переменные":\[\)/\1'"$prefix"'/' "$output/base-$variant.json" > "$output/long-$variant.json"
            done
            step_sub < "$output/long-sub-3.json" | cmp - "$output/long-sub-4.json"
            prefix="$prefix{\"значение\":$n,\"имя\":\"p$n\"},"
        done
        # Дополнительная ссылка на аргумент запрещает специализацию.
        sed 's/],"результат":\["переменная","результат"\]/,{"значение":["сложить",1,["переменная","аргумент"]],"имя":"ещё"}],"результат":["переменная","результат"]/' "$output/inherited.json" > "$output/dependent.json"
        if cmp -s "$output/inherited.json" "$output/dependent.json"; then exit 1; fi
        step_sub < "$output/dependent.json" | cmp - "$output/dependent.json"
        sed 's/],"результат":\["переменная","результат"\]/,{"значение":["переменная","ещё"],"имя":"q"}],"результат":["переменная","результат"]/' "$output/dependent.json" > "$output/indirect.json"
        if cmp -s "$output/dependent.json" "$output/indirect.json"; then exit 1; fi
        step_sub < "$output/indirect.json" | cmp - "$output/indirect.json"
        sed 's/"аргумент"\]\],"имя":"ещё"/"проба-аргумент"]],"имя":"ещё"/' "$output/dependent.json" > "$output/undefined.json"
        if cmp -s "$output/dependent.json" "$output/undefined.json"; then exit 1; fi
        step_sub < "$output/undefined.json" | cmp - "$output/undefined.json"
        sed 's/^\({"переменные":\[\)/\1{"значение":7,"имя":"проба-x"},/' "$output/inherited.json" > "$output/collision.json"
        if cmp -s "$output/inherited.json" "$output/collision.json"; then exit 1; fi
        step_sub < "$output/collision.json" | cmp - "$output/collision.json"
        prefix=''
        for ((n=1; n<=54; n++)); do
            value=1
            if ((n > 1)); then value='["сложить",1,["переменная","p'"$((n-1))"'"]]'; fi
            prefix="$prefix{\"значение\":$value,\"имя\":\"p$n\"},"
            for variant in inherited sub-3; do
                sed 's/^\({"переменные":\[\)/\1'"$prefix"'/' "$output/$variant.json" > "$output/extra-$variant.json"
            done
            step_sub < "$output/extra-inherited.json" | cmp - "$output/extra-sub-3.json"
            if ((n == 1)); then
                extra_disk="$output/extra.raw"
                cp "$inherited" "$extra_disk"
                cp "$output/extra-inherited.json" "$output/extra.page"
                truncate -s 4096 "$output/extra.page"
                dd if="$output/extra.page" of="$extra_disk" bs=512 seek=144 conv=notrunc 2>/dev/null
                {
                    gzip -cn < "$output/extra-inherited.json" | tail -c4
                    gzip -cn < "$output/extra.page" | tail -c8 | head -c4
                } | dd of="$extra_disk" bs=1 seek=$((143*512+4)) conv=notrunc 2>/dev/null
                cp "$extra_disk" "$output/extra-before.raw"
                "$output/vz" --проверить-arm64 "$output/развитие.Image" "$extra_disk" --запись > "$output/extra.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/extra.out"
                dd if="$extra_disk" bs=512 count=159 2>/dev/null | cmp - <(dd if="$output/extra-before.raw" bs=512 count=159 2>/dev/null)
                dd if="$extra_disk" bs=512 skip=160 count=8 2>/dev/null | tr -d '\000' | cmp - "$output/extra-sub-3.json"
            fi
        done
        # Независимую область записи переносим перед x.
        for variant in inherited sub-3 sub-4; do
            sed -E 's/^(\{"переменные":\[)(.*)(\{"значение":\["область-записи",0,8\],"имя":"код"\},)/\1\3\2/' "$output/$variant.json" > "$output/moved-$variant.json"
            if cmp -s "$output/moved-$variant.json" "$output/$variant.json"; then exit 1; fi
        done
        step_sub < "$output/moved-inherited.json" | cmp - "$output/moved-sub-3.json"
        step_sub < "$output/moved-sub-3.json" | cmp - "$output/moved-sub-4.json"
        "$output/vz" --проверить-arm64 "$output/развитие.Image" "$chain" --запись > "$output/stable.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/stable.out"
        cmp "$extended" "$chain"
        "$output/vz" --проверить-arm64 "$output/цикл-разности.Image" "$chain" --запись > "$output/chain-4.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/chain-4.out"
        cmp "$extended" "$chain"
        for generation in 3 4; do
            sector=$((111+16*generation))
            for cut in 1 513 4096 4105 4607; do
                resume="$output/resume-$generation.raw"
                cp "$extended" "$resume"
                dd if=/dev/zero of="$resume" bs=512 seek="$sector" count=9 conv=notrunc 2>/dev/null
                if ((generation == 3)); then
                    dd if=/dev/zero of="$resume" bs=512 seek=175 count=9 conv=notrunc 2>/dev/null
                fi
                offset=$(((sector+1)*512))
                dd if="$extended" of="$resume" bs=1 skip="$offset" seek="$offset" count="$((cut<4096 ? cut : 4096))" conv=notrunc 2>/dev/null
                if ((cut>4096)); then
                    dd if="$extended" of="$resume" bs=1 skip="$((sector*512))" seek="$((sector*512))" count="$((cut-4096))" conv=notrunc 2>/dev/null
                fi
                "$output/vz" --проверить-arm64 "$output/развитие.Image" "$resume" --запись > "$output/resume.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/resume.out"
                head -c "$(((sector+9)*512))" "$extended" | cmp - <(head -c "$(((sector+9)*512))" "$resume")
                if ((generation == 3)); then
                    "$output/vz" --проверить-arm64 "$output/развитие.Image" "$resume" --запись > "$output/continue.out"
                    printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/continue.out"
                fi
                cmp "$extended" "$resume"
            done
        done
        # Ошибка только в ветке специализации. Тот же образ должен продолжить с SUB3.
        sed 's/\["переменная","индекс"\],\["переменная","узел"\]/["переменная","индекс"],["если",["равно",["путь",["переменная","узел"],"имя"],"сумма"],{"имя":"сумма","значение":["массив","дописать-байты",["массив","переменная","код"],0,0,["массив","переменная","поле"],["массив","переменная","верх"],17]},["переменная","узел"]]/' "$substep" > "$output/add-step.fuma"
        if cmp -s "$substep" "$output/add-step.fuma"; then exit 1; fi
        fix="$definition/исправить-шаг-вычитания.fuma"
        compile_graph fix-step "$fix"
        fix_step() { "$output/fix-step/граф" "$fix" граф < "$1"; }
        fix_step "$output/add-step.fuma" > "$output/fixed-step.fuma"
        fix_step "$substep" > "$output/canonical-step.fuma"
        cmp "$output/fixed-step.fuma" "$output/canonical-step.fuma"
        fix_step "$output/fixed-step.fuma" | cmp - "$output/fixed-step.fuma"
        wrap_graph fixed-step
        for variant in moved extra; do
            "$output/swift-fixed-step/граф" "$output/operator-fixed-step.fuma" граф < "$output/$variant-inherited.json" | cmp - "$output/$variant-sub-3.json"
        done
        build_cycle_image ремонт-шага "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$output/add-step.fuma\""
        cp "$inherited" "$output/repair-step.raw"
        "$output/vz" --проверить-arm64 "$output/ремонт-шага.Image" "$output/repair-step.raw" --запись > "$output/repair-step.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/repair-step.out"
        # Две группы по семь секторов и два сектора перед заголовком.
        write_step_reference() {
            local program=$1 target=$2 slot rest
            cp "$program" "$output/step.page"
            truncate -s 8192 "$output/step.page"
            for slot in 152:0:7 168:7:7 184:14:2; do
                rest=${slot#*:}
                dd if="$output/step.page" of="$target" bs=512 seek="${slot%%:*}" skip="${rest%%:*}" count="${rest#*:}" conv=notrunc 2>/dev/null
            done
            {
                printf STP1
                gzip -cn < "$program" | tail -c4
                gzip -cn < "$output/step.page" | tail -c8 | head -c4
                dd if="$inherited" bs=1 skip=$((143*512+4)) count=8 2>/dev/null
                dd if=/dev/zero bs=491 count=1 2>/dev/null
                printf '\245'
            } | dd of="$target" bs=512 seek=186 conv=notrunc 2>/dev/null
        }
        cp "$extended" "$output/with-step.raw"
        write_step_reference "$output/fixed-step.fuma" "$output/with-step.raw"
        cp "$output/with-step.raw" "$output/with-step-3.raw"
        dd if=/dev/zero of="$output/with-step-3.raw" bs=512 seek=175 count=9 conv=notrunc 2>/dev/null
        cmp "$output/with-step-3.raw" "$output/repair-step.raw"
        step_prefix() {
            local remaining=$1 target=$2 sector count base=${3:-152} source=${4:-"$output/with-step.raw"}
            if ((base == 152)); then cp "$inherited" "$target"; fi
            for sector in "$base" "$((base+16))" "$((base+32))"; do
                count=3584
                if ((sector == base+32)); then count=1536; fi
                if ((remaining < count)); then count=$remaining; fi
                dd if="$source" of="$target" bs=1 skip=$((sector*512)) seek=$((sector*512)) count="$count" conv=notrunc 2>/dev/null
                remaining=$((remaining-count))
                if ((remaining == 0)); then break; fi
            done
        }
        for cut in 1 512 3584 3585 7168 7200 8192 8193 8205 8703 8704; do
            step_prefix "$cut" "$output/torn-step.raw"
            "$output/vz" --проверить-arm64 "$output/ремонт-шага.Image" "$output/torn-step.raw" --запись > "$output/torn-step.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/torn-step.out"
            cmp "$output/with-step-3.raw" "$output/torn-step.raw"
        done
        cp "$output/repair-step.raw" "$output/reboot-step.raw"
        "$output/vz" --проверить-arm64 "$output/ремонт-шага.Image" "$output/reboot-step.raw" --запись > "$output/reboot-step.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/reboot-step.out"
        cmp "$output/with-step.raw" "$output/reboot-step.raw"
        placement="$definition/место-в-пакете.fuma"
        compile_graph placement "$placement"
        printf '%s\n' '[0,1]' '[63,1]' '[511,1]' '[512,1]' '[-1,1]' '[0,0]' '[1,2]' '[0,1,1]' '[511,1,0]' |
            "$output/placement/граф" "$placement" графы | cmp - <(printf '%s\n' 8 512 4096 0 0 0 0 0 0)
        # Для каждого места сверяем свободное и занятое состояния одним запуском.
        for slot in {0..511}; do
            printf '[%d,1]\n[%d,0]\n' "$slot" "$slot"
        done | "$output/placement/граф" "$placement" графы |
            awk 'NF != 1 || $1 != (NR % 2 ? (NR + 1) * 4 : 0) {exit 1} END {if (NR != 1024) exit 1}'
        plutil -extract шаги.0.аргументы.граф json -o "$output/placement.fuma" "$placement"
        continuation_rule="$definition/сверить-продолжение.fuma"
        compile_graph continuation "$continuation_rule"
        {
            printf '[%s,%s]\n' "$(cat "$output/sub-4.json")" "$(cat "$output/sub-4.json")"
            printf '[%s,%s]\n' "$(cat "$output/sub-4.json")" "$(cat "$output/sub-3.json")"
            printf '[%s,%s]\n' "$(cat "$output/sub-4.json")" "$(sed 's/,81\]/,49]/' "$output/sub-4.json")"
            printf '[{},{}]\n'
        } | "$output/continuation/граф" "$continuation_rule" графы | cmp - <(printf '1\n0\n0\n0\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/continuation.fuma" "$continuation_rule"
        extra+=("-DFUMA_CONTINUATION=\"$output/continuation.fuma\"")
        direct_flags=(-DFUMA_SUB_DIRECT "-DFUMA_SUB_PACKED=\"$output/placement.fuma\"")
        direct_volumes='[12288,12288,12288,12288,528,11760]'
        auto_flags=("${direct_flags[@]}")
        check_auto_report() {
            if (( ${#diagnostic[@]} )); then
                check_memory_report "$1" "$direct_volumes"
            else
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$1"
            fi
        }
        build_cycle_image шаг-с-диска "${direct_flags[@]}" -DFUMA_SUB_EVOLVE -DFUMA_SUB_STEP -DFUMA_SUB_DISK_ONLY
        "$output/vz" --проверить-arm64 "$output/шаг-с-диска.Image" "$output/repair-step.raw" --запись > "$output/read-step.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/read-step.out"
        cmp "$output/with-step.raw" "$output/repair-step.raw"
        if (( ${#diagnostic[@]} )); then
            build_cycle_image измерение -DFUMA_SUB_IO "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$output/add-step.fuma\""
            # К базовому профилю добавляется чтение расширения на каждый вход в цикл.
            with_extension() {
                local runs=$1
                shift
                printf '%d %d %d %d %d\n' "$(($1+runs))" "$2" "$3" "$(($4+runs*8*extension_pages))" "$5"
            }
            check_io() {
                local expected_counts=$1 expected_disk=$2 report="$output/$stage.io"
                local image=${3:-измерение} disk=${4:-profile}
                "$output/vz" --проверить-arm64 "$output/$image.Image" "$output/$disk.raw" --запись > "$report"
                printf FUMIO1 | cmp - <(head -c 6 "$report")
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - <(tail -c +17 "$report")
                # Чтения, записи, FLUSH, прочитанные и записанные секторы.
                with_extension 1 $expected_counts | cmp - <(od -An -tu2 -j6 -N10 "$report" | awk 'NF {$1=$1;print}')
                cmp "$expected_disk" "$output/$disk.raw"
            }
            cp "$inherited" "$output/profile.raw"
            stage=repair; check_io '5 6 6 178 26' "$output/with-step-3.raw"
            stage=reload; check_io '6 2 2 187 9' "$output/with-step.raw"
            stage=stable; check_io '7 0 0 196 0' "$output/with-step.raw"
            for cut in 1 3584 7168 8192; do
                step_prefix "$cut" "$output/profile.raw"
                stage="resume-$cut"
                case "$cut" in
                    1) counts='5 6 6 178 26' ;;
                    3584) counts='5 5 5 178 19' ;;
                    7168) counts='5 4 4 178 12' ;;
                    8192) counts='5 3 3 178 10' ;;
                esac
                check_io "$counts" "$output/with-step-3.raw"
            done
            memory_graph="$definition/измерить-память-выпуска.fuma"
            compile_graph memory-profile "$memory_graph"
            measure_memory() { "$output/memory-profile/граф" "$memory_graph" граф; }
            printf '[5,4,3,2,16]\n' | measure_memory | cmp - <(printf '[20480,16384,12288,8192,16,8176]')
            check_memory_report() {
                local report="$1" volumes="$2"
                printf FUMEM1 | cmp - <(head -c 6 "$report")
                od -An -tu2 -j6 -N10 "$report" | awk 'NF {printf "[%d,%d,%d,%d,%d]\n",$1,$2,$3,$4,$5}' |
                    measure_memory | cmp - <(printf '%s' "$volumes")
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - <(tail -c +17 "$report")
            }
            auto_flags+=(-DFUMA_SUB_IO -DFUMA_SUB_MEMORY)
            for layout in pages packed direct; do
                packing=()
                volumes='[270336,270336,270336,270336,528,269808]'
                if [[ $layout != pages ]]; then
                    packing=("-DFUMA_SUB_PACKED=\"$output/placement.fuma\"")
                    volumes='[4096,4096,4096,4096,512,3584]'
                    if [[ $layout == direct ]]; then
                        packing+=(-DFUMA_SUB_DIRECT)
                        volumes="$direct_volumes"
                    fi
                fi
                build_cycle_image память-$layout ${packing[@]+"${packing[@]}"} -DFUMA_SUB_IO -DFUMA_SUB_MEMORY "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$output/add-step.fuma\""
                cp "$inherited" "$output/memory.raw"
                for stage in repair reload stable; do
                    report="$output/$layout-$stage.memory"
                    "$output/vz" --проверить-arm64 "$output/память-$layout.Image" "$output/memory.raw" --запись > "$report"
                    check_memory_report "$report" "$volumes"
                    if [[ $stage == repair ]]; then
                        cmp "$output/with-step-3.raw" "$output/memory.raw"
                    else
                        cmp "$output/with-step.raw" "$output/memory.raw"
                    fi
                done
            done
        fi
        # Неизвестный шаг выдаёт ADDS вместо SUB при том же значении аргумента.
        wrong_opcode() {
            printf '{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":'
            sed 's/\[/["массив",/g;s/\["массив",\]/["массив"]/g;s/,81\]/,49]/' "$1"
            printf '}'
        }
        wrong_opcode "$output/inherited.json" > "$output/equal.fuma"
        wrong_opcode "$output/sub-3.json" > "$output/wrong-op.fuma"
        grep -Fq ',49]' "$output/wrong-op.fuma"
        # На операндах 65k для k от 0 до 63 делители 64 и 65 неразличимы.
        sed 's/,49\]/,81]/;s/,64\]/,65]/' "$output/wrong-op.fuma" > "$output/wrong-high.fuma"
        grep -Fq ',65]' "$output/wrong-high.fuma"
        # Ошибка ровно на 2049 невидима и на границах поля.
        # Сокращаем имя, чтобы кандидат с условием был короче родителя.
        sed 's/,65\],"имя":"верх"/,["массив","если",["массив","равно",["массив","переменная","аргумент"],2049],65,64]],"имя":"верх"/;s/"аргумент"/"a"/g' "$output/wrong-high.fuma" > "$output/wrong-inner.fuma"
        grep -Fq ',2049],65,64]' "$output/wrong-inner.fuma"
        sed 's/"a"/"аргумент"/g' "$output/wrong-inner.fuma" > "$output/oversize.fuma"
        # Обе пробы проходят через тот же вызов вычислителя с выходом 4096 байт.
        step_fixture() {
            printf '{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":%s}' "$1"
        }
        step_fixture '["потребовать-диапазон",2,0,1]' > "$output/evaluation.fuma"
        step_fixture '["массив",["переменная","вход"],["переменная","вход"],["переменная","вход"]]' > "$output/capacity.fuma"
        fallback_rule="$definition/выбрать-резерв-шага.fuma"
        compile_graph fallback "$fallback_rule"
        printf '%s\n' '[28,0]' '[31,0]' '[27,0]' '[32,0]' '[29,1]' |
            "$output/fallback/граф" "$fallback_rule" графы | cmp - <(printf '1\n1\n0\n0\n0\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/fallback.fuma" "$fallback_rule"
        check_trial() {
            local fault=$1 code=$2
            build_cycle_image проба-шаг "${direct_flags[@]}" -DFUMA_SUB_EVOLVE -DFUMA_SUB_STEP -DFUMA_SUB_DISK_ONLY \
                "-DFUMA_SUB_TRIAL=\"$output/$fault.fuma\"" "-DFUMA_SUB_RETRY=\"$output/fallback.fuma\"" "-DFUMA_EXPECT_ROLLBACK=$code"
            step_prefix 8704 "$output/trial.raw"
            "$output/vz" --проверить-arm64 "$output/проба-шаг.Image" "$output/trial.raw" --запись > "$output/trial-$fault.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/trial-$fault.out"
            cmp "$output/with-step-3.raw" "$output/trial.raw"
        }
        for fault in evaluation capacity wrong-op wrong-high wrong-inner equal oversize; do
            case "$fault" in
                evaluation) code=30 ;;
                capacity) code=31 ;;
                oversize|equal) code=29 ;;
                *) code=28 ;;
            esac
            build_cycle_image отказ-шага "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$output/$fault.fuma\""
            cp "$inherited" "$output/rejected-step.raw"
            "$output/vz" --проверить-arm64 "$output/отказ-шага.Image" "$output/rejected-step.raw" --запись > "$output/rejected-$fault.out"
            if (( ${#diagnostic[@]} )); then
                printf 'FUMA:CHOICE:0%d\nFUMA:VZ:PSCI:OFF\n' "$code" | cmp - "$output/rejected-$fault.out"
            else
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/rejected-$fault.out"
            fi
            cmp "$inherited" "$output/rejected-step.raw"
            for generation in 3 4; do
                "$output/vz" --проверить-arm64 "$output/развитие.Image" "$output/rejected-step.raw" --запись > "$output/retry.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/retry.out"
            done
            cmp "$extended" "$output/rejected-step.raw"
            # STP1 уже опубликован, а SUB3 ещё нет. Проверяем причину отката внутри гостя.
            check_trial "$fault" "$code"
            build_cycle_image резерв-шага "${auto_flags[@]}" "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$output/$fault.fuma\"" \
                "-DFUMA_SUB_FALLBACK=\"$output/canonical-step.fuma\"" "-DFUMA_SUB_RETRY=\"$output/fallback.fuma\""
            cp "$output/выбор-диск.raw" "$output/auto.raw"
            boot=0
            for reference in "$selected" "$inherited" "$output/with-step-3.raw" "$output/with-step.raw" "$output/with-step.raw"; do
                boot=$((boot + 1))
                report="$output/auto-$fault-$boot.out"
                "$output/vz" --проверить-arm64 "$output/резерв-шага.Image" "$output/auto.raw" --запись > "$report"
                check_auto_report "$report"
                cmp "$reference" "$output/auto.raw"
                if [[ $reference == "$output/with-step-3.raw" ]]; then
                    cp "$output/auto.raw" "$output/disk-only.raw"
                fi
            done
        done
        # Константа верна на SUB2, но повторяет SUB3 вместо выпуска SUB4.
        sed 's/,49\]/,81]/' "$output/wrong-op.fuma" > "$output/constant.fuma"
        check_trial constant 29
        # Без встроенного рабочего шага продолжить можно только с диска.
        "$output/vz" --проверить-arm64 "$output/шаг-с-диска.Image" "$output/disk-only.raw" --запись > "$output/disk-only.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/disk-only.out"
        cmp "$output/with-step.raw" "$output/disk-only.raw"
        for cut in 1 3584 7168 8192 8703 8704; do
            step_prefix "$cut" "$output/torn-fallback.raw"
            "$output/vz" --проверить-arm64 "$output/резерв-шага.Image" "$output/torn-fallback.raw" --запись > "$output/torn-fallback.out"
            check_auto_report "$output/torn-fallback.out"
            cmp "$output/with-step-3.raw" "$output/torn-fallback.raw"
        done
        "$output/vz" --проверить-arm64 "$output/шаг-с-диска.Image" "$output/trial.raw" --запись > "$output/after-trial.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/after-trial.out"
        cmp "$output/with-step.raw" "$output/trial.raw"
        # Гость получает правило преобразования. Эталон вычисляем отдельно на хосте.
        inline="$definition/встроить-условие-шага.fuma"
        compile_graph inline "$inline"
        plutil -extract шаги.0.аргументы.граф json -o "$output/inline.fuma" "$inline"
        "$output/inline/граф" "$inline" граф < "$output/canonical-step.fuma" > "$output/short.fuma"
        "$output/inline/граф" "$inline" граф < "$output/short.fuma" | cmp - "$output/short.fuma"
        sed -E 's/("имя":"отдельно"\},)(.*"имя":"замена"\}),(.*"имя":"удаление"\})/\1\3,\2/' "$output/canonical-step.fuma" > "$output/reordered.fuma"
        if cmp -s "$output/reordered.fuma" "$output/canonical-step.fuma"; then exit 1; fi
        sed 's/"имя":"замена"/"имя":"удаление"/' "$output/canonical-step.fuma" > "$output/duplicate-step.fuma"
        "$output/inline/граф" "$inline" граф < "$output/duplicate-step.fuma" | cmp - "$output/duplicate-step.fuma"
        sed 's/"имя":"допуск"},/"имя":"допуск"},{"значение":["переменная","удаление"],"имя":"копия"},/' "$output/canonical-step.fuma" > "$output/shared.fuma"
        sed 's/"имя":"допуск"},/"имя":"допуск"},{"значение":["отобразить",["массив",0],"элемент",["переменная","удаление"]],"имя":"копия"},/' "$output/canonical-step.fuma" > "$output/nested.fuma"
        sed 's/"имя":"допуск"},/"имя":"допуск"},{"значение":["истина"],"имя":"флаг"},{"значение":["если",["переменная","флаг"],["истина"],["переменная","допуск"]],"имя":"второй"},/' "$output/canonical-step.fuma" > "$output/ambiguous.fuma"
        for variant in shared nested ambiguous; do
            if cmp -s "$output/$variant.fuma" "$output/canonical-step.fuma"; then exit 1; fi
            "$output/inline/граф" "$inline" граф < "$output/$variant.fuma" | cmp - "$output/$variant.fuma"
        done
        wrap_graph short
        for variant in moved extra; do
            "$output/swift-short/граф" "$output/operator-short.fuma" граф < "$output/$variant-inherited.json" | cmp - "$output/$variant-sub-3.json"
        done
        [[ $(wc -c < "$output/short.fuma") -lt $(wc -c < "$output/canonical-step.fuma") ]]
        transform_flags=("${direct_flags[@]}" -DFUMA_SUB_EVOLVE -DFUMA_SUB_STEP -DFUMA_SUB_DISK_ONLY "-DFUMA_SUB_TRANSFORM=\"$output/inline.fuma\"" "-DFUMA_SUB_RETRY=\"$output/fallback.fuma\"")
        build_cycle_image замена-шага "${transform_flags[@]}"
        build_cycle_image общая-ссылка "${transform_flags[@]}" -DFUMA_EXPECT_ROLLBACK=29
        for variant in shared nested ambiguous; do
            cp "$inherited" "$output/$variant.raw"
            write_step_reference "$output/$variant.fuma" "$output/$variant.raw"
            cp "$output/with-step-3.raw" "$output/$variant-reference.raw"
            write_step_reference "$output/$variant.fuma" "$output/$variant-reference.raw"
            "$output/vz" --проверить-arm64 "$output/общая-ссылка.Image" "$output/$variant.raw" --запись > "$output/$variant.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$variant.out"
            cmp "$output/$variant-reference.raw" "$output/$variant.raw"
        done
        step_prefix 8704 "$output/upgrade.raw"
        cp "$output/upgrade.raw" "$output/occupied-step.raw"
        printf X | dd of="$output/occupied-step.raw" bs=1 seek=$((216*512+7)) conv=notrunc 2>/dev/null
        write_upgrade_reference() {
            local program=$1 target=$2 slot rest
            cp "$program" "$output/short.page"
            truncate -s 8192 "$output/short.page"
            for slot in 200:0:7 216:7:7 232:14:2; do
                rest=${slot#*:}
                dd if="$output/short.page" of="$target" bs=512 seek="${slot%%:*}" skip="${rest%%:*}" count="${rest#*:}" conv=notrunc 2>/dev/null
            done
            {
                printf STP2
                gzip -cn < "$program" | tail -c4
                gzip -cn < "$output/short.page" | tail -c8 | head -c4
                dd if="$target" bs=1 skip=$((186*512+12)) count=8 2>/dev/null
                dd if="$target" bs=1 skip=$((186*512+8)) count=4 2>/dev/null
                dd if=/dev/zero bs=487 count=1 2>/dev/null
                printf '\245'
            } | dd of="$target" bs=512 seek=234 conv=notrunc 2>/dev/null
        }
        cp "$output/with-step-3.raw" "$output/upgrade-reference.raw"
        write_upgrade_reference "$output/short.fuma" "$output/upgrade-reference.raw"
        # TRF1 хранит граф и длину под одной контрольной суммой.
        build_cycle_image правило-с-диска "${transform_flags[@]}" -DFUMA_TRANSFORM_PAGE
        if LC_ALL=C grep -aFq -f "$output/inline.fuma" "$output/правило-с-диска.Image"; then exit 1; fi
        write_transform_page() {
            local disk=$1 page=$2
            dd if="$page" of="$disk" bs=512 seek="${3:-1024}" count=7 conv=notrunc 2>/dev/null
            dd if="$page" of="$disk" bs=512 skip=7 seek=$((${3:-1024}+8)) count=2 conv=notrunc 2>/dev/null
        }
        make_transform_page() {
            local graph_file=$1 page=$2
            [[ $(wc -c < "$graph_file") -le 4096 ]]
            cp "$graph_file" "$page"
            truncate -s 4096 "$page"
            printf "%s" "${3:-TRF1}" >> "$page"
            gzip -cn < "$graph_file" | tail -c4 >> "$page"
            gzip -cn < "$page" > "$output/transform.gz"
            tail -c8 "$output/transform.gz" | head -c4 >> "$page"
            truncate -s 4608 "$page"
        }
        step_fixture '["переменная","вход"]' > "$output/identity.fuma"
        make_transform_page "$output/inline.fuma" "$output/transform.page"
        make_transform_page "$output/identity.fuma" "$output/identity.page"
        for state in absent damaged identity valid; do
            disk="$output/transform-$state.raw"
            expected_disk="$output/transform-$state-reference.raw"
            cp "$output/upgrade.raw" "$disk"
            if [[ $state == valid ]]; then
                cp "$output/upgrade-reference.raw" "$expected_disk"
            else
                cp "$output/with-step-3.raw" "$expected_disk"
            fi
            if [[ $state != absent ]]; then
                page="$output/transform.page"
                if [[ $state == identity ]]; then page="$output/identity.page"; fi
                cp "$page" "$output/test-transform.page"
                if [[ $state == damaged ]]; then
                    printf X | dd of="$output/test-transform.page" bs=1 seek=4095 conv=notrunc 2>/dev/null
                fi
                write_transform_page "$disk" "$output/test-transform.page"
                write_transform_page "$expected_disk" "$output/test-transform.page"
            fi
            "$output/vz" --проверить-arm64 "$output/правило-с-диска.Image" "$disk" --запись > "$output/transform-$state.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/transform-$state.out"
            cmp "$disk" "$expected_disk"
        done
        check_step_restart() {
            local name=$1 image_name=$2 restart="$output/restart-$1"
            cp "$output/$name.raw" "$restart.raw"
            cp "$output/$name-reference.raw" "$restart-reference.raw"
            dd if="$output/with-step.raw" of="$restart-reference.raw" bs=512 seek=175 skip=175 count=9 conv=notrunc 2>/dev/null
            "$output/vz" --проверить-arm64 "$output/$image_name.Image" "$restart.raw" --запись > "$restart.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$restart.out"
            cmp "$restart-reference.raw" "$restart.raw"
        }
        check_step_restart transform-valid правило-с-диска
        # В исходном правиле проверка единственности сама допускает подстановку.
        sed 's/кандидаты/пробы/g;s/кандидат/тест/g;s/условие/индекс/g;s/правила/узлы/g;s/маска/биты/g;s/}],"результат":\["если",\["равно",\["сумма",\["переменная","биты"\]\],1\],/},{"имя":"н","значение":["ложь"]},{"имя":"у","значение":["равно",["сумма",["переменная","биты"]],1]},{"имя":"д","значение":["если",["переменная","у"],["истина"],["переменная","н"]]}],"результат":["если",["переменная","д"],/' "$output/inline.fuma" > "$output/self.fuma"
        wrap_graph self
        "$output/swift-self/граф" "$output/operator-self.fuma" граф < "$output/self.fuma" > "$output/self-next.fuma"
        [[ $(wc -c < "$output/self-next.fuma") -lt $(wc -c < "$output/self.fuma") ]]
        wrap_graph self-next
        "$output/swift-self-next/граф" "$output/operator-self-next.fuma" граф < "$output/canonical-step.fuma" | cmp - "$output/short.fuma"
        build_cycle_image самоприменение "${transform_flags[@]}" -DFUMA_TRANSFORM_PAGE -DFUMA_SELF_TRANSFORM
        make_transform_page "$output/self.fuma" "$output/seed.page"
        make_transform_page "$output/self-next.fuma" "$output/next-rule.page" TRF2
        step_prefix 8704 "$output/self.raw"
        write_transform_page "$output/self.raw" "$output/seed.page"
        cp "$output/upgrade-reference.raw" "$output/self-reference.raw"
        write_transform_page "$output/self-reference.raw" "$output/seed.page"
        write_transform_page "$output/self-reference.raw" "$output/next-rule.page" 1040
        "$output/vz" --проверить-arm64 "$output/самоприменение.Image" "$output/self.raw" --запись > "$output/self.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/self.out"
        cmp "$output/self-reference.raw" "$output/self.raw"
        check_step_restart self самоприменение
        step_prefix 8704 "$output/self-busy.raw"
        cp "$output/with-step-3.raw" "$output/self-busy-reference.raw"
        for target in "$output/self-busy.raw" "$output/self-busy-reference.raw"; do
            write_transform_page "$target" "$output/seed.page"
            printf X | dd of="$target" bs=1 seek=$((1049*512+511)) conv=notrunc 2>/dev/null
        done
        "$output/vz" --проверить-arm64 "$output/самоприменение.Image" "$output/self-busy.raw" --запись > "$output/self-busy.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/self-busy.out"
        cmp "$output/self-busy-reference.raw" "$output/self-busy.raw"
        branch_rule="$definition/ветка-правила.fuma"
        compile_graph branch-policy "$branch_rule"
        printf '%s\n' '[0,0]' '[0,1]' '[1,0]' '[1,1]' | "$output/branch-policy/граф" "$branch_rule" графы | cmp - <(printf '0\n0\n0\n512\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/branch.fuma" "$branch_rule"
        fold="$definition/встроить-поле-графа.fuma"
        compile_graph fold "$fold"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fold.fuma" "$fold"
        sed 's/{"значение":\(\["если",\["переменная","допуск"\].*\]\),"имя":"шаг"},{"значение":{"переменные":\["переменная","шаг"\]/{"значение":{"переменные":\1/' "$output/short.fuma" > "$output/folded.fuma"
        [[ $(wc -c < "$output/folded.fuma") -lt $(wc -c < "$output/short.fuma") ]]
        for input in short folded; do
            "$output/fold/граф" "$fold" граф < "$output/$input.fuma" | cmp - "$output/folded.fuma"
        done
        # Второе использование удаляемого имени делает подстановку недопустимой.
        sed 's/"переменная","проба"/"переменная","шаг"/g' "$output/short.fuma" > "$output/shared-field.fuma"
        if cmp -s "$output/short.fuma" "$output/shared-field.fuma"; then exit 1; fi
        "$output/fold/граф" "$fold" граф < "$output/shared-field.fuma" | cmp - "$output/shared-field.fuma"
        sed 's/"шаг"/"иной"/g' "$output/short.fuma" > "$output/renamed-field.fuma"
        "$output/fold/граф" "$fold" граф < "$output/renamed-field.fuma" | cmp - "$output/folded.fuma"
        wrap_graph folded
        for variant in moved extra; do
            "$output/swift-folded/граф" "$output/operator-folded.fuma" граф < "$output/$variant-inherited.json" | cmp - "$output/$variant-sub-3.json"
        done
        cp "$output/restart-self-reference.raw" "$output/folded-reference.raw"
        write_upgrade_reference "$output/folded.fuma" "$output/folded-reference.raw"
        cost="$definition/отбор-по-операциям.fuma"
        compile_graph cost "$cost"
        printf '%s\n' '[12,11]' '[12,12]' '[12,13]' '[12,0]' | "$output/cost/граф" "$cost" графы | cmp - <(printf '1\n0\n0\n0\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/cost.fuma" "$cost"
        fold_flag="-DFUMA_BRANCH_FOLD=\"$output/fold.fuma\""
        branch_flags=("${transform_flags[@]}" -DFUMA_TRANSFORM_PAGE -DFUMA_SELF_TRANSFORM "-DFUMA_RULE_BRANCH=\"$output/branch.fuma\"")
        build_cycle_image ветка "-DFUMA_BRANCH_COST=\"$output/cost.fuma\"" "$fold_flag" "${branch_flags[@]}"
        step_fixture 0 > "$output/veto.fuma"
        build_cycle_image отказ-отбора "-DFUMA_BRANCH_COST=\"$output/veto.fuma\"" "$fold_flag" "${branch_flags[@]}"
        # Константа совпадает с первым ответом, но повторяет его и на следующем шаге.
        literal_arrays() {
            sed 's/\[/["массив",/g;s/\["массив",\]/["массив"]/g'
        }
        dd if="$output/restart-self-reference.raw" bs=512 skip=160 count=8 2>/dev/null | tr -d '\000' > "$output/first-answer.json"
        step_fixture "$(literal_arrays < "$output/first-answer.json")" > "$output/constant.fuma"
        step_fixture "$(literal_arrays < "$output/constant.fuma")" > "$output/branch-regression.fuma"
        build_cycle_image регрессия "-DFUMA_BRANCH_COST=\"$output/cost.fuma\"" "-DFUMA_BRANCH_FOLD=\"$output/branch-regression.fuma\"" "${branch_flags[@]}"
        step_prefix 8704 "$output/branch.raw"
        write_transform_page "$output/branch.raw" "$output/seed.page"
        cp "$output/self-reference.raw" "$output/branch-reference.raw"
        for phase in parent child next stable; do
            case "$phase" in
                parent|stable) branch_slots=() ;;
                child)
                    branch_slots=(159:9 200:7 216:7 232:3)
                    cp "$output/branch.raw" "$output/branch-regression.raw"
                    cp "$output/branch.raw" "$output/veto.raw"
                    cp "$output/branch-reference.raw" "$output/veto-reference.raw"
                    ;;
                next) branch_slots=(175:9) ;;
            esac
            for slot in ${branch_slots[@]+"${branch_slots[@]}"}; do
                sector=${slot%%:*}
                if [[ "$phase" == child ]]; then
                    dd if="$output/restart-self-reference.raw" of="$output/veto-reference.raw" bs=512 skip="$sector" seek=$((sector+512)) count="${slot#*:}" conv=notrunc 2>/dev/null
                fi
                dd if="$output/folded-reference.raw" of="$output/branch-reference.raw" bs=512 skip="$sector" seek=$((sector+512)) count="${slot#*:}" conv=notrunc 2>/dev/null
            done
            "$output/vz" --проверить-arm64 "$output/ветка.Image" "$output/branch.raw" --запись > "$output/branch-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/branch-$phase.out"
            cmp "$output/branch-reference.raw" "$output/branch.raw"
        done
        # При запрете FUMA даже более короткая программа должна уступить исходной.
        "$output/vz" --проверить-arm64 "$output/отказ-отбора.Image" "$output/veto.raw" --запись > "$output/veto.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/veto.out"
        cmp "$output/veto-reference.raw" "$output/veto.raw"
        "$output/vz" --проверить-arm64 "$output/регрессия.Image" "$output/branch-regression.raw" --запись > "$output/branch-regression.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/branch-regression.out"
        cmp "$output/veto-reference.raw" "$output/branch-regression.raw"
        cp "$output/veto-reference.raw" "$output/resumed-reference.raw"
        dd if="$output/restart-self-reference.raw" of="$output/resumed-reference.raw" bs=512 skip=175 seek=687 count=9 conv=notrunc 2>/dev/null
        "$output/vz" --проверить-arm64 "$output/регрессия.Image" "$output/branch-regression.raw" --запись > "$output/resumed.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/resumed.out"
        cmp "$output/resumed-reference.raw" "$output/branch-regression.raw"
        result_rule="$definition/встроить-результат.fuma"
        compile_graph result-rule "$result_rule"
        plutil -extract шаги.0.аргументы.граф json -o "$output/result-rule.fuma" "$result_rule"
        dd if="$output/branch-reference.raw" bs=512 skip=688 count=8 2>/dev/null | tr -d '\000' > "$output/compiler4.json"
        sed 's/,{"значение":\(\["опубликовать-область",\["переменная","возврат"\]\]\),"имя":"результат"}\],"результат":\["переменная","результат"\]/],"результат":\1/' "$output/compiler4.json" > "$output/compiler5.json"
        if cmp -s "$output/compiler4.json" "$output/compiler5.json"; then exit 1; fi
        for n in 4 5; do
            "$output/result-rule/граф" "$result_rule" граф < "$output/compiler$n.json" | cmp - "$output/compiler5.json"
        done
        route="$definition/сектор-правила.fuma"
        compile_graph route "$route"
        printf '%s\n' '[0,4]' '[0,5]' '[512,3]' '[512,4]' '[512,5]' '[512,6]' '[512,7]' '[513,4]' |
            "$output/route/граф" "$route" графы | cmp - <(printf '0\n0\n0\n1056\n1088\n1034\n0\n0\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/route.fuma" "$route"
        release_flags=("-DFUMA_RESULT_RULE=\"$output/route.fuma\"" "-DFUMA_BRANCH_COST=\"$output/cost.fuma\"" "$fold_flag" "${branch_flags[@]}")
        build_cycle_image выпуск5 "${release_flags[@]}"
        bank="$definition/следующая-область-кода.fuma"
        compile_graph bank "$bank"
        printf '%s\n' '[0,1]' '[0,2]' '[1,2]' '[2,6]' '[4,6]' '[5,6]' '[6,6]' '[-1,6]' |
            "$output/bank/граф" "$bank" графы | cmp - <(printf '0\n1\n0\n3\n5\n0\n0\n0\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/bank.fuma" "$bank"
        "$llvm_bin/clang" -std=c11 -O2 -Wall -Wextra -Werror "$source_dir/проверка-банка-ram-fdt.c" \
            "$source_dir/банк-ram-fdt.c" -o "$output/test-fdt"
        "$output/test-fdt"
        grep -B7 '^            bank_code=.*FUMA_PAGE_BANK_CODE' "$vz_profile" > "$output/frame-bank.sh"
        grep -q 'банк-ram-fdt.c' "$output/frame-bank.sh"
        source "$output/frame-bank.sh"
        advance_flags=("-DFUMA_PROGRAM_SPLIT=\"$output/pageSplit.fuma\"" "-DFUMA_EXTENSION_RULE=\"$output/extensionPlan.fuma\"" "$bank_code" -DFUMA_AUTO_ADVANCE "-DFUMA_BANK_RULE=\"$output/bank.fuma\"" "${release_flags[@]}")
        build_cycle_image автономный "${advance_flags[@]}"
        build_cycle_image сдвиг-кадра -DFUMA_TEST_PROGRAM_MAPPING "${advance_flags[@]}"
        build_cycle_image правила-диска -DFUMA_DISK_POLICIES "${advance_flags[@]}"
        build_cycle_image отказ-банка-программы -DFUMA_TEST_PROGRAM_BANK "${advance_flags[@]}"
        build_cycle_image отказ-кадра -DFUMA_TEST_PAGE_BANK "${advance_flags[@]}"
        build_cycle_image занятая-область -DFUMA_TEST_BANK_OWNER "${advance_flags[@]}"
        build_cycle_image отказ-родителя -DFUMA_TEST_BAD_PARENT -DFUMA_TEST_RESTORED_IMM12 "${advance_flags[@]}"
        build_cycle_image проверка-восстановления -DFUMA_TEST_RESTORED_IMM12 "${advance_flags[@]}"
        build_cycle_image защита-кода -DFUMA_TEST_SEALED_STORE "${advance_flags[@]}"
        result_rule="$definition/принять-результат-выборки.fuma"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fetch-result.raw" "$result_rule"
        fetch_inputs=(-DFUMA_FETCH_FIRST=27 -DFUMA_FETCH_SECOND=39)
        fetch_base=("${fetch_inputs[@]}" -DFUMA_TEST_FETCH_REBUILD "-DFUMA_FETCH_RESULT=\"$output/fetch-result.raw\"")
        build_cycle_image выборка "${fetch_base[@]}" "${advance_flags[@]}"
        # После публикации SUB текущим кандидатом становится граф ADD.
        plutil -extract шаги.0.аргументы.граф json -o "$output/fetch-selector.raw" "$fetch_rule"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fetch-binding.raw" "$definition/связать-страницу-рецепта.fuma"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fetch-slot.raw" "$definition/выбрать-место-в-странице.fuma"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fetch-sector.raw" "$definition/сектор-рецепта.fuma"
        fetch_flags=("-DFUMA_FETCH_SLOT_RULE=\"$output/fetch-slot.raw\"" "-DFUMA_FETCH_BINDING=\"$output/fetch-binding.raw\"" "-DFUMA_CODE_MAPPINGS=\"$output/mappings.raw\"" "${fetch_base[@]}" "-DFUMA_TEST_FETCH_NEXT=\"$graph\"" "-DFUMA_FETCH_SELECTOR=\"$output/fetch-selector.raw\"")
        build_cycle_image история-выборки "${fetch_flags[@]}" "${advance_flags[@]}"
        # Десять секторов за кадром. Каждый профиль запускается в новой VM.
        fetch_sector=$((disk_bytes / 512))
        plutil -extract шаги.0.аргументы.граф json -o "$output/recipe-root.raw" "$definition/проверить-корень-рецепта.fuma"
        recipe_flags=("-DFUMA_RECIPE_ROOT=\"$output/recipe-root.raw\"" "-DFUMA_FETCH_SECTOR=\"$output/fetch-sector.raw\"" "${fetch_flags[@]}")
        for mode in SAVE LOAD; do
            build_cycle_image "рецепт-$mode" "-DFUMA_FETCH_$mode" "${recipe_flags[@]}" "${advance_flags[@]}"
        done
        if (( ${#diagnostic[@]} )); then
            for mapping in ALIAS BLOCK; do
                for access in READONLY WRITE; do
                    access_flags=()
                    if [[ $access == READONLY ]]; then access_flags=(-DFUMA_TEST_FETCH_READONLY); fi
                    build_cycle_image "рецепт-$mapping-$access" ${access_flags[@]+"${access_flags[@]}"} -DFUMA_FETCH_LOAD "-DFUMA_TEST_FETCH_$mapping" "${recipe_flags[@]}" "${advance_flags[@]}"
                done
            done
            for call in FIRST SECOND; do
                if [[ $call == FIRST ]]; then value=28; else value=40; fi
                build_cycle_image "рецепт-$call" -DFUMA_FETCH_LOAD "${recipe_flags[@]}" "-UFUMA_FETCH_$call" "-DFUMA_FETCH_$call=$value" "${advance_flags[@]}"
            done
            plutil -replace результат -integer 0 -o "$output/no-binding.raw" "$output/fetch-binding.raw"
            build_cycle_image рецепт-BIND -DFUMA_FETCH_LOAD "${recipe_flags[@]}" -UFUMA_FETCH_BINDING "-DFUMA_FETCH_BINDING=\"$output/no-binding.raw\"" "${advance_flags[@]}"
            plutil -replace результат -integer "$((fetch_sector - 1))" -o "$output/sector-overlap.raw" "$output/fetch-sector.raw"
            build_cycle_image рецепт-OVERLAP -DFUMA_FETCH_SAVE "${recipe_flags[@]}" -UFUMA_FETCH_SECTOR "-DFUMA_FETCH_SECTOR=\"$output/sector-overlap.raw\"" "${advance_flags[@]}"
            # Вторая запись пересекает предел на байт. Место 513 выходит за страницу.
            for slot_case in 2:4111 513:8192; do
                slot=${slot_case%:*}
                plutil -replace результат -integer "$slot" -o "$output/slot-$slot.raw" "$output/fetch-slot.raw"
                build_cycle_image "рецепт-slot-$slot" -DFUMA_FETCH_SAVE "-DFUMA_TEST_FETCH_LIMIT=${slot_case#*:}" "${recipe_flags[@]}" -UFUMA_FETCH_SLOT_RULE "-DFUMA_FETCH_SLOT_RULE=\"$output/slot-$slot.raw\"" "${advance_flags[@]}"
            done
            for limit in 4103 4104 4111 6152 8191; do
                build_cycle_image "рецепт-limit-$limit" -DFUMA_FETCH_SAVE "-DFUMA_TEST_FETCH_LIMIT=$limit" "${recipe_flags[@]}" "${advance_flags[@]}"
            done
            build_cycle_image рецепт-SHIFT -DFUMA_FETCH_LOAD -DFUMA_TEST_FETCH_SHIFT "${recipe_flags[@]}" "${advance_flags[@]}"
            build_cycle_image рецепт-LATE -DFUMA_FETCH_LOAD -DFUMA_TEST_FETCH_LATE "${recipe_flags[@]}" "${advance_flags[@]}"
            build_cycle_image рецепт-PXN -DFUMA_FETCH_LOAD -DFUMA_TEST_FETCH_PXN "${recipe_flags[@]}" "${advance_flags[@]}"
            # Правильный машинный код должен получить отказ от изменённого графа.
            sed 's/,22]/,23]/' "$result_rule" > "$output/reject-fetch.fuma"
            plutil -extract шаги.0.аргументы.граф json -o "$output/reject-fetch.raw" "$output/reject-fetch.fuma"
            build_cycle_image отказ-выборки "${fetch_inputs[@]}" -DFUMA_TEST_FETCH_REBUILD "-DFUMA_FETCH_RESULT=\"$output/reject-fetch.raw\"" "${advance_flags[@]}"
            build_cycle_image подмена-выборки "${fetch_base[@]}" -DFUMA_TEST_FETCH_CHANGED "${advance_flags[@]}"
            build_cycle_image без-истории -DFUMA_TEST_FETCH_MISSING "${fetch_flags[@]}" "${advance_flags[@]}"
        fi
        cp "$output/branch.raw" "$output/compiler.raw"
        cp "$output/branch-reference.raw" "$output/compiler-reference.raw"
        make_transform_page "$output/result-rule.fuma" "$output/result.page" TRF3
        for disk in compiler compiler-reference; do
            write_transform_page "$output/$disk.raw" "$output/result.page" 1056
        done
        compiler_reference() {
            local reference_disk=${2:-"$output/compiler-reference.raw"} generation=$1 sector=$((623+16*$1))
            cp "$output/compiler$generation.json" "$output/compiler$generation.page"
            truncate -s 4096 "$output/compiler$generation.page"
            {
                printf SUBN
                gzip -cn < "$output/compiler$generation.json" | tail -c4
                gzip -cn < "$output/compiler$generation.page" | tail -c8 | head -c4
                printf "\\$(printf '%03o' "$generation")\000\000\000"
                dd if="$reference_disk" bs=512 skip=$((sector-16)) count=1 2>/dev/null | head -c32 | tail -c16
                dd if="$reference_disk" bs=512 skip=$((sector-16)) count=1 2>/dev/null | head -c12 | tail -c8
                dd if=/dev/zero bs=471 count=1 2>/dev/null
                printf '\245'
                cat "$output/compiler$generation.page"
            } | dd of="$reference_disk" bs=512 seek="$sector" conv=notrunc 2>/dev/null
        }
        compiler_reference 5
        for boot in publish restart; do
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/compiler.raw" --запись > "$output/compiler-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/compiler-$boot.out"
            cmp "$output/compiler-reference.raw" "$output/compiler.raw"
        done
        dd if="$output/compiler.raw" bs=512 skip=704 count=8 2>/dev/null | tr -d '\000' > "$output/compiler5.fuma"
        wrap_graph compiler5
        for ((operand=0; operand<4096; operand++)); do
            printf '{"переменные":[],"результат":["вычесть",["переменная","вход"],%d],"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей"}\n' "$operand"
        done | "$output/swift-compiler5/граф" "$output/operator-compiler5.fuma" графы > "$output/compiler5.codes"
        for ((operand=0; operand<4096; operand++)); do
            printf '[0,%d,%d,81,192,3,95,214]\n' "$((operand%64*4))" "$((operand/64))"
        done | cmp - "$output/compiler5.codes"
        fusion="$definition/объединить-дописывания.fuma"
        compile_graph fusion "$fusion"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fusion.fuma" "$fusion"
        sed 's/81\],"имя":"сумма"},{"значение":\["дописать-байты",\["переменная","сумма"\],4,192/81,192/' "$output/compiler5.json" > "$output/compiler6.json"
        if cmp -s "$output/compiler5.json" "$output/compiler6.json"; then exit 1; fi
        for n in 5 6; do
            "$output/fusion/граф" "$fusion" граф < "$output/compiler$n.json" | cmp - "$output/compiler6.json"
        done
        sed 's/\],4,192/],5,192/' "$output/compiler5.json" > "$output/gap6.json"
        if cmp -s "$output/gap6.json" "$output/compiler5.json"; then exit 1; fi
        "$output/fusion/граф" "$fusion" граф < "$output/gap6.json" | cmp - "$output/gap6.json"
        make_transform_page "$output/fusion.fuma" "$output/fusion.page" TRF4
        cp "$output/compiler-reference.raw" "$output/sub5-reference.raw"
        for disk in compiler compiler-reference; do
            write_transform_page "$output/$disk.raw" "$output/fusion.page" 1088
        done
        compiler_reference 6
        for boot in publish restart; do
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/compiler.raw" --запись > "$output/compiler6-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/compiler6-$boot.out"
            cmp "$output/compiler-reference.raw" "$output/compiler.raw"
        done
        dd if="$output/compiler.raw" bs=512 skip=720 count=8 2>/dev/null | tr -d '\000' > "$output/compiler6.fuma"
        wrap_graph compiler6
        for ((operand=0; operand<4096; operand++)); do
            printf '{"переменные":[],"результат":["вычесть",["переменная","вход"],%d],"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей"}\n' "$operand"
        done | "$output/swift-compiler6/граф" "$output/operator-compiler6.fuma" графы | cmp - "$output/compiler5.codes"
        mv "$output/sub5-reference.raw" "$output/compiler-reference.raw"
        # Ошибочная версия выдаёт ADDS вместо SUB. После отказа снова исполняем SUB4.
        sed 's/,81\]/,49]/' "$output/compiler5.json" > "$output/compiler5-bad.json"
        if cmp -s "$output/compiler5.json" "$output/compiler5-bad.json"; then exit 1; fi
        step_fixture "$(literal_arrays < "$output/compiler5-bad.json")" > "$output/bad-result-rule.fuma"
        build_cycle_image откат5 -DFUMA_EXPECT_RESULT_ROLLBACK=28 "-DFUMA_RESULT_RULE=\"$output/route.fuma\"" "-DFUMA_BRANCH_COST=\"$output/cost.fuma\"" "$fold_flag" "${branch_flags[@]}"
        sed 's/,81,192/,49,192/' "$output/compiler6.json" > "$output/compiler6-bad.json"
        if cmp -s "$output/compiler6.json" "$output/compiler6-bad.json"; then exit 1; fi
        step_fixture "$(literal_arrays < "$output/compiler6-bad.json")" > "$output/bad-fusion.fuma"
        make_transform_page "$output/bad-fusion.fuma" "$output/bad-fusion.page" TRF4
        cp "$output/compiler-reference.raw" "$output/rollback6.raw"
        write_transform_page "$output/rollback6.raw" "$output/bad-fusion.page" 1088
        cp "$output/rollback6.raw" "$output/rollback6-reference.raw"
        "$output/vz" --проверить-arm64 "$output/откат5.Image" "$output/rollback6.raw" --запись > "$output/rollback6.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/rollback6.out"
        cmp "$output/rollback6-reference.raw" "$output/rollback6.raw"
        cp "$output/branch.raw" "$output/rollback5.raw"
        make_transform_page "$output/bad-result-rule.fuma" "$output/bad-result.page" TRF3
        write_transform_page "$output/rollback5.raw" "$output/bad-result.page" 1056
        cp "$output/rollback5.raw" "$output/rollback5-reference.raw"
        for boot in reject restart; do
            profile=выпуск5
            if [[ "$boot" == restart ]]; then profile=откат5; fi
            "$output/vz" --проверить-arm64 "$output/$profile.Image" "$output/rollback5.raw" --запись > "$output/rollback5-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/rollback5-$boot.out"
            cmp "$output/rollback5-reference.raw" "$output/rollback5.raw"
        done
        # Последнее имя раскрывается самим правилом. Готовой TRF3 на входе нет.
        result_seed() {
            sed 's/}],"результат":\(\["если",\["допустимый-граф-JSON".*\]\)}/},{"имя":"итог","значение":\1}],"результат":["переменная","итог"]}/' "$1"
        }
        result_seed "$output/result-rule.fuma" > "$output/result-seed.fuma"
        wrap_graph result-seed
        "$output/swift-result-seed/граф" "$output/operator-result-seed.fuma" граф < "$output/result-seed.fuma" > "$output/generated-rule.fuma"
        [[ $(wc -c < "$output/generated-rule.fuma") -lt $(wc -c < "$output/result-seed.fuma") ]]
        wrap_graph generated-rule
        "$output/swift-generated-rule/граф" "$output/operator-generated-rule.fuma" граф < "$output/compiler4.json" | cmp - "$output/compiler5.json"
        make_transform_page "$output/result-seed.fuma" "$output/result-seed.page" TRF1
        make_transform_page "$output/generated-rule.fuma" "$output/generated-rule.page" TRF3
        cp "$output/branch.raw" "$output/generate5.raw"
        cp "$output/compiler-reference.raw" "$output/generate5-reference.raw"
        for disk in generate5 generate5-reference; do
            write_transform_page "$output/$disk.raw" "$output/result-seed.page" 1072
        done
        write_transform_page "$output/generate5-reference.raw" "$output/generated-rule.page" 1056
        for boot in generate restart; do
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/generate5.raw" --запись > "$output/generate5-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/generate5-$boot.out"
            cmp "$output/generate5-reference.raw" "$output/generate5.raw"
        done
        # Сохранённая TRF3 строит TRF4 из исходника с дополнительной ссылкой.
        result_seed "$output/fusion.fuma" > "$output/fusion-seed.fuma"
        "$output/swift-generated-rule/граф" "$output/operator-generated-rule.fuma" граф < "$output/fusion-seed.fuma" > "$output/generated-fusion.fuma"
        [[ $(wc -c < "$output/generated-fusion.fuma") -lt $(wc -c < "$output/fusion-seed.fuma") ]]
        make_transform_page "$output/fusion-seed.fuma" "$output/fusion-seed.page" TRF1
        make_transform_page "$output/generated-fusion.fuma" "$output/generated-fusion.page" TRF4
        cp "$output/generate5.raw" "$output/generate6.raw"
        write_transform_page "$output/generate6.raw" "$output/fusion-seed.page" 1104
        cp "$output/generate6.raw" "$output/generate6-reference.raw"
        write_transform_page "$output/generate6-reference.raw" "$output/generated-fusion.page" 1088
        dd if="$output/compiler.raw" of="$output/generate6-reference.raw" bs=512 skip=719 seek=719 count=9 conv=notrunc 2>/dev/null
        for boot in generate restart; do
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/generate6.raw" --запись > "$output/generate6-$boot.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/generate6-$boot.out"
            cmp "$output/generate6-reference.raw" "$output/generate6.raw"
        done
        # После подготовки только гость меняет диск. Эталон накапливает ожидаемые записи.
        grant_frame() {
            local quota=$2 shift_bits
            {
                printf 'BNK516\000\000'
                for shift_bits in 0 8 16 24; do
                    printf "\\$(printf '%03o' "$(((quota >> shift_bits) & 255))")"
                done
            } | dd of="$1" bs=512 seek=2047 conv=notrunc 2>/dev/null
        }
        grant_banks() {
            # Последний сектор вне диапазона полных записей SUB.
            printf 'BNK1%s' "$2" | dd of="$1" bs=512 seek=2047 conv=notrunc 2>/dev/null
        }
        step_prefix 8704 "$output/continuous.raw"
        write_transform_page "$output/continuous.raw" "$output/seed.page"
        write_transform_page "$output/continuous.raw" "$output/result-seed.page" 1072
        write_transform_page "$output/continuous.raw" "$output/fusion-seed.page" 1104
        cp "$output/continuous.raw" "$output/auto.raw"
        # Банки кода разрешены. Отказ относится только к физическому кадру программы.
        cp "$output/auto.raw" "$output/без-банка.raw"
        grant_banks "$output/без-банка.raw" 6
        cp "$output/без-банка.raw" "$output/до-банка.raw"
        "$output/vz" --проверить-arm64 "$output/отказ-банка-программы.Image" "$output/без-банка.raw" --запись > "$output/без-банка.out"
        printf 'FUMA:CHOICE:031\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/без-банка.out"
        cmp "$output/до-банка.raw" "$output/без-банка.raw"
        # Один образ принимает разные квоты кадра. BNK5 сохраняет поля BNK2.
        fusion_slots=(719:9 1088:10)
        frame_pages=$((extension_pages + 2))
        for probe in zero short reserved tail exact spare disjoint maximum; do
            quota=$frame_pages
            cp "$output/auto.raw" "$output/квота.raw"
            case "$probe" in
                zero) quota=0 ;;
                short) quota=$((frame_pages - 1)) ;;
                spare) quota=$((frame_pages + 1)) ;;
                disjoint) quota=$((2 * frame_pages)) ;;
                maximum) quota=4294967295 ;;
            esac
            grant_frame "$output/квота.raw" "$quota"
            case "$probe" in
                reserved|tail)
                    offset=6
                    if [[ $probe == tail ]]; then offset=511; fi
                    printf X | dd of="$output/квота.raw" bs=1 seek=$((2047*512 + offset)) conv=notrunc 2>/dev/null ;;
            esac
            if [[ $probe == exact || $probe == spare || $probe == disjoint || $probe == maximum ]]; then
                cp "$output/generate6-reference.raw" "$output/квота-эталон.raw"
                dd if="$output/квота.raw" of="$output/квота-эталон.raw" bs=512 skip=2047 seek=2047 count=1 conv=notrunc 2>/dev/null
                printf 'FUMA:VZ:PSCI:OFF\n' > "$output/квота-эталон.out"
            else
                cp "$output/квота.raw" "$output/квота-эталон.raw"
                printf 'FUMA:CHOICE:031\nFUMA:VZ:PSCI:OFF\n' > "$output/квота-эталон.out"
            fi
            "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/квота.raw" --запись-цикла > "$output/квота.out"
            cmp "$output/квота-эталон.out" "$output/квота.out"
            cmp "$output/квота-эталон.raw" "$output/квота.raw"
            if [[ $probe == spare ]]; then
                # После перезапуска гостя проверяем фактический перевод каждой страницы.
                "$output/vz" --проверить-arm64 "$output/сдвиг-кадра.Image" "$output/квота.raw" --запись > "$output/сдвиг.out"
                cmp "$output/квота-эталон.out" "$output/сдвиг.out"
                cmp "$output/квота-эталон.raw" "$output/квота.raw"
            fi
            if [[ $probe == exact ]]; then
                # Состояние после результата, до слияния. Сохраняем точную квоту BNK5.
                cp "$output/квота.raw" "$output/до-слияния.raw"
                for slot in "${fusion_slots[@]}"; do
                    sector=${slot%%:*}
                    dd if="$output/auto.raw" of="$output/до-слияния.raw" bs=512 skip="$sector" seek="$sector" count="${slot#*:}" conv=notrunc 2>/dev/null
                done
                if cmp -s "$output/до-слияния.raw" "$output/квота.raw"; then exit 1; fi
                "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/до-слияния.raw" --запись > "$output/слияние.out"
                cmp "$output/квота-эталон.out" "$output/слияние.out"
                cmp "$output/квота-эталон.raw" "$output/до-слияния.raw"
            fi
        done
        for grant in '' BNK0X BNK10 BNK17 BNK11X BNK221 BNK217 BNK201 BNK216X BNK366 $'BNK366\205' $'BNK366\002X'; do
            cp "$output/auto.raw" "$output/denied.raw"
            printf '%s' "$grant" | dd of="$output/denied.raw" bs=512 seek=2047 conv=notrunc 2>/dev/null
            cp "$output/denied.raw" "$output/denied-reference.raw"
            "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/denied.raw" --запись > "$output/denied.out"
            printf 'FUMA:CHOICE:031\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/denied.out"
            cmp "$output/denied-reference.raw" "$output/denied.raw"
        done
        check_extension() {
            local limit=$1 reference=$2 disk
            cp "$output/auto.raw" "$output/extend.raw"
            cp "$reference" "$output/extend-reference.raw"
            for disk in extend extend-reference; do
                printf 'BNK21%s' "$limit" | dd of="$output/$disk.raw" bs=512 seek=2047 conv=notrunc 2>/dev/null
            done
            "$output/vz" --проверить-arm64 "$output/защита-кода.Image" "$output/extend.raw" --запись-цикла > "$output/extend-$limit.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/extend-$limit.out"
            cmp "$output/extend-reference.raw" "$output/extend.raw"
        }
        check_extension 6 "$output/generate6-reference.raw"
        # На входе тот же BNK2, что в проверке защиты кода.
        cp "$output/auto.raw" "$output/выборка.raw"
        # Следующий check_extension меняет рабочий эталон для двух банков.
        cp "$output/extend-reference.raw" "$output/выборка-эталон.raw"
        for part in program.page delegation.page extension.pages deep.pages; do
            cp "$packed/$part" "$output/выборка-$part"
        done
        printf BNK216 | dd of="$output/выборка.raw" bs=512 seek=2047 conv=notrunc 2>/dev/null
        if (( ${#diagnostic[@]} )); then
            cp "$output/выборка.raw" "$output/до-выборки.raw"
            "$output/vz" --проверить-arm64 "$output/отказ-выборки.Image" "$output/выборка.raw" --запись > "$output/отказ-выборки.out"
            printf 'FUMA:CHOICE:031\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/отказ-выборки.out"
            cmp "$output/до-выборки.raw" "$output/выборка.raw"
            "$output/vz" --проверить-arm64 "$output/подмена-выборки.Image" "$output/выборка.raw" --запись > "$output/подмена-выборки.out"
            printf 'FUMA:CHOICE:030\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/подмена-выборки.out"
            cmp "$output/до-выборки.raw" "$output/выборка.raw"
            "$output/vz" --проверить-arm64 "$output/без-истории.Image" "$output/выборка.raw" --запись > "$output/без-истории.out"
            printf 'FUMA:CHOICE:029\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/без-истории.out"
            cmp "$output/до-выборки.raw" "$output/выборка.raw"
        fi
        for profile in выборка история-выборки; do
            cp "$output/выборка.raw" "$output/$profile-test.raw"
            for turn in выпуск повтор; do
                "$output/vz" --проверить-arm64 "$output/$profile.Image" "$output/$profile-test.raw" --запись-цикла > "$output/$profile-$turn.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$profile-$turn.out"
                cmp "$output/выборка-эталон.raw" "$output/$profile-test.raw"
            done
        done
        # За пределами десяти новых секторов диск должен остаться прежним.
        cold="$output/рецепт.raw"
        frozen="$output/рецепт-эталон.raw"
        cp "$output/выборка.raw" "$cold"
        truncate -s "$((disk_bytes + 5120))" "$cold"
        check_recipe() {
            local mode=$1 refusal=$2
            "$output/vz" --проверить-arm64 "$output/рецепт-$mode.Image" "$cold" --запись > "$output/рецепт.out"
            {
                if [[ -n $refusal ]]; then printf 'FUMA:CHOICE:%s\n' "$refusal"; fi
                printf 'FUMA:VZ:PSCI:OFF\n'
            } | cmp - "$output/рецепт.out" || {
                printf 'Рецепт %s, ожидание %s, фактический ответ\n' "$mode" "${refusal:-PSCI}" >&2
                cat "$output/рецепт.out" >&2
                return 1
            }
        }
        if (( ${#diagnostic[@]} )); then
            cp "$cold" "$output/рецепт-пустой.raw"
            check_recipe LOAD 031
            cmp "$cold" "$output/рецепт-пустой.raw"
            check_recipe OVERLAP 031
            cmp "$cold" "$output/рецепт-пустой.raw"
            # Отказ по пересечению должен предшествовать разбору расширения.
            first_byte=$(od -An -tu1 -j 1048576 -N1 "$cold")
            printf "\\$(printf '%03o' "$((first_byte ^ 1))")" | dd of="$cold" bs=1 seek=1048576 conv=notrunc 2>/dev/null
            if cmp -s "$cold" "$output/рецепт-пустой.raw"; then exit 1; fi
            cp "$cold" "$frozen"
            check_recipe OVERLAP 031
            cmp "$cold" "$frozen"
            for mode in SAVE LOAD; do
                check_recipe "$mode" 034
                cmp "$cold" "$frozen"
            done
            cp "$output/рецепт-пустой.raw" "$cold"
            for slot in 2 513; do
                check_recipe "slot-$slot" 031
                cmp "$cold" "$output/рецепт-пустой.raw"
            done
            check_recipe limit-4103 031
            cmp "$cold" "$output/рецепт-пустой.raw"
            for limit in 4104 4111 6152 8191; do
                check_recipe "limit-$limit" ''
                case "$limit" in
                    4104|4111) offset=0 ;;
                    6152) offset=2048 ;;
                    8191) offset=4080 ;;
                    *) exit 1 ;;
                esac
                [[ $(od -An -tu4 -j "$((disk_bytes + 4632))" -N4 "$cold") -eq $offset ]]
                # Независимый эталон страницы SUB W0,W0,#5 и RET.
                {
                    if (( offset )); then head -c "$offset" /dev/zero; fi
                    printf '\000\024\000\121\300\003\137\326'
                    head -c "$((4088-offset))" /dev/zero
                } | gzip -cn | tail -c8 | head -c4 > "$output/slot.crc"
                dd if="$cold" bs=1 skip="$((disk_bytes+4628))" count=4 2>/dev/null | cmp - "$output/slot.crc"
                head -c "$disk_bytes" "$cold" | cmp - "$output/выборка.raw"
                cp "$cold" "$frozen"
                check_recipe "limit-$limit" 031
                cmp "$cold" "$frozen"
                check_recipe LOAD ''
                cmp "$cold" "$frozen"
                cp "$output/рецепт-пустой.raw" "$cold"
            done
            # Размер выдачи не должен сдвигать окно рецепта.
            for quota in "$((frame_pages - 1))" "$frame_pages" "$((frame_pages + 1))" "$((2 * frame_pages))"; do
                grant_frame "$cold" "$quota"
                cp "$cold" "$frozen"
                if (( quota < frame_pages )); then
                    check_recipe SAVE 031
                    cmp "$cold" "$frozen"
                    check_recipe LOAD 031
                else
                    check_recipe SAVE ''
                    head -c "$disk_bytes" "$cold" | cmp - <(head -c "$disk_bytes" "$frozen")
                    cp "$cold" "$frozen"
                    check_recipe LOAD ''
                fi
                cmp "$cold" "$frozen"
                cp "$output/рецепт-пустой.raw" "$cold"
            done
        fi
        check_recipe SAVE ''
        # На этом диске первый каталог пуст. Считаем CRC32 по страницам кадра.
        {
            dd if="$cold" bs=4096 skip=1 count=1 2>/dev/null
            dd if="$cold" bs=4096 skip=3 count=1 2>/dev/null
            dd if="$cold" bs=4096 skip=256 count="$extension_pages" 2>/dev/null
        } | gzip -cn | tail -c8 | head -c4 > "$output/root.crc"
        dd if="$cold" bs=1 skip="$((disk_bytes + 4648))" count=4 2>/dev/null | cmp - "$output/root.crc"
        [[ $(od -An -tu4 -j "$((disk_bytes + 4652))" -N4 "$cold") -eq 1 ]]
        # Независимый эталон CRC32 для нулевой страницы с SUB W0,W0,#5 и RET в конце.
        [[ $(od -An -tu4 -j "$((disk_bytes + 4628))" -N4 "$cold") -eq 2003187858 ]]
        [[ $(od -An -tu4 -j "$((disk_bytes + 4632))" -N4 "$cold") -eq 4088 ]]
        head -c "$disk_bytes" "$cold" | cmp - "$output/выборка.raw"
        cp "$cold" "$frozen"
        for turn in 1 2; do
            check_recipe LOAD ''
            cmp "$cold" "$frozen"
        done
        if (( ${#diagnostic[@]} )); then
            for mapping in ALIAS BLOCK; do
                check_recipe "$mapping-READONLY" ''
                cmp "$cold" "$frozen"
                check_recipe "$mapping-WRITE" 033
                cmp "$cold" "$frozen"
            done
            # После каждого отказа повторяем загрузку без восстановления диска из копии.
            for call in FIRST SECOND; do
                check_recipe "$call" 031
                cmp "$cold" "$frozen"
                check_recipe LOAD ''
                cmp "$cold" "$frozen"
            done
            [[ $(wc -c < "$output/рецепт-SHIFT.Image") -gt $(wc -c < "$output/рецепт-SAVE.Image") ]]
            check_recipe BIND 031
            cmp "$cold" "$frozen"
            check_recipe SHIFT ''
            cmp "$cold" "$frozen"
            check_recipe LATE ''
            cmp "$cold" "$frozen"
            check_recipe PXN 032
            cmp "$cold" "$frozen"
            check_recipe SAVE 031
            cmp "$cold" "$frozen"
            # Неполная публикация в пустом окне, включая частичную запись CRC.
            for cut in 512 1024 1536 2048 2560 3072 3584 4096 4608 5116 5117 5118 5119; do
                head -c "$((disk_bytes + cut))" "$frozen" > "$cold"
                truncate -s "$((disk_bytes + 5120))" "$cold"
                if cmp -s "$cold" "$frozen"; then continue; fi
                cp "$cold" "$output/рецепт-до.raw"
                check_recipe LOAD 031
                cmp "$cold" "$output/рецепт-до.raw"
                check_recipe SAVE 031
                cmp "$cold" "$output/рецепт-до.raw"
            done
            # Потеря сектора при сохранённом последнем секторе с CRC.
            for sector in {0..8}; do
                cp "$frozen" "$cold"
                dd if=/dev/zero of="$cold" bs=512 count=1 seek="$((fetch_sector + sector))" conv=notrunc 2>/dev/null
                if cmp -s "$cold" "$frozen"; then continue; fi
                cp "$cold" "$output/рецепт-до.raw"
                check_recipe LOAD 031
                cmp "$cold" "$output/рецепт-до.raw"
            done
            # Пересчитываем внешнюю CRC, чтобы проверить внутренние связи записи.
            for field in oldRoot root version legacy address base alignment low high graph source page unaligned outside moved; do
                mask=1
                cp "$frozen" "$cold"
                case "$field" in
                    oldRoot) offset=4648; code='' ;;
                    root) offset=4648; code=031 ;;
                    version) offset=4652; mask=2; code=031 ;;
                    legacy) offset=4640; code=031 ;;
                    low) offset=0; code=031 ;;
                    high) offset=7; mask=128; code=031 ;;
                    address) offset=1; mask=16; code=031 ;;
                    base) offset=4641; mask=16; code=031 ;;
                    alignment) offset=4640; code=031 ;;
                    graph) offset=16; code=029 ;;
                    source) offset=4112; code=028 ;;
                    page) offset=4628; code=030 ;;
                    unaligned) offset=4632; code=031 ;;
                    outside) offset=4633; mask=16; code=031 ;;
                    moved) offset=4632; mask=8; code=030 ;;
                esac
                if [[ $field == legacy || $field == oldRoot ]]; then
                    dd if=/dev/zero of="$cold" bs=1 count=8 seek="$((disk_bytes + offset))" conv=notrunc 2>/dev/null
                elif [[ $field == source ]]; then
                    size=$(od -An -tu4 -j "$((disk_bytes + 4624))" -N4 "$cold" | tr -d "[:space:]")
                    [[ $size -gt 0 && $size -le 512 ]]
                    dd if="$cold" bs=1 skip="$((disk_bytes + offset))" count="$size" 2>/dev/null |
                        sed 's/,5\]/,6]/' | head -c "$size" > "$output/изменённый-исходник"
                    grep -Fq ',6]' "$output/изменённый-исходник"
                    dd if="$output/изменённый-исходник" of="$cold" bs=1 seek="$((disk_bytes + offset))" conv=notrunc 2>/dev/null
                else
                    byte=$(od -An -tu1 -j "$((disk_bytes + offset))" -N1 "$cold")
                    printf "\\$(printf '%03o' "$((byte ^ mask))")" | dd of="$cold" bs=1 seek="$((disk_bytes + offset))" conv=notrunc 2>/dev/null
                fi
                tail -c 5120 "$cold" | head -c 5116 | gzip -cn | tail -c8 | head -c4 > "$output/рецепт.crc"
                dd if="$output/рецепт.crc" of="$cold" bs=1 seek="$((disk_bytes + 5116))" conv=notrunc 2>/dev/null
                cp "$cold" "$output/рецепт-до.raw"
                if [[ $field == legacy ]]; then
                    check_recipe SHIFT 031
                    cmp "$cold" "$output/рецепт-до.raw"
                    if [[ $(wc -c < "$output/рецепт-LOAD.Image") == "$(wc -c < "$output/рецепт-SAVE.Image")" ]]; then code=''; fi
                fi
                check_recipe LOAD "$code"
                cmp "$cold" "$output/рецепт-до.raw"
            done
            # Два заполненных каталога из профиля «диск». Меняется только третья страница.
            check_catalog_recipes() {
                local cold="$output/catalog-work.raw" variant other sector byte sample before="$output/catalog-before.raw"
                for variant in original other; do
                    cp "$output/рецепт-пустой.raw" "$cold"
                    dd if="$output/$variant.snapshot" of="$cold" bs=512 seek=32 conv=notrunc 2>/dev/null
                    {
                        dd if="$cold" bs=4096 skip=1 count=1 2>/dev/null
                        dd if="$cold" bs=4096 skip=3 count=1 2>/dev/null
                        dd if="$cold" bs=4096 skip=256 count="$extension_pages" 2>/dev/null
                        dd if="$cold" bs=512 skip=33 count=1 2>/dev/null | head -c508
                    } | gzip -cn | tail -c8 | head -c4 > "$output/$variant.crc"
                    # Связываем корни, намерения, квитанции и зеркала выбора на тестовой копии.
                    for sector in 2 3 4 5 6 7 113; do
                        dd if="$output/$variant.crc" of="$cold" bs=512 seek="$sector" conv=notrunc 2>/dev/null
                    done
                    dd if="$cold" bs=512 skip=113 count=1 2>/dev/null | head -c24 > "$output/catalog-record"
                    gzip -cn < "$output/catalog-record" | tail -c8 | head -c4 > "$output/catalog-check"
                    cat "$output/catalog-check" >> "$output/catalog-record"
                    for byte in $(od -An -tu1 "$output/catalog-check"); do
                        printf "\\$(printf '%03o' "$((byte ^ 255))")" >> "$output/catalog-record"
                    done
                    [[ $(wc -c < "$output/catalog-record") -eq 32 ]]
                    dd if="$output/catalog-record" of="$cold" bs=512 seek=113 conv=notrunc 2>/dev/null
                    for sector in 114 115; do
                        dd if="$output/catalog-record" of="$cold" bs=1 seek="$((sector*512 + 8))" conv=notrunc 2>/dev/null
                    done
                    cp "$cold" "$before"
                    check_recipe SAVE 026
                    cmp "$cold" "$before"
                    for sector in 127 143; do
                        dd if="$output/$variant.crc" of="$cold" bs=1 seek="$((sector*512 + 16))" conv=notrunc 2>/dev/null
                    done
                    cp "$cold" "$before"
                    check_recipe SAVE ''
                    head -c "$disk_bytes" "$cold" | cmp - <(head -c "$disk_bytes" "$before")
                    dd if="$cold" bs=1 skip="$((disk_bytes + 4648))" count=4 2>/dev/null | cmp - "$output/$variant.crc"
                    cp "$cold" "$output/recipe-$variant.raw"
                    check_recipe LOAD ''
                    cmp "$cold" "$output/recipe-$variant.raw"
                done
                if cmp -s "$output/original.crc" "$output/other.crc"; then return 1; fi
                for variant in original other; do
                    if [[ $variant == original ]]; then other=other; else other=original; fi
                    sample="$output/recipe-$variant.raw"
                    cp "$sample" "$cold"
                    dd if="$output/recipe-$other.raw" of="$cold" bs=512 skip="$fetch_sector" seek="$fetch_sector" count=10 conv=notrunc 2>/dev/null
                    cp "$cold" "$before"
                    check_recipe LOAD 031
                    cmp "$cold" "$before"
                    dd if="$sample" of="$cold" bs=512 skip="$fetch_sector" seek="$fetch_sector" count=10 conv=notrunc 2>/dev/null
                    check_recipe LOAD ''
                    cmp "$cold" "$sample"
                done
            }
            check_catalog_recipes
        fi
        grant_banks "$output/continuous.raw" 1
        cp "$output/auto.raw" "$output/two.raw"
        grant_banks "$output/two.raw" 2
        cp "$output/continuous.raw" "$output/continuous-reference.raw"
        for phase in parent child next result fusion stable; do
            case "$phase" in
                parent) continuous_slots=(159:9 200:7 216:7 232:3 1040:10) ;;
                child) continuous_slots=(671:9 712:7 728:7 744:3) ;;
                next) continuous_slots=(687:9) ;;
                result) continuous_slots=(703:9 1056:10) ;;
                fusion) continuous_slots=("${fusion_slots[@]}") ;;
                stable) continuous_slots=() ;;
            esac
            for slot in ${continuous_slots[@]+"${continuous_slots[@]}"}; do
                sector=${slot%%:*}
                dd if="$output/generate6-reference.raw" of="$output/continuous-reference.raw" bs=512 skip="$sector" seek="$sector" count="${slot#*:}" conv=notrunc 2>/dev/null
            done
            "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/continuous.raw" --запись > "$output/continuous-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/continuous-$phase.out"
            cmp "$output/continuous-reference.raw" "$output/continuous.raw"
            if [[ "$phase" == parent ]]; then
                for probe in отказ-кадра занятая-область; do
                    cp "$output/auto.raw" "$output/frames.raw"
                    cp "$output/continuous-reference.raw" "$output/frames-reference.raw"
                    grant_banks "$output/frames.raw" 6
                    grant_banks "$output/frames-reference.raw" 6
                    "$output/vz" --проверить-arm64 "$output/$probe.Image" "$output/frames.raw" --запись > "$output/frames.out"
                    printf 'FUMA:CHOICE:031\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/frames.out"
                    cmp "$output/frames-reference.raw" "$output/frames.raw"
                done
            fi
            if [[ "$phase" == child ]]; then
                check_extension 2 "$output/continuous-reference.raw"
            fi
            if [[ "$phase" == child || "$phase" == result || "$phase" == stable ]]; then
                cp "$output/continuous-reference.raw" "$output/two-reference.raw"
                grant_banks "$output/two-reference.raw" 2
                "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/two.raw" --запись-цикла > "$output/two-$phase.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/two-$phase.out"
                cmp "$output/two-reference.raw" "$output/two.raw"
            fi
        done
        cp "$output/generate6-reference.raw" "$output/granted-reference.raw"
        grant_banks "$output/granted-reference.raw" 1
        cmp "$output/granted-reference.raw" "$output/continuous.raw"
        grant_banks "$output/granted-reference.raw" 6
        for phase in full restart resume; do
            if [[ "$phase" == resume ]]; then
                cp "$output/generate5-reference.raw" "$output/auto.raw"
                write_transform_page "$output/auto.raw" "$output/fusion-seed.page" 1104
            fi
            if [[ "$phase" != restart ]]; then grant_banks "$output/auto.raw" 6; fi
            "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/auto.raw" --запись-цикла > "$output/auto-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/auto-$phase.out"
            cmp "$output/granted-reference.raw" "$output/auto.raw"
        done
        # Ошибка TRF4 должна привести к исполнению SUB5 и после перезапуска.
        cp "$output/rollback6-reference.raw" "$output/auto-reject.raw"
        grant_banks "$output/auto-reject.raw" 6
        cp "$output/auto-reject.raw" "$output/auto-reject-ref.raw"
        for phase in reject restart; do
            "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/auto-reject.raw" --запись > "$output/replay-$phase.out"
            {
                if (( ${#diagnostic[@]} )); then printf 'FUMA:REPLAY:028\n'; fi
                printf 'FUMA:VZ:PSCI:OFF\n'
            } | cmp - "$output/replay-$phase.out"
            cmp "$output/auto-reject-ref.raw" "$output/auto-reject.raw"
        done
        # На копии SUB5 оставляем только TRF4. Новый SUB6 должен совпасть с эталоном.
        cp "$output/granted-reference.raw" "$output/restore-ref.raw"
        for sector in 1024 1040 1056 1072 1104; do
            dd if=/dev/zero of="$output/restore-ref.raw" bs=512 seek="$sector" count=10 conv=notrunc 2>/dev/null
        done
        cp "$output/restore-ref.raw" "$output/restore-check.raw"
        dd if=/dev/zero of="$output/restore-check.raw" bs=512 seek=719 count=9 conv=notrunc 2>/dev/null
        for phase in rebuild cold; do
            if [[ "$phase" == cold ]]; then
                for disk in restore-check restore-ref; do
                    dd if=/dev/zero of="$output/$disk.raw" bs=512 seek=1088 count=10 conv=notrunc 2>/dev/null
                done
            fi
            "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/restore-check.raw" --запись > "$output/$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$phase.out"
            cmp "$output/restore-ref.raw" "$output/restore-check.raw"
        done
        if (( ${#diagnostic[@]} )); then
            # Отказ обеих версий не должен оставлять решение на диске.
            for probe in отказ-родителя проверка-восстановления автономный; do
                replay_status=REPLAY
                if [[ "$probe" == отказ-родителя ]]; then replay_status=CHOICE; fi
                if [[ "$probe" == проверка-восстановления ]]; then
                    dd if="$output/restore-check.raw" of="$output/restore-ref.raw" bs=512 skip=719 seek=2046 count=1 conv=notrunc 2>/dev/null
                fi
                "$output/vz" --проверить-arm64 "$output/$probe.Image" "$output/restore-check.raw" --запись > "$output/$probe.out"
                printf 'FUMA:%s:028\nFUMA:VZ:PSCI:OFF\n' "$replay_status" | cmp - "$output/$probe.out"
                cmp "$output/restore-ref.raw" "$output/restore-check.raw"
            done
            for mismatch in parent torn gap last full extend boundary; do
                cp "$output/restore-ref.raw" "$output/mismatch.raw"
                case "$mismatch" in
                    parent|torn) next_slot=2045 ;;
                    gap) next_slot=2043 ;;
                    last) next_slot=2040 ;;
                    full) next_slot=0 ;;
                    extend) next_slot=2039 ;;
                    boundary) next_slot=1123 ;;
                esac
                dd if="$output/restore-ref.raw" of="$output/mismatch.raw" bs=512 skip=703 seek=2046 count=1 conv=notrunc 2>/dev/null
                case "$mismatch" in
                    torn)
                        dd if="$output/restore-ref.raw" of="$output/mismatch.raw" bs=512 skip=719 seek=2046 count=1 conv=notrunc 2>/dev/null
                        printf '\000' | dd of="$output/mismatch.raw" bs=1 seek=$((2046*512+511)) conv=notrunc 2>/dev/null ;;
                    gap) printf X | dd of="$output/mismatch.raw" bs=512 seek=2044 conv=notrunc 2>/dev/null ;;
                    extend|boundary)
                        if [[ "$mismatch" == extend ]]; then
                            printf 'BNK366\002'
                        else
                            printf 'BNK366\204'
                        fi | dd of="$output/mismatch.raw" bs=512 seek=2047 conv=notrunc 2>/dev/null
                        printf X | dd of="$output/mismatch.raw" bs=512 seek=$((next_slot+1)) conv=notrunc 2>/dev/null ;;
                    last|full)
                        for ((slot=2045; slot>=2040 && slot>next_slot; --slot)); do
                            printf X | dd of="$output/mismatch.raw" bs=512 seek="$slot" conv=notrunc 2>/dev/null
                        done ;;
                esac
                cp "$output/mismatch.raw" "$output/mismatch-ref.raw"
                "$output/vz" --проверить-arm64 "$output/автономный.Image" "$output/mismatch.raw" --запись > "$output/mismatch.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/mismatch.out"
                cmp "$output/mismatch-ref.raw" "$output/mismatch.raw"
                if (( next_slot )); then
                    dd if="$output/restore-ref.raw" of="$output/mismatch-ref.raw" bs=512 skip=719 seek="$next_slot" count=1 conv=notrunc 2>/dev/null
                fi
                for probe in проверка-восстановления автономный; do
                    "$output/vz" --проверить-arm64 "$output/$probe.Image" "$output/mismatch.raw" --запись > "$output/mismatch.out"
                    {
                        if [[ "$probe" == проверка-восстановления || "$next_slot" != 0 ]]; then printf 'FUMA:REPLAY:028\n'; fi
                        printf 'FUMA:VZ:PSCI:OFF\n'
                    } | cmp - "$output/mismatch.out"
                    cmp "$output/mismatch-ref.raw" "$output/mismatch.raw"
                done
            done
            # Тот же диск с полным первым окном. Ответ хоста меняется без пересборки.
            cp "$output/restore-ref.raw" "$output/ask.raw"
            dd if=/dev/zero of="$output/ask.raw" bs=512 seek=2046 count=2 conv=notrunc 2>/dev/null
            printf BNK466 | dd of="$output/ask.raw" bs=512 seek=2047 conv=notrunc 2>/dev/null
            cp "$output/ask.raw" "$output/ask-ref.raw"
            for phase in spare denied granted restart; do
                probe=проверка-восстановления
                mode=--запись-и-история
                case "$phase" in
                    spare) probe=автономный ;;
                    denied)
                        mode=--запись
                        for disk in ask ask-ref; do
                            printf X | dd of="$output/$disk.raw" bs=512 seek=2040 conv=notrunc 2>/dev/null
                        done ;;
                    granted)
                        dd if="$output/restore-ref.raw" of="$output/ask-ref.raw" bs=512 skip=719 seek=2039 count=1 conv=notrunc 2>/dev/null ;;
                    restart) probe=автономный ;;
                esac
                "$output/vz" --проверить-arm64 "$output/$probe.Image" "$output/ask.raw" "$mode" > "$output/ask-$phase.out"
                {
                    if [[ "$phase" != spare ]]; then printf 'FUMA:HISTORY:02\nFUMA:REPLAY:028\n'; fi
                    printf 'FUMA:VZ:PSCI:OFF\n'
                } | cmp - "$output/ask-$phase.out"
                cmp "$output/ask-ref.raw" "$output/ask.raw"
            done
        fi
        write_policy() {
            local disk=$1 sector=$2 magic=$3 graph_file=$4 record="$output/policy.bin"
            [[ $(wc -c < "$graph_file") -le 1012 ]]
            cp "$graph_file" "$record"
            truncate -s 1012 "$record"
            printf '%s' "$magic" >> "$record"
            gzip -cn < "$graph_file" | tail -c4 >> "$record"
            gzip -cn < "$record" > "$output/policy.gz"
            tail -c8 "$output/policy.gz" | head -c4 >> "$record"
            dd if="$record" of="$disk" bs=512 seek="$sector" conv=notrunc 2>/dev/null
        }
        if (( ${#diagnostic[@]} )); then
            sed 's/,28\]/,29]/' "$output/fallback.fuma" > "$output/no-retry.fuma"
            if cmp -s "$output/no-retry.fuma" "$output/fallback.fuma"; then exit 1; fi
            for variant in absent swapped damaged normal refuse; do
                cp "$output/auto-reject-ref.raw" "$output/policy-check.raw"
                write_policy "$output/policy-check.raw" 1114 BNK1 "$output/bank.fuma"
                write_policy "$output/policy-check.raw" 1116 RTY1 "$output/fallback.fuma"
                expected_policy=CHOICE:031
                case "$variant" in
                    absent) dd if=/dev/zero of="$output/policy-check.raw" bs=512 seek=1114 count=2 conv=notrunc 2>/dev/null ;;
                    swapped) write_policy "$output/policy-check.raw" 1116 BNK1 "$output/bank.fuma" ;;
                    damaged) printf X | dd of="$output/policy-check.raw" bs=512 seek=1116 conv=notrunc 2>/dev/null ;;
                    normal) expected_policy=REPLAY:028 ;;
                    refuse)
                        write_policy "$output/policy-check.raw" 1116 RTY1 "$output/no-retry.fuma"
                        expected_policy=CHOICE:028 ;;
                esac
                cp "$output/policy-check.raw" "$output/policy-ref.raw"
                "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/policy-check.raw" --запись > "$output/policy-$variant.out"
                printf 'FUMA:%s\nFUMA:VZ:PSCI:OFF\n' "$expected_policy" | cmp - "$output/policy-$variant.out"
                cmp "$output/policy-ref.raw" "$output/policy-check.raw"
            done
        fi
        # Ошибка в исходнике до построения TRF4. Вместо SUB получается ADDS.
        sed 's/\["переменная","начало"\],\["переменная","байты"\]/["без-элемента",["переменная","начало"],6],["соединить-массивы",["массив",49],["переменная","байты"]]/' "$output/fusion-seed.fuma" > "$output/regression.fuma"
        if cmp -s "$output/regression.fuma" "$output/fusion-seed.fuma"; then exit 1; fi
        "$output/swift-generated-rule/граф" "$output/operator-generated-rule.fuma" граф < "$output/regression.fuma" > "$output/generated-regression.fuma"
        wrap_graph generated-regression
        "$output/swift-generated-regression/граф" "$output/operator-generated-regression.fuma" граф < "$output/compiler5.json" | cmp - "$output/compiler6-bad.json"
        make_transform_page "$output/regression.fuma" "$output/regression.page" TRF1
        cp "$output/generate5-reference.raw" "$output/regression.raw"
        grant_banks "$output/regression.raw" 6
        write_policy "$output/regression.raw" 1114 BNK1 "$output/bank.fuma"
        write_policy "$output/regression.raw" 1116 RTY1 "$output/fallback.fuma"
        # Два продолжения одной принятой версии. Отвергнутый исходник сохраняется.
        cp "$output/regression.raw" "$output/policy-boot.raw"
        write_transform_page "$output/regression.raw" "$output/regression.page" 1104
        cp "$output/regression.raw" "$output/regression-ref.raw"
        for phase in reject restart; do
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/regression.raw" --запись > "$output/regression-$phase.out"
            {
                if (( ${#diagnostic[@]} )); then printf 'FUMA:REPLAY:028\n'; fi
                printf 'FUMA:VZ:PSCI:OFF\n'
            } | cmp - "$output/regression-$phase.out"
            cmp "$output/regression-ref.raw" "$output/regression.raw"
        done
        write_transform_page "$output/policy-boot.raw" "$output/fusion-seed.page" 1104
        cp "$output/granted-reference.raw" "$output/policy-boot-ref.raw"
        write_policy "$output/policy-boot-ref.raw" 1114 BNK1 "$output/bank.fuma"
        write_policy "$output/policy-boot-ref.raw" 1116 RTY1 "$output/fallback.fuma"
        for phase in generate restart; do
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/policy-boot.raw" --запись > "$output/policy-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/policy-$phase.out"
            cmp "$output/policy-boot.raw" "$output/policy-boot-ref.raw"
        done
        # Второй исходник в свободных промежутках после TRF4 и RTY1.
        alternate_rule="$definition/выбрать-второй-исходник.fuma"
        compile_graph alternate-rule "$alternate_rule"
        printf '%s\n' '[27,0]' '[28,0]' '[28,1]' '[29,0]' '[31,0]' '[32,0]' |
            "$output/alternate-rule/граф" "$alternate_rule" графы | cmp - <(printf '0\n2\n0\n1\n1\n0\n')
        plutil -extract шаги.0.аргументы.граф json -o "$output/alternate.fuma" "$alternate_rule"
        write_alternate_source() {
            dd if="$2" of="$1" bs=512 count=6 seek=1098 conv=notrunc 2>/dev/null
            dd if="$2" of="$1" bs=512 skip=6 count=3 seek=1118 conv=notrunc 2>/dev/null
        }
        for disk in alternate alternate-ref; do
            if [[ "$disk" == alternate ]]; then
                cp "$output/regression-ref.raw" "$output/$disk.raw"
            else
                cp "$output/policy-boot-ref.raw" "$output/$disk.raw"
                write_transform_page "$output/$disk.raw" "$output/regression.page" 1104
            fi
            write_policy "$output/$disk.raw" 1116 RTY1 "$output/alternate.fuma"
            write_alternate_source "$output/$disk.raw" "$output/fusion-seed.page"
        done
        for variant in original repeated; do
            cp "$output/alternate.raw" "$output/alternate-denied.raw"
            if [[ "$variant" == original ]]; then
                write_policy "$output/alternate-denied.raw" 1116 RTY1 "$output/fallback.fuma"
            else
                write_alternate_source "$output/alternate-denied.raw" "$output/regression.page"
            fi
            cp "$output/alternate-denied.raw" "$output/alternate-denied-ref.raw"
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/alternate-denied.raw" --запись > "$output/alternate-$variant.out"
            {
                if (( ${#diagnostic[@]} )); then printf 'FUMA:REPLAY:028\n'; fi
                printf 'FUMA:VZ:PSCI:OFF\n'
            } | cmp - "$output/alternate-$variant.out"
            cmp "$output/alternate-denied-ref.raw" "$output/alternate-denied.raw"
        done
        for phase in correct restart; do
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/alternate.raw" --запись > "$output/alternate-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/alternate-$phase.out"
            cmp "$output/alternate-ref.raw" "$output/alternate.raw"
        done
        fix_rule="$definition/исправить-склейку-байтов.fuma"
        compile_graph fix-rule "$fix_rule"
        plutil -extract шаги.0.аргументы.граф json -o "$output/fix.fuma" "$fix_rule"
        for input in regression fusion-seed; do
            "$output/fix-rule/граф" "$fix_rule" граф < "$output/$input.fuma" > "$output/repaired-$input.fuma"
            "$output/swift-generated-rule/граф" "$output/operator-generated-rule.fuma" граф < "$output/repaired-$input.fuma" | cmp - "$output/generated-fusion.fuma"
        done
        make_transform_page "$output/fix.fuma" "$output/fix.page" FIX1
        cp "$output/regression-ref.raw" "$output/repair.raw"
        write_policy "$output/repair.raw" 1116 RTY1 "$output/alternate.fuma"
        cp "$output/alternate-ref.raw" "$output/repair-ref.raw"
        for disk in repair repair-ref; do
            write_alternate_source "$output/$disk.raw" "$output/fix.page"
        done
        make_transform_page "$output/identity.fuma" "$output/identity-fix.page" FIX1
        for variant in unchanged damaged; do
            cp "$output/repair.raw" "$output/repair-denied.raw"
            if [[ "$variant" == unchanged ]]; then
                write_alternate_source "$output/repair-denied.raw" "$output/identity-fix.page"
            else
                printf X | dd of="$output/repair-denied.raw" bs=512 seek=1098 conv=notrunc 2>/dev/null
            fi
            cp "$output/repair-denied.raw" "$output/repair-denied-ref.raw"
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/repair-denied.raw" --запись > "$output/repair-$variant.out"
            {
                if (( ${#diagnostic[@]} )) && [[ "$variant" == unchanged ]]; then printf 'FUMA:REPLAY:028\n'; fi
                printf 'FUMA:VZ:PSCI:OFF\n'
            } | cmp - "$output/repair-$variant.out"
            cmp "$output/repair-denied-ref.raw" "$output/repair-denied.raw"
        done
        for phase in generate restart; do
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/repair.raw" --запись > "$output/repair-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/repair-$phase.out"
            cmp "$output/repair-ref.raw" "$output/repair.raw"
        done
        inline_input="$definition/встроить-вход-вычитания.fuma"
        compile_graph inline-input "$inline_input"
        plutil -extract шаги.0.аргументы.граф json -o "$output/inline-input.fuma" "$inline_input"
        "$output/inline-input/граф" "$inline_input" граф < "$output/compiler6.json" > "$output/compiler7.json"
        [[ $(wc -c < "$output/compiler7.json") -lt $(wc -c < "$output/compiler6.json") ]]
        "$output/inline-input/граф" "$inline_input" граф < "$output/compiler7.json" | cmp - "$output/compiler7.json"
        make_transform_page "$output/inline-input.fuma" "$output/inline-input.page" TRF5
        # Готовим один диск до первого запуска. Между загрузками пишет только гость.
        cp "$output/regression-ref.raw" "$output/next-cycle.raw"
        write_policy "$output/next-cycle.raw" 1116 RTY1 "$output/alternate.fuma"
        write_alternate_source "$output/next-cycle.raw" "$output/fix.page"
        cp "$output/repair-ref.raw" "$output/next-reference.raw"
        for disk in next-cycle next-reference; do
            dd if="$output/inline-input.page" of="$output/$disk.raw" bs=512 count=6 seek=1034 conv=notrunc 2>/dev/null
            dd if="$output/inline-input.page" of="$output/$disk.raw" bs=512 skip=6 count=3 seek=1050 conv=notrunc 2>/dev/null
        done
        if (( ${#diagnostic[@]} )); then
            cp "$output/next-cycle.raw" "$output/meter-start.raw"
            cp "$output/next-reference.raw" "$output/meter-six.raw"
        fi
        "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/next-cycle.raw" --запись > "$output/next-repair.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/next-repair.out"
        cmp "$output/next-reference.raw" "$output/next-cycle.raw"
        cp "$output/next-cycle.raw" "$output/next-bad.raw"
        printf X | dd of="$output/next-bad.raw" bs=512 seek=1034 conv=notrunc 2>/dev/null
        cp "$output/next-bad.raw" "$output/next-bad-ref.raw"
        "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/next-bad.raw" --запись > "$output/next-bad.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/next-bad.out"
        cmp "$output/next-bad-ref.raw" "$output/next-bad.raw"
        compiler_reference 7 "$output/next-reference.raw"
        for phase in generate restart; do
            "$output/vz" --проверить-arm64 "$output/правила-диска.Image" "$output/next-cycle.raw" --запись > "$output/next-$phase.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/next-$phase.out"
            cmp "$output/next-reference.raw" "$output/next-cycle.raw"
        done
        dd if="$output/next-cycle.raw" bs=512 skip=736 count=8 2>/dev/null | tr -d '\000' > "$output/compiler7.fuma"
        wrap_graph compiler7
        for ((operand=0; operand<4096; operand++)); do
            printf '{"переменные":[],"результат":["вычесть",["переменная","вход"],%d],"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей"}\n' "$operand"
        done | "$output/swift-compiler7/граф" "$output/operator-compiler7.fuma" графы | cmp - "$output/compiler5.codes"
        if (( ${#diagnostic[@]} )); then
            # Один и тот же начальный диск для двух независимых серий.
            build_cycle_image расходы -DFUMA_DISK_POLICIES -DFUMA_SUB_IO "${advance_flags[@]}"
            build_cycle_image память-цикла -DFUMA_DISK_POLICIES -DFUMA_SUB_IO -DFUMA_SUB_MEMORY "${advance_flags[@]}"
            for profile_name in расходы память-цикла; do
                cp "$output/meter-start.raw" "$output/meter.raw"
                for phase in fix next reload; do
                    case "$phase" in
                        fix) boots=2; counts='49 4 4 589 16'; expected="$output/meter-six.raw" ;;
                        next) boots=2; counts='43 2 2 571 9'; expected="$output/next-reference.raw" ;;
                        reload) boots=1; counts='23 0 0 295 0'; expected="$output/next-reference.raw" ;;
                    esac
                    report="$output/$profile_name-$phase.io"
                    LC_ALL=C /usr/bin/time -l "$output/vz" --проверить-arm64 "$output/$profile_name.Image" "$output/meter.raw" --запись > "$report" 2> "$report.time"
                    cmp "$expected" "$output/meter.raw"
                    if [[ "$profile_name" == расходы ]]; then
                        printf FUMIO1 | cmp - <(head -c 6 "$report")
                        with_extension "$boots" $counts | cmp - <(od -An -tu2 -j6 -N10 "$report" | awk 'NF {$1=$1;print}')
                        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - <(tail -c +17 "$report")
                    elif [[ "$phase" == reload ]]; then
                        check_memory_report "$report" '[73728,73728,73728,12288,528,11760]'
                    else
                        check_memory_report "$report" '[73728,73728,73728,24576,1056,23520]'
                    fi
                done
            done
            wc -c "$output/vz" "$output/правила-диска.Image" "$output/расходы.Image" "$output/память-цикла.Image" > "$output/cycle-sizes.txt"
        fi
        for variant in prefix builder source conflict; do
            cp "$output/generate5.raw" "$output/continue6.raw"
            write_transform_page "$output/continue6.raw" "$output/fusion-seed.page" 1104
            case "$variant" in
                prefix) dd if="$output/generated-fusion.page" of="$output/continue6.raw" bs=512 count=2 seek=1088 conv=notrunc 2>/dev/null ;;
                builder) printf X | dd of="$output/continue6.raw" bs=1 seek=$((1056*512)) conv=notrunc 2>/dev/null ;;
                source) printf X | dd of="$output/continue6.raw" bs=1 seek=$((1104*512)) conv=notrunc 2>/dev/null ;;
                conflict) printf X | dd of="$output/continue6.raw" bs=1 seek=$((1088*512+7)) conv=notrunc 2>/dev/null ;;
            esac
            cp "$output/continue6.raw" "$output/continue6-reference.raw"
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/continue6.raw" --запись > "$output/continue6-$variant.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/continue6-$variant.out"
            if [[ "$variant" == prefix ]]; then
                cmp "$output/generate6-reference.raw" "$output/continue6.raw"
            else
                cmp "$output/continue6-reference.raw" "$output/continue6.raw"
            fi
        done
        # Повторный выпуск по сохранённой TRF3 без исходной программы.
        cp "$output/branch.raw" "$output/reuse5.raw"
        cp "$output/compiler-reference.raw" "$output/reuse5-reference.raw"
        for disk in reuse5 reuse5-reference; do
            for slot in 1056:7 1064:2; do
                sector=${slot%%:*}
                dd if="$output/generate5.raw" of="$output/$disk.raw" bs=512 skip="$sector" seek="$sector" count="${slot#*:}" conv=notrunc 2>/dev/null
            done
        done
        "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/reuse5.raw" --запись > "$output/reuse5.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/reuse5.out"
        cmp "$output/reuse5-reference.raw" "$output/reuse5.raw"
        # Даже при наличии исходника нельзя перезаписать незавершённую страницу.
        cp "$output/branch.raw" "$output/occupied5.raw"
        write_transform_page "$output/occupied5.raw" "$output/result-seed.page" 1072
        printf X | dd of="$output/occupied5.raw" bs=1 seek=$((1065*512+511)) conv=notrunc 2>/dev/null
        cp "$output/occupied5.raw" "$output/occupied5-reference.raw"
        "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/occupied5.raw" --запись > "$output/occupied5.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/occupied5.out"
        cmp "$output/occupied5-reference.raw" "$output/occupied5.raw"
        # Оборванная TRF3 без заголовка. При несовпадении сохраняем весь диск.
        if (( ${#diagnostic[@]} )); then
            # При доступной TRF3 отказ FUMA и адрес исходника не должны вызвать чтение.
            for destination in 0 1072; do
                sed "s/1056/$destination/" "$output/route.fuma" > "$output/alternate.fuma"
                build_cycle_image маршрут -DFUMA_SUB_IO "-DFUMA_RESULT_RULE=\"$output/alternate.fuma\"" "-DFUMA_BRANCH_COST=\"$output/cost.fuma\"" "$fold_flag" "${branch_flags[@]}"
                cp "$output/branch.raw" "$output/alternate.raw"
                write_transform_page "$output/alternate.raw" "$output/result.page" 1056
                cp "$output/alternate.raw" "$output/alternate-reference.raw"
                stage="route-$destination" check_io '17 0 0 256 0' "$output/alternate-reference.raw" маршрут alternate
            done
            build_cycle_image измерение5 -DFUMA_SUB_IO "-DFUMA_RESULT_RULE=\"$output/route.fuma\"" "-DFUMA_BRANCH_COST=\"$output/cost.fuma\"" "$fold_flag" "${branch_flags[@]}"
        fi
        for cut in 0 1 2 7 8 mismatch gap partial; do
            cp "$output/branch.raw" "$output/cut5.raw"
            write_transform_page "$output/cut5.raw" "$output/result-seed.page" 1072
            expected5="$output/generate5-reference.raw"
            case "$cut" in
                mismatch|gap|partial)
                    dd if="$output/generated-rule.page" of="$output/cut5.raw" bs=512 count=1 seek=1056 conv=notrunc 2>/dev/null
                    offset=511
                    if [[ $cut == gap ]]; then offset=1700; fi
                    if [[ $cut == partial ]]; then
                        dd if="$output/generated-rule.page" of="$output/cut5.raw" bs=1 skip=512 seek=$((1057*512)) count=37 conv=notrunc 2>/dev/null
                    else
                        printf X | dd of="$output/cut5.raw" bs=1 seek=$((1056*512+offset)) conv=notrunc 2>/dev/null
                    fi
                    expected5="$output/cut5-reference.raw"
                    cp "$output/cut5.raw" "$expected5" ;;
                8) write_transform_page "$output/cut5.raw" "$output/generated-rule.page" 1056
                   dd if=/dev/zero of="$output/cut5.raw" bs=512 seek=1065 count=1 conv=notrunc 2>/dev/null ;;
                *) dd if="$output/generated-rule.page" of="$output/cut5.raw" bs=512 count="$cut" seek=1056 conv=notrunc 2>/dev/null ;;
            esac
            if (( ${#diagnostic[@]} )); then
                # Девять секторов SUB5, заголовок TRF3 и остаток трёх секторов графа.
                case "$cut" in
                    0|1|2) counts="21 4 4 274 $((13-cut))" ;;
                    7|8) counts='21 3 3 274 10' ;;
                    *) counts='21 0 0 274 0' ;;
                esac
                cp "$output/cut5.raw" "$output/profile5.raw"
                stage="cut5-$cut" check_io "$counts" "$expected5" измерение5 profile5
            fi
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/cut5.raw" --запись > "$output/cut5-$cut.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/cut5-$cut.out"
            cmp "$expected5" "$output/cut5.raw"
        done
        for fault in missing damaged version; do
            cp "$output/branch.raw" "$output/invalid5.raw"
            case "$fault" in
                missing) ;;
                damaged)
                    write_transform_page "$output/invalid5.raw" "$output/result.page" 1056
                    printf X | dd of="$output/invalid5.raw" bs=1 seek=$((1056*512)) conv=notrunc 2>/dev/null ;;
                version)
                    make_transform_page "$output/result-rule.fuma" "$output/wrong-result.page" TRF2
                    write_transform_page "$output/invalid5.raw" "$output/wrong-result.page" 1056 ;;
            esac
            cp "$output/invalid5.raw" "$output/invalid5-reference.raw"
            "$output/vz" --проверить-arm64 "$output/выпуск5.Image" "$output/invalid5.raw" --запись > "$output/invalid5-$fault.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/invalid5-$fault.out"
            cmp "$output/invalid5-reference.raw" "$output/invalid5.raw"
        done
        cp "$output/self.raw" "$output/branch-busy.raw"
        printf X | dd of="$output/branch-busy.raw" bs=1 seek=$((728*512+7)) conv=notrunc 2>/dev/null
        cp "$output/branch-busy.raw" "$output/branch-busy-reference.raw"
        status=0
        "$output/vz" --проверить-arm64 "$output/ветка.Image" "$output/branch-busy.raw" --запись > "$output/branch-busy.out" 2> "$output/branch-busy.err" || status=$?
        if (( ${#diagnostic[@]} )); then
            [[ $status == 0 && ! -s "$output/branch-busy.err" ]]
            printf 'FUMA:CHOICE:026\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/branch-busy.out"
        else
            [[ $status == 4 && ! -s "$output/branch-busy.out" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/branch-busy.err"
        fi
        cmp "$output/branch-busy-reference.raw" "$output/branch-busy.raw"
        rename_step() { sed 's/"удаление"/"условие1"/g;s/"допуск"/"выбор1"/g;s/"замена"/"запас1"/g' "$1"; }
        rename_step "$output/canonical-step.fuma" > "$output/renamed.fuma"
        rename_step "$output/short.fuma" > "$output/renamed-short.fuma"
        if cmp -s "$output/renamed.fuma" "$output/canonical-step.fuma"; then exit 1; fi
        add_shared_choice() { sed 's/"имя":"замена"},/"имя":"замена"},{"значение":["если",["переменная","замена"],["истина"],["переменная","ядро"]],"имя":"второй"},/' "$1"; }
        add_shared_choice "$output/canonical-step.fuma" > "$output/multiple.fuma"
        add_shared_choice "$output/short.fuma" > "$output/multiple-short.fuma"
        if cmp -s "$output/multiple.fuma" "$output/canonical-step.fuma"; then exit 1; fi
        for variant in reordered renamed multiple; do
            expected_step="$output/short.fuma"
            if [[ $variant != reordered ]]; then expected_step="$output/$variant-short.fuma"; fi
            "$output/inline/граф" "$inline" граф < "$output/$variant.fuma" | cmp - "$expected_step"
            cp "$inherited" "$output/$variant.raw"
            write_step_reference "$output/$variant.fuma" "$output/$variant.raw"
            cp "$output/with-step-3.raw" "$output/$variant-reference.raw"
            write_step_reference "$output/$variant.fuma" "$output/$variant-reference.raw"
            write_upgrade_reference "$expected_step" "$output/$variant-reference.raw"
            "$output/vz" --проверить-arm64 "$output/замена-шага.Image" "$output/$variant.raw" --запись > "$output/$variant.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$variant.out"
            cmp "$output/$variant-reference.raw" "$output/$variant.raw"
            check_step_restart "$variant" шаг-с-диска
        done
        # На новой ветке проверяем TRF2 отдельно и вместе с тождественной TRF1.
        for mode in valid both damaged wrong-version; do
            name="reuse-$mode"
            cp "$inherited" "$output/$name.raw"
            cp "$output/with-step-3.raw" "$output/$name-reference.raw"
            for target in "$output/$name.raw" "$output/$name-reference.raw"; do
                write_step_reference "$output/renamed.fuma" "$target"
                dd if="$output/self.raw" of="$target" bs=512 skip=1040 seek=1040 count=10 conv=notrunc 2>/dev/null
                if [[ $mode == both ]]; then
                    write_transform_page "$target" "$output/identity.page"
                elif [[ $mode == wrong-version ]]; then
                    write_transform_page "$target" "$output/seed.page" 1040
                elif [[ $mode == damaged ]]; then
                    printf X | dd of="$target" bs=1 seek=$((1040*512+1)) conv=notrunc 2>/dev/null
                fi
            done
            if [[ $mode == valid || $mode == both ]]; then
                write_upgrade_reference "$output/renamed-short.fuma" "$output/$name-reference.raw"
            fi
            "$output/vz" --проверить-arm64 "$output/самоприменение.Image" "$output/$name.raw" --запись > "$output/$name.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$name.out"
            cmp "$output/$name-reference.raw" "$output/$name.raw"
            check_step_restart "$name" самоприменение
        done
        for variant in renamed multiple ambiguous nested; do
            expected_rule_result="$output/$variant.fuma"
            if [[ $variant == renamed || $variant == multiple ]]; then
                expected_rule_result="$output/$variant-short.fuma"
            fi
            "$output/swift-self-next/граф" "$output/operator-self-next.fuma" граф < "$output/$variant.fuma" | cmp - "$expected_rule_result"
        done
        for cut in 1 511 512 3584 3585 7168 7171 8192 8193 8216 8703 8704; do
            cp "$output/upgrade.raw" "$output/torn-upgrade.raw"
            step_prefix "$cut" "$output/torn-upgrade.raw" 200 "$output/upgrade-reference.raw"
            "$output/vz" --проверить-arm64 "$output/замена-шага.Image" "$output/torn-upgrade.raw" --запись > "$output/upgrade-$cut.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/upgrade-$cut.out"
            cmp "$output/upgrade-reference.raw" "$output/torn-upgrade.raw"
        done
        for profile in замена-шага шаг-с-диска шаг-с-диска; do
            "$output/vz" --проверить-arm64 "$output/$profile.Image" "$output/upgrade.raw" --запись > "$output/upgrade.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/upgrade.out"
            cmp "$output/upgrade-reference.raw" "$output/upgrade.raw"
            dd if="$output/with-step.raw" of="$output/upgrade-reference.raw" bs=512 seek=175 skip=175 count=9 conv=notrunc 2>/dev/null
        done
        build_cycle_image отказ-резерва "-DFUMA_SUB_EVOLVE=\"$optimizer\"" "-DFUMA_SUB_STEP=\"$output/oversize.fuma\"" \
            "-DFUMA_SUB_FALLBACK=\"$output/evaluation.fuma\"" "-DFUMA_SUB_RETRY=\"$output/fallback.fuma\""
        cp "$inherited" "$output/no-retry.raw"
        "$output/vz" --проверить-arm64 "$output/отказ-резерва.Image" "$output/no-retry.raw" --запись > "$output/no-retry.out"
        if (( ${#diagnostic[@]} )); then
            printf 'FUMA:CHOICE:030\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/no-retry.out"
        else
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/no-retry.out"
        fi
        cmp "$inherited" "$output/no-retry.raw"
        for generation in 1 2; do
            if ((generation == 1)); then
                cp "$output/legacy-sub.raw" "$chain"
                reference="$selected"
            else
                cp "$output/after-publish.raw" "$chain"
                dd if=/dev/zero of="$chain" bs=512 count=1 seek=143 conv=notrunc 2>/dev/null
                reference="$inherited"
            fi
            "$output/vz" --проверить-arm64 "$output/цикл-разности.Image" "$chain" --запись > "$output/recover-$generation.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/recover-$generation.out"
            cmp "$reference" "$chain"
        done
        sed 's/,112,/,128,/' "$subsector" > "$output/outside.fuma"
        if cmp -s "$subsector" "$output/outside.fuma"; then exit 1; fi
        build_cycle_image вне-окна -UFUMA_SUB_SECTOR "-DFUMA_SUB_SECTOR=\"$output/outside.fuma\""
        sed 's/,112,/,120,/;s/,16,/,8,/' "$subsector" > "$output/overlap.fuma"
        build_cycle_image пересечение -DFUMA_NO_REOPTIMIZE "-DFUMA_SUB_EVOLVE=\"$optimizer\"" -UFUMA_SUB_SECTOR "-DFUMA_SUB_SECTOR=\"$output/overlap.fuma\""
        for fault in пустая код хвост длина префикс метка корень родитель потомок метка2 пустой2 окно пересечение нет-шага занятый-шаг разрыв-STP2 поздний-STP2 crc-шага правило связь-правила размер-правила обрыв-правила чужая-часть разрыв-правила чужой-заголовок четвёртая обрыв4 номер4 чужой4 лишний5; do
            invalid="$output/sub-$fault.raw"
            cp "$selected" "$invalid"
            profile=восстановить-разность
            case "$fault" in
                метка2) code=21; profile=улучшить-разность
                    printf '\001' | dd of="$invalid" bs=1 seek=$((144*512-1)) conv=notrunc 2>/dev/null ;;
                чужая-часть|разрыв-правила|чужой-заголовок)
                    profile=ремонт-шага; code=27
                    step_prefix 8205 "$invalid"
                    offset=$((168*512+1))
                    if [[ $fault == чужой-заголовок ]]; then offset=$((186*512+2)); fi
                    if [[ $fault == разрыв-правила ]]; then
                        dd if=/dev/zero of="$invalid" bs=512 count=1 seek=168 conv=notrunc 2>/dev/null
                    else
                        printf '\001' | dd of="$invalid" bs=1 seek="$offset" conv=notrunc 2>/dev/null
                    fi ;;
                разрыв-STP2|поздний-STP2) profile=замена-шага; code=26
                    cp "$output/with-step-3.raw" "$invalid"
                    step_prefix 8216 "$invalid" 200 "$output/upgrade-reference.raw"
                    if [[ $fault == разрыв-STP2 ]]; then
                        dd if=/dev/zero of="$invalid" bs=512 seek=159 count=9 conv=notrunc 2>/dev/null
                        printf X | dd of="$invalid" bs=1 seek=$((234*512+20)) conv=notrunc 2>/dev/null
                    fi ;;
                занятый-шаг) profile=замена-шага; code=26; cp "$output/occupied-step.raw" "$invalid" ;;
                crc-шага) profile=шаг-с-диска; code=25; cp "$output/upgrade.raw" "$invalid"
                    printf X | dd of="$invalid" bs=1 seek=$((200*512)) conv=notrunc 2>/dev/null ;;
                нет-шага) profile=шаг-с-диска; code=26; cp "$inherited" "$invalid" ;;
                размер-правила|обрыв-правила) profile=шаг-с-диска; cp "$output/with-step-3.raw" "$invalid"
                    code=26
                    if [[ $fault == размер-правила ]]; then
                        printf '\002\000\000\000' | dd of="$invalid" bs=1 seek=$((186*512+4)) conv=notrunc 2>/dev/null
                    else
                        dd if=/dev/zero of="$invalid" bs=512 count=1 seek=186 conv=notrunc 2>/dev/null
                    fi ;;
                правило|связь-правила) profile=шаг-с-диска; cp "$output/with-step-3.raw" "$invalid"
                    code=25; offset=$((152*512))
                    if [[ $fault == связь-правила ]]; then code=26; offset=$((186*512+12)); fi
                    printf '\001' | dd of="$invalid" bs=1 seek="$offset" conv=notrunc 2>/dev/null ;;
                чужой4) code=27; profile=развитие; cp "$extended" "$invalid"
                    dd if=/dev/zero of="$invalid" bs=512 count=1 seek=175 conv=notrunc 2>/dev/null
                    printf '\001' | dd of="$invalid" bs=1 seek=$((176*512+1)) conv=notrunc 2>/dev/null ;;
                лишний5) code=22; profile=развитие; cp "$extended" "$invalid"
                    printf '\001' | dd of="$invalid" bs=1 seek=$((192*512)) conv=notrunc 2>/dev/null ;;
                обрыв4) code=22; profile=цикл-разности; cp "$extended" "$invalid"
                    dd if=/dev/zero of="$invalid" bs=512 count=1 seek=175 conv=notrunc 2>/dev/null ;;
                номер4) code=26; profile=цикл-разности; cp "$extended" "$invalid"
                    printf '\003' | dd of="$invalid" bs=1 seek=$((175*512+12)) conv=notrunc 2>/dev/null ;;
                четвёртая) code=25; profile=цикл-разности; cp "$extended" "$invalid"
                    printf '\001' | dd of="$invalid" bs=1 seek=$((176*512+1)) conv=notrunc 2>/dev/null ;;
                пересечение) code=23; profile=пересечение ;;
                окно) code=23; profile=вне-окна; cp "$output/выбор-диск.raw" "$invalid" ;;
                пустой2) code=22; profile=наследовать-разность ;;
                родитель|потомок)
                    cp "$inherited" "$invalid"
                    profile=улучшить-разность
                    code=26; offset=$((143*512+32))
                    if [[ $fault == потомок ]]; then code=25; offset=$((144*512+1)); fi
                    printf '\001' | dd of="$invalid" bs=1 seek="$offset" conv=notrunc 2>/dev/null ;;
                метка) code=21; printf '\001' | dd of="$invalid" bs=1 seek=$((128*512-1)) conv=notrunc 2>/dev/null ;;
                корень) code=26; printf '\001' | dd of="$invalid" bs=1 seek=$((127*512+24)) conv=notrunc 2>/dev/null ;;
                длина) code=23; printf '\001' | dd of="$invalid" bs=1 seek=$((127*512+4)) conv=notrunc 2>/dev/null ;;
                префикс) code=27; profile=разность-диск
                    cp "$output/legacy-sub.raw" "$invalid"
                    printf '\001' | dd of="$invalid" bs=1 seek=$((128*512+2)) conv=notrunc 2>/dev/null ;;
                пустая) code=22; cp "$output/выбор-диск.raw" "$invalid" ;;
                код) code=25; printf '\001' | dd of="$invalid" bs=1 seek=$((128*512+1)) conv=notrunc 2>/dev/null ;;
                хвост) code=24; profile=разность-диск
                    printf '\001' | dd of="$invalid" bs=1 seek=$((136*512-1)) conv=notrunc 2>/dev/null ;;
            esac
            if [[ $fault != пустой2 && $fault != пересечение ]] && cmp -s "$selected" "$invalid"; then exit 1; fi
            cp "$invalid" "$output/unchanged.raw"
            status=0
            "$output/vz" --проверить-arm64 "$output/$profile.Image" "$invalid" --запись > "$output/sub-$fault.out" 2> "$output/sub-$fault.err" || status=$?
            if (( ${#diagnostic[@]} )); then
                [[ $status == 0 && ! -s "$output/sub-$fault.err" ]]
                printf 'FUMA:CHOICE:0%d\nFUMA:VZ:PSCI:OFF\n' "$code" | cmp - "$output/sub-$fault.out"
            else
                [[ $status == 4 && ! -s "$output/sub-$fault.out" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/sub-$fault.err"
            fi
            cmp "$output/unchanged.raw" "$invalid"
        done
        echo 'Страница SUB записана и восстановлена без графа специализации'
        continue
    fi
    if [[ $expected == пауза-диск ]]; then
        cp "$output/full.raw" "$output/paused.raw"
        "$output/vz" --проверить-arm64 "$output/$expected.Image" "$output/paused.raw" --запись > "$output/paused.out"
        printf "FUMA:VZ:PSCI:OFF\n" | cmp - "$output/paused.out"
        continue
    fi
    if [[ $expected == выбор-диск || $expected == откат-диск ]]; then
        selected="$output/$expected.raw"
        cp "$output/full.raw" "$selected"
        for boot in первый повтор продолжение зеркало программа; do
            if [[ $boot == продолжение ]]; then cp "$output/pending-choice.raw" "$selected"; fi
            if [[ $boot == зеркало ]]; then cp "$output/old-root.raw" "$selected"; fi
            if [[ $boot == программа ]]; then cp "$output/without-program.raw" "$selected"; fi
            "$output/vz" --проверить-arm64 "$output/$expected.Image" "$selected" --запись > "$output/$expected.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$expected.out"
            if [[ $boot == первый ]]; then
                dd if="$selected" bs=512 skip=113 count=1 2>/dev/null > "$output/record"
                dd if="$selected" bs=512 skip=3 count=1 2>/dev/null | head -c 16 | cmp - <(head -c 16 "$output/record")
                [[ $(od -An -tu4 -j20 -N4 "$output/record" | tr -d ' ') == "$rejected" ]]
                cp "$output/full.raw" "$output/record.raw"
                dd if="$output/record" of="$output/record.raw" bs=512 seek=113 conv=notrunc 2>/dev/null
                if [[ $rejected == 0 ]]; then
                    cmp "$output/record.raw" "$output/paused.raw"
                    cp "$output/paused.raw" "$output/pending-choice.raw"
                else
                    cp "$output/record.raw" "$output/pending-choice.raw"
                fi
                { printf 'FMR1\161\000\000\000'; head -c 32 "$output/record"; } |
                    dd of="$output/record.raw" bs=512 seek=114 conv=notrunc 2>/dev/null
                cp "$output/record.raw" "$output/old-root.raw"
                dd if="$output/old-root.raw" bs=512 skip=114 count=1 2>/dev/null |
                    dd of="$output/record.raw" bs=512 seek=115 conv=notrunc 2>/dev/null
                cp "$output/record.raw" "$output/without-program.raw"
                dd if="$selected" bs=512 skip=116 count=8 2>/dev/null > "$output/program-page"
                if [[ $rejected == 0 ]]; then
                    tr -d "\000" < "$output/program-page" > "$output/guest-compact.json"
                    test -s "$output/guest-compact.json"
                    cp "$output/guest-compact.json" "$output/expected-page"
                    truncate -s 4096 "$output/expected-page"
                    dd if="$output/expected-page" of="$output/record.raw" bs=512 seek=116 conv=notrunc 2>/dev/null
                fi
            fi
            cmp "$output/record.raw" "$selected"
        done
        build_cycle_image "$expected-без-повтора" -DFUMA_NO_REOPTIMIZE
        "$output/vz" --проверить-arm64 "$output/$expected-без-повтора.Image" "$selected" --запись > "$output/cold.out"
        printf "FUMA:VZ:PSCI:OFF\n" | cmp - "$output/cold.out"
        cmp "$output/record.raw" "$selected"
        faults=(хвост корень решение контроль обрыв потеря ссылка копия хвост-корня двойная-потеря зеркало граф хвост-графа маска)
        if [[ $rejected == 1 ]]; then faults=(преобразование двойная-потеря обрыв хвост корень решение); fi
        for fault in "${faults[@]}"; do
            fault_image="$expected"
            if [[ $fault == преобразование ]]; then fault_image=выбор-диск; fi
            invalid="$output/$fault.raw"
            cp "$selected" "$invalid"
            case "$fault" in
                хвост) code=11; offset=511; value='\001' ;;
                корень) code=12; offset=8; value='\041' ;;
                преобразование) code=13 ;;
                решение) code=14; offset=20; value='\002' ;;
                контроль) code=15; offset=20; value='\001' ;;
                обрыв) code=15; offset=24; value='\000\000\000\000\000\000\000\000' ;;
                потеря) code=16; dd if=/dev/zero of="$invalid" bs=512 count=1 seek=113 conv=notrunc 2>/dev/null ;;
                двойная-потеря) code=16; dd if=/dev/zero of="$invalid" bs=512 count=2 seek=113 conv=notrunc 2>/dev/null ;;
                зеркало) code=16; offset=1535; value="\001" ;;
                граф) code=16; offset=1536; value="\001" ;;
                маска) code=16; offset=$((1536 + $(LC_ALL=C grep -bo "63]" "$output/guest-compact.json" | cut -d: -f1) + 1)); value=2 ;;
                хвост-графа) code=16; offset=5631; value="\001" ;;
                ссылка) code=16; offset=516; value='\160' ;;
                копия) code=16; offset=540; value='\001' ;;
                хвост-корня) code=16; offset=1023; value='\001' ;;
            esac
            if [[ $fault != преобразование && $fault != потеря && $fault != двойная-потеря ]]; then
                printf '%b' "$value" | dd of="$invalid" bs=1 seek=$((113*512+offset)) conv=notrunc 2>/dev/null
                if cmp -s "$selected" "$invalid"; then exit 1; fi
            fi
            cp "$invalid" "$output/unchanged.raw"
            status=0
            "$output/vz" --проверить-arm64 "$output/$fault_image.Image" "$invalid" --запись > "$output/$fault.out" 2> "$output/$fault.err" || status=$?
            if (( ${#diagnostic[@]} )); then
                [[ $status == 0 && ! -s "$output/$fault.err" ]]
                printf 'FUMA:CHOICE:0%d\nFUMA:VZ:PSCI:OFF\n' "$code" | cmp - "$output/$fault.out"
            else
                [[ $status == 4 && ! -s "$output/$fault.out" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$fault.err"
            fi
            cmp "$output/unchanged.raw" "$invalid"
        done
        echo "$expected — выбор транслятора восстановлен без изменения диска"
        continue
    fi
    if [[ $expected == резерв-диск ]]; then continue; fi
    if [[ $expected == авто-начало ]]; then
        auto="$output/auto-start.raw"
        truncate -s "$disk_bytes" "$auto"
        auto_boot() {
            "$output/vz" --проверить-arm64 "$output/$1.Image" "$auto" --запись > "$output/auto.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/auto.out"
        }
        auto_boot шаг-начало
        {
            printf '\001\000\000\000\030\000\000\000'
            for page in 1 2 3; do
                dd if=/dev/zero bs=4096 count=1 2>/dev/null | gzip -cn | tail -c8 | head -c4
            done
        } > "$output/initial"
        truncate -s 508 "$output/initial"
        {
            cat "$output/initial"
            gzip -cn < "$output/initial" | tail -c8 | head -c4
        } | cmp - <(dd if="$auto" bs=512 skip=33 count=1 2>/dev/null)
        auto_boot диск
        dd if="$auto" bs=512 skip=21 count=3 2>/dev/null | cmp - "$output/copy.seed"
        cp "$auto" "$output/auto-base.raw"
        for limit in 2 4 7; do
            cp "$output/auto-base.raw" "$auto"
            if [[ $limit -lt 7 ]]; then
                printf X | dd of="$auto" bs=1 seek=$(((limit+8)*4096-1)) conv=notrunc 2>/dev/null
            fi
            cp "$auto" "$output/auto-expected.raw"
            if [[ $limit -gt 2 ]]; then
                request_copy "$output/auto-expected.raw" "$limit"
            fi
            for ((n=3;n<=limit;n++)); do
                reference_copy "$output/auto-expected.raw" "$n"
                if [[ $limit == 7 && $n == 4 ]]; then
                    cp "$output/auto-expected.raw" "$output/auto-cut.raw"
                fi
            done
            auto_boot диск
            cmp "$auto" "$output/auto-expected.raw"
            auto_boot диск
            cmp "$auto" "$output/auto-expected.raw"
        done
        # После сброса пятой страницы каталог ещё не опубликован.
        cp "$output/auto-cut.raw" "$auto"
        dd if="$output/auto-expected.raw" bs=512 skip=88 count=8 2>/dev/null |
            dd of="$auto" bs=512 seek=88 conv=notrunc 2>/dev/null
        auto_boot диск
        cmp "$auto" "$output/auto-expected.raw"
        truncate -s 0 "$auto"
        truncate -s "$disk_bytes" "$auto"
        auto_boot авто-начало
        cmp "$auto" "$output/auto-expected.raw"
        auto_boot перенос-диск
        cmp "$auto" "$output/auto-expected.raw"
        # Воспроизводим границы пяти подтверждённых записей установки.
        prefix="$output/seed-prefix.raw"
        truncate -s "$disk_bytes" "$prefix"
        for part in '8 8' '24 8' "2048 $((extension_pages*8))" '33 1' '21 3'; do
            dd if="$output/auto-expected.raw" bs=512 skip="${part% *}" count="${part#* }" 2>/dev/null |
                dd of="$prefix" bs=512 seek="${part% *}" conv=notrunc 2>/dev/null
            cp "$prefix" "$auto"
            auto_boot авто-начало
            cmp "$auto" "$output/auto-expected.raw"
        done
        echo 'Восстановлены пять префиксов первичной установки'
        occupied="$output/occupied-start.raw"
        confirm_rejection() {
            cp "$occupied" "$output/occupied-before.raw"
            "$output/vz" --проверить-arm64 "$output/отказ$1-начало.Image" "$occupied" --запись > "$output/rejection.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/rejection.out"
            cmp "$occupied" "$output/occupied-before.raw"
        }
        for mask in 2 4 5 6 8 9 10 11 12 13 14; do
            truncate -s 0 "$occupied"
            truncate -s "$disk_bytes" "$occupied"
            bit=1
            for part in '8 8' '24 8' '33 1' '21 3'; do
                if ((mask & bit)); then
                    dd if="$prefix" bs=512 skip="${part% *}" count="${part#* }" 2>/dev/null |
                        dd of="$occupied" bs=512 seek="${part% *}" conv=notrunc 2>/dev/null
                fi
                bit=$((bit*2))
            done
            confirm_rejection 32
        done
        for defect in tail gap first program catalog copy; do
            cp "$prefix" "$occupied"
            case $defect in
                first) reason=1; printf X | dd of="$occupied" bs=1 seek=8191 conv=notrunc 2>/dev/null ;;
                tail) reason=16; printf X | dd of="$occupied" bs=1 seek=57343 conv=notrunc 2>/dev/null ;;
                gap) reason=32; dd if=/dev/zero of="$occupied" bs=512 seek=24 count=8 conv=notrunc 2>/dev/null ;;
                program) reason=2; printf X | dd of="$occupied" bs=1 seek=16383 conv=notrunc 2>/dev/null ;;
                catalog) reason=4; printf X | dd of="$occupied" bs=1 seek=17407 conv=notrunc 2>/dev/null ;;
                copy) reason=8; printf X | dd of="$occupied" bs=1 seek=12287 conv=notrunc 2>/dev/null ;;
            esac
            confirm_rejection "$reason"
            status=0
            "$output/vz" --проверить-arm64 "$output/авто-начало.Image" "$occupied" --запись > "$output/start.out" 2> "$output/start.err" || status=$?
            [[ $status == 4 && ! -s "$output/start.out" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/start.err"
            cmp "$occupied" "$output/occupied-before.raw"
        done
        # Неверный код причины не должен давать подтверждения.
        status=0
        "$output/vz" --проверить-arm64 "$output/отказ32-начало.Image" "$occupied" --запись > "$output/start.out" 2> "$output/start.err" || status=$?
        [[ $status == 4 && ! -s "$output/start.out" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/start.err"
        cmp "$occupied" "$output/occupied-before.raw"
        echo 'Подтверждены шесть причин отказа и все 11 пропусков установки'
        cp "$output/auto-expected.raw" "$auto"
        echo 'С пустого диска за одну загрузку опубликованы 64 версии и пять копий'
        echo 'За одну загрузку гость выполнил заявку до границы, включая повтор после обрыва'
    fi
    if [[ $expected == группы-начало ]]; then
        deep="$output/deep.raw"
        truncate -s "$disk_bytes" "$deep"
        for boot in группы-начало диск диск; do
            "$output/vz" --проверить-arm64 "$output/$boot.Image" "$deep" --запись > "$output/deep.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/deep.out"
            dd if="$deep" bs=4096 skip=3 count=1 2>/dev/null | cmp - "$packed/delegation.page"
            dd if="$deep" bs=4096 skip=256 2>/dev/null | cmp - "$packed/deep.pages"
            if [[ $boot == диск ]]; then
                head -c 1024 "$deep" | cmp - "$output/expected.bin"
                if [[ -e "$output/deep-full.raw" ]]; then cmp "$deep" "$output/deep-full.raw"; fi
                cp "$deep" "$output/deep-full.raw"
            fi
        done
        echo 'Общий образ восстановил четыре группы по 16 страниц без изменения диска'
    fi
    if [[ $expected == *начало || $expected == обрыв-* ]]; then continue; fi
    if [[ $expected == перенос-диск ]]; then
        chain="$output/chain.raw"
        cp "$output/page-only.raw" "$chain"
        guest="$output/guest.raw"
        request_copy() {
            printf "FUMA\\$(printf '%03o' "$2")\\$(printf '%03o' "$((255-$2))")" |
                dd of="$1" bs=512 seek=20 conv=notrunc 2>/dev/null
            dd if="$copy_graph" of="$1" bs=512 seek=21 conv=notrunc 2>/dev/null
        }
        cp "$chain" "$guest"
        request_copy "$guest" 7
        mirror() {
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$guest" --запись > "$output/guest.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/guest.out"
            cp "$chain" "$output/expected.raw"
            request_copy "$output/expected.raw" 7
            cmp "$output/expected.raw" "$guest"
        }
        for generation in 3 4 5 6 7; do
            reference_copy "$chain" "$generation"
            if [[ $generation == 5 ]]; then
                # Обрыв после FLUSH страницы до публикации каталога.
                dd if="$chain" bs=512 skip=88 count=8 2>/dev/null |
                    dd of="$guest" bs=512 seek=88 conv=notrunc 2>/dev/null
            fi
            mirror
            cp "$chain" "$output/chain-before.raw"
            boot=диск
            if [[ $generation == 7 ]]; then boot=перенос-диск; fi
            "$output/vz" --проверить-arm64 "$output/$boot.Image" "$chain" --запись > "$output/chain.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/chain.out"
            cmp "$output/chain-before.raw" "$chain"
        done
        mirror
        for target in 2 4 8; do
            cp "$output/page-only.raw" "$guest"
            request_copy "$guest" "$target"
            for step in 1 2 3; do
                cp "$guest" "$output/expected.raw"
                if [[ $target == 4 && $step -lt 3 ]]; then
                    for part in "$((34+step)) 1" "$((64+8*step)) 8"; do
                        dd if="$chain" bs=512 skip="${part% *}" count="${part#* }" 2>/dev/null |
                            dd of="$output/expected.raw" bs=512 seek="${part% *}" conv=notrunc 2>/dev/null
                    done
                fi
                "$output/vz" --проверить-arm64 "$output/диск.Image" "$guest" --запись > "$output/guest.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/guest.out"
                cmp "$output/expected.raw" "$guest"
            done
        done
        for fault in gap parent occupied graph target; do
            cp "$chain" "$output/broken.raw"
            if [[ $fault == occupied || $fault == graph || $fault == target ]]; then
                cp "$output/page-only.raw" "$output/broken.raw"
                request_copy "$output/broken.raw" 7
                offset=40959
                if [[ $fault == graph ]]; then offset=10752; fi
                if [[ $fault == target ]]; then offset=10245; fi
                printf X | dd of="$output/broken.raw" bs=1 seek="$offset" conv=notrunc 2>/dev/null
            elif [[ $fault == gap ]]; then
                dd if=/dev/zero of="$output/broken.raw" bs=512 seek=36 count=1 conv=notrunc 2>/dev/null
            else
                dd if=/dev/zero of="$output/header" bs=4 seek=5 count=1 conv=notrunc 2>/dev/null
                {
                    cat "$output/header"
                    gzip -cn < "$output/header" | tail -c8 | head -c4
                } | dd of="$output/broken.raw" bs=512 seek=39 conv=notrunc 2>/dev/null
            fi
            cp "$output/broken.raw" "$output/chain-before.raw"
            status=0
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/broken.raw" --запись > "$output/chain.out" 2> "$output/chain.err" || status=$?
            [[ $status == 4 && ! -s "$output/chain.out" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/chain.err"
            cmp "$output/chain-before.raw" "$output/broken.raw"
        done
        echo 'Проверены каталоги 3–7, разрыв и неверная ссылка с верной CRC'
        continue
    fi
    if [[ $expected == отказ-диск ]]; then
        truncate -s "$disk_bytes" "$output/occupied.raw"
        "$output/vz" --проверить-arm64 "$output/отказ-начало.Image" "$output/occupied.raw" --запись > "$output/seed.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/seed.out"
        head -c 512 "$output/occupied.raw" | cmp - <(head -c 512 "$output/expected.bin")
        cp "$output/occupied.raw" "$output/before.raw"
        "$output/vz" --проверить-arm64 "$output/$expected.Image" "$output/occupied.raw" --запись > "$output/occupied.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/occupied.out"
        cmp "$output/occupied.raw" "$output/before.raw"
        echo 'Гость отклонил повторный выбор сектора 0 до записи намерения'
        continue
    fi
    if [[ $expected == исправление-диск ]]; then
        cp "$output/occupied.raw" "$output/repaired.raw"
        for attempt in 1 2; do
            "$output/vz" --проверить-arm64 "$output/$expected.Image" "$output/repaired.raw" --запись > "$output/repaired.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/repaired.out"
            head -c 1024 "$output/repaired.raw" | cmp - "$output/expected.bin"
            if [[ $attempt == 1 ]]; then
                dd if="$output/repaired.raw" bs=256 skip=37 count=1 2>/dev/null | cmp - "$output/choice.bin"
                cp "$output/repaired.raw" "$output/accepted.raw"
                # Независимый эталон CRC двух исходных страниц и принятой программы.
                {
                    dd if="$output/repaired.raw" bs=4096 skip=1 count=1 2>/dev/null
                    dd if="$output/repaired.raw" bs=4096 skip=3 count=1 2>/dev/null
                    dd if="$output/repaired.raw" bs=4096 skip=256 count="$extension_pages" 2>/dev/null
                    dd if="$output/repaired.raw" bs=512 skip=18 count=1 2>/dev/null
                } | gzip -cn | tail -c 8 | head -c 4 > "$output/program.crc"
                for record in 3 5 7; do
                    dd if="$output/repaired.raw" bs=4 skip="$((record*128))" count=1 2>/dev/null | cmp - "$output/program.crc"
                done
                for record in 2 4 6; do
                    dd if="$output/repaired.raw" bs=512 skip="$record" count=1 2>/dev/null |
                        cmp - <(dd if="$output/occupied.raw" bs=512 skip="$record" count=1 2>/dev/null)
                done
                # Обрыв после сохранения программы до намерения второго поколения.
                cp "$output/occupied.raw" "$output/resume-policy.raw"
                dd if="$output/repaired.raw" of="$output/resume-policy.raw" bs=512 skip=18 seek=18 count=1 conv=notrunc 2>/dev/null
                if cmp -s "$output/occupied.raw" "$output/resume-policy.raw"; then exit 1; fi
                # Регрессия вне текущей заявки должна остановить запись.
                dd if="$output/resume-policy.raw" bs=512 skip=18 count=1 2>/dev/null |
                    head -c "$(wc -c < "$slots" | tr -d ' ')" > "$output/candidate.fuma"
                # Исполняем тот же граф выпуска в интерпретаторе и Swift.
                compile_graph swift-builder "$builder_definition"
                printf '1\n' | "$output/swift-builder/граф" "$builder_definition" граф | cmp - "$output/candidate.fuma"
                printf '%s\n' -1 0 2 3 16 17 99 | "$output/swift-builder/граф" "$builder_definition" отказ-диапазона |
                    cmp - <(printf 'диапазон-JSON\n%.0s' 1 2 3 4 5 6 7)
                sed 's/16,17/16,16/' "$output/candidate.fuma" > "$output/slot-regression.fuma"
                if cmp -s "$output/candidate.fuma" "$output/slot-regression.fuma"; then exit 1; fi
                dd if="$output/repaired.raw" of="$output/policy.bin" bs=512 skip=18 count=1 2>/dev/null
                for n in 7 103 207 208 256 257 360 "$((255+choice_size))" 360:7 360:360; do
                    bank=19
                    cp "$output/occupied.raw" "$output/partial.raw"
                    head -c "${n%:*}" "$output/policy.bin" | dd of="$output/partial.raw" bs=512 seek=18 conv=notrunc 2>/dev/null
                    if [[ $n == *:* ]]; then
                        head -c "${n#*:}" "$output/policy.bin" | dd of="$output/partial.raw" bs=512 seek=19 conv=notrunc 2>/dev/null
                        bank=112
                    fi
                    cp "$output/repaired.raw" "$output/expected-recovery.raw"
                    dd if="$output/partial.raw" of="$output/expected-recovery.raw" bs=512 skip=18 seek=18 count=2 conv=notrunc 2>/dev/null
                    dd if="$output/repaired.raw" of="$output/expected-recovery.raw" bs=512 skip=18 seek="$bank" count=1 conv=notrunc 2>/dev/null
                    for boot in исправление-диск отказ-диск; do
                        "$output/vz" --проверить-arm64 "$output/$boot.Image" "$output/partial.raw" --запись > "$output/partial.out"
                        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/partial.out"
                        cmp "$output/partial.raw" "$output/expected-recovery.raw"
                    done
                    echo "Программа восстановлена с сохранением первых $n байт"
                    # Полная программа уже записана, намерения второго поколения ещё нет.
                    if [[ $n == 360 || $n == 360:360 ]]; then
                        trial="$output/resume-$bank.raw"
                        cp "$output/occupied.raw" "$trial"
                        for sector in 18 19 112; do
                            dd if="$output/expected-recovery.raw" of="$trial" bs=512 skip="$sector" seek="$sector" count=1 conv=notrunc 2>/dev/null
                        done
                        if cmp -s "$trial" "$output/expected-recovery.raw"; then exit 1; fi
                        cp "$trial" "$output/padding-$bank.raw"
                        for pass in 1 2; do
                            "$output/vz" --проверить-arm64 "$output/отказ-диск.Image" "$trial" --запись > "$output/resume-$bank.out"
                            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/resume-$bank.out"
                            cmp "$output/expected-recovery.raw" "$trial"
                        done
                        echo "Восстановлен выбор из сектора $bank до намерения, повтор не изменил диск"
                    fi
                done
                # Только три незавершённые записи дают подтверждение исчерпания.
                reserve_disk="$output/reserve.raw"
                for condition in free exhausted published; do
                    cp "$output/occupied.raw" "$reserve_disk"
                    for sector in 18 19 112; do
                        if [[ $condition == free && $sector == 112 ]]; then break; fi
                        head -c 360 "$output/policy.bin" | dd of="$reserve_disk" bs=512 seek="$sector" conv=notrunc 2>/dev/null
                    done
                    if [[ $condition == published ]]; then
                        dd if="$output/repaired.raw" of="$reserve_disk" bs=512 skip=3 seek=3 count=1 conv=notrunc 2>/dev/null
                    fi
                    cp "$reserve_disk" "$output/reserve-before.raw"
                    status=0
                    "$output/vz" --проверить-arm64 "$output/резерв-диск.Image" "$reserve_disk" --запись > "$output/reserve.out" 2> "$output/reserve.err" || status=$?
                    cmp "$reserve_disk" "$output/reserve-before.raw"
                    if [[ $condition == exhausted ]]; then
                        [[ $status == 0 && ! -s "$output/reserve.err" ]]
                        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/reserve.out"
                        if (( ${#diagnostic[@]} )); then
                            "$output/vz" --проверить-arm64 "$output/исправление-диск.Image" "$reserve_disk" --запись > "$output/reason.out"
                            printf 'FUMA:RESERVE:99\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/reason.out"
                            cmp "$reserve_disk" "$output/reserve-before.raw"
                        else
                            echo 'Проверка канала Custom VirtIO пропущена'
                        fi
                        echo 'FUMA подтвердила исчерпание резерва выпуска без записи'
                    else
                        [[ $status == 4 && ! -s "$output/reserve.out" ]]
                        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/reserve.err"
                    fi
                done
                check_slot_program candidate 0 1 16 17
                check_slot_program slot-regression 0 1 16 16
                check_slot_program reserve 18 19 112 99
                check_slot_program choice 99 0 18 18
                echo 'Интерпретатор и Swift сверены для двух программ и графа выбора'
                cp "$output/resume-policy.raw" "$output/slot-regression.raw"
                dd if="$output/slot-regression.fuma" of="$output/slot-regression.raw" bs=512 seek=18 conv=notrunc 2>/dev/null
                cp "$output/slot-regression.raw" "$output/slot-regression-ref.raw"
                # Четыре сочетания результатов исходной программы и кандидата.
                check_slot_selection
                for mask in $(cat "$output/slot-admission.values"); do
                    trial="$output/select-$mask.raw"
                    source_disk=occupied
                    proposal=slot-regression
                    if ((mask & 1)); then source_disk=first-joined; fi
                    if ((mask & 2)); then proposal=candidate; fi
                    cp "$output/$source_disk.raw" "$trial"
                    dd if="$output/$proposal.fuma" of="$trial" bs=512 seek=18 conv=notrunc 2>/dev/null
                    dd if="$output/choice.bin" of="$trial" bs=256 seek=37 conv=notrunc 2>/dev/null
                    cp "$trial" "$output/pre-select.raw"
                    if [[ $mask == 0 ]]; then
                        "$output/vz" --проверить-arm64 "$output/двойной-отказ.Image" "$trial" --запись > "$output/select.out"
                        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/select.out"
                        cmp "$trial" "$output/pre-select.raw"
                        # Отдельно проверяем неизменность диска штатным образом.
                        status=0
                        "$output/vz" --проверить-arm64 "$output/исправление-диск.Image" "$trial" --запись > "$output/select.out" 2> "$output/select.err" || status=$?
                        if (( ${#diagnostic[@]} )); then
                            [[ $status == 0 && ! -s "$output/select.err" ]]
                            printf 'FUMA:SLOTERR:99\nFUMA:VZ:PSCI:OFF\n' | cmp - "$output/select.out"
                        else
                            [[ $status == 4 && ! -s "$output/select.out" ]]
                            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/select.err"
                        fi
                        cmp "$trial" "$output/pre-select.raw"
                        continue
                    fi
                    image=диск
                    if [[ $mask == 2 ]]; then image=исправление-диск; fi
                    for pass in 1 2; do
                        "$output/vz" --проверить-arm64 "$output/$image.Image" "$trial" --запись > "$output/select.out"
                        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/select.out"
                        head -c 1024 "$trial" | cmp - "$output/expected.bin"
                        dd if="$trial" bs=512 skip=18 count=1 2>/dev/null |
                            cmp - <(dd if="$output/pre-select.raw" bs=512 skip=18 count=1 2>/dev/null)
                        if [[ $pass == 1 ]]; then cp "$trial" "$output/select-once.raw"; fi
                        cmp "$trial" "$output/select-once.raw"
                    done
                    if [[ $mask == 2 ]]; then
                        # Пригоден только кандидат. Исключаем повторное исправление при загрузке.
                        cmp "$output/accepted.raw" "$trial"
                        "$output/vz" --проверить-arm64 "$output/отказ-диск.Image" "$trial" --запись > "$output/restart-candidate.out"
                        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/restart-candidate.out"
                        cmp "$output/accepted.raw" "$trial"
                    fi
                    if [[ $mask == 1 ]]; then
                        cp "$output/full-joined.raw" "$output/fallback.raw"
                        dd if="$output/pre-select.raw" of="$output/fallback.raw" bs=512 skip=18 seek=18 count=1 conv=notrunc 2>/dev/null
                        cmp "$trial" "$output/fallback.raw"
                    else
                        # Корень второго поколения включает принятый сектор 18.
                        {
                            dd if="$trial" bs=4096 skip=1 count=1 2>/dev/null
                            dd if="$trial" bs=4096 skip=3 count=1 2>/dev/null
                    dd if="$trial" bs=4096 skip=256 count="$extension_pages" 2>/dev/null
                            if [[ $mask == 3 ]]; then
                                dd if="$trial" bs=1 skip=$((33*512)) count=508 2>/dev/null
                            fi
                            dd if="$trial" bs=512 skip=18 count=1 2>/dev/null
                            if [[ $mask == 3 ]]; then
                                dd if="$trial" bs=1 skip=$((34*512)) count=508 2>/dev/null
                            fi
                        } | gzip -cn | tail -c8 | head -c4 > "$output/selected.crc"
                        dd if="$trial" bs=512 skip=3 count=1 2>/dev/null | head -c4 | cmp - "$output/selected.crc"
                    fi
                done
                echo 'После отказа кандидата сохранена исходная программа и восстановлены 64 версии'
                for fault in slot-regression missing padding padding-19 padding-112 torn choice-crc; do
                    if [[ $fault == padding* ]]; then
                        sector=18
                        if [[ $fault == padding ]]; then
                            cp "$output/accepted.raw" "$output/$fault.raw"
                        else
                            sector=${fault#padding-}
                        fi
                        printf '\001' | dd of="$output/$fault.raw" bs=1 seek=$((sector*512+511)) conv=notrunc 2>/dev/null
                    elif [[ $fault != slot-regression ]]; then
                        cp "$output/accepted.raw" "$output/$fault.raw"
                        if [[ $fault == missing ]]; then
                            dd if=/dev/zero of="$output/$fault.raw" bs=512 seek=18 count=1 conv=notrunc 2>/dev/null
                        elif [[ $fault == choice-crc ]]; then
                            # Синтаксически допустимая подмена решения при неизменной длине.
                            perl -0777 -i -pe '
                                my $g=substr($_,18*512+256,256);
                                $g =~ s/99,0,18,18/99,0,18,19/ or die;
                                substr($_,18*512+256,256)=$g
                            ' "$output/$fault.raw"
                        elif [[ $fault == torn ]]; then
                            dd if=/dev/zero of="$output/$fault.raw" bs=1 seek=$((18*512+360)) count=152 conv=notrunc 2>/dev/null
                        fi
                    fi
                    cp "$output/$fault.raw" "$output/before.raw"
                    status=0
                    "$output/vz" --проверить-arm64 "$output/$expected.Image" "$output/$fault.raw" --запись > "$output/$fault.out" 2> "$output/$fault.err" || status=$?
                    if (( ${#diagnostic[@]} )); then
                        [[ $status == 0 && ! -s "$output/$fault.err" ]]
                        case "$fault" in
                            missing) reason=SLOTERR:18 ;;
                            torn) reason=SLOTERR:19 ;;
                            slot-regression) reason=SLOTERR:99 ;;
                            padding*|choice-crc) reason=SLOTCRC:01 ;;
                            *) exit 1 ;;
                        esac
                        printf 'FUMA:%s\nFUMA:VZ:PSCI:OFF\n' "$reason" | cmp - "$output/$fault.out"
                    else
                        [[ $status == 4 && ! -s "$output/$fault.out" ]]
                        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$fault.err"
                    fi
                    cmp "$output/$fault.raw" "$output/before.raw"
                done
                # Этот образ останавливается при первом отказе и не умеет исправлять.
                "$output/vz" --проверить-arm64 "$output/отказ-диск.Image" "$output/resume-policy.raw" --запись > "$output/resume-policy.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/resume-policy.out"
                cmp "$output/repaired.raw" "$output/resume-policy.raw"
            else
                cmp "$output/repaired.raw" "$output/accepted.raw"
            fi
        done
        echo 'После отказа FUMA исправила сектор и восстановила 64 версии без изменения диска при повторной загрузке'
        continue
    fi
    if [[ $expected == диск ]]; then
        # Снимок из трёх страниц с относительными адресами 8, 16, 24.
        for variant in original other; do
            snapshot="$output/$variant.snapshot"
            truncate -s 16384 "$snapshot"
            printf '%s' "$variant" | dd of="$snapshot" bs=512 seek=24 conv=notrunc 2>/dev/null
            {
                printf '\001\000\000\000\030\000\000\000'
                for page in 1 2 3; do
                    dd if="$snapshot" bs=4096 skip="$page" count=1 2>/dev/null | gzip -cn | tail -c 8 | head -c 4
                done
            } > "$output/catalog"
            truncate -s 508 "$output/catalog"
            gzip -cn < "$output/catalog" | tail -c 8 | head -c 4 > "$output/catalog.crc"
            cat "$output/catalog" "$output/catalog.crc" | dd of="$snapshot" bs=512 seek=1 conv=notrunc 2>/dev/null
        done
        joined="$output/joined.raw"
        truncate -s "$disk_bytes" "$joined"
        dd if="$output/original.snapshot" of="$joined" bs=512 seek=32 conv=notrunc 2>/dev/null
        for boot in начало диск диск; do
            "$output/vz" --проверить-arm64 "$output/$boot.Image" "$joined" --запись > "$output/joined.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/joined.out"
            if [[ $boot == начало ]]; then
                dd if="$joined" bs=512 skip=32 count=32 2>/dev/null | cmp - "$output/original.snapshot"
                cp "$joined" "$output/first-joined.raw"
            else
                dd if="$joined" bs=512 skip=34 count=1 2>/dev/null | head -c 8 | cmp - <(printf '\002\000\000\000\040\000\000\000')
                dd if="$joined" bs=512 skip=64 count=2 2>/dev/null | cmp - <(head -c 1024 "$joined")
                dd if="$joined" bs=512 skip=33 count=1 2>/dev/null | cmp - <(dd if="$output/original.snapshot" bs=512 skip=1 count=1 2>/dev/null)
            fi
            if [[ -e "$output/full-joined.raw" ]]; then cmp "$joined" "$output/full-joined.raw"; fi
            if [[ $boot == диск ]]; then cp "$joined" "$output/full-joined.raw"; fi
        done
        cp "$joined" "$output/page-only.raw"
        dd if=/dev/zero of="$output/page-only.raw" bs=1024 count=1 conv=notrunc 2>/dev/null
        cp "$output/page-only.raw" "$output/before.raw"
        "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/page-only.raw" --запись > "$output/page-only.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/page-only.out"
        cmp "$output/page-only.raw" "$output/before.raw"
        echo 'Восстановлены 64 версии из страницы без обоих секторов кода'
        for count in 8 9; do
            cp "$output/first-joined.raw" "$output/resume-joined.raw"
            dd if="$joined" of="$output/resume-joined.raw" bs=512 skip=64 seek=64 count=8 conv=notrunc 2>/dev/null
            if [[ $count == 9 ]]; then
                dd if="$joined" of="$output/resume-joined.raw" bs=512 skip=34 seek=34 count=1 conv=notrunc 2>/dev/null
            fi
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/resume-joined.raw" --запись > "$output/resume-joined.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/resume-joined.out"
            cmp "$joined" "$output/resume-joined.raw"
        done
        for fault in page catalog codepage published-zero disagreement; do
            cp "$joined" "$output/mixed.raw"
            if [[ $fault == disagreement ]]; then
                printf 'X' | dd of="$output/mixed.raw" bs=1 seek=77 conv=notrunc 2>/dev/null
            elif [[ $fault == published-zero ]]; then
                cp "$output/first-joined.raw" "$output/mixed.raw"
                dd if="$joined" bs=512 skip=34 count=1 2>/dev/null | head -c 508 > "$output/zero.header"
                head -c 4096 /dev/zero | gzip -cn | tail -c 8 | head -c 4 |
                    dd of="$output/zero.header" bs=1 seek=16 conv=notrunc 2>/dev/null
                {
                    cat "$output/zero.header"
                    gzip -cn < "$output/zero.header" | tail -c 8 | head -c 4
                } | dd of="$output/mixed.raw" bs=512 seek=34 conv=notrunc 2>/dev/null
            elif [[ $fault == codepage ]]; then
                printf 'X' | dd of="$output/mixed.raw" bs=512 seek=64 conv=notrunc 2>/dev/null
            elif [[ $fault == page ]]; then
                printf 'X' | dd of="$output/mixed.raw" bs=512 seek=56 conv=notrunc 2>/dev/null
            else
                dd if="$output/other.snapshot" of="$output/mixed.raw" bs=512 seek=32 conv=notrunc 2>/dev/null
            fi
            cp "$output/mixed.raw" "$output/before.raw"
            status=0
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/mixed.raw" --запись > "$output/mixed.out" 2> "$output/mixed.err" || status=$?
            [[ $status == 4 && ! -s "$output/mixed.out" ]]
            printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/mixed.err"
            cmp "$output/mixed.raw" "$output/before.raw"
        done
        echo 'Два поколения связаны с каталогом трёх страниц'
        disk="$output/cycle.raw"
        truncate -s "$disk_bytes" "$disk"
        for start in 0 32; do
            boot="$output/диск.Image"
            if [[ $start == 0 ]]; then boot="$output/начало.Image"; fi
            cp "$disk" "$output/interrupted.raw"
            "$output/vz" --проверить-arm64 "$output/обрыв-${boot##*/}" "$output/interrupted.raw" --запись > "$output/break.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/break.out"
            dd if="$output/interrupted.raw" bs=512 skip="$((2+start/32))" count=1 2>/dev/null | cmp - <(head -c 512 /dev/zero)
            "$output/vz" --проверить-arm64 "$boot" "$disk" --запись > "$output/$start.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$start.out"
            dd if="$disk" bs=4096 skip=3 count=1 2>/dev/null | cmp - "$packed/delegation.page"
            dd if="$disk" bs=4096 skip=1 count=1 2>/dev/null | cmp - "$packed/program.page"
            dd if="$disk" bs=4096 skip=256 2>/dev/null | cmp - "$packed/extension.pages"
            if [[ $start == 0 ]]; then
                truncate -s "$disk_bytes" "$output/one.raw"
                dd if="$packed/program.page" of="$output/one.raw" bs=4096 seek=1 conv=notrunc 2>/dev/null
                "$output/vz" --проверить-arm64 "$boot" "$output/one.raw" --запись > "$output/one.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/one.out"
                cmp "$disk" "$output/one.raw"
                echo 'После обрыва между страницами восстановлен эталонный диск'
                cp "$disk" "$output/seed-only.raw"
                dd if=/dev/zero of="$output/seed-only.raw" bs=4096 count=1 conv=notrunc 2>/dev/null
                cp "$output/seed-only.raw" "$output/stray.raw"
                printf '\001' | dd of="$output/stray.raw" bs=1 seek=4087 conv=notrunc 2>/dev/null
                cp "$output/stray.raw" "$output/before.raw"
                status=0
                "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/stray.raw" --запись > "$output/stray.out" 2> "$output/stray.err" || status=$?
                [[ $status == 4 && ! -s "$output/stray.out" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/stray.err"
                cmp "$output/before.raw" "$output/stray.raw"
                "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/seed-only.raw" --запись > "$output/seed-only.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/seed-only.out"
                cmp "$disk" "$output/seed-only.raw"
                echo 'Первое поколение восстановлено после записи обеих страниц до намерения'
            fi
            for ((k=start; k<start+32; k++)); do
                byte=$((4*k))
                printf "\\000$(printf '\\%03o' "$byte")\\000\\021\\300\\003\\137\\326"
                printf "\\377$(printf '\\%03o' "$((255-byte))")\\377\\356\\077\\374\\240\\051"
            done >> "$output/expected.bin"
            head -c "$((512 + start*16))" "$disk" | cmp - "$output/expected.bin"
            head -c "$((512 + start*16))" "$output/interrupted.raw" | cmp - "$output/expected.bin"
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/interrupted.raw" --запись > "$output/recover.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/recover.out"
            cmp "$disk" "$output/interrupted.raw"
            cp "$disk" "$output/pending.raw"
            dd if=/dev/zero of="$output/pending.raw" bs=512 count=1 seek="$((6+start/32))" conv=notrunc 2>/dev/null
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/pending.raw" --запись > "$output/confirm.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/confirm.out"
            cmp "$disk" "$output/pending.raw"
            echo "Восстановлена публикация $((start+32)) версий"
            cp "$output/interrupted.raw" "$output/intent.raw"
            for sector in 0 2 6; do
                dd if=/dev/zero of="$output/intent.raw" bs=512 count=1 seek="$((sector+start/32))" conv=notrunc 2>/dev/null
            done
            slot=$((start/32))
            for prefix in 7 257 511; do
                cp "$output/intent.raw" "$output/torn.raw"
                dd if="$disk" of="$output/torn.raw" bs=1 skip="$((slot*512))" seek="$((slot*512))" count="$prefix" conv=notrunc 2>/dev/null
                cp "$disk" "$output/reference.raw"
                dd if="$disk" of="$output/reference.raw" bs=512 skip="$slot" seek="$((16+slot))" count=1 conv=notrunc 2>/dev/null
                dd if="$output/torn.raw" of="$output/reference.raw" bs=512 skip="$slot" seek="$slot" count=1 conv=notrunc 2>/dev/null
                "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/torn.raw" --запись > "$output/torn.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/torn.out"
                cmp "$output/reference.raw" "$output/torn.raw"
                "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/torn.raw" --запись > "$output/reopen.out"
                printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/reopen.out"
                if ((slot == 1)); then cmp "$output/reference.raw" "$output/torn.raw"; fi
                echo "Сектор $slot восстановлен после $prefix байтов"
            done
            "$output/vz" --проверить-arm64 "$output/диск.Image" "$output/intent.raw" --запись > "$output/intent.out"
            printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/intent.out"
            cmp "$disk" "$output/intent.raw"
            echo "По намерению восстановлены $((start+32)) версии"
            offsets=(496 4096 12288 16383 1048576 0 1024 2048)
            if [[ $start == 32 ]]; then offsets=(512 1536 2560); fi
            for offset in "${offsets[@]}"; do
                cp "$disk" "$output/bad.raw"
                if ((offset == 16383)); then
                    printf '\020' | dd of="$output/bad.raw" bs=1 seek="$offset" conv=notrunc 2>/dev/null
                elif ((offset < 3072 && offset % 512 == 0)); then
                    dd if=/dev/zero of="$output/bad.raw" bs=512 count=1 seek="$((offset/512))" conv=notrunc 2>/dev/null
                else
                    printf '\001' | dd of="$output/bad.raw" bs=1 seek="$offset" conv=notrunc 2>/dev/null
                fi
                if cmp -s "$disk" "$output/bad.raw"; then exit 1; fi
                cp "$output/bad.raw" "$output/before.raw"
                status=0
                "$output/vz" --проверить-arm64 "$output/$expected.Image" "$output/bad.raw" --запись > "$output/$offset.out" 2> "$output/$offset.err" || status=$?
                [[ $status == 4 && ! -s "$output/$offset.out" ]]
                printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$offset.err"
                cmp "$output/before.raw" "$output/bad.raw"
                echo "Диск с повреждением по смещению $offset остался неизменным"
            done
            echo "На диске проверены $((start+32)) версии"
        done
        cp "$disk" "$output/full.raw"
        "$output/vz" --проверить-arm64 "$output/$expected.Image" "$disk" --запись > "$output/full.out"
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/full.out"
        cmp "$disk" "$output/full.raw"
        echo 'Третья загрузка восстановила все 64 версии, диск не изменился'
        continue
    fi
    status=0
    "$output/vz" --проверить-arm64 "$output/$expected.Image" > "$output/$expected.out" 2> "$output/$expected.err" || status=$?
    if [[ $expected == запрет ]]; then
        [[ $status == 0 ]]
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$expected.out"
        echo 'Запрет графа FUMA остановил публикацию в свободную страницу'
    elif [[ $expected == пропуск ]]; then
        [[ $status == 0 ]]
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$expected.out"
        echo 'Проверены заявки 63 и 67 страниц, отказ 64 из 63 и вложенное разделение на 31 и 32'
        echo 'Отклонены смещения −4096, 270336, 4294967296, 8, пропуск страницы и выходы в обе соседние области'
    elif [[ $expected == 10 || $expected == глубина || $expected == регрессия12 || $expected == разность12 || $expected == сумма12 ]]; then
        if [[ $expected == сумма12 ]]; then echo 'Сокращённый в госте транслятор, цепочка ADD от 0 до 4095 с шагом 65'; fi
        if [[ $expected == глубина ]]; then echo "Проверка четырёх групп по 16 страниц"; fi
        [[ $status == 0 ]]
        printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/$expected.out"
        if [[ $expected == разность12 ]]; then
            echo "SUB A(7)=5, B(15)=10, A(11)=9, 64 версии, 128 сравнений и 128 повторных вызовов"
            continue
        fi
        echo 'A(3)=5, B(5)=10, A(7)=9, 64 версии, 128 сравнений с FUMA, 128 повторных вызовов'
    else
        [[ $status == 4 && ! -s "$output/$expected.out" ]]
        printf 'FUMA:VZ:TIMEOUT\n' | cmp - "$output/$expected.err"
        echo "Контроль $expected завершился без подтверждения"
    fi
done
# Сверяем результаты повторно после всех трёх опытов, пока их ещё можно различить.
cmp "$output/resumed-reference.raw" "$output/branch-regression.raw"
cmp "$output/regression-ref.raw" "$output/regression.raw"
cmp "$output/slot-regression-ref.raw" "$output/slot-regression.raw"

# Полный граф суммы служит входом транслятора у обоих исполнителей.

for operator in следующая-сумма выпустить-сумму-arm64; do
    definition="$repo/fuma/packages/обратная-связь/$operator.fuma"
    compile_graph "$operator" "$definition"
done
sum_graph() {
    printf '%s\n' "$1" | "$output/следующая-сумма/граф" "$repo/fuma/packages/обратная-связь/следующая-сумма.fuma" граф
}
translate_sum() {
    "$output/выпустить-сумму-arm64/граф" "$repo/fuma/packages/обратная-связь/выпустить-сумму-arm64.fuma" пакет
}
for ((n=0; n<4096; n++)); do printf '%d\n' "$n"; done |
    "$output/следующая-сумма/граф" "$repo/fuma/packages/обратная-связь/следующая-сумма.fuma" графы |
    tee "$output/sums.graphs" | translate_sum > "$output/sums.actual"
# Ожидаемые операнды строим независимо от генератора FUMA.
n=0
while IFS= read -r program; do
    x='["переменная","вход"]'
    if ((n < 32)); then actual="$x,$n"; other="$n,$x"
    else actual="$n,$x"; other="$x,$n"; fi
    prefix='["сложить",'
    [[ $program == *"$prefix$actual]"* ]]
    printf '%s\n' "${program/"$prefix$actual]"/$prefix$other]}"
    ((++n))
done < "$output/sums.graphs" > "$output/reversed.graphs"
[[ $n == 4096 ]]
translate_sum < "$output/reversed.graphs" | cmp - "$output/sums.actual"
for ((n=0; n<4096; n++)); do
    printf '[0,%d,%d,17,192,3,95,214]\n' "$(((n<<2)&255))" "$((n>>6))"
done | cmp - "$output/sums.actual"
sum_graph 1 | sed 's/граф-JSON.2/граф-JSON.3/' > "$output/wrong-schema.fuma"
if translate_sum < "$output/wrong-schema.fuma" > "$output/wrong-schema.out" 2> "$output/wrong-schema.err"; then exit 1; fi
[[ ! -s "$output/wrong-schema.out" ]]
grep -q 'диапазон-JSON' "$output/wrong-schema.err"
echo 'Сверены 4096 пар графов суммы и инструкции ARM64, чужая схема отклонена'
# Проверяем ту же специализацию независимо от гостевой загрузки.
definition="$repo/fuma/packages/обратная-связь"
optimizer_definition="$definition/упростить-поле-транслятора.fuma"
compile_graph optimizer "$optimizer_definition"
optimize() {
    "$output/optimizer/граф" "$optimizer_definition" граф
}
optimize < "$graph" > "$output/compact.json"
cmp "$output/guest-compact.json" "$output/compact.json"
page_definition="$definition/проверить-страницу-транслятора.fuma"
compile_graph page-check "$page_definition"
records="$output/replacements.S"
: > "$records"
count=0
check_replacement() {
    local input="$output/pair-$count" answer="$output/expected-$count"
    if [[ -z $3 ]]; then
        printf "[%s,%s]" "$1" "$2" > "$input"
    else
        printf "[%s,%s,%s]" "$1" "$2" "$3" > "$input"
    fi
    printf '%s' "$4" > "$answer"
    "$output/page-check/граф" "$page_definition" граф < "$input" | cmp - "$answer"
    record_case replacement "$page_check" "$input" "$answer"
}
record_case() {
    local label=$1 program=$2 input=$3 answer=$4
    {
        printf '    .quad .L%sGraph\n    .word %d, %d, 0, %d\n' \
            "$label" "$(wc -c < "$program")" "$(wc -c < "$input")" "$(wc -c < "$answer")"
        printf '    .incbin "%s"\n    .incbin "%s"\n    .balign 8\n' "$input" "$answer"
    } >> "$records"
    count=$((count+1))
}
trusted=$(tr -d '\n' < "$page_rule")
original=$(cat "$graph")
accepted=$(cat "$output/compact.json")
check_replacement "$trusted" "$original" "" "$accepted"
check_replacement "$trusted" "$original" "$accepted" "$accepted"
wrong_source=$(sed 's/4,\["вычесть"/5,["вычесть"/' "$graph")
[[ "$wrong_source" != "$original" ]]
check_replacement "$trusted" "$wrong_source" "$accepted" 0
check_replacement "$trusted" "$wrong_source" "" 0
for mutation in 's/,63]/,62]/' 's/целые64/целые32/' 's/верх/низ/'; do
    changed=$(sed "$mutation" "$output/compact.json")
    [[ "$changed" != "$accepted" ]]
    check_replacement "$trusted" "$original" "$changed" 0
done
# Независимое правило свёртки константы в графах другой длины.
old='{"значение":["умножить",3,7],"имя":"k"}'
new='{"значение":21,"имя":"k"}'
other='{"значение":1,"имя":"n"}'
fold="[$old,$new]"
small_graph() {
    printf '{"переменные":[%s],"результат":["переменная","k"],"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей"}' "$1"
}
for prefix in '' "$other,"; do
    check_replacement "$fold" "$(small_graph "$prefix$old")" "" "$(small_graph "$prefix$new")"
    check_replacement "$fold" "$(small_graph "$prefix$old")" "$(small_graph "$prefix$new")" "$(small_graph "$prefix$new")"
done
check_replacement "$fold" "$(small_graph "$old,$old")" "" 0
check_replacement "$fold" "$(small_graph "$new")" "" 0
check_replacement "$fold" "$(small_graph "$old,$old")" "$(small_graph "$new,$new")" 0
check_replacement "$fold" "$(small_graph "$new")" "$(small_graph "$new")" 0
check_replacement "$fold" "$(small_graph "$other,$old")" "$(small_graph "$new,$other")" 0
check_replacement "[$old,$old]" "$(small_graph "$old")" "$(small_graph "$old")" 0
check_replacement "$fold" "$(small_graph "$old")" "$(small_graph "$new" | sed 's/"результат":\[.*\],"схема"/"результат":42,"схема"/')" 0
check_replacement "$fold" "$(small_graph "$old")" "$(small_graph "$new" | sed 's/^{/{"лишнее":0,/')" 0
derive_definition="$definition/вывести-правило-остатка.fuma"
compile_graph derive "$derive_definition"
# Готовая пара используется только как независимый эталон.
expected_rule=$(printf '[{"значение":%s,"имя":"поле"},{"значение":%s,"имя":"поле"}]' \
    "$(plutil -extract 0.значение json -o - "$page_rule")" \
    "$(plutil -extract 1.значение json -o - "$page_rule")")
check_derivation() {
    local input="$output/source-$count" answer="$output/expected-$count"
    printf '%s' "$1" > "$input"
    printf '%s' "$2" > "$answer"
    "$output/derive/граф" "$derive_definition" граф < "$input" | cmp - "$answer"
    record_case derive "$derive_rule" "$input" "$answer"
}
check_derivation "$original" "$expected_rule"
check_derivation "$(sed 's/,64/,32/g' "$graph")" "$(printf '%s' "$expected_rule" | sed 's/,64/,32/g;s/,63]/,31]/g')"
check_derivation "$(sed 's/,64/,48/g' "$graph")" 0
check_derivation "$(sed 's/,64/,0/g' "$graph")" 0
check_derivation "$(sed 's/,64]/,32]/' "$graph")" 0
check_derivation "$(sed 's/,0,4095]/,-1,4095]/' "$graph")" 0
check_derivation "$wrong_source" 0
check_derivation "$accepted" 0
for anchor in x верх поле; do
    shifted=$(sed "s/{\"имя\":\"$anchor\"/$other,{\"имя\":\"$anchor\"/" "$graph")
    [[ "$shifted" != "$original" ]]
    check_derivation "$shifted" "$expected_rule"
done
for duplicate in аргумент верх поле; do
    changed=$(printf '%s' "$shifted" | sed "s/\"имя\":\"n\"/\"имя\":\"$duplicate\"/")
    [[ "$changed" != "$shifted" ]]
    check_derivation "$changed" 0
done
# Выбор каталога по маске команды чтения. Биты повреждения меняют только CRC.
root_definition="$definition/корень-снимка.json"
compile_graph snapshot-root "$root_definition"
root_program="$output/snapshot-root.raw"
plutil -extract шаги.0.аргументы.граф json -o "$root_program" "$root_definition"
check_interpreter() {
    "$output/modules/debug/FUMStructuringOperatorMemoryProbe" исполнить --определение "$1" --вход текст < "$2" |
        plutil -extract результат.значение raw -n -o - - | cmp - "$3"
}
check_root_case() {
    check_interpreter "$root_definition" "$root_input" "$root_answer"
    "$output/snapshot-root/граф" "$root_definition" граф < "$root_input" | cmp - "$root_answer"
    record_case snapshotRoot "$root_program" "$root_input" "$root_answer"
}
# Даже целый первый каталог не разрешает читать неполную пару.
fields=""
length=0
for field in 1 24 10 10 2 32 20 20 0 0 3 24 30 30 3 0 0; do
    root_input="$output/root-prefix-$length.input"
    root_answer="$output/root-prefix-$length.answer"
    printf '[%s]' "$fields" > "$root_input"
    case $length in
        8|10|11) generation=2 ;;
        15) generation=3 ;;
        *) generation=0 ;;
    esac
    printf "%d" "$generation" > "$root_answer"
    length=$((length+1))
    check_root_case
    fields="${fields:+$fields,}$field"
done
for slots in 0 1 2 3 4 7; do
    for damage in {0..7}; do
        fields="1,24,10,$((10+(damage&1))),2,32,20,$((20+(damage&2))),0,0"
        if (( slots == 7 )); then
            fields="$fields,3,24,30,$((30+(damage&4))),3"
        else
            fields="$fields,$slots"
        fi
        root_input="$output/root-$slots-$damage.input"
        root_answer="$output/root-$slots-$damage.answer"
        printf '[%s]' "$fields" > "$root_input"
        generation=0
        if (( slots != 4 )); then
            for index in 1 2 3; do
                if (( slots & ~damage & (1 << (index-1)) )); then generation=$index; fi
            done
        fi
        printf '%d' "$generation" > "$root_answer"
        check_root_case
    done
done
# Восемь масок проверенных каталогов для старта до включения MMU.
root_table="$output/выбор-корня.S.inc"
{
    printf '// @generated FUMA · корень-снимка.json\n    .byte '
    for valid in {0..7}; do
        if (( valid )); then printf ','; fi
        "$output/snapshot-root/граф" "$root_definition" граф < "$output/root-7-$((7-valid)).input"
    done
    printf '\n'
} > "$root_table"
cmp "$root_table" "$source_dir/выбор-корня.S.inc"
check_catalog_table() {
    local name=$1 rule="$definition/$2.fuma" table="$output/$3.S.inc"
    local program="$output/$name.raw" input answer mask expected size=${4:-8}
    compile_graph "$name" "$rule"
    plutil -extract шаги.0.аргументы.граф json -o "$program" "$rule"
    printf '// @generated FUMA · %s.fuma\n    .byte ' "$2" > "$table"
    for ((mask=0; mask<size; mask++)); do
        input="$output/$name-$mask.input"
        answer="$output/$name-$mask.answer"
        printf '%d' "$mask" > "$input"
        case "$name" in
            frameWrite) expected=$((mask == 0 ? 0 : ((mask & 5) != 5 ? 2 : !(mask & 2)))) ;;
            pageSource) expected=$(((mask & 4) ? 3 : ((mask & 2) ? 2 : (mask & 1)))) ;;
            journalRead) expected=$((mask == 16 ? 1 : (mask == 7 || mask == 15 ? 8 : 0))) ;;
            journalStep)
                if (( (mask & 3) == 3 )); then expected=0
                elif (( mask & 16 )); then expected=$(((mask & 2) ? ((mask & 8) ? 5 : 7) : 0))
                elif (( mask & 8 )); then expected=$(((mask & 4) ? ((mask & 2) ? 5 : 6) : 4))
                else expected=$(((mask & 1) ? ((mask & 4) ? 3 : 2) : 1)); fi ;;
            receiptReadback) expected=$(((mask & 1) && (mask & 2) && (mask & 4))) ;;
            grantReply) expected=$(((mask & 4) ? ((mask & 2) ? 2 : 0) : (mask & 1))) ;;
            grantRequest) expected=$(((mask & 32) == 0 || (mask & 16) == 0 || (mask & 8) == 0 ? 0 : ((mask & 7) == 7 ? 1 : 2))) ;;
            receiptLink) expected=$(((mask & 7) == 7 && (mask & 24) == 24)) ;;
            receiptGrant) expected=$(((mask & 24) == 24 && ((mask & 7) == 2 || (mask & 7) == 3 || (mask & 7) == 4))) ;;
            pageLink) expected=$((mask != 0 && (mask & (mask-1)) == 0)) ;;
            uniqueBranch) expected=$((mask < 2 ? mask : 2)) ;;
            branchPage) expected=$((mask == 7)) ;;
            writerRoot) expected=$(((mask & 1) && (mask & 2) ? ((mask & 4) ? 1 : 2) : 0)) ;;
            parentLink) expected=$(((mask & 1) ? ((mask & 6) == 2) : ((mask & 4) != 0))) ;;
            *) return 1 ;;
        esac
        printf '%d' "$expected" > "$answer"
        check_interpreter "$rule" "$input" "$answer"
        "$output/$name/граф" "$rule" граф < "$input" > "$output/$name.value"
        cmp "$output/$name.value" "$answer"
        if (( mask )); then printf ',' >> "$table"; fi
        cat "$output/$name.value" >> "$table"
        record_case "$name" "$program" "$input" "$answer"
    done
    printf '\n' >> "$table"
    cmp "$table" "$source_dir/$3.S.inc"
}
check_catalog_table frameWrite решить-выгрузку-кадра выгрузка-кадра 16
check_catalog_table pageSource выбрать-источник-страницы-сеанса источник-страницы-сеанса
check_catalog_table journalRead размер-чтения-журнала размер-чтения-журнала 32
check_catalog_table journalStep шаг-обхода-журнала шаг-обхода-журнала 32
check_catalog_table receiptReadback подтвердить-запись-квитанции подтверждение-квитанции
check_catalog_table grantReply принять-ответ-журнала ответ-журнала
check_catalog_table grantRequest запросить-место-журнала запрос-места-журнала 64
check_catalog_table receiptLink принять-звено-журнала звено-журнала 32
check_catalog_table receiptGrant принять-расширение-журнала расширение-журнала 32
check_catalog_table pageLink принять-ссылку-страницы ссылка-страницы
check_catalog_table parentLink принять-предшественника предшественник
check_catalog_table writerRoot допустить-запись-корня допуск-корня
check_catalog_table branchPage выбрать-ветвь-страницы ветвь-страницы
check_catalog_table uniqueBranch разрешить-выбор-ветви однозначность-ветви
# Независимо меняем одну из четырёх позиций у каждой программы.
check_slot_regressions() {
    local original candidate mask bank i j input answer
    local vectors=('0,1,16,17' '1,1,16,17' '0,0,16,17' '0,1,17,17' '0,1,16,16')
    local admission="$definition/маска-приёмки-секторов.fuma"
    local selection="$definition/принять-выбор-сектора.fuma"
    compile_graph slotPair "$admission"
    compile_graph slotBank "$selection"
    plutil -extract шаги.0.аргументы.граф json -o "$output/slotPair.raw" "$admission"
    plutil -extract шаги.0.аргументы.граф json -o "$output/slotBank.raw" "$selection"
    # Приёмка относится ровно к двум программам. Лишний ответ не игнорируется.
    local sample expected n=0
    while read -r sample expected; do
        input="$output/shape-$n.input"
        answer="$output/shape-$n.answer"
        printf '%s' "$sample" > "$input"
        printf '%s' "$expected" > "$answer"
        "$output/slotPair/граф" "$admission" граф < "$input" | cmp - "$answer"
        record_case slotPair "$output/slotPair.raw" "$input" "$answer"
        n=$((n+1))
    done <<'SHAPE'
[[0,1,16,17],[0,1,16,17],[]] 0
[[0,1,16,17]] 0
[] 0
[[0,1,16],[0,1,16,17]] 2
[[0,1,16,17],[0,1,16,17,18]] 1
SHAPE
    for i in 0 1 2 3 4; do
        original=${vectors[i]}
        for j in 0 1 2 3 4; do
            candidate=${vectors[j]}
            input="$output/pair-$i-$j.input"
            answer="$output/pair-$i-$j.answer"
            printf '[[%s],[%s]]' "$original" "$candidate" > "$input"
            printf '%d' "$(((i == 0) + 2 * (j == 0)))" > "$answer"
            "$output/slotPair/граф" "$admission" граф < "$input" > "$output/pair.value"
            cmp "$answer" "$output/pair.value"
            record_case slotPair "$output/slotPair.raw" "$input" "$answer"
            bank=99
            if (( j == 0 )); then bank=18; elif (( i == 0 )); then bank=0; fi
            "$output/slotBank/граф" "$selection" граф < "$output/pair.value" > "$output/bank.value"
            printf '%d' "$bank" | cmp - "$output/bank.value"
        done
    done
    for mask in 0 1 2 3; do
        input="$output/bank-$mask.input"
        answer="$output/bank-$mask.answer"
        printf '%d' "$mask" > "$input"
        "$output/slotBank/граф" "$selection" граф < "$input" > "$answer"
        record_case slotBank "$output/slotBank.raw" "$input" "$answer"
    done
}
check_slot_regressions
# Биты 0, 1, 2 означают своё пространство, выравнивание и полное покрытие страницы.
nativeRule="$definition/выбрать-нативную-страницу.fuma"
compile_graph nativePage "$nativeRule"
plutil -extract шаги.0.аргументы.граф json -o "$output/nativePage.raw" "$nativeRule"
for bits in {0..7}; do
    printf '%d' "$bits" > "$output/native-$bits.input"
    printf '%d' "$((bits == 7))" > "$output/native-$bits.answer"
    "$output/nativePage/граф" "$nativeRule" граф < "$output/native-$bits.input" > "$output/native.value"
    cmp "$output/native.value" "$output/native-$bits.answer"
    record_case nativePage "$output/nativePage.raw" "$output/native-$bits.input" "$output/native-$bits.answer"
done
# Два результата после восстановления и состояние сектора. Ответы заданы независимо.
check_fetch_cases() {
    local name=$1 rule="$definition/$2" sample expected input answer n=0
    [[ $rule == *.json ]] || rule="$rule.fuma"
    if [[ $name == frameCapacity ]]; then
        [[ $rule == "$capacity_rule" ]] || return 1
    else
        compile_graph "$name" "$rule"
    fi
    plutil -extract шаги.0.аргументы.граф json -o "$output/$name.raw" "$rule"
    while read -r sample expected; do
        n=$((n+1))
        input="$output/$name-$n.input"
        answer="$output/$name-$n.answer"
        printf '%s' "$sample" > "$input"
        printf '%s' "$expected" > "$answer"
        "$output/$name/граф" "$rule" граф < "$input" > "$output/$name.value"
        cmp "$output/$name.value" "$answer"
        check_interpreter "$rule" "$input" "$answer"
        record_case "$name" "$output/$name.raw" "$input" "$answer"
    done
}
check_fetch_cases receiptSlot место-квитанции.json <<'CASES'
[321,5,8,5,0,4294967296] 0
[321,5,8,5,0,4294967295] 338
[321,5,8,6,12345,12346] 339
[321,5,8,7,12346,12347] 340
[945,5,8,5,0,12345] 962
[945,5,8,6,12345,12346] 963
[945,5,8,7,12346,12347] 964
[1,5,8,5,0,1] 0
[322,5,8,5,0,1] 0
[177,5,8,5,0,1] 0
[969,5,8,5,0,1] 0
[99,1,2,1,0,1] 116
[60309,1,3500,3499,0,1] 63824
[60326,1,3501,3500,0,1] 0
[321,5,8,8,0,1] 0
[321,5,8,4,0,1] 0
[321,5,8,5,1,1] 0
[321,5,8,5,-1,1] 0
[321,5,8,5,0,1,7] 0
[] 0
[321,5,8,5,0] 0
[9223372036854775807,5,8,5,0,1] 0
[321,5,8,9223372036854775807,0,1] 0
CASES
check_fetch_cases frameCapacity вместимость-программы <<'CASES'
[] 0
[1] 0
[12288,1] 0
[12287,1] 12287
[12288,2] 16383
[8249,1] 12287
[1,0] 0
[0,1] 0
[1,-1] 0
[1,1,1] 0
[4294963199,1048573] 4294963199
[4294963200,1048573] 0
[1,1048574] 0
CASES
check_fetch_cases slotRepair исправить-сектор <<'CASES'
[1,0,9] 99
[1,0] 1
[0,1] 99
[1,1] 99
[0,0] 99
[1] 99
[] 99
[-1,0] 99
[1,99] 99
CASES
check_fetch_cases fetchResult принять-результат-выборки <<'CASES'
[22,34,0] 1
[22,34,1] 2
[22,34,2] 0
[23,34,0] 0
[22,35,1] 0
[34,22,0] 0
[0,0,1] 0
[4294967295,34,0] 0
CASES
check_fetch_cases fetchBinding связать-страницу-рецепта <<'CASES'
[101,0,101,100] 1
[101,0,102,101] 0
[101,100,102,101] 1
[101,100,103,101] 0
[101,102,103,104] 0
[101,102,103,101] 0
[4503599627370495,4503599627370494,2,1] 1
[4294967297,0,1,1] 0
[101,100,101,99] 0
CASES
check_fetch_cases recipeRoot проверить-корень-рецепта <<'CASES'
[0,0,42] 1
[0,1,1] 0
[1,0,0] 1
[1,0,1] 0
[1,42,42] 1
[1,4294967295,4294967295] 1
[1,4294967295,2147483647] 0
[2,42,42] 0
CASES
check_fetch_cases fetchSector сектор-рецепта <<'CASES'
[2048,1] 2056
[2048,2] 2064
[2048,16] 2176
[2048,0] 0
[2048,-1] 0
[2047,1] 0
[2048,124999743] 999999992
[2048,124999744] 0
CASES
check_fetch_cases fetchSlot выбрать-место-в-странице <<'CASES'
[0,1024,512] 512
[0,513,512] 1
[0,769,512] 257
[0,512,512] 0
[0,511,512] 0
[513,1024,512] 0
[512,1536,512] 512
[0,1536,1024] 512
[1024,512,512] 0
CASES
# Сначала все записи подряд, затем тела графов.
for name in receiptSlot frameWrite pageSource journalRead journalStep receiptReadback grantReply grantRequest receiptGrant receiptLink pageLink parentLink writerRoot branchPage uniqueBranch slotPair slotBank slotRepair frameCapacity nativePage fetchResult fetchBinding fetchSlot fetchSector recipeRoot; do
    printf '.L%sGraph: .incbin "%s"\n' "$name" "$output/$name.raw" >> "$records"
done
printf '.LsnapshotRootGraph: .incbin "%s"\n' "$root_program" >> "$records"
printf '.LderiveGraph: .incbin "%s"\n' "$derive_rule" >> "$records"
printf '.LreplacementGraph: .incbin "%s"\n' "$page_check" >> "$records"
extra=()
build_cycle_image замены "-DFUMA_GUEST_COUNT=$count" "-DFUMA_GUEST_CASES=\"$records\""
truncate -s "$disk_bytes" "$output/replacements.raw"
"$output/vz" --проверить-arm64 "$output/замены.Image" "$output/replacements.raw" --запись > "$output/replacements.out"
printf 'FUMA:VZ:PSCI:OFF\n' | cmp - "$output/replacements.out"
echo 'Проверены замены ADD и свёртки константы, подмена источника, повтор и перестановка'
[[ $(wc -c < "$output/compact.json") -lt $(wc -c < "$graph") ]]
optimize < "$output/compact.json" | cmp - "$output/compact.json"
plutil -replace шаги.0.аргументы.граф -json "$(cat "$output/compact.json")" -o "$output/compact.plist" "$definition/выпустить-сумму-arm64.fuma"
plutil -convert json -o "$output/compact.fuma" "$output/compact.plist"
compile_graph compact "$output/compact.fuma"
for programs in sums reversed; do
    "$output/compact/граф" "$output/compact.fuma" пакет < "$output/$programs.graphs" | cmp - "$output/sums.actual"
done
echo 'Сокращённый транслятор повторно не изменился, обе формы совпали с эталоном ARM64'
compile_graph check-choice "$definition/проверить-выбор-транслятора.fuma"
for ((mask=0; mask<64; mask++)); do printf '%d\n' "$mask"; done |
    "$output/check-choice/граф" "$definition/проверить-выбор-транслятора.fuma" графы |
    cmp - <(printf '%s\n' 0 11 12 11 13 11 12 11 14 11 12 11 13 11 12 11 15 11 12 11 13 11 12 11 14 11 12 11 13 11 12 11 16 11 12 11 13 11 12 11 14 11 12 11 13 11 12 11 15 11 12 11 13 11 12 11 14 11 12 11 13 11 12 11)
echo 'Сверены 64 сочетания признаков записи выбора транслятора'
# Из того же графа ADD получаем транслятор x − k.
compile_graph difference "$definition/следующая-разность.fuma"

optimize < "$output/sub.json" > "$output/sub-compact.json"
cmp "$output/sub-compact.json" "$output/inherited.json"
for variant in sub sub-compact sub-3 sub-4; do
    plutil -replace шаги.0.аргументы.граф -json "$(cat "$output/$variant.json")" -o "$output/$variant.plist" "$definition/выпустить-сумму-arm64.fuma"
    plutil -convert json -o "$output/$variant.fuma" "$output/$variant.plist"
    compile_graph "$variant" "$output/$variant.fuma"
done
translate_difference() {
    "$output/sub/граф" "$output/sub.fuma" пакет
}
for ((n=0; n<4096; n++)); do printf '%d\n' "$n"; done |
    "$output/difference/граф" "$definition/следующая-разность.fuma" графы |
    tee "$output/differences.graphs" | translate_difference > "$output/sub.actual"
for ((n=0; n<4096; n++)); do
    printf '[0,%d,%d,81,192,3,95,214]\n' "$(((n<<2)&255))" "$((n>>6))"
done | cmp - "$output/sub.actual"
for variant in sub-compact sub-3 sub-4; do
    "$output/$variant/граф" "$output/$variant.fuma" пакет < "$output/differences.graphs" | cmp - "$output/sub.actual"
done
for input in sums reversed; do
    head -1 "$output/$input.graphs" > "$output/invalid-sub"
    if [[ $input == reversed ]]; then
        sed 's/сложить/вычесть/' "$output/invalid-sub" > "$output/invalid-sub.tmp"
        mv "$output/invalid-sub.tmp" "$output/invalid-sub"
    fi
    if translate_difference < "$output/invalid-sub" > "$output/sub.out" 2> "$output/sub.err"; then exit 1; fi
    [[ ! -s "$output/sub.out" ]]
    grep -q 'диапазон-JSON' "$output/sub.err"
done
echo 'Сверены 4096 инструкций SUB, отклонены сложение и k − x'
compile_graph sub-sector "$definition/сектор-поколения.fuma"
for ((page=128; page+8<=2048; page+=16)); do printf '%d\n' "$((page-1))"; done > "$output/sectors.expected"
for ((generation=1; generation<=120; generation++)); do printf '%d\n' "$generation"; done |
    "$output/sub-sector/граф" "$definition/сектор-поколения.fuma" графы |
    cmp - "$output/sectors.expected"
for generation in 0 121; do
    if printf '%d\n' "$generation" | "$output/sub-sector/граф" "$definition/сектор-поколения.fuma" граф > "$output/sector.out" 2> "$output/sector.err"; then exit 1; fi
    test ! -s "$output/sector.out"
    grep -q 'диапазон-JSON' "$output/sector.err"
done
echo 'Сверено размещение 120 поколений в пределах 2048 секторов'
compile_graph sub-choice "$definition/восстановить-вычитание.fuma"
for ((mask=0; mask<256; mask++)); do
    if ((mask & 4)); then result=21
    elif ((mask & 8)); then result=23
    elif ((mask & 16)); then result=24
    elif ((mask & 32)); then result=25
    elif ((mask & 64)); then result=26
    elif ((mask & 128)); then result=27
    elif ((mask & 1)); then result=2
    elif ((mask & 2)); then result=22
    else result=1
    fi
    printf '%d\n' "$result"
done > "$output/sub-choice.expected"
for ((mask=0; mask<256; mask++)); do printf '%d\n' "$mask"; done |
    "$output/sub-choice/граф" "$definition/восстановить-вычитание.fuma" графы |
    cmp - "$output/sub-choice.expected"
echo 'Сверены 256 сочетаний признаков восстановления SUB'
finish_cycle_build 0
