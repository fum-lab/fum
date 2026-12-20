#!/bin/bash
set -euo pipefail
probe=$1
here=$(cd "$(dirname "$0")" && pwd -P)
order="$here/../источники-состояния/порядок-двух-вкладов/переход.json"
navigation="$here/../источники-состояния/навигация.json"
scratch=${3:-}
if [[ -n $scratch ]]; then
    mkdir -- "$scratch"
    # Отслеживаем только каталоги, созданные этим процессом для правки журнала.
    build_count=0
    release_builds() {
        local dir
        while (( build_count > 0 )); do
            build_count=$((build_count-1))
            dir=${journal_builds[build_count]}
            [[ -d $dir && ! -L $dir ]] || continue
            rm -f -- "$dir/перевод" "$dir/граф"
        done
    }
    case ${2:-} in
        --исправить-журнал|--исправить-отказ|--продолжить-правку|--следующий)
            trap release_builds EXIT
            release_on_exit=1 ;;
        *) release_on_exit=0 ;;
    esac
    compile_graph() {
        local graph=$1 dir="$scratch/${1##*/}"
        if [[ $release_on_exit == 1 ]]; then
            mkdir -- "$dir"
            journal_builds[build_count]=$dir
            build_count=$((build_count+1))
        fi
        bash "$here/../../../Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
            "$(dirname "$probe")" "$dir" "$graph"
    }
    if [[ ${2:-} != --повтор && ${2:-} != --продолжить-правку && ${2:-} != --исправить-журнал && ${2:-} != --следующий && ${2:-} != --исправить-отказ ]]; then
    mkdir "$scratch/основание"
    cp "$here/развить-журнал.json" "$here/продолжить-журнал.json" "$scratch/основание/"
    develop="$scratch/основание/развить-журнал.json"
    current="$scratch/основание/продолжить-журнал.json"
    compile_graph "$here/запросы-страницы.fuma"
    compile_graph "$here/окно-запросов.fuma"
    compile_graph "$here/удержание-кадра.fuma"
    compile_graph "$here/чтение-общей-страницы.fuma"
    compile_graph "$here/бюджет-окон.fuma"
    for graph in "$here/доступность-адреса.json" "$here/проверить-причину.json" "$here/найти-операцию.json" "$here/исход-публикации.json" "$here/самовложение.json" "$here/делегировать.json" "$here/принять-событие.json" "$develop" "$here/../текстовый-буфер/границы-правки.json" "$current" "$here/активация.json" "$order" "$navigation"; do
        compile_graph "$graph"
    done
    fi
fi
step() {
    local input expected actual
    input=$(cat)
    expected=$("$probe" исполнить --определение "$1" --вход текст <<< "$input" |
        jq -ceS '."результат"."значение"|fromjson') || return 1
    if [[ -n $scratch ]]; then
        actual=$(jq -Rsc '[.]' <<< "$input" | "$scratch/${1##*/}/граф" |
            jq -ceS 'select(length==1)|.[0]|fromjson') || return 1
        [[ $expected == "$actual" ]] || { echo "Расхождение Swift для $1: $expected / $actual" >&2; return 1; }
    fi
    printf '%s\n' "$expected"
}
# Состояния открытой цепи, свободного хвоста и ожидающей записи.
journal_cases=('0 true true 0' '0 true false 19' '0 false false -1' '0 false true -2' \
    '-1 false false -1' '-1 true true -2' '7 false false 7' '7 true false -2' '7 true true -2' '-2 false false -2')
expression='."шаги"[0]."аргументы"."граф"."результат"'
digest_stream() {
    local output hash
    if command -v sha256sum >/dev/null; then
        output=$(sha256sum) || return 1
    else
        output=$(shasum -a 256) || return 1
    fi
    hash=${output%% *}
    [[ $hash =~ ^[0-9a-f]{64}$ ]] || return 1
    printf '%s\n' "$hash"
}
digest_file() {
    digest_stream < "$1"
}
assemble_definition() {
    jq -c --argjson ast "$2" '{"собрать":true,"программа":.,"замена":$ast}' "$1" | step "$develop"
}
assemble_candidate() {
    local base=$1 proposal=$2 definition
    definition=$(assemble_definition "${3:-$base}" "$proposal") || return 1
    [[ $definition != '[]' ]] || return 1
    # Не принимаем потерю неизвестных полей или дополнительных шагов.
    jq -eS --slurpfile base "$base" --argjson ast "$proposal" "
        select($expression == \$ast and (del($expression) == (\$base[0] | del($expression))))" <<< "$definition"
}
build_candidate() {
    local base=$1 recipe=$2 destination=$3 observed request proposal
    observed=$(jq -ce '."вход"' <<< "$recipe" | step "$base") || return 1
    request=$(jq -ce --argjson actual "$observed" --argjson tree "$(jq -c "$expression" "$base")" '
        select(."наблюдение"==$actual and (."граница"|type)=="number" and (."ожидание"|type)=="number")
        | {"программа":$tree,"отбор":false,"наблюдение":."наблюдение","ожидание":."ожидание","граница":."граница","факт":$actual}' <<< "$recipe") || return 1
    proposal=$(step "$develop" <<< "$request") || return 1
    case $(jq -r '."сборка" // "историческая"' <<< "$recipe") in
        FUMA) assemble_candidate "$base" "$proposal" > "$destination" ;;
        историческая) jq --argjson ast "$proposal" "$expression = \$ast" "$base" > "$destination" ;;
        *) return 1 ;;
    esac
}
check_selection() {
    local receipt=$1 base=$2 change answer
    for change in 'del(."входы")' '."входы"|= .[:21]' '."входы"[2]."ввод"=true' \
        '."входы"[6]."состояние"=8' '."входы"[7]."результат"=true' \
        '."входы"[12:14] |= reverse'; do
        answer=$(jq -c "$change" <<< "$receipt" | step "$develop") || return 1
        [[ $answer == "\"$base\"" ]] || { echo "Принята подмена испытания: $change" >&2; return 1; }
    done
    for change in '."кандидат"=("a"*64)' 'del(."испытано")' '."испытано"=null' '."испытано"=."программа"'; do
        answer=$(jq -c "$change" <<< "$receipt" | step "$develop") || return 1
        [[ $answer == "\"$base\"" ]] || { echo "Принята подмена: $change" >&2; return 1; }
    done
    for change in '[]' '.[:21]' '. + [0]' '.[20]=-2' '.[0]=19' 'null'; do
        answer=$(jq -c ".[\"ожидание\"] |= ($change) | .[\"наблюдение\"] = .[\"ожидание\"]" <<< "$receipt" | step "$develop") || return 1
        [[ $answer == "\"$base\"" ]] || { echo "Принят искажённый набор: $change" >&2; return 1; }
    done
    answer=$(jq -c '."проверки"="адреса-4"' <<< "$receipt" | step "$develop") || return 1
    [[ $answer == "\"$base\"" ]] || return 1
}
check_version() {
    local program=$1 example state input result expected actual address
    local input_json
    inputs=()
    outcomes=()
    expectations=()
    # Первые 12 результатов воспроизводят исходные квитанции.
    for example in "${journal_cases[@]}" '-3 false false -2' '-99 false false -2' \
        '0 true false -2 -1' '0 true false -2 0' '0 true false 1 1' \
        '0 true false 4095 4095' '0 true false 4096 4096' '0 true false 4294967297 4294967297' \
        '0 true true 0 0' '23 false false 23 4096' \
        '0 false false -1 0' '0 false true -2 0'; do
        read -r state input result expected address <<< "$example"
        input_json="{\"состояние\":$state,\"ввод\":$input,\"результат\":$result,\"адрес\":${address:-19}}"
        actual=$(step "$program" <<< "$input_json") || return 1
        inputs+=("$input_json")
        outcomes+=("$actual")
        expectations+=("$expected")
    done
    input_vector=$(printf '%s\n' "${inputs[@]}" | jq -sc .)
    signature=$(printf '%s\n' "${outcomes[@]}" | jq -sc .)
    target=$(printf '%s\n' "${expectations[@]}" | jq -sc .)
}
prepare_selector() {
    selector="$scratch/основание/выбор-журнала.fuma"
    jq -s '.[0] + {"определения":(.[1]."определения" + (.[2:]|map({
        "идентификатор":."идентификатор","версия":."версия",
        "вход":"объект","выход":"массив","граф":."шаги"[0]."аргументы"."граф"})))}' \
        "$here/выбрать-исправление-журнала.fuma" "$develop" "$planner" "$repair_address" "$here/исправить-хвост-журнала.fuma" "$here/снять-запрет-адреса.fuma" > "$selector"
    compile_graph "$selector"
    diagnosis_input() {
        local outcomes expectations signature target inputs input_vector
        check_version "$1" || return 1
        jq -c --argjson inputs "$input_vector" --argjson answers "$signature" \
            '{"программа":."шаги"[0]."аргументы"."граф"."результат","ответы":$answers,"входы":$inputs}' "$1"
    }
}
prepare_progress() {
    progress="$scratch/основание/улучшение.fuma"
    jq -s '.[0] + {"определения":.[1]."определения"}' "$here/проверить-улучшение-журнала.fuma" "$develop" > "$progress"
    compile_graph "$progress"
    builder="$scratch/основание/предложение.fuma"
    jq -cs '.[0] + {"определения":(.[1]."определения" + (.[1:]|map({
        "идентификатор":."идентификатор","версия":."версия",
        "вход":"объект","выход":"массив","граф":."шаги"[0]."аргументы"."граф"})))}' \
        "$here/построить-правку-журнала.fuma" "$selector" "$develop" > "$builder"
    compile_graph "$builder"
    controller="$scratch/основание/следующая-правка.fuma"
    jq -cs '.[0] + {"определения":(.[1]."определения" + (.[1:]|map({
        "идентификатор":."идентификатор","версия":."версия",
        "вход":"объект","выход":"массив","граф":."шаги"[0]."аргументы"."граф"})))}' \
        "$here/следующая-правка-журнала.fuma" "$builder" "$progress" > "$controller"
    compile_graph "$controller"
    next_repair() {
        jq -cn --argjson a "$1" --argjson b "$2" '{"до":$a,"после":$b}' | step "$controller"
    }
    improvement() {
        jq -cn --argjson a "$1" --argjson b "$2" '{"до":$a,"после":$b}' | step "$progress"
    }
}
snapshot_record() {
    local payload checksum
    if [[ $inherited == '[]' ]]; then
        jq -cn --arg a "$1" --arg b "$2" '{"схема":"fuma.первая-правка.1","начало":$a,"шаг":$b}'
        return
    fi
    payload=$(jq -cnS --arg a "$1" --arg b "$2" --argjson list "$inherited" \
        '{"схема":"fuma.первая-правка.2","начало":$a,"шаг":$b,"адреса":$list}') || return 1
    checksum=$(digest_stream <<< "$payload") || return 1
    jq -c --arg hash "$checksum" '."суммаСнимка"=$hash' <<< "$payload"
}
publish_first() {
    local pending initial_sha improved_sha
    pending="$scratch/подготовка-улучшения"
    mkdir "$pending"
    cp "$1" "$pending/начало.json"
    cp "$2" "$pending/шаг.json"
    initial_sha=$(digest_file "$1")
    improved_sha=$(digest_file "$2")
    snapshot_record "$initial_sha" "$improved_sha" > "$pending/запись.json"
    mv "$pending" "$scratch/первое-улучшение"
}
start_repair() {
    develop="$here/развить-журнал.json"
    planner="$here/предложить-исправления-журнала.fuma"
    repair_address="$here/исправить-адрес-журнала.fuma"
    compile_graph "$develop"
    prepare_selector
    prepare_progress
    compile_graph "$source"
    before=$(diagnosis_input "$source")
    proposal=$(step "$builder" <<< "$before")
}
# В первом отчёте ещё нет истории. Сохраняем совместимость с его форматом.
save_rejection() {
    local payload checksum
    if [[ ${addresses:-[]} == '[]' ]]; then
        cat
        return
    fi
    payload=$(jq -ceS --argjson a "$addresses" '."схема" |= sub("[.]1$";".2") | ."адреса"=$a')
    checksum=$(digest_stream <<< "$payload")
    jq --arg hash "$checksum" '."суммаОтчёта"=$hash' <<< "$payload"
}
verify_final() {
    local gate="$here/контроль-итога-журнала.fuma" cases row answers verdict response checked_sha
    local -a results
    if [[ ${1:-} != повторно ]]; then compile_graph "$gate"; fi
    cases=$(step "$gate" <<< '{}')
    jq -e --argjson report "$after" 'length==12 and (unique|length)==12 and
        (. - $report."входы" | length)==12' <<< "$cases" >/dev/null || return 2
    results=()
    while IFS= read -r row; do
        response=$(step "$candidate" <<< "$row") || return 1
        results+=("$response")
    done < <(jq -c '.[]' <<< "$cases")
    answers=$(printf '%s\n' "${results[@]}" | jq -sc .)
    verdict=$(jq -cn --argjson a "$cases" --argjson b "$answers" '{"входы":$a,"ответы":$b}' | step "$gate")
    checked_sha=$(digest_file "$candidate") || return 1
    if [[ ${1:-} == сверить ]]; then
        jq -es --arg sha "$checked_sha" --argjson v "$verdict" '
            $v[0]=="отказ" and .==[{"схема":"fuma.отказ-журнала.1","sha256":$sha,
                "ошибки":($v[1]|map(select(.!=null)))}]' "$2" >/dev/null || return 2
        return 0
    fi
    [[ $verdict == '["готово"]' ]] && return 0
    if jq -e '.[0]=="отказ" and (.[1]|map(select(.!=null))|length)>0' <<< "$verdict" >/dev/null; then
        jq --arg sha "$checked_sha" \
            '{"схема":"fuma.отказ-журнала.1","sha256":$sha,"ошибки":(.[1]|map(select(.!=null)))}' \
            <<< "$verdict" | save_rejection > "$scratch/отказ.json"
        cp "$candidate" "$scratch/отклонено.json"
        echo "Итог отклонён. Примеры для повтора в $scratch/отказ.json" >&2
    else
        echo 'Неполный отчёт независимой проверки журнала' >&2
    fi
    return 2
}
verify_addresses() {
    local graph="$here/проверить-адрес-из-условия.fuma" conditions condition probes row result expected
    # Граф снимает внешний запрет первым. После удаления дублей вернём порядок обхода.
    local mismatch receipt
    conditions=$(jq -ce --argjson extra "${addresses:-[]}" '[
        (."шаги"[0]."аргументы"."граф"."результат" | .. | arrays |
          select(length==3 and .[0]=="равно" and
            ((.[1]|type)=="number" or (.[2]|type)=="number")))
        , ($extra[] | ["равно",["переменная","адрес"],.])
        , ["равно",["переменная","адрес"],89]
        ] | to_entries | unique_by(.value) | sort_by(.key) | map(.value)' "$candidate")
    if [[ ${1:-} != повторно ]]; then compile_graph "$graph"; fi
    while IFS= read -r condition; do
        probes=$(step "$graph" <<< "$condition")
        jq -e 'length==0 or length==4' <<< "$probes" >/dev/null || return 2
        while IFS= read -r row; do
            result=$(jq -c '."вход"' <<< "$row" | step "$candidate")
            expected=$(jq -c '."ожидание"' <<< "$row")
            if [[ $result != "$expected" ]]; then
                mismatch=$(jq --argjson actual "$result" '. + {"факт":$actual}' <<< "$row")
                receipt=$(jq --arg sha "$(digest_file "$candidate")" '{"схема":"fuma.отказ-адреса-журнала.1","sha256":$sha,"ошибки":[.]}' <<< "$mismatch")
                if [[ ${1:-} == сверить ]]; then
                    jq -es --argjson ref "$receipt" '.==[$ref]' "$2" >/dev/null || return 2
                    return 0
                fi
                cp "$candidate" "$scratch/отклонено.json"
                printf '%s\n' "$receipt" | save_rejection > "$scratch/отказ.json"
                printf '%s\n' "$mismatch" >&2
                return 2
            fi
        done < <(jq -c '.[]' <<< "$probes")
    done < <(jq -c '.[] | {"условие":.}' <<< "$conditions")
    [[ ${1:-} != сверить ]] || return 2
}
accept_repair_step() {
    proposal=$(next_repair "$before" "$after")
    [[ $proposal != '[]' ]] || return 2
    # В том числе при восстановлении, пока следующая правка ещё не начата.
    if [[ $n == 1 ]]; then
        publish_first "$source" "$candidate"
    fi
}
acceptance_record() {
    local hash payload checksum
    hash=$(digest_file "$1") || return 1
    payload=$(jq -cnS --arg hash "$hash" --argjson list "$2" \
        '{"схема":"fuma.приёмка-журнала.1","sha256":$hash,"адреса":$list}') || return 1
    checksum=$(digest_stream <<< "$payload") || return 1
    jq --arg hash "$checksum" '."суммаПриёмки"=$hash' <<< "$payload"
}
publish_checked() {
    acceptance_record "$candidate" "$addresses" > "$scratch/приёмка.json"
    mv "$candidate" "$scratch/итог.json"
}
next_version() {
    local prior="$1/итог.json" record="$1/приёмка.json" proof
    [[ -f $prior && ! -L $prior && -f $record && ! -L $record && ! -e $1/отказ.json ]] || return 2
    cp "$prior" "$scratch/принято.json"
    cp "$record" "$scratch/проверки.json"
    inherited=$(jq -ces 'select(length==1) | .[0]."адреса" |
        select(type=="array" and length<=8192 and unique==. and
        all(.[]; type=="number" and .>0 and floor==.))' "$scratch/проверки.json") || return 2
    proof=$(acceptance_record "$scratch/принято.json" "$inherited")
    jq -es --argjson expected "$proof" '.==[$expected]' "$scratch/проверки.json" >/dev/null || return 2
    repair_file "${2:-$scratch/принято.json}"
}
inherited='[]'
show_example=0
journal_example() {
    local row='{"состояние":-3,"ввод":false,"результат":false,"адрес":19}' original repaired
    if [[ $show_example == 2 ]]; then row=$comparison_input; fi
    original=$(step "$source" <<< "$row")
    repaired=$(step "$candidate" <<< "$row")
    if [[ $show_example == 2 ]]; then
        jq -ne --argjson row "$row" --argjson a "$original" --argjson b "$repaired" \
            '{"вход":$row,"до":$a,"после":$b}' > "$scratch/пример.json"
        return
    fi
    jq -ne --argjson row "$row" --argjson a "$original" --argjson b "$repaired" \
        '{"вход":$row,"до":$a,"после":$b,"ожидание":-2} |
         select(."до"!=."ожидание" and ."после"==."ожидание")' > "$scratch/пример.json"
}
finish_repair() {
    local addresses=$inherited
    while [[ $proposal != '["готово"]' ]]; do
        jq -e 'length==2 and (.[1]|type=="array")' <<< "$proposal" >/dev/null || return 2
        n=$((n+1))
        assemble_candidate "$candidate" "$(jq -ce '.[1]' <<< "$proposal")" > "$scratch/основание/кандидат-$n.json"
        candidate="$scratch/основание/кандидат-$n.json"
        compile_graph "$candidate"
        before=$after
        after=$(diagnosis_input "$candidate")
        accept_repair_step
    done
    verify_final
    verify_addresses
    if [[ $show_example != 0 ]]; then journal_example; fi
    publish_checked
}
repair_rejection() {
    local receipt="$scratch/основание/отказ.json" graph="$here/исправить-отказ-журнала.fuma"
    local replacement trial="$scratch/основание/повторная-правка.json"
    cp "$1" "$receipt"
    [[ $proposal == '["готово"]' ]] || return 2
    local addresses='[]' mode=обычно checksum
    if jq -es 'length==1 and (.[0]."схема"|endswith(".2"))' "$receipt" >/dev/null; then
        checksum=$(jq -cS 'del(."суммаОтчёта")' "$receipt" | digest_stream)
        addresses=$(jq -ce --arg hash "$checksum" 'select(."суммаОтчёта"==$hash) |
            ."адреса" | select(type=="array" and length>0 and length<=8192 and
            (unique==.) and all(.[]; type=="number" and .>0 and floor==.))' "$receipt") || return 2
        jq 'del(."суммаОтчёта",."адреса") | ."схема" |= sub("[.]2$";".1")' "$receipt" > "$scratch/основание/сверка.json"
        receipt="$scratch/основание/сверка.json"
    fi
    if jq -es 'length==1 and .[0]."схема"=="fuma.отказ-адреса-журнала.1"' "$receipt" >/dev/null; then
        verify_final
        verify_addresses сверить "$receipt"
        mode=повторно
    else
        verify_final сверить "$receipt"
    fi
    compile_graph "$graph"
    addresses=$(jq -ce --argjson old "$addresses" '($old + [."ошибки"[]."вход"."адрес" | select(.>0)]) | unique' "$receipt")
    local walk="$here/ветвь-отказа-журнала.fuma" tree child depth=0
    local -a parents
    tree=$(jq -c '."шаги"[0]."аргументы"."граф"."результат"' "$source")
    while true; do
        replacement=$(jq -c --slurpfile record "$receipt" \
            '{"программа":.,"ошибки":$record[0]."ошибки"}' <<< "$tree" | step "$graph")
        [[ $replacement == '[]' ]] || break
        if [[ $depth == 0 ]]; then compile_graph "$walk"; fi
        child=$(jq -c '{"программа":.,"ход":"вниз"}' <<< "$tree" | step "$walk")
        jq -e 'length==1 and (.[0]|type=="array")' <<< "$child" >/dev/null || return 2
        parents[depth]=$tree
        depth=$((depth+1))
        tree=$(jq -c '.[0]' <<< "$child")
    done
    while [[ $depth -gt 0 ]]; do
        depth=$((depth-1))
        replacement=$(printf '%s\n' "${parents[depth]}" "$replacement" |
            jq -sc '{"программа":.[0],"ход":"вверх","правка":.[1]}' | step "$walk")
        [[ $replacement != '[]' ]] || return 2
    done
    # repair_file уже сверил весь каркас. Вложение исходного дерева в запрос
    # добавило бы уровень JSON. Сравнение результата остаётся с оригиналом.
    assemble_candidate "$source" "$replacement" "$here/продолжить-журнал.json" > "$trial"
    compile_graph "$trial"
    candidate=$trial
    after=$(diagnosis_input "$candidate")
    [[ $(step "$builder" <<< "$after") == '["готово"]' ]] || return 2
    verify_final повторно
    verify_addresses "$mode"
    publish_checked
}
repair_file() {
    local source="$scratch/основание/начало.json" before after proposal candidate n=0
    mkdir "$scratch/основание"
    cp "$1" "$source"
    # Допускается только одно определение с заменой выражения результата.
    jq -es --slurpfile ref "$here/продолжить-журнал.json" "
        length == 1 and (.[0] | (($expression | type) == \"array\") and
        (del($expression) == (\$ref[0] | del($expression))))" "$source" >/dev/null || return 2
    start_repair
    candidate=$source
    after=$before
    if [[ $# == 2 ]]; then repair_rejection "$2"; else finish_repair; fi
}
resume_repair() {
    local original=$1 checkpoint=$2 pinned=$3 before after proposal candidate n=1
    local source="$scratch/основание/начало.json" saved="$scratch/основание/шаг.json"
    mkdir "$scratch/основание"
    # Читаем снимок один раз. До сверки с заново собранной правкой его не исполняем.
    cp "$checkpoint" "$saved"
    [[ $(digest_file "$saved") == "$pinned" ]] || return 2
    cp "$original" "$source"
    start_repair
    assemble_candidate "$source" "$(jq -ce 'select(length==2)|.[1]' <<< "$proposal")" > "$scratch/ожидание.json"
    cmp "$saved" "$scratch/ожидание.json" || return 2
    compile_graph "$saved"
    after=$(diagnosis_input "$saved")
    candidate=$saved
    accept_repair_step
    finish_repair
}
if [[ ${2:-} == --следующий ]]; then
    [[ -n $scratch && ( $# == 4 || $# == 5 ) && -d $4 ]] || exit 2
    next_version "$4" "${5:-}"
    exit
fi
if [[ ${2:-} == --исправить-отказ ]]; then
    [[ $# == 5 && -n $scratch && -f $4 && -f $5 ]] || exit 2
    repair_file "$4" "$5"
    exit
fi
if [[ ${2:-} == --исправить-журнал ]]; then
    if [[ $# == 5 && $5 == --пример && $4 == "$here/продолжить-журнал.json" ]]; then
        show_example=1
        set -- "$1" "$2" "$3" "$4"
    elif [[ $# == 6 && $5 == --сравнить && $4 == "$here/продолжить-журнал.json" ]]; then
        show_example=2
        comparison_input=$6
        set -- "$1" "$2" "$3" "$4"
    fi
    [[ $# == 4 && -f $4 && -n $scratch ]] || exit 2
    repair_file "$4"
    exit
fi
if [[ ${2:-} == --продолжить-правку ]]; then
    if [[ $# == 4 ]]; then
        snapshot="$4/первое-улучшение"
        [[ -d $snapshot && ! -L $snapshot ]] || exit 2
        for item in начало.json шаг.json запись.json; do
            [[ -f $snapshot/$item && ! -L $snapshot/$item ]] || exit 2
        done
        # До исполнения сверяем обе локальные копии с одной записью.
        cp "$snapshot/начало.json" "$scratch/начало-снимка.json"
        cp "$snapshot/шаг.json" "$scratch/шаг-снимка.json"
        pinned=$(digest_file "$scratch/шаг-снимка.json")
        source_sha=$(digest_file "$scratch/начало-снимка.json")
        cp "$snapshot/запись.json" "$scratch/запись-снимка.json"
        inherited=$(jq -ces 'select(length==1) | .[0] |
            (if has("адреса") then ."адреса" else [] end) |
            select(type=="array" and length<=8192 and unique==. and
            all(.[]; type=="number" and .>0 and floor==.))' "$scratch/запись-снимка.json") || exit 2
        expected_record=$(snapshot_record "$source_sha" "$pinned")
        jq -es --argjson expected "$expected_record" '.==[$expected]' "$scratch/запись-снимка.json" >/dev/null || exit 2
        resume_repair "$scratch/начало-снимка.json" "$scratch/шаг-снимка.json" "$pinned"
    elif [[ $# == 6 ]]; then
        resume_repair "$4" "$5" "$6"
    else
        exit 2
    fi
    exit
fi
if [[ ${2:-} == --повтор ]]; then
    [[ $# == 5 && $4 == /* && $5 =~ ^[0-9a-f]{64}$ ]] || exit 2
    record="$4/ссылки.json"
    [[ -f $record && ! -L $record ]] || exit 3
    cp "$record" "$scratch/квитанция.json"
    record="$scratch/квитанция.json"
    [[ $(digest_file "$record") == "$5" ]] || exit 3
    source_hash=$(jq -er '."программа"' "$record") || exit 3
    rule_hash=$(jq -er '."правилоОтбора"' "$record") || exit 3
    jq -e --arg h "$source_hash" '."снимок"==[0,$h] and ."программа"==$h and ."отпечаток"==$h and ."ревизия"==0 and ."отбор"==true' "$record" >/dev/null || exit 3
    id=$(jq -er '."кандидат"' "$record")
    [[ $id =~ ^[0-9a-f]{64}$ && $id != "$source_hash" ]] || exit 3
    archive="$4/исходники"
    [[ -d $archive && ! -L $archive ]] || exit 4
    mkdir "$scratch/исходники"
    for key in "$source_hash" "$rule_hash" "$id"; do
        [[ $key =~ ^[0-9a-f]{64}$ ]] || exit 3
        file="$archive/$key.json"
        if [[ $key == "$id" && ! -e $file && ! -L $file ]]; then continue; fi
        [[ -f $file && ! -L $file ]] || exit 4
        copy="$scratch/исходники/$key.json"
        cp "$file" "$copy"
        [[ $(digest_file "$copy") == "$key" ]] || exit 4
    done
    restored="$scratch/исходники/$id.json"
    develop="$scratch/исходники/$rule_hash.json"
    compile_graph "$develop"
    # Сохраняем прежний код отказа для неизвестной версии набора до отбора.
    jq -e 'has("проверки") == false or ."проверки"=="адреса-2" or ."проверки"=="адреса-3"' "$record" >/dev/null || exit 6
    selected=$(step "$develop" < "$record")
    [[ $selected == "\"$id\"" ]] || exit 5
    has_recipe=$(jq -r 'has("рецепт")' "$record") || exit 4
    if [[ ! -f $restored || $has_recipe == true ]]; then
        recipe=$(jq -ce '."рецепт"' "$record") || exit 4
        base="$scratch/исходники/$source_hash.json"
        compile_graph "$base"
        rebuilt="$scratch/кандидат.json"
        build_candidate "$base" "$recipe" "$rebuilt" || exit 8
        [[ $(digest_file "$rebuilt") == "$id" ]] || exit 8
        if [[ -f $restored ]]; then
            cmp -s "$rebuilt" "$restored" || exit 8
        else
            mv "$rebuilt" "$restored"
        fi
    fi
    compile_graph "$restored"
    check_version "$restored"
    jq -e --argjson actual "$input_vector" 'has("входы") == false or ."входы"==$actual' "$record" >/dev/null || exit 6
    [[ $signature == "$target" ]] || exit 6
    # Старую квитанцию сверяем по историческому набору после проверки допуска к продолжению.
    if jq -e 'has("проверки") | not' "$record" >/dev/null; then
        signature=$(jq -c '.[:12]' <<< "$signature")
        target=$(jq -c '.[:12]' <<< "$target")
    elif jq -e '."проверки"=="адреса-2"' "$record" >/dev/null; then
        signature=$(jq -c '.[:20]' <<< "$signature")
        target=$(jq -c '.[:20]' <<< "$target")
    fi
    jq -e --argjson actual "$signature" '."наблюдение"==$actual and ."ожидание"==$actual' "$record" >/dev/null || exit 6
    tree=$(jq -c "$expression" "$restored")
    next=$(step "$develop" <<< "{\"программа\":$tree,\"отбор\":false,\"факт\":$signature,\"наблюдение\":$signature,\"ожидание\":$target}")
    [[ $tree == "$next" ]] || exit 7
    if [[ $has_recipe == true ]]; then
        # Следующий цикл получает принятое определение и ту же задачу.
        follow=$(jq -ce '."наблюдение"=."ожидание"' <<< "$recipe") || exit 8
        stable="$scratch/следующая-программа.json"
        build_candidate "$restored" "$follow" "$stable" || exit 8
        cmp -s "$restored" "$stable" || exit 8
    fi
    printf '%s\n' "$id"
    exit 0
fi
delegate() {
    step "$here/делегировать.json" <<< "[$1,$2]"
}
while read -r fact expected; do
    actual=$(step "$here/исход-публикации.json" <<< "$fact")
    [[ $actual == "$expected" ]] || exit 1
done <<'OUTCOMES'
[1,1,1,17,17,100] 1
[2,2,1,0,17,120] 2
[2,2,2,0,17,98] 3
[2,2,2,17,17,0] 0
[1,1,1,5,17,-1] 0
[1,1,3,0,17,0] 0
OUTCOMES
while read -r fact expected; do
    actual=$(step "$here/найти-операцию.json" <<< "$fact")
    [[ $actual == "$expected" ]] || exit 1
done <<'MATCH'
[0,0,65,65,0,1] 0
[42,42,65,65,0,3] 3
[42,42,65,66,0,3] -1
[42,43,65,65,3,4] 3
[42,42,65,65,3,4] -1
MATCH
while read -r fact expected; do
    actual=$(step "$here/проверить-причину.json" <<< "$fact")
    [[ $actual == "$expected" ]] || exit 1
done <<'CAUSE'
[3,1,100,100,0,0] 1
[3,1,100,101,0,0] 0
[3,1,100,0,0,0] 0
[3,3,100,100,0,0] 0
[3,4,100,100,0,0] 0
[3,1,0,0,0,0] 0
CAUSE
while read -r fact expected; do
    actual=$(step "$here/доступность-адреса.json" <<< "$fact")
    [[ $actual == "$expected" ]] || exit 1
done <<'STATUS'
[7,7,0,0,0,0] -1
[5,7,0,0,0,0] -1
[8,7,0,0,0,0] 0
[8,7,1,0,0,0] 1
[7,7,1,0,0,0] 1
STATUS
# Две выдачи квот на одну опубликованную страницу. Физический кадр уже учтён у владельца.
shared_page() {
    local program="$here/чтение-общей-страницы.fuma" entry expected answer pool grant i
    while IFS=$'\t' read -r entry expected; do
        answer=$(step "$program" <<< "$entry")
        [[ $answer == "$expected" ]] || return 1
    done < "$here/чтение-общей-страницы.tsv"
    local hold="$here/удержание-кадра.fuma" live pending next last first other
    while IFS=$'\t' read -r entry expected; do
        answer=$(step "$hold" <<< "$entry")
        [[ $answer == "$expected" ]] || return 1
    done < "$here/удержание-кадра.tsv"
    live='[17,8,0,[1],0,[[[1,1],0],[[1,2],0]]]'
    pool='[[1],0,7,[2,0,0,2]]'
    for i in 1 2; do
        grant=$(delegate "$pool" "[[1],$((i-1)),1,[1,0,0,1]]")
        pool=$(jq -ce '.[0]' <<< "$grant")
        [[ $pool == "[[1],$i,7,[$((2-i)),0,0,$((2-i))]]" ]] || return 1
        answer=$(step "$program" <<< "[[[1],17,1,$i],$grant,[[1,$i],17,1]]")
        [[ $answer == '[17,1,0]' ]] || return 1
        live=$(step "$hold" <<< "[$live,[17,8,$((i-1)),1,[1,$i],0,$answer]]")
        [[ $live != '[]' ]] || return 1
        answer=$(step "$program" <<< "[[[1],17,1,$i],$grant,[[1,$i],17,2]]")
        [[ $answer == '[]' ]] || return 1
        answer=$(step "$program" <<< "[[[1],17,1,$((3-i))],$grant,[[1,$i],17,1]]")
        [[ $answer == '[]' ]] || return 1
    done
    grant=$(delegate "$pool" '[[1],2,1,[1,0,0,1]]')
    [[ $grant == "[$pool,null]" ]] || return 1
    [[ $live == '[17,8,2,[1],0,[[[1,1],1],[[1,2],2]]]' ]] || return 1
    pending=$(step "$hold" <<< "[$live,[17,8,2,2,[1],0,[]]]")
    [[ $pending == '[17,8,3,[1],1,[[[1,1],1],[[1,2],2]]]' ]] || return 1
    for first in 1 2; do
        other=$((3-first))
        next=$(step "$hold" <<< "[$pending,[17,8,3,3,[1,$first],$first,[]]]")
        [[ $next == "[17,8,4,[1],1,[[[1,1],$((first-1))],[[1,2],$((2*(2-first)))]]]" ]] || return 1
        answer=$(step "$hold" <<< "[$next,[17,8,4,3,[1,$first],$first,[]]]")
        [[ $answer == '[]' ]] || return 1
        answer=$(step "$hold" <<< "[$next,[17,8,4,1,[1,$first],0,[17,1,0]]]")
        [[ $answer == '[]' ]] || return 1
        last=$(step "$hold" <<< "[$next,[17,8,4,3,[1,$other],$other,[]]]")
        [[ $last == '[17,8,5,[1],2,[[[1,1],0],[[1,2],0]]]' ]] || return 1
    done
    echo 'FUMA: кадр удержан до последнего подтверждения в обоих порядках'
    echo 'FUMA: два читателя одной страницы, запись и чужая выдача отклонены'
}
shared_page
root_state='[[1],0,7,[100,80,4,500]]'
request='[[1],0,3,[60,40,2,300]]'
first=$(delegate "$root_state" "$request")
[[ $first == '[[[1],1,7,[40,40,2,200]],[[1,1],0,3,[60,40,2,300]]]' ]] || exit 1
parent=$(jq -c '.[0]' <<< "$first")
child=$(jq -c '.[1]' <<< "$first")
observed_step=$(delegate "$parent" "$request") || exit 1
[[ $observed_step == "[$parent,null]" ]] || exit 1
for ask in '[[1,1],0,4,[1,1,1,1]]' '[[1],0,1,[1,1,1,1]]' '[[1,1],0,1,[-1,1,1,1]]' \
    '[[1,1],0,1,[61,1,1,1]]' '[[1,1],0,1,[1,41,1,1]]' '[[1,1],0,1,[1,1,3,1]]' '[[1,1],0,1,[1,1,1,301]]'; do
    observed_step=$(delegate "$child" "$ask") || exit 1
    [[ $observed_step == "[$child,null]" ]] || exit 1
done
second=$(delegate "$child" '[[1,1],0,1,[40,20,1,150]]')
[[ $second == '[[[1,1],1,3,[20,20,1,150]],[[1,1,1],0,1,[40,20,1,150]]]' ]] || exit 1
remaining=$(jq -c '.[0]' <<< "$second")
observed_step=$(delegate "$remaining" '[[1,1],1,1,[40,20,1,150]]') || exit 1
[[ $observed_step == "[$remaining,null]" ]] || exit 1
leaf=$(jq -c '.[1]' <<< "$second")
observed_step=$(delegate "$leaf" '[[1,1,1],0,1,[40,20,1,150]]') || exit 1
[[ $observed_step == '[[[1,1,1],1,1,[0,0,0,0]],[[1,1,1,1],0,1,[40,20,1,150]]]' ]] || exit 1
echo 'FUMA: три уровня делегирования и отказы без списания'

# Конкурирующие заявки на одну версию. В обоих порядках проходит только первая.
other='[[1],0,1,[10,20,1,100]]'
other_first=$(delegate "$root_state" "$other")
[[ $other_first == '[[[1],1,7,[90,60,3,400]],[[1,1],0,1,[10,20,1,100]]]' ]] || exit 1
other_parent=$(jq -c '.[0]' <<< "$other_first")
observed_step=$(delegate "$other_parent" "$request") || exit 1
[[ $observed_step == "[$other_parent,null]" ]] || exit 1
observed_step=$(delegate "$parent" "$other") || exit 1
[[ $observed_step == "[$parent,null]" ]] || exit 1
observed_step=$(delegate "$parent" '[[1],1,1,[10,20,1,100]]') || exit 1
[[ $observed_step == '[[[1],2,7,[30,20,1,100]],[[1,2],0,1,[10,20,1,100]]]' ]] || exit 1

# Отложенная заявка после пересмотра в обратном порядке.
observed_step=$(delegate "$other_parent" '[[1],1,3,[60,40,2,300]]')
[[ $observed_step == '[[[1],2,7,[30,20,1,100]],[[1,2],0,3,[60,40,2,300]]]' ]] || exit 1
last='[[1],9223372036854775807,7,[39,39,1,199]]'
observed_step=$(delegate '[[1],9223372036854775806,7,[40,40,2,200]]' '[[1],9223372036854775806,1,[1,1,1,1]]')
[[ $observed_step == "[$last,[[1,9223372036854775807],0,1,[1,1,1,1]]]" ]] || exit 1
observed_step=$(delegate "$last" '[[1],9223372036854775807,1,[1,1,1,1]]')
[[ $observed_step == "[$last,null]" ]] || exit 1

transfer() {
    step "$here/самовложение.json" <<< "[$1,$2]"
}
prepared="[1,42,$parent,$child,null,2]"
confirmation="[1,2,42,$parent,$child]"
moved=$(transfer "$prepared" "$confirmation")
[[ $moved == "[2,null,$parent,null,[1,42,$child],0]" ]] || exit 1
observed_step=$(transfer "$moved" "$confirmation") || exit 1
[[ $observed_step == "$moved" ]] || exit 1
for bad in "[1,3,42,$parent,$child]" "[1,2,41,$parent,$child]" "[1,2,42,$parent,$leaf]" "[1,2,42,$other_parent,$child]"; do
    observed_step=$(transfer "$prepared" "$bad") || exit 1
    [[ $observed_step == "$prepared" ]] || exit 1
done
for pair in "$parent null" "$child $leaf" "$parent $root_state"; do
    read -r host guest <<< "$pair"
    denied="[1,42,$host,$guest,null,2]"
    observed_step=$(transfer "$denied" "[1,2,42,$host,$guest]") || exit 1
    [[ $observed_step == "$denied" ]] || exit 1
done
echo 'FUMA: конкуренция, самовложение и отказ без смены владельца'

# Проверяем продолжение отдельно для каждой внешней ленты.
stream_reader=${5:-}
receive() {
    local source=$1 payload=$2 request received
    request=$(jq -cn --arg s "$source" --arg d "$payload" '{"позиция":[$s,0],"событие":{"начало":[$s,0],"данные":$d}}')
    if [[ -n $stream_reader ]]; then
        local bytes
        bytes=$(printf '%s\n' "$request" | wc -c)
        printf '%s\n' "$request" | "$stream_reader" "$source" | cmp - <(printf '[%d,%d,1,0]\n' "$bytes" "$bytes")
    fi
    received=$(step "$here/принять-событие.json" <<< "$request")
    jq -e --argjson r "$request" '."запись"==$r."событие" and ."позиция"==[$r."позиция"[0],1]' <<< "$received" >/dev/null
    for gap in 0 2; do
        jq -c --argjson r "$received" --argjson g "$gap" '."позиция"=$r."позиция"|."событие"."начало"[1]=$g' <<< "$request" |
            step "$here/принять-событие.json" | jq -e --argjson r "$received" '."запись"==null and ."позиция"==$r."позиция"' >/dev/null
    done
}
receive Codex '{"type":"event_msg","payload":{"type":"user_message","message":"Я"}}'
if [[ ${2:-} == --git ]]; then
    root=$(cd "$here/../../.." && pwd -P)
    path=fuma/packages/обратная-связь/продолжить-журнал.json
    head_oid=$(git -C "$root" rev-parse HEAD)
    file_hash=$(digest_file "$root/$path")
    blob_hash=$(git -C "$root" cat-file blob "$head_oid:$path" | digest_stream)
    receive Файл "$path $file_hash"
    receive Git "$head_oid $path $blob_hash"
    [[ $file_hash == "$blob_hash" ]] || exit 1
    if [[ ${4:-} == --github ]]; then
        ref=refs/heads/fum-lab/fum/master
        [[ $(git -C "$root" remote get-url origin) == https://github.com/fum-lab/fum.git ]] || exit 1
        remote=$(git -C "$root" ls-remote --exit-code origin "$ref")
        receive GitHub "$remote"
        [[ $remote == "$head_oid"$'\t'"$ref" ]] || exit 1
    fi
fi

# Два края основания и конец вставки в новой версии.
while read -r data expected; do
    actual=$(step "$here/../текстовый-буфер/границы-правки.json" <<< "$data")
    [[ "$actual" == "$expected" ]] || { echo "Правка: $data → $actual" >&2; exit 1; }
done <<'CASES'
[[],[]] [0,0,0]
[[],[1,2]] [0,0,2]
[[1,2],[]] [0,2,0]
[[1,1],[1,1,1]] [2,2,3]
[[1,2,3],[1,3]] [1,2,1]
[[1,2,3],[1,2,3]] [3,3,3]
[[208,176],[208,177]] [1,2,2]
[[1,2,3],[1,7,8,3]] [1,2,3]
[[1,2,3],[0,2,7]] [0,3,3]
CASES

check_requests() {
    local answer
    answer=$(step "$here/запросы-страницы.fuma") || return 1
    [[ $answer == "$1" ]] || { echo "Запросы страницы: $answer вместо $1" >&2; return 1; }
}
request_count=0
while read -r answer input; do
    check_requests "$answer" <<< "$input"
    request_count=$((request_count+1))
done < "$here/запросы-страницы.tsv"
[[ $request_count == 4 ]]
window_dir=$(mktemp -d)
trap 'rm -f "$window_dir/переход-окон.fuma"; rmdir "$window_dir"' EXIT
bash "$here/собрать-переход-окон.sh" "$probe" > "$window_dir/переход-окон.fuma"
if [[ -n $scratch && ${2:-} != --повтор ]]; then
    compile_graph "$window_dir/переход-окон.fuma"
fi
for sample in окно-запросов бюджет-окон переход-окон; do
    sample_graph="$here/$sample.fuma"
    if [[ $sample == переход-окон ]]; then sample_graph="$window_dir/$sample.fuma"; fi
    window_count=0
    while read -r answer input; do
        actual=$(step "$sample_graph" <<< "$input")
        [[ $actual == "$answer" ]] || { echo "$sample: $actual вместо $answer" >&2; exit 1; }
        window_count=$((window_count+1))
    done < "$here/$sample.tsv"
    case "$sample" in
        окно-запросов) [[ $window_count == 9 ]] ;;
        бюджет-окон) [[ $window_count == 10 ]] ;;
        переход-окон) [[ $window_count == 7 ]] ;;
    esac
done
echo 'FUMA: счёт запросов страницы, повторы, готовность и предел следа'

for example in "${journal_cases[@]}"; do
    read -r state input result expected <<< "$example"
    actual=$(step "$here/продолжить-журнал.json" <<EOF
{"состояние":$state,"ввод":$input,"результат":$result,"адрес":19}
EOF
    )
    [[ $actual == "$expected" ]] || { echo "Журнал: $example → $actual" >&2; exit 1; }
done

if [[ -n $scratch ]]; then
    mkdir "$scratch/исходники"
    example_input='{"состояние":-3,"ввод":false,"результат":false,"адрес":19}'
    observe() { step "$1" <<< "$example_input"; }
    observation=$(observe "$current")
    [[ $observation == -3 ]] || exit 1
    source_program=$current
    planner="$here/предложить-исправления-журнала.fuma"
    compile_graph "$planner"
    propose_repairs() {
        local sample=$1 observed=$2 control
        control=$(step "$current" <<< '{"состояние":0,"ввод":false,"результат":false,"адрес":19}') || return 1
        jq -cn --argjson sample "$sample" --argjson observed "$observed" --argjson control "$control" \
            '{"вход":$sample,"наблюдение":$observed,"ожидание":-2,"свободныйХвост":$control}' | step "$planner"
    }
    repair_address="$here/исправить-адрес-журнала.fuma"
    compile_graph "$repair_address"
    address_result() {
        step "$1" <<< "{\"состояние\":0,\"ввод\":true,\"результат\":false,\"адрес\":$2}"
    }
    repair_request() {
        local a b
        a=$(address_result "$1" 1) || return 1
        b=$(address_result "$1" 4095) || return 1
        jq -c --argjson a "$a" --argjson b "$b" \
            '{"программа":."шаги"[0]."аргументы"."граф"."результат","пробы":[[1,$a],[4095,$b]]}' "$1"
    }
    prepare_selector
    diagnose() {
        diagnosis_input "$1" | step "$selector"
    }
    initial_report=$(diagnosis_input "$current")
    initial=$(step "$selector" <<< "$initial_report")
    for change in '."ответы"[2]=0' '."ответы"[10]=7' '."ответы"[14:16]=[19,19]' \
        '."ответы"|= .[:21]' '."ответы"+=[0]' 'del(."ответы")'; do
        denied=$(jq -c "$change" <<< "$initial_report" | step "$selector")
        [[ $denied == '[]' ]] || exit 1
    done
    for change in '."свободныйХвост"=0' '."наблюдение"=7' '."пробы"=[[1,19],[4095,19]]'; do
        denied=$(jq -c "$change" <<< "$initial_report" | step "$selector")
        [[ $denied == '[]' ]] || exit 1
    done
    jq -e '.[0]=="граница"' <<< "$initial" >/dev/null
    recipes=$(jq -ce '.[1]' <<< "$initial")
    [[ $recipes == "$(propose_repairs "$example_input" "$observation")" ]] || exit 1
    jq -e 'map(."граница")==[0,-2,-1]' <<< "$recipes" >/dev/null
    alternate=$(jq -c '."состояние"=-99 | ."адрес"=4096' <<< "$example_input")
    propose_repairs "$alternate" "$(step "$current" <<< "$alternate")" |
        jq -e --argjson input "$alternate" 'length==3 and all(.[]; ."вход"==$input and ."наблюдение" == -99)' >/dev/null
    [[ $(propose_repairs "$example_input" -99) == '[]' ]] || exit 1
    [[ $(propose_repairs "$example_input" 0) == '[]' ]] || exit 1
    for extra in '' ',"факт":null' ',"факт":-2' ',"факт":-3'; do
        answer=$(step "$develop" <<< '{"программа":["переменная","состояние"],"отбор":false,"наблюдение":-3,"ожидание":-2,"граница":-2'"$extra"'}')
        if [[ $extra == ',"факт":-3' ]]; then
            [[ $answer == '["если",["меньше",["переменная","состояние"],-2],-2,["переменная","состояние"]]' ]] || exit 1
        else
            [[ $answer == '[]' ]] || exit 1
        fi
    done
    echo 'FUMA: без совпавшего факта исправление не выпускается'
    other_goal=$(step "$develop" <<< '{"программа":["переменная","состояние"],"отбор":false,"факт":-3,"наблюдение":-3,"ожидание":42,"граница":-2}')
    [[ $other_goal == '[]' ]] || { echo "Выпущена правка для чужой цели: $other_goal" >&2; exit 1; }
    assemble_candidate "$source_program" 17 > "$scratch/контроль.json"
    jq -e "$expression == 17" "$scratch/контроль.json" >/dev/null
    # Сравниваем непосредственные ответы обоих исполнителей до проверки оболочкой.
    for change in '."шаги" += ."шаги"' '."ещё"=1' '."шаги"[0]."ещё"=2' \
        '."шаги"[0]."аргументы"."ещё"=3' '."шаги"[0]."аргументы"."граф"."ещё"=4'; do
        jq "$change" "$source_program" > "$scratch/расширение.json"
        response=$(assemble_definition "$scratch/расширение.json" 17)
        [[ $response == '[]' ]] || exit 1
    done
    echo 'FUMA: отказ при потере шага или поля на четырёх уровнях определения'
    for invalid in '["переменная","неизвестная"]' '["сложить",1]' '["нет-операции",1]'; do
        response=$(assemble_definition "$source_program" "$invalid")
        [[ $response == '[]' ]] || exit 1
        # Независимый вход транслятора в обход предварительного отбора.
        jq --argjson ast "$invalid" "$expression = \$ast" "$source_program" > "$scratch/ошибка.json"
        code=0
        "$scratch/${develop##*/}/перевод" "$scratch/ошибка.json" > "$scratch/отказ.swift" 2> "$scratch/отказ.log" || code=$?
        [[ $code == 2 && ! -s "$scratch/отказ.swift" ]] || exit 1
        grep -q '^граф:' "$scratch/отказ.log"
    done
    assemble_candidate "$source_program" '["переменная","адрес"]' > "$scratch/адрес.json"
    "$scratch/${develop##*/}/перевод" "$scratch/адрес.json" > "$scratch/адрес.swift"
    [[ -s "$scratch/адрес.swift" ]] || exit 1
    echo 'FUMA: проверены имя переменной, число аргументов и известность операции до выпуска'
    original=$(jq -c "$expression" "$source_program")
    source_hash=$(digest_file "$source_program")
    rule_hash=$(digest_file "$develop")
    for program in "$source_program" "$develop"; do
        cp "$program" "$scratch/исходники/$(digest_file "$program").json"
    done
    pool=$root_state
    revision=0
    clones=()
    for serial in 0 1 2; do
        grant=$(delegate "$pool" "[[1],$serial,1,[10,10,1,100]]")
        pool=$(jq -c '.[0]' <<< "$grant")
        clones+=("$(jq -ce '.[1] | select(.[2]==1)' <<< "$grant")")
    done
    [[ $pool == '[[1],3,7,[70,50,1,200]]' ]] || exit 1
    serial=0
    while IFS= read -r recipe; do
        clone=${clones[$serial]}
        serial=$((serial+1))
        bound=$(jq -er '."граница"' <<< "$recipe")
        candidate="$scratch/исходники/вариант-$bound.json"
        build_candidate "$source_program" "$recipe" "$candidate"
        proposal=$(jq -c "$expression" "$candidate")
        candidate_hash=$(digest_file "$candidate")
        mv "$candidate" "$scratch/исходники/$candidate_hash.json"
        candidate="$scratch/исходники/$candidate_hash.json"
        compile_graph "$candidate"
        tested=$(digest_file "$candidate")
        [[ $tested == "$candidate_hash" ]] || exit 1
        check_version "$candidate"
        [[ $(digest_file "$candidate") == "$tested" ]] || exit 1
        active=$(jq -c "$expression" "$current")
        digest=$(digest_file "$current")
        selection=$(jq -cn --argjson inputs "$input_vector" --arg program "$digest" --arg proposal "$candidate_hash" --arg tested "$tested" --argjson clone "$clone" \
            --argjson revision "$revision" --arg digest "$digest" --arg source "$source_hash" \
            --argjson actual "$signature" --argjson target "$target" --arg rule "$rule_hash" --argjson recipe "$recipe" \
            '{"входы":$inputs,"программа":$program,"кандидат":$proposal,"испытано":$tested,"правилоОтбора":$rule,"рецепт":$recipe,"проверки":"адреса-3","отбор":true,"наблюдение":$actual,"ожидание":$target,
              "клон":$clone,"снимок":[0,$source],"ревизия":$revision,"отпечаток":$digest}')
        chosen_id=$(step "$develop" <<< "$selection")
        if [[ $chosen_id == "\"$candidate_hash\"" ]]; then
            chosen=$proposal
        elif [[ $chosen_id == "\"$digest\"" ]]; then
            chosen=$active
        else
            exit 1
        fi
        case $bound in
            0) [[ ${outcomes[4]} == -2 && $chosen == "$original" ]] || exit 1
               regression=$candidate_hash ;;
            -2)
                [[ $chosen == "$proposal" && $chosen != "$original" && $signature == "$target" ]] || exit 1
                printf '%s\n' "$selection" > "$scratch/ссылки.json"
                jq -c --argjson a "$active" --argjson b "$proposal" '."программа"=$a|."кандидат"=$b|."испытано"=$b|."отпечаток"=$a|."снимок"[1]=$a' <<< "$selection" > "$scratch/деревья.json"
                check_selection "$selection" "$digest"
                tree_choice=$(step "$develop" < "$scratch/деревья.json")
                [[ $tree_choice == "$proposal" ]] || exit 1
                denied=$(jq -c '."программа"="другая"' <<< "$selection" | step "$develop")
                [[ $denied == '"другая"' ]] || exit 1
                for tamper in '."клон"[2]=7' '."ревизия"=1' '."отпечаток"="иной"' '."отпечаток"="чужой"|."снимок"[1]="чужой"'; do
                    denied=$(jq -c "$tamper" <<< "$selection" | step "$develop")
                    [[ $denied == "\"$digest\"" ]] || exit 1
                done
                [[ $(digest_file "$candidate") == "$candidate_hash" ]] || exit 1
                current=$candidate
                revision=1 ;;
            -1) [[ $signature == "$target" && $proposal != "$active" && $chosen == "$active" ]] ;;
        esac
        [[ $(jq -c "$expression" "$current") == "$chosen" ]] || exit 1
        observed=$(observe "$current")
    done < <(jq -c '.[]' <<< "$recipes")
    [[ $serial == 3 && $observed == -2 ]] || exit 1
    [[ $(propose_repairs "$example_input" "$observed") == '[]' ]] || exit 1
    echo 'FUMA: после исправления новые рецепты не предложены'
    repeated=$(step "$develop" <<< "{\"программа\":$chosen,\"отбор\":false,\"факт\":$observed,\"наблюдение\":$observed,\"ожидание\":-2,\"граница\":-2}")
    [[ $repeated == "$chosen" ]] || exit 1
    receipt_hash=$(digest_file "$scratch/ссылки.json")
    # В отдельном дереве есть инструменты сборки, но нет текущих программ журнала.
    isolated="$scratch/холодный/fuma/packages/обратная-связь"
    mkdir -p "$isolated"
    ln -s "$here/../../../Приложения" "$scratch/холодный/Приложения"
    cp "$here/проверить.sh" "$isolated/"
    resumed=$(bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/повтор" "$scratch" "$receipt_hash")
    [[ $resumed == "$(digest_file "$current")" ]] || exit 1
    # Подставляем воспроизводимый рецепт с границей 0 и ответы успешной версии.
    # Рецепт и отпечаток согласованы, но свободный хвост получает неверное значение.
    legacy="$scratch/архив-проверок"
    mkdir "$legacy"
    cp -R "$scratch/исходники" "$legacy/"
    jq -c --arg id "$regression" '."кандидат"=$id' "$scratch/ссылки.json" > "$legacy/ссылки.json"
    code=0
    failed=$(bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/подмена-версии" "$legacy" "$(
        digest_file "$legacy/ссылки.json")") || code=$?
    [[ $code == 5 && -z $failed && ! -e "$scratch/подмена-версии/следующая-программа.json" ]] || exit 1
    echo 'FUMA: отклонена подмена программы после испытаний'
    # Оба адреса дают −2, перестановка не меняет вектор ответов.
    jq -c '."входы"[12:14] |= reverse' "$scratch/ссылки.json" > "$legacy/ссылки.json"
    code=0
    failed=$(bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/перестановка" "$legacy" "$(
        digest_file "$legacy/ссылки.json")") || code=$?
    [[ $code == 5 && -z $failed && ! -e "$scratch/перестановка/следующая-программа.json" ]] || exit 1
    echo 'FUMA: перестановка испытаний с равными ответами отклонена'
    jq -c --arg id "$regression" '."рецепт"."граница"=0 | ."кандидат"=$id | ."испытано"=$id' \
        "$scratch/ссылки.json" > "$legacy/ссылки.json"
    code=0
    failed=$(bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/регрессия" "$legacy" "$(
        digest_file "$legacy/ссылки.json")") || code=$?
    [[ $code == 6 && -z $failed && ! -e "$scratch/регрессия/следующая-программа.json" ]] || exit 1
    echo 'FUMA: регрессия остановлена до формирования следующей программы'
    # Новое правило не должно выбирать кандидата по сокращённому старому набору.
    for size in 12 20 22; do
        jq -c --argjson n "$size" '
            ."наблюдение" |= .[:$n] | ."ожидание" |= .[:$n] |
            if $n==12 then del(."проверки")
            elif $n==20 then ."проверки"="адреса-2"
            else ."проверки"="адреса-3\n" end' "$scratch/ссылки.json" > "$legacy/ссылки.json"
        code=0
        old=$(bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/архив-$size" "$legacy" "$(digest_file "$legacy/ссылки.json")") || code=$?
        if ((size == 22)); then
            [[ $code == 6 ]] || exit 1
        else
            [[ $code == 5 ]] || exit 1
        fi
        [[ -z $old && ! -e "$scratch/архив-$size/следующая-программа.json" ]] || exit 1
    done
    echo 'FUMA: отклонены сокращённые и неизвестные наборы для нового правила'
    # Кандидат с константой проходит исходные 12 примеров, но должен проиграть отбор.
    restored_base="$scratch/повтор/следующая-программа.json"
    cmp "$current" "$restored_base"
    compile_graph "$restored_base"
    constant="$scratch/исходники/константа.json"
    jq 'walk(if .==["переменная","адрес"] then 19 else . end)' "$restored_base" > "$constant"
    compile_graph "$constant"
    check_version "$constant"
    [[ ${outcomes[14]} == 19 && ${expectations[14]} == 1 ]] || exit 1
    jq -en --argjson a "$signature" --argjson b "$target" '$a[:12]==$b[:12] and $a!=$b' >/dev/null
    rejected=$(jq -c --arg id "$(digest_file "$constant")" --argjson observed "$signature" \
        '."кандидат"=$id | ."испытано"=$id | ."наблюдение"=$observed' "$scratch/ссылки.json" | step "$develop")
    [[ $rejected == "\"$source_hash\"" ]] || exit 1
    echo 'FUMA: отклонён постоянный адрес, проходивший первые 12 примеров'
    request=$(repair_request "$constant")
    for change in '."пробы"[1][1]=1' '."пробы"[1][0]=1' '."пробы"=[]' \
        '."пробы"=[[1,23],[4095,23]]' '."программа"[2]=0'; do
        denied=$(jq -c "$change" <<< "$request" | step "$repair_address")
        [[ $denied == '[]' ]] || exit 1
    done
    # Отдельная ветвь с маркером исключает возврат заготовленного дерева.
    other=$(jq -c '."программа" |= walk(if .==19 then 23 else . end) |
        ."программа"[3][3]=77 | ."пробы"=[[1,23],[4095,23]]' <<< "$request")
    preserved=$(step "$repair_address" <<< "$other")
    expected_tree=$(jq -c "$expression | .[3][3]=77" "$restored_base")
    [[ $preserved == "$expected_tree" ]] || exit 1
    fixed="$scratch/исходники/исправленный-адрес.json"
    decision=$(diagnose "$constant")
    jq -e '.[0]=="адрес"' <<< "$decision" >/dev/null
    repaired=$(jq -ce '.[1]' <<< "$decision")
    [[ $repaired == "$(step "$repair_address" <<< "$request")" ]] || exit 1
    assemble_candidate "$constant" "$repaired" > "$fixed"
    cmp "$restored_base" "$fixed"
    compile_graph "$fixed"
    check_version "$fixed"
    [[ $signature == "$target" ]] || exit 1
    for address in 2 4097 4294967301; do
        [[ $(address_result "$fixed" "$address") == "$address" ]] || exit 1
    done
    stable=$(repair_request "$fixed" | step "$repair_address")
    [[ $stable == '[]' ]] || exit 1
    [[ $(diagnose "$fixed") == '["готово"]' ]] || exit 1
    [[ $(diagnose "$restored_base") == '["готово"]' ]] || exit 1
    # Пять проб не различают ошибку на границе страницы.
    changed=$(jq -c "$expression" "$restored_base")
    for blocked in 4096 1 4294967297; do
        boundary="$scratch/исходники/ошибка-$blocked.json"
        assemble_candidate "$restored_base" '["если",["равно",["переменная","адрес"],'"$blocked"'],-2,'"$changed"']' > "$boundary"
        compile_graph "$boundary"
        [[ $(address_result "$boundary" "$blocked") == -2 ]] || exit 1
        report=$(diagnosis_input "$boundary")
        decision=$(step "$selector" <<< "$report")
        jq -e '.[0]=="запрет"' <<< "$decision" >/dev/null || { echo "Не исправлен адрес $blocked" >&2; exit 1; }
        repaired="$scratch/исходники/разрешён-$blocked.json"
        assemble_candidate "$boundary" "$(jq -ce '.[1]' <<< "$decision")" > "$repaired"
        cmp "$restored_base" "$repaired"
        compile_graph "$repaired"
        [[ $(diagnose "$repaired") == '["готово"]' ]] || exit 1
        [[ $(address_result "$repaired" "$blocked") == "$blocked" ]] || exit 1
        if [[ $blocked == 4096 ]]; then
            denied=$(jq -c '."ответы"[19]=23' <<< "$report" | step "$selector")
            [[ $denied == '[]' ]] || exit 1
        fi
        for change in '."ответы"[4]=23' '."программа"[1][2]=7' '."программа"[2]=-1' 'del(."входы")' '."входы"|= .[:20]' '."входы"+=[0]'; do
            denied=$(jq -c "$change" <<< "$report" | step "$selector")
            [[ $denied == '[]' ]] || exit 1
        done
    done
    echo 'FUMA: устранены подтверждённые запреты трёх адресов'
    complete=$(diagnosis_input "$restored_base")
    denied=$(jq -c '."наблюдение"=-3' <<< "$complete" | step "$selector")
    [[ $denied == '[]' ]] || { echo 'Повторное наблюдение вызвало лишнюю правку' >&2; exit 1; }
    for change in '."входы"[12:14] |= reverse' 'del(."входы")' 'del(."ответы")' '."ответы"|= .[:21]' '."ответы"+=[0]' '."ответы"[16]=-2'; do
        denied=$(jq -c "$change" <<< "$complete" | step "$selector")
        [[ $denied == '[]' ]] || exit 1
    done
    echo 'FUMA: готовность требует всех ответов журнала'
    echo 'FUMA: после перезапуска исправлена подстановка постоянного адреса'
    # При отсутствии ввода ошибочно отклоняем свободный хвост из-за нулевого адреса.
    hidden="$scratch/исходники/лишняя-зависимость.json"
    changed=$(jq -c "$expression" "$current")
    assemble_candidate "$current" '["если",["переменная","пакет"],'"$changed"',["если",["равно",["переменная","адрес"],0],-2,'"$changed"']]' > "$hidden"
    compile_graph "$hidden"
    check_version "$hidden"
    jq -en --argjson a "$signature" --argjson b "$target" \
        '$a[:20]==$b[:20] and $a[20]==-2 and $b[20]==-1 and $a[21]==$b[21]' >/dev/null
    rejected=$(jq -c --arg id "$(digest_file "$hidden")" --argjson observed "$signature" \
        '."кандидат"=$id | ."испытано"=$id | ."наблюдение"=$observed' "$scratch/ссылки.json" | step "$develop")
    [[ $rejected == "\"$source_hash\"" ]] || exit 1
    decision=$(diagnose "$hidden")
    jq -e '.[0]=="хвост"' <<< "$decision" >/dev/null
    fixed_tail="$scratch/исходники/исправленный-хвост.json"
    assemble_candidate "$hidden" "$(jq -ce '.[1]' <<< "$decision")" > "$fixed_tail"
    cmp "$fixed_tail" "$restored_base"
    compile_graph "$fixed_tail"
    check_version "$fixed_tail"
    [[ $signature == "$target" && $(diagnose "$fixed_tail") == '["готово"]' ]] || exit 1
    for address in -1 0 4097; do
        [[ $(step "$fixed_tail" <<< "{\"состояние\":0,\"ввод\":false,\"результат\":false,\"адрес\":$address}") == -1 ]] || exit 1
    done
    for change in '."программа"[3][3]=0' '."программа"[3][1][2]=1' '."ответы"[10]=-3' '."ответы"[20]=null'; do
        denied=$(diagnosis_input "$hidden" | jq -c "$change" | step "$selector")
        [[ $denied == '[]' ]] || exit 1
    done
    echo 'FUMA: восстановлен свободный хвост при нулевом адресе'
    echo 'FUMA: отклонена зависимость свободного хвоста от адреса без ввода'
    prepare_progress
    # Обе ошибки в одном дереве. До полной проверки работаем только с копиями.
    chain="$scratch/исходники/две-ошибки.json"
    changed=$(jq -c "$expression" "$constant")
    assemble_candidate "$restored_base" '["если",["переменная","пакет"],'"$changed"',["если",["равно",["переменная","адрес"],0],-2,'"$changed"']]' > "$chain"
    compile_graph "$chain"
    before=$(diagnosis_input "$chain")
    first_report=$before
    decision=$(step "$builder" <<< "$before")
    round=0
    while [[ $decision != '["готово"]' ]]; do
        jq -e 'length==2 and (.[1]|type=="array")' <<< "$decision" >/dev/null || exit 1
        round=$((round+1))
        trial="$scratch/исходники/правка-$round.json"
        assemble_candidate "$chain" "$(jq -ce '.[1]' <<< "$decision")" > "$trial"
        compile_graph "$trial"
        after=$(diagnosis_input "$trial")
        decision=$(next_repair "$before" "$after")
        [[ $decision != '[]' ]] || exit 1
        [[ $(next_repair "$after" "$before") == '[]' ]] || exit 1
        [[ $(next_repair "$before" "$before") == '[]' ]] || exit 1
        [[ $(improvement "$after" "$before") == '[]' ]] || exit 1
        [[ $(improvement "$before" "$before") == '[]' ]] || exit 1
        if [[ $round == 1 ]]; then
            # Вернули один ранее неверный ответ, но сломали другой, ранее верный.
            regression=$(jq -c '."ответы"[0]=-2' <<< "$after")
            [[ $(improvement "$before" "$regression") == '[]' ]] || exit 1
            cmp "$trial" "$constant"
            publish_first "$chain" "$trial"
            # У второго процесса ещё нет ни следующей правки, ни её отчёта.
            [[ ! -e "$scratch/исходники/правка-2.json" ]] || exit 1
            bash "$0" "$probe" --продолжить-правку "$scratch/возврат" "$scratch"
        fi
        chain=$trial
        before=$after
    done
    # Это ожидания для конкретного примера, число шагов заранее не задаётся.
    [[ $round == 2 ]] || exit 1
    [[ $(improvement "$first_report" "$before") == '[1]' ]] || exit 1
    [[ $(next_repair "$first_report" "$before") == '[]' ]] || exit 1
    echo 'FUMA: граф завершил цикл и отклонил пропуск предложенной правки'
    cmp "$chain" "$restored_base"
    input_file="$scratch/исходники/две-ошибки.json"
    initial_hash=$(digest_file "$input_file")
    bash "$0" "$probe" --исправить-журнал "$scratch/из-файла" "$input_file"
    [[ $(digest_file "$input_file") == "$initial_hash" ]] || exit 1
    cmp "$chain" "$scratch/из-файла/итог.json"
    cmp "$scratch/исходники/правка-1.json" "$scratch/из-файла/первое-улучшение/шаг.json"
    status=0
    bash "$0" "$probe" --исправить-журнал "$scratch/чужой-граф" "$develop" || status=$?
    [[ $status == 2 && ! -e "$scratch/чужой-граф/итог.json" ]] || exit 1
    bash "$0" "$probe" --исправить-журнал "$scratch/уже-готово" "$chain"
    cmp "$chain" "$scratch/уже-готово/итог.json"
    [[ ! -e "$scratch/уже-готово/первое-улучшение" ]] || exit 1
    bash "$0" "$probe" --исправить-журнал "$scratch/из-примера" "$here/продолжить-журнал.json"
    cmp "$chain" "$scratch/из-примера/итог.json"
    hidden_error="$scratch/исходники/скрытая-ошибка.json"
    jq '."шаги"[0]."аргументы"."граф"."результат" |= ["если",["равно",["переменная","адрес"],37],-2,.]' "$chain" > "$hidden_error"
    compile_graph "$hidden_error"
    [[ $(diagnose "$hidden_error") == '["готово"]' ]] || exit 1
    status=0
    bash "$0" "$probe" --исправить-журнал "$scratch/скрытая-ошибка" "$hidden_error" || status=$?
    [[ $status == 2 && ! -e "$scratch/скрытая-ошибка/итог.json" ]] || exit 1
    report_file="$scratch/скрытая-ошибка/отказ.json"
    [[ $(jq -r '.sha256' "$report_file") == "$(digest_file "$hidden_error")" ]] || exit 1
    jq -e '."ошибки" | length==3 and map(."ожидание")==[37,0,-1] and
        all(.[]; ."факт" == -2 and ."вход"."адрес" == 37)' "$report_file" >/dev/null
    while IFS= read -r example; do
        observed=$(jq -c '."вход"' <<< "$example" | step "$hidden_error")
        [[ $observed == "$(jq -c '."факт"' <<< "$example")" ]] || exit 1
    done < <(jq -c '."ошибки"[]' "$report_file")
    [[ ! -e "$scratch/из-примера/отказ.json" ]] || exit 1
    report_hash=$(digest_file "$report_file")
    bash "$0" "$probe" --исправить-отказ "$scratch/по-отказу" "$hidden_error" "$report_file"
    cmp "$chain" "$scratch/по-отказу/итог.json"
    [[ $(digest_file "$report_file") == "$report_hash" && ! -e "$scratch/скрытая-ошибка/итог.json" ]] || exit 1
    jq '."ошибки"[0]."ожидание"=38' "$report_file" > "$scratch/ложный-отказ.json"
    status=0
    bash "$0" "$probe" --исправить-отказ "$scratch/по-подмене" "$hidden_error" "$scratch/ложный-отказ.json" || status=$?
    [[ $status == 2 && ! -e "$scratch/по-подмене/итог.json" ]] || exit 1
    # Внешний запрет 37 устраним, внутренний адрес отсутствует в статических наборах.
    layered="$scratch/исходники/вложенный-запрет.json"
    jq '."шаги"[0]."аргументы"."граф"."результат"[3] |=
        ["если",["равно",733,["переменная","адрес"]],-2,.]' "$hidden_error" > "$layered"
    jq --arg hash "$(digest_file "$layered")" '.sha256=$hash' "$report_file" > "$scratch/вложенный-отказ.json"
    status=0
    bash "$0" "$probe" --исправить-отказ "$scratch/вложенный" "$layered" "$scratch/вложенный-отказ.json" \
        2>"$scratch/расхождение-адреса.json" || status=$?
    [[ $status == 2 && ! -e "$scratch/вложенный/итог.json" ]] || exit 1
    jq -e '."вход"."адрес"==733 and ."ожидание"==733 and ."факт" == -2' "$scratch/расхождение-адреса.json" >/dev/null
    echo 'FUMA: подтверждённый отказ исправлен, подмена ожидания отклонена'
    echo 'FUMA: программа из файла исправлена без изменения источника'
    damaged="$scratch/неполный/первое-улучшение"
    mkdir -p "$damaged"
    cp "$scratch/первое-улучшение/"*.json "$damaged/"
    for damage in начало.json шаг.json запись.json; do
        printf '{' > "$damaged/$damage"
        status=0
        dest="$scratch/отказ-снимка-$damage"
        bash "$0" "$probe" --продолжить-правку "$dest" "$scratch/неполный" 2>/dev/null || status=$?
        [[ $status == 2 && ! -e "$dest/итог.json" ]] || exit 1
        cp "$scratch/первое-улучшение/$damage" "$damaged/$damage"
    done
    original="$scratch/исходники/две-ошибки.json"
    checkpoint="$scratch/исходники/правка-1.json"
    pinned=$(digest_file "$checkpoint")
    cmp "$chain" "$scratch/возврат/итог.json"
    # Если сохранённая правка уже завершает задачу, следующая не нужна.
    bash "$0" "$probe" --продолжить-правку "$scratch/одна-правка" "$checkpoint" "$chain" "$(digest_file "$chain")"
    cmp "$chain" "$scratch/одна-правка/итог.json"
    [[ ! -e "$scratch/одна-правка/основание/кандидат-2.json" ]] || exit 1
    for hash in "$pinned" "$(digest_file "$chain")"; do
        denied_dir="$scratch/отказ-$hash"
        status=0
        bash "$0" "$probe" --продолжить-правку "$denied_dir" "$original" "$chain" "$hash" || status=$?
        [[ $status == 2 && ! -e "$denied_dir/итог.json" ]] || exit 1
    done
    echo 'FUMA: новый процесс продолжил первый шаг, обе подмены отклонены'
    echo 'FUMA: две последовательные правки без регрессии'
    minimal="$scratch/по-рецепту"
    mkdir -p "$minimal/исходники"
    for key in "$source_hash" "$rule_hash"; do
        cp "$scratch/исходники/$key.json" "$minimal/исходники/"
    done
    cp "$scratch/ссылки.json" "$minimal/"
    derived=$(bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/пересчёт" "$minimal" "$receipt_hash")
    [[ $derived == "$resumed" && ! -e "$minimal/исходники/$resumed.json" ]] || exit 1
    cmp "$current" "$scratch/пересчёт/исходники/$resumed.json"
    jq -c '."рецепт"."граница"=0' "$scratch/ссылки.json" > "$minimal/ссылки.json"
    code=0
    bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/иной-рецепт" "$minimal" "$(
        digest_file "$minimal/ссылки.json"
    )" || code=$?
    [[ $code == 8 && ! -e "$scratch/иной-рецепт/исходники/$resumed.json" ]] || exit 1
    cp "$current" "$minimal/исходники/$resumed.json"
    code=0
    bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/иной-рецепт-с-кандидатом" "$minimal" "$(
        digest_file "$minimal/ссылки.json"
    )" > "$scratch/ответ-при-расхождении" || code=$?
    [[ $code == 8 && ! -s "$scratch/ответ-при-расхождении" ]] || exit 1
    jq -c '."рецепт"."ожидание"=42' "$scratch/ссылки.json" > "$minimal/ссылки.json"
    code=0
    bash "$isolated/проверить.sh" "$probe" --повтор "$scratch/иная-цель" "$minimal" "$(
        digest_file "$minimal/ссылки.json"
    )" > "$scratch/ответ-при-иной-цели" || code=$?
    [[ $code == 8 && ! -s "$scratch/ответ-при-иной-цели" ]] || exit 1
    cmp "$current" "$scratch/повтор/следующая-программа.json"
    cmp "$current" "$scratch/пересчёт/следующая-программа.json"
    echo "FUMA: принятое определение повторно решило исходную задачу, иная цель отклонена"
    echo 'FUMA: точное восстановление без кандидата и отказ при смене границы'
    bad="$scratch/подмена"
    mkdir -p "$bad/исходники"
    cp "$scratch/ссылки.json" "$bad/ссылки.json"
    for key in "$source_hash" "$rule_hash" "$resumed"; do
        cp "$scratch/исходники/$key.json" "$bad/исходники/$key.json"
    done
    for key in "$source_hash" "$rule_hash"; do
        printf ' ' >> "$bad/исходники/$key.json"
        code=0
        bash "$isolated/проверить.sh" "$probe" --повтор "$bad/запуск-$key" "$bad" "$receipt_hash" || code=$?
        [[ $code == 4 ]] || exit 1
        cp "$scratch/исходники/$key.json" "$bad/исходники/$key.json"
    done
    cp "$source_program" "$bad/исходники/$resumed.json"
    for status in 4 3; do
        code=0
        bash "$here/проверить.sh" "$probe" --повтор "$bad/запуск-$status" "$bad" "$receipt_hash" || code=$?
        [[ $code == "$status" ]] || exit 1
        printf ' ' >> "$bad/ссылки.json"
    done
    echo 'FUMA: холодный повтор и отказ при подмене программы или квитанции'
    echo 'FUMA: регрессия отклонена, исправление принято, повтор устойчив'
fi

packet() {
    jq -cn --arg link "$1" --argjson source "$2" '
        {"связь":$link,"выход":($source|with_entries(.value=(.value|if type=="object" then .+{"адрес":17} else . end))),"адрес":17,"автор":"А","читатель":"Б",
         "среда":{"запись":{"А":{($link):17}},"чтение":{"Б":{($link):17}},"опубликовано":{($link):17}}}'
}
send() {
    packet "$1" "$2" | step "$here/активация.json"
}
sample=$(packet x '{"x":{"значение":137},"y":{"значение":283}}')
for change in '."выход".x."адрес"=18' 'del(."среда")' '."автор"="В"' '."читатель"="В"' '."адрес"=18' '."связь"="y"' \
    'del(."среда"."запись")' 'del(."среда"."чтение")' 'del(."среда"."опубликовано")' \
    '."среда"."запись"."А".x=16' '."среда"."чтение"."Б".x=16' '."среда"."опубликовано".x=16' \
    'del(."адрес",."среда")' 'del(."выход")|del(."среда"."чтение")'; do
    jq -c "$change" <<< "$sample" | step "$here/активация.json" |
        jq -e '.=={"активен":false}' >/dev/null || { echo "Ошибка допуска $change" >&2; exit 1; }
done
[[ $(send x '{}') == '{"активен":false}' ]] || exit 1
for value in 0 false 137 283; do
    send x "{\"x\":{\"значение\":$value},\"лишнее\":42}" |
        jq -e --argjson v "$value" '.=={"активен":true,"вход":$v}' >/dev/null
done
# Внешний цикл передаёт достигнутое значение как цель следующего запуска.
rounds() {
    local goal=$1 ready=$2 first next last i
    for i in 1 2; do
        first=$(step "$order" <<< "{\"цель\":$goal,\"готовность\":\"$ready\",\"значение\":1,\"шаг\":\"начало\"}") || return 1
        next=$(send шаг "{\"шаг\":{\"значение\":$first}}" | jq -ce '."вход"|select(."значение"==2)') || return 1
        last=$(step "$order" <<< "$next") || return 1
        jq -cn --argjson a "$first" --argjson b "$last" '[$a."шаг"+$b."шаг" ,$b."значение"]' || return 1
        if [[ $i == 1 ]]; then
            goal=$(send итог "{\"итог\":{\"значение\":$last}}" | jq -ce '."вход"."значение"') || return 1
        fi
    done
}
for goal in 3 4; do
    for ready in АБ БА; do
        trace=$(rounds "$goal" "$ready")
        replay=$(rounds "$goal" "$ready")
        [[ $trace == "$replay" ]] || exit 1
        jq -se --argjson goal "$goal" '
            (if $goal==3 then ["БА",3] else ["АБ",4] end) as $round |
            .==[$round,$round]' <<< "$trace" >/dev/null
    done
done
# Зафиксированный граф слияния можно воспроизвести без Git.
merge=9cd77060ab6aaf45e71d8983fbf3072af59e6102
parents='["bbf72cdc825275f8e07381bbd417a47cdf099384","5d49e70b47763bfbef50ebf6dd363e8958622353"]'
if [[ ${2:-} == --git ]]; then
    root=$(cd "$here/../../.." && pwd -P)
    actual=$(git -C "$root" show -s --format=%P "$merge")
    [[ $(git -C "$root" merge-base "$merge^1" "$merge^2") == 3897c39ca0cc73e70702226128c4290839b2b5a3 ]] || exit 1
    jq -en --arg p "$actual" --argjson expected "$parents" '($p|split(" "))==$expected' >/dev/null
    parents=$(jq -cn --arg p "$actual" '$p|split(" ")')
fi
record=$(jq -cn --arg id "$merge" --argjson p "$parents" '{"адрес":$id,"прочитано":$p}')
for branch in А Б; do
    send "$branch" "{\"А\":{\"значение\":$record},\"Б\":{\"значение\":$record}}" |
        jq -e --argjson r "$record" '."активен" and ."вход"==$r' >/dev/null
done
echo 'FUMA: выбор выхода, два порядка вкладов, два получателя слияния'

# Одна ревизия Git образует доступное только для чтения сечение памяти.
snapshot=$(jq -cn --argjson r "$record" '
    $r."адрес" as $m | $r."прочитано" as $p |
    {"читатель":"агент","область":"Git","ревизия":$m,"корни":{"слияние":$m},
     "узлы":{($m):{"значение":$r,"связи":{"А":$p[0],"Б":$p[1]}},
       ($p[0]):{"значение":$p[0],"связи":{}},($p[1]):{"значение":$p[1],"связи":{}}}}')
navigate() {
    jq -cn --argjson s "$snapshot" --arg pos "$1" --arg op "$2" --arg name "$3" --arg rev "${4:-$merge}" '
      {"снимок":$s,"позиция":$pos,"запрос":{"операция":$op,"имя":$name},
       "допуск":{"читатель":"агент","область":"Git","ревизия":$rev}}' | step "$navigation"
}
start=$(navigate '' перейти слияние | jq -er '."позиция"')
[[ $start == "$merge" ]] || exit 1
navigate "$start" перейти А старая | jq -e '.=={"пробел":"другая-ревизия"}' >/dev/null
for index in 0 1; do
    branch=$(jq -nr --argjson i "$index" '["А","Б"][$i]')
    parent=$(navigate "$start" перейти "$branch" | jq -er '."позиция"')
    observation=$(navigate "$parent" читать '')
    payload=$(jq -cn --arg key "$branch" --argjson o "$observation" '{($key):$o}')
    for right in чтение запись; do
        packet "$branch" "$payload" | jq -c --arg right "$right" 'del(."среда"[$right])' |
            step "$here/активация.json" | jq -e '.=={"активен":false}' >/dev/null
    done
    send "$branch" "$payload" |
        jq -e --argjson p "$parents" --argjson i "$index" '."активен" and ."вход"==$p[$i]' >/dev/null
done
echo 'FUMA: навигация Git и активация по обоим родителям'
