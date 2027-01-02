#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../../.." && pwd -P)
kernel_dir="$here"
previous_kernel=${FUMA_PREVIOUS_GRAPH_HEADER:-}
if [[ -n "$previous_kernel" && "$previous_kernel" != /* ]]; then
    echo "Укажите абсолютный путь к прежнему ядру" >&2
    exit 2
fi
vz=${FUMA_VZ:-"$root/.fum-sdk/голая-машина-arm64/vz"}
llvm=${FUMA_LLVM:-/opt/homebrew/opt/llvm/bin}
link=("${FUMA_LLD:-$llvm/ld.lld}")
if [[ ${link[0]##*/} == lld ]]; then link+=(-flavor gnu); fi
d=$(mktemp -d "$root/.build/stream-vz.XXXXXXXX")
readonly d
trap 'rm -rf -- "$d"' EXIT
cd "$d"
profile=(-DFUMA_VZ_STREAM)
source "$here/граф-vz.sh.inc"
if [[ ${1-} == --пакет-графов || ${1-} == --создание || ${1-} == --допуск || ${1-} == --связи || ${1-} == --состав || ${1-} == --просмотр-правки ]]; then
    if [[ -z ${FUMA_LLD:-} && ! -x ${link[0]} ]]; then
        link=("${ANDROID_HOME:-$HOME/Library/Android/sdk}/build-tools/36.0.0/lld" -flavor gnu)
    fi
    profile=()
    prepare_graph() {
        local name=$1
        (cd "$root" && "${FUMA_CONSTRUCTOR:-.build/debug/fum-konstruktor}" допустить-снимок -) < "$2" > plan.json || return $?
        jq -es -L "$root/fuma" --arg name "$name" '
            include "вызовы";
            if length==1 then .[0]|create_source_after_input_check($name) else error("Нужен один план") end
        ' plan.json > created.fuma || {
            status=$?
            # Передаём снимок плана интерпретатору FUMA. Сохраняем исходный отказ.
            probe=${FUMA_MESH_PROBE:-"$root/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
            if [[ -x "$probe" ]] && diagnosis=$(
                {
                    # При отказе выпуска самого диагностического графа не вызываем диагностику рекурсивно.
                    (cd "$root" && FUMA_MESH_PROBE=/dev/null .build/debug/fum-konstruktor развернуть-исходник fuma/packages/конструктор/проект-из-плана.fuma) > project.fuma &&
                    (cd "$root" && .build/debug/fum-konstruktor развернуть-исходник fuma/packages/конструктор/адресный-отказ.fuma --без-вм) > diagnosis.fuma &&
                    jq -ces --arg name "$name" 'select(length==1) | {"имя":$name,"план":.[0]}' plan.json |
                        "$probe" исполнить --определение project.fuma --вход текст |
                        jq -ce '."результат"."значение" | fromjson | .[0]' |
                        "$probe" исполнить --определение diagnosis.fuma --вход текст |
                        jq -ce '."результат"."значение" | fromjson | .[]'
                } 2>/dev/null
            ); then
                printf '%s\n' "$diagnosis" >&2
            fi
            exit "$status"
        }
        jq -e '.cases' plan.json > cases.json
    }
    read_checked_graph() {
        local program cases
        IFS= read -r -d '' program && [[ -n $program ]] || exit 2
        IFS= read -r -d '' cases && [[ -n $cases ]] || exit 2
        printf '%s' "$program" > created.fuma
        printf '%s' "$cases" > cases.json
    }
    if [[ $1 == --пакет-графов ]]; then
        shift
        if [[ ${1-} == --validate ]]; then
            shift
            [[ $# -gt 0 ]] || exit 2
            for plan in "$@"; do
                IFS= read -r -d '' name && [[ -n $name ]] || exit 2
                prepare_graph "$name" "$plan" </dev/null
                cat created.fuma
                printf '\0'
            done
            exit
        fi
        checked=0
        if [[ ${1-} == --checked ]]; then
            shift
            checked=1
        fi
        named=0
        if [[ $checked == 0 && ${1-} == --имена ]]; then
            shift
            named=1
            names=()
            for plan in "$@"; do
                IFS= read -r -d '' name && [[ -n $name ]] || exit 2
                names+=("$name")
            done
        fi
        [[ $# -gt 0 ]] || exit 2
        if [[ $checked == 0 ]]; then cat > suite.c; fi
        suite_objects=()
        for plan in "$@"; do
            if [[ $checked == 1 ]]; then
                read_checked_graph
            else
                if [[ $named == 1 ]]; then
                    name=${names[${#suite_objects[@]}]}
                else
                    name=${plan##*/}
                    name=${name%.fuma}
                fi
                prepare_graph "$name" "$plan"
                cat created.fuma
                printf '\0'
            fi
            emit_check_graph created.fuma cases.json created </dev/null
            symbol="suite_${#suite_objects[@]}"
            profile=("-Dfuma_check_graph=$symbol")
            compile_graph </dev/null
            mv graph.o "$symbol.o"
            suite_objects+=("$symbol.o")
        done
        if [[ $checked == 1 ]]; then cat > suite.c; fi
        profile=()
        mv suite.c graph.c
        run_guest_check suite fuma_check_graph >&2
        exit
    fi
    if [[ $1 == --создание ]]; then
        if [[ $# == 2 && $2 == --checked ]]; then
            set -- "$1" "$2" --role
        else
            [[ $# -ge 2 && $2 == /* && -f $2 ]] || exit 2
            [[ $# == 2 || ( $# == 3 && $3 == --role ) ]] || exit 2
            IFS= read -r name && [[ -n $name ]] || exit 2
        fi
        if [[ $# == 3 ]]; then
            IFS= read -r role || exit 2
            case "$role" in
                --общий) set -- "$1" "$2" ;;
                --свёртка|--место-свёртки|--корень-экстремума) set -- "$1" "$2" "$role" ;;
                *) exit 2 ;;
            esac
        fi
        if [[ $2 == --checked ]]; then
            read_checked_graph
            if IFS= read -r -n 1 extra; then exit 2; fi
            check_graph created.fuma cases.json created "${@:3}" >&2
            exit
        fi
        prepare_graph "$name" "$2"
        check_graph created.fuma cases.json created "${@:3}" >&2
        cat created.fuma
        exit
    fi
    if [[ $1 == --состав || $1 == --просмотр-правки ]]; then
        [[ $# == 4 && $2 == /* && -f $2 && $3 == /* && -f $3 && $4 == /* && -f $4 ]] || exit 2
        (cd "$root" && "${FUMA_CONSTRUCTOR:-.build/debug/fum-konstruktor}" передать-режим-и-план -) < "$3" > snapshot || exit $?
        { IFS= read -r kind; cat > plan.json; } < snapshot
        case "$kind" in
            шаги) [[ $1 == --просмотр-правки ]] || { echo "Нужен один составной план" >&2; exit 1; } ;;
            контракт|вывод) ;;
            *) exit 1 ;;
        esac
        cp "$4" source.fuma
        if [[ $1 == --просмотр-правки ]]; then
            cmp -s source.fuma "$2" || { echo "Сменился исходный текст" >&2; exit 1; }
        fi
        jq -Rjse -L "$root/fuma" --slurpfile p plan.json '
            include "вызовы";
            if ($p|length)!=1 then error("Нужна одна программа")
            else constructor_source_after_input_check(.;$p[0]) end
        ' source.fuma > compound.fuma
        if [[ $1 == --состав ]]; then
            cmp -s compound.fuma "$2" || { echo "Кандидат отличается от результата плана" >&2; exit 1; }
        fi
        if [[ $kind != шаги ]]; then
            jq -e '.cases' plan.json > cases.json
            check_graph compound.fuma cases.json compound > verdict
            printf 'PASS compound\n' | cmp -s - verdict || exit 1
        fi
        if [[ $1 == --состав ]]; then cat verdict; else cat compound.fuma; fi
        exit
    fi
    [[ $# == 2 && $2 == /* && -f $2 ]] || exit 2
    if [[ $1 == --связи ]]; then
        jq -es 'if length==1 and (.[0]|length)>0 then
            .[0] | map({"вход":.,"ожидание":1})
            else error("Нет связей") end' > admission.json
    else
        jq -es 'if length==1 and (.[0]|length)==3 then
            [{"вход":.[0],"ожидание":(if .[0][0]==1 then 1 else 2 end)}]
            else error("Нужен один запрос допуска") end' > admission.json
    fi
    cp "$2" admission.fuma
    jq -es -L "$root/fuma" --slurpfile batch admission.json '
        include "вызовы";
        if length!=1 then error("Нужен один граф допуска")
        else .[0] | check_admission($batch[0]) | true end
    ' admission.fuma >/dev/null
    check_graph admission.fuma admission.json admission
    exit
fi
jq '.[5:6]' "$here/перелистнуть.json" > save.json
jq '.[6:7]' "$here/перелистнуть.json" > resume.json
if [[ ${1-} == --образ-http ]]; then
    [[ $# == 1 && ! -t 1 ]] || exit 2
    build_http >&2
    cat "$d/http.Image"
    exit
fi
if [[ ${1-} == --ответ-http || ${1-} == --запрос-http ]]; then
    if [[ $1 == --запрос-http ]]; then
        [[ $# == 3 ]] || exit 2
    else
        [[ $# == 1 || ( $# == 2 && $2 == --наблюдение ) ]] || exit 2
        shift
    fi
    build_http
    node "$root/fuma/packages/браузер/канал-ответа.mjs" "$vz" "$d/http.Image" "$@"
    exit
fi
if [[ $# == 0 || $1 == --сверить-заголовки || $1 == --граница-ячеек ]]; then
    FUMA_MESH_PROBE=${FUMA_MESH_PROBE:-"$root/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
    [[ -x "$FUMA_MESH_PROBE" && -f "$FUMA_MESH_PROBE" ]] || { echo 'Нужна сборка FUMStructuringOperatorMemoryProbe' >&2; exit 2; }
fi
if [[ $# == 0 || $1 == --сверить-заголовки ]]; then
    (
        check_header() {
            local src="fuma/packages/типизация/$1.fuma"
            (cd "$root" && "${FUMA_CONSTRUCTOR:-.build/debug/fum-konstruktor}" развернуть-исходник "$src" --без-вм) > header.fuma
            printf '%s' "$2" | "$FUMA_MESH_PROBE" исполнить --определение header.fuma --вход текст > header.result
            { printf '['; plutil -extract результат.значение raw -o - header.result; printf ']'; } |
                plutil -extract 0 raw -n -o - - | cmp - "$here/$3.h"
            echo "PASS header-$3"
        }
        check_header выпустить-обход-ячеек '"input"' обход-входа
        check_header выпустить-обход-ячеек '"json"' обход-ячеек
        check_header выпустить-сравнение-ячеек '[1,2]' сравнение-ячеек
        check_header выпустить-чтение-контейнеров '[1,2]' контейнеры-json
    )
    if [[ $# != 0 ]]; then exit 0; fi
fi
if [[ $# == 0 || $1 == --граница-ячеек ]]; then
    (
        expand_limit() {
            (cd "$root" && "${FUMA_CONSTRUCTOR:-.build/debug/fum-konstruktor}" развернуть-исходник "fuma/packages/типизация/$1.fuma" --без-вм)
        }
        expand_limit чтение-вложенного-определения > size.fuma
        limit_cases() {
            expand_limit "$1" > limits.fuma
            printf '[[1,2,3,4,5,6,7,8,9,10,11,12,13],%s]' "$2" |
                "$FUMA_MESH_PROBE" исполнить --определение limits.fuma --вход текст |
                plutil -extract результат.значение raw -o - - > limits.json
            plutil -extract полный json -o exact.json limits.json
            plutil -extract меньший json -o short.json limits.json
            plutil -extract полный raw -expect array -o - limits.json | cmp - <(printf '%s\n' "$3")
        }
        host_bytes() {
            plutil -extract "$2.ожидание" raw -expect integer -o expected.bytes "$1"
            plutil -extract "$2.входJSON" raw -expect string -n -o - "$1" |
                "$FUMA_MESH_PROBE" исполнить --определение size.fuma --вход текст |
                plutil -extract результат.значение raw -n -o - - | cmp - expected.bytes
        }
        limit_cases граница-ячеек-чтения 16391 4
        for row in 0 1 2 3; do host_bytes exact.json "$row"; done
        echo 'PASS translator-raw-host'
        # Объект добавляет две ячейки к 8192 связям массива.
        (profile=(-DFUMA_GRAPH_CELL_LIMIT=8194); check_graph size.fuma exact.json translator-raw-exact)
        (profile=(-DFUMA_GRAPH_CELL_LIMIT=8193); check_graph size.fuma short.json translator-raw-short)
        limit_cases граница-полей-чтения 49147 3
        for row in 0 1 2; do host_bytes exact.json "$row"; done
        plutil -extract ключи json -o fields.json limits.json
        plutil -extract 0.входJSON raw -expect string -n -o duplicate.input fields.json
        status=0
        "$FUMA_MESH_PROBE" исполнить --определение size.fuma --вход текст < duplicate.input > duplicate.out 2> duplicate.err || status=$?
        [[ $status == 1 && ! -s duplicate.out ]] || exit 1
        plutil -extract 0.отказ raw -expect string -o expected.code fields.json
        plutil -extract код raw -expect string -n -o - duplicate.err | cmp - expected.code
        for row in 1 2; do host_bytes fields.json "$row"; done
        echo 'PASS translator-fields-host'
        (profile=(-DFUMA_GRAPH_CELL_LIMIT=16384); check_graph size.fuma exact.json translator-fields-exact)
        (profile=(-DFUMA_GRAPH_CELL_LIMIT=16383); check_graph size.fuma short.json translator-fields-short)
        (profile=(-DFUMA_GRAPH_CELL_LIMIT=16386); check_graph size.fuma fields.json translator-fields-keys)
    )
    if [[ $# != 0 ]]; then exit 0; fi
fi
graph() {
    node "$here/выпустить-граф-json-a64.mjs" "${3:-$gesture}" "$1.json" "$2" > graph.c || return 1
    compile_graph
}
run() {
    local image=$1 disk=$2
    shift 2
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/$image.Image" "$d/$disk.raw" "$@" |
        cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
    echo "PASS $image $disk"
}
check_readonly() {
    cp "$1.raw" before.raw
    run "$2" "$1"
    cmp before.raw "$1.raw"
}
reference_page() {
    node -e 'const b=Buffer.alloc(4096); JSON.parse(process.argv[1]).forEach((v,i)=>b.writeBigInt64LE(BigInt(v),8*i)); process.stdout.write(b)' "$1"
}
contributions="$root/fuma/packages/источники-состояния/два-вклада"
archive=archive
check_route_stream() (
    local profile=()
    local src="$root/fuma/packages/внимание/наблюдать-маршрут.fuma"
    # Разворачиваем девять вызовов одного определения. Между ними нет обмена с хостом.
    jq '
      . as $op |
      ."идентификатор"="обойти-маршрут" |
      ."определения"=[{"идентификатор":$op."идентификатор","версия":$op."версия",
        "вход":"массив","выход":"массив","граф":$op."шаги"[0]."аргументы"."граф"}] |
      ."шаги"[0]."аргументы"."граф" |= (
        ."переменные"=[] |
        ."результат"=(reduce range(9) as $i (["путь",["переменная","вход"],1];
          ["вызвать",("шаг-"+($i|tostring)),$op."идентификатор",$op."версия",
            ["массив",["путь",["переменная","вход"],0,$i],.]])))' "$src" > route.fuma
    # Независимый эталон перебирает момент смены позиции.
    jq -n '
      def state($w;$a;$b):
        if any(range(10); . as $i |
          ($w[:$i]|index($a))==null and ($w[$i:]|index($b))==null)
        then (if ($w|index($a))==null then 0 else 1 end) else 2 end;
      [2,3,4,1,2,0,3,4,2] as $r |
      [($r,($r|reverse),[0,0,0,0,0,0,0,0,0]) as $w |
        (true,false) as $full |
        [range(5) as $a|range(5) as $b|select($full or ([$a,$b]!=[0,1] and [$a,$b]!=[1,0]))|[$a,$b,0]] as $rows |
        {"вход":[$w,$rows],"ожидание":($rows|map(.[2]=state($w;.[0];.[1])))}]' > routes.json
    jq -e 'length==6 and ([.[]|."ожидание"|map(select(.[2]!=2))|length]==[1,0,1,0,24,22])' routes.json >/dev/null
    check_graph route.fuma routes.json route-stream
)
if [[ ${1-} == --маршрут-внимания ]]; then
    [[ $# == 1 ]] || exit 2
    check_route_stream
    exit
fi
publish_snapshot() {
    local target="$2/$3" stage
    if [[ ! -e $target && ! -L $target ]]; then
        stage=$(mktemp "$2/.pending.XXXXXXXX")
        cat "$1" > "$stage"
        ln "$stage" "$target"
        unlink "$stage"
    fi
    [[ -f $target && ! -L $target ]] || return 2
    cmp "$1" "$target"
}
bind_choice() {
    local digest key
    jq -cSe -s 'if length==1 then .[0] else error("Нужен один граф") end' "$1" > choice.json
    key=$(shasum -a 256 < choice.json)
    key=${key%% *}
    digest=$(printf %s "$key" | node -e '
      const b=Buffer.from(require("fs").readFileSync(0,"utf8").split(" ")[0],"hex")
      if(b.length!==32) process.exit(1)
      console.log(JSON.stringify(Array.from({length:8},(_,i)=>b.readUInt32BE(i*4))))')
    case $2 in
        page)
            # Публикуем целый неизменяемый снимок до подготовки сеанса.
            publish_snapshot choice.json "$archive" "$key"
            jq -c --argjson session true -f "$contributions/ожидать-ответ.jq" choice.json |
                jq -c --argjson history true --argjson mirror true --argjson digest "$digest" -f "$contributions/страница-сеанса.jq" ;;
        receipt)
            jq -cn --argjson revision "$(jq -e '."шаги"[0]."аргументы"."граф"."переменные"[] | select(."имя"=="версияВыбора")."значение"' choice.json)" \
                --argjson digest "$digest" -f "$contributions/подтверждение-сеанса.jq" ;;
        replay|advance)
            jq -cn --argjson adjacent true --argjson advance "$([[ $2 == advance ]] && echo true || echo false)" \
                --slurpfile replay choice.json --argjson digest "$digest" -f "$contributions/подтверждение-сеанса.jq" ;;
        *) return 2 ;;
    esac
}
build_lookup() {
    jq -cn --argjson lookup true -f "$contributions/подтверждение-сеанса.jq" > lookup.fuma
    printf '{"длина":80,"длинаСобытия":8,"команда":[%s,%s]}\n' "$1" "$2" > lookup.json
    graph lookup --согласовать-страницы lookup.fuma
    build lookup -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_SINGLE_STEP
}
lookup_address() {
    dd if=confirmed.raw of=lookup.raw bs=4096 count=1 2>/dev/null
    reference_page '[0]' >> lookup.raw
    run lookup lookup --запись
    address=$(node -e '
      const b=require("fs").readFileSync("lookup.raw")
      const h=Buffer.alloc(32)
      for(let i=0;i<8;i++) h.writeUInt32BE(Number(b.readBigUInt64LE(4096+8*i)),4*i)
      console.log(h.toString("hex"))')
}
restore_choice() {
    local file="$archive/$address" actual
    [[ -f $file && ! -L $file ]] || { echo 'Нет определения графа' >&2; return 1; }
    cp "$file" restored.fuma || return 1
    actual=$(shasum -a 256 < restored.fuma) || return 1
    [[ ${actual%% *} == "$address" ]] || { echo 'Изменено определение графа' >&2; return 1; }
}
apply_session() {
    printf '{"длина":80,"длинаСобытия":83,"команда":[%s,%s]}\n' "$1" "$2" > durable.json
    graph durable --согласовать-страницы durable.fuma
    build durable -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_SINGLE_STEP
    run durable durable --запись
}
acceptance_record() {
    printf 'FUMA1 %s %s %s %s %s %s\n' "$1" "$2" "$3" "$4" "$5" "$6"
}
read_acceptance() {
    local marker epoch rank parent extra
    [[ -f $decision && ! -L $decision ]] || { echo 'Нет принятого продолжения' >&2; return 1; }
    cp "$decision" accepted.record
    if ! read -r marker epoch rank parent event_epoch event_code expected extra < accepted.record ||
       [[ $marker != FUMA1 || ! $epoch =~ ^[1-9][0-9]{0,4}$ || $epoch -gt 65535 ||
          ! $rank =~ ^[1-9]$ || $parent != "$3" ||
          $event_epoch != "$epoch" || ! $event_code =~ ^([1-9]|10)$ || ! $expected =~ ^[0-9a-f]{64}$ ]] ||
       ! acceptance_record "$epoch" "$rank" "$parent" "$event_epoch" "$event_code" "$expected" | cmp -s - accepted.record; then
        echo 'Повреждена запись принятия' >&2
        return 1
    fi
    [[ $epoch == "$1" && $rank == "$2" ]] || { echo 'Не совпадает сеанс или ранг' >&2; return 1; }
}
advance_session() {
    bind_choice restored.fuma page > durable.fuma
    apply_session "$event_epoch" "$event_code" > event.log
    bind_choice restored.fuma advance > durable.fuma
    apply_session "$1" "$2" > advance.log
    session=$(shasum -a 256 < durable.raw)
    session=${session%% *}
}
verify_child() {
    [[ $session == "$expected" ]] || { echo 'Получен другой снимок' >&2; exit 1; }
    [[ -f $sessions/$session && ! -L $sessions/$session ]] &&
        cmp -s durable.raw "$sessions/$session" ||
        { echo 'Нет точной копии продолжения' >&2; exit 1; }
}
external_root() {
    local path
    [[ $1 == /* && -d $1 ]] || return 2
    path=$(cd "$1" && pwd -P) || return 2
    [[ $path != / ]] || return 2
    while [[ $path != / ]]; do
        [[ ! -e "$path/.git" && ! -L "$path/.git" ]] || return 2
        path=$(dirname "$path")
    done
    (cd "$1" && pwd -P)
}
separate_roots() {
    local path=$1
    while [[ $path != / ]]; do
        [[ ! $path -ef $2 ]] || { echo 'Каталоги памяти и границы пересекаются' >&2; return 2; }
        path=$(dirname "$path")
    done
}
boundary_record() {
    printf 'FUMA2 %s %s %s %s %s %s\n' "$1" "$2" "$3" "$4" "$5" "$6"
}
resolve_witness() {
    witness=$(external_root "${FUM_WITNESS_ROOT:-}")
    separate_roots "$witness" "$memory"
    separate_roots "$memory" "$witness"
}
load_boundary() {
    local marker epoch rank start extra witness
    resolve_witness
    boundary="$witness/$4"
    if [[ ! -e $boundary && ! -L $boundary ]]; then
        [[ $1 == --закрепить-цепочку ]] || { echo 'Нет границы истории' >&2; exit 1; }
        return 0
    fi
    [[ -f $boundary && ! -L $boundary ]] || exit 2
    cp "$boundary" boundary.record
    if ! read -r marker epoch rank start pinned end_key chain_key extra < boundary.record ||
       [[ $marker != FUMA2 || $epoch != "$2" || $rank != "$3" || $start != "$4" ||
          ! $pinned =~ ^[1-9]$ || $pinned -le $rank || ! $end_key =~ ^[0-9a-f]{64}$ ||
          ! $chain_key =~ ^[0-9a-f]{64}$ ]] ||
       ! boundary_record "$epoch" "$rank" "$start" "$pinned" "$end_key" "$chain_key" | cmp -s - boundary.record; then
        echo 'Повреждена граница истории' >&2
        exit 1
    fi
    if [[ $1 == --проверить-границу ]]; then
        limit=$pinned
        target=$end_key
    elif (( limit < pinned )); then
        echo 'Нельзя отступить за принятую границу' >&2
        exit 1
    fi
}
save_boundary() {
    local stage
    stage=$(mktemp "${boundary%/*}/.boundary.XXXXXXXX")
    boundary_record "$1" "$2" "$3" "$limit" "$session" "$digest_chain" > "$stage"
    if (( pinned == 0 )); then
        ln "$stage" "$boundary"
        unlink "$stage"
    else
        cmp boundary.record "$boundary"
        mv "$stage" "$boundary"
    fi
}
verify_chain() {
    local epoch=$1 rank=$2 limit=$3 target=$4 decision
    : > chain.record
    while (( rank < limit )); do
        decision="$accepted/$session"
        read_acceptance "$epoch" "$rank" "$session"
        advance_session "$epoch" "$rank"
        verify_child
        rank=$((rank+1))
        cat accepted.record >> chain.record
        if (( rank == pinned || rank == limit )); then
            digest_chain=$(shasum -a 256 < chain.record)
            digest_chain=${digest_chain%% *}
            if (( rank == pinned )) && [[ $session != "$end_key" || $digest_chain != "$chain_key" ]]; then
                echo 'Изменена закреплённая история' >&2
                exit 1
            fi
        fi
    done
    [[ $session == "$target" ]] || { echo 'Конечный снимок не совпадает' >&2; exit 1; }
    [[ ! -e $accepted/$session && ! -L $accepted/$session ]] ||
        { echo 'Есть запись за ожидаемой границей' >&2; exit 1; }
}
prepare_snapshot() {
    printf '{"длина":%s,"длинаСобытия":%s}\n' "$2" "$3" > pending.json
    graph pending --применить-событие "$1"
    build pending -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 "${@:4}"
    build reject_pending -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 -DFUMA_GRAPH_REJECTION=1
}
combine_support() {
    jq -sc -f "$contributions/сеанс-оснований.jq" support.fuma pending.fuma > combined.fuma
}
apply_support_page() {
    reference_page "[$1]" > message.raw
    cat state.raw message.raw > pending.raw
    run pending pending --запись > run.log
    dd if=pending.raw of=returned.raw bs=4096 skip=1 2>/dev/null
    if ! cmp -s message.raw returned.raw; then
        reference_page "[-1,${1#*,}]" > rejection.raw
        cat state.raw rejection.raw | cmp - pending.raw
        echo 'FUMA: отказ графа, состояние сохранено без изменений' >&2
        exit 3
    fi
}
support_record() {
    local sum
    sum=$(printf '%s %s %s %s\n' "$support_format" "$1" "$2" "$3" | shasum -a 256)
    printf '%s %s %s %s %s\n' "$support_format" "$1" "$2" "$3" "${sum%% *}"
}
replace_selection() {
    local stage
    cmp -s previous.record "$1" || exit 2
    stage=$(mktemp "${1%/*}/.selected.XXXXXXXX")
    cat selected.record > "$stage"
    mv "$stage" "$1"
}
if [[ ${1:-} == --сохранить-основания || ${1:-} == --продолжить-основания ||
      ${1:-} == --начать-основания || ${1:-} == --актуальные-основания ||
      ${1:-} == --принять-основания || ${1:-} == --завершить-принятие-оснований ]]; then
    umask 077
    [[ ${2:-} =~ ^[1-9][0-9]{0,4}$ && $2 -le 65535 ]] || exit 2
    memory=$(external_root "${FUM_MEMORY_ROOT:-}")
    archive="$memory/FUMOS/support"
    for dir in "$memory/FUMOS" "$archive"; do
        [[ ! -L $dir ]] || exit 2
        if [[ $1 == --сохранить-основания && ! -e $dir ]]; then mkdir "$dir"; fi
        [[ -d $dir && ! -e $dir/.git && ! -L $dir/.git ]] || exit 2
    done
    mode=$1
    selection="$archive/session-$2"
    support_format=FUMA3
    if [[ ${FUM_WITNESS_ROOT+x} && $mode != --сохранить-основания && $mode != --продолжить-основания ]]; then
        resolve_witness
        witness_file="$witness/support-$2"
        support_format=FUMA4
    fi
    case $mode in
        --начать-основания)
            [[ $# == 3 && ! -e $selection && ! -L $selection ]] || exit 2
            if [[ $support_format == FUMA4 ]]; then
                [[ ! -e $witness_file && ! -L $witness_file ]] || exit 2
            fi
            revision=0 ;;
        --актуальные-основания|--принять-основания|--завершить-принятие-оснований)
            [[ -f $selection && ! -L $selection ]] || exit 2
            cp "$selection" previous.record
            read -r mark epoch revision current checksum < previous.record || exit 2
            [[ $epoch == "$2" && $revision =~ ^(0|[1-9][0-9]{0,8})$ && $current =~ ^[0-9a-f]{64}$ ]] || exit 2
            support_record "$2" "$revision" "$current" | cmp -s - previous.record || exit 2
            if [[ $mode == --завершить-принятие-оснований ]]; then
                [[ $support_format == FUMA4 && $# == 9 && -f $witness_file && ! -L $witness_file ]] || exit 2
                support_record "$2" "$((revision + 1))" "$5" | cmp -s - "$witness_file" || exit 2
            elif [[ $support_format == FUMA4 ]]; then
                [[ -f $witness_file && ! -L $witness_file ]] || exit 2
                cmp -s previous.record "$witness_file" || exit 2
            fi
            if [[ $mode == --актуальные-основания ]]; then
                [[ $# == 2 ]] || exit 2
                set -- "$mode" "$2" "$current"
            else
                [[ $# == 9 && $3 == "$revision" && $4 == "$current" && $revision -lt 999999999 &&
                   $5 =~ ^[0-9a-f]{64}$ && $5 != "$current" ]] || exit 2
                candidate=$5
                set -- --продолжить-основания "$2" "$current" "$6" "$7" "$8" "$9"
            fi ;;
    esac
    jq -s -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать,решить}.fuma > resume.fuma
    jq --argjson session true -f "$contributions/ожидать-ответ.jq" resume.fuma > pending.fuma
    jq -s -f "$contributions/версии-оснований.jq" "$contributions"/{основания,версия-условия}.fuma > support.fuma
    combine_support
    shasum -a 256 < combined.fuma | cut -c1-64 | tr -d '\n' > fingerprint
    if [[ $1 == --сохранить-основания ]]; then
        [[ $# == 3 && $3 == /* && -f $3 && ! -L $3 ]] || exit 2
        cp "$3" state.raw
    else
        [[ ${3:-} =~ ^[0-9a-f]{64}$ ]] || exit 2
        if [[ $1 == --продолжить-основания && $# != 7 ]]; then exit 2; fi
        for word in "${@:4}"; do
            [[ $word =~ ^(0|[1-9][0-9]{0,9})$ && $word -le 2147483648 ]] || exit 2
        done
        [[ -f $archive/$3 && ! -L $archive/$3 ]] || exit 2
        cp "$archive/$3" bundle
        digest=$(shasum -a 256 < bundle)
        [[ ${digest%% *} == "$3" ]] || exit 2
        head -c 64 bundle | cmp - fingerprint
        dd if=bundle of=state.raw bs=64 skip=1 2>/dev/null
    fi
    [[ $(wc -c < state.raw) -eq 4096 ]] || exit 2
    profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=2)
    prepare_snapshot combined.fuma 41 5 -DFUMA_VZ_REPORT_REJECTION
    apply_support_page "0,0,0,$2,0"
    cat state.raw message.raw | cmp - pending.raw
    if [[ $1 == --продолжить-основания ]]; then
        apply_support_page "$4,$5,$6,$2,$7"
        dd if=pending.raw of=state.raw bs=4096 count=1 2>/dev/null
    fi
    cat fingerprint state.raw > bundle
    digest=$(shasum -a 256 < bundle)
    key=${digest%% *}
    case $mode in
        --начать-основания)
            support_record "$2" "$revision" "$key" > selected.record
            if [[ $support_format == FUMA4 ]]; then
                publish_snapshot selected.record "$witness" "support-$2"
            fi
            publish_snapshot selected.record "$archive" "session-$2" ;;
        --принять-основания|--завершить-принятие-оснований)
            [[ $key == "$candidate" && -f $archive/$key && ! -L $archive/$key ]] || exit 2
            cmp -s bundle "$archive/$key" || exit 2
            revision=$((revision + 1))
            support_record "$2" "$revision" "$key" > selected.record
            if [[ $mode == --завершить-принятие-оснований ]]; then
                [[ -f $witness_file && ! -L $witness_file ]] || exit 2
                cmp -s selected.record "$witness_file" || exit 2
            elif [[ $support_format == FUMA4 ]]; then
                replace_selection "$witness_file"
            fi
            replace_selection "$selection" ;;
        --актуальные-основания) ;;
        *)
            publish_snapshot bundle "$archive" "$key"
            echo "$key"
            exit 0 ;;
    esac
    echo "$revision $key"
    exit 0
fi
if [[ $# -gt 0 ]]; then
    umask 077
    [[ ${2:-} =~ ^[1-9][0-9]{0,4}$ && $2 -le 65535 && ${3:-} =~ ^[1-9]$ ]] || exit 2
    memory=$(external_root "${FUM_MEMORY_ROOT:-}")
    pinned=0
    archive="$memory/FUMOS/graphs"
    sessions="$memory/FUMOS/sessions"
    for dir in "$memory/FUMOS" "$archive" "$sessions"; do
        [[ ! -L $dir ]] || exit 2
        if [[ $1 == --сохранить-сеанс && ! -e $dir ]]; then mkdir "$dir"; fi
        [[ -d $dir && ! -e $dir/.git ]] || exit 2
    done
    case $1 in
        --сохранить-сеанс)
            [[ $# == 5 && $4 == /* && $5 == /* && -f $4 && -f $5 ]] || exit 2
            cp "$4" confirmed.raw
            session=$(shasum -a 256 < confirmed.raw)
            session=${session%% *} ;;
        --повторить-сеанс|--продолжить-сеанс|--принять-продолжение|--повторить-принятое|--проверить-цепочку|--закрепить-цепочку|--проверить-границу)
            [[ ${4:-} =~ ^[0-9a-f]{64}$ ]] || exit 2
            accepted="$memory/FUMOS/accepted"
            decision="$accepted/$4"
            if [[ $1 == --проверить-цепочку || $1 == --закрепить-цепочку || $1 == --проверить-границу ]]; then
                if [[ $1 == --проверить-границу ]]; then
                    [[ $# == 4 ]] || exit 2
                else
                    [[ $# == 6 && $5 =~ ^[1-9]$ && $5 -gt $3 && $6 =~ ^[0-9a-f]{64}$ ]] || exit 2
                    limit=$5
                    target=$6
                fi
                [[ ! -L $accepted && ! -e $accepted/.git ]] || exit 2
                if [[ $1 != --проверить-цепочку ]]; then load_boundary "$@"; fi
            elif [[ $1 == --продолжить-сеанс || $1 == --принять-продолжение ]]; then
                if [[ $1 == --принять-продолжение ]]; then
                    [[ $# == 7 && $7 =~ ^[0-9a-f]{64}$ ]] || exit 2
                    expected=$7
                else
                    [[ $# == 6 ]] || exit 2
                fi
                [[ $5 =~ ^[1-9][0-9]{0,4}$ && $5 -le 65535 && $6 =~ ^([1-9]|10)$ ]] || exit 2
                event_epoch=$5
                event_code=$6
            else
                [[ $# == 4 ]] || exit 2
            fi
            if [[ $1 == --принять-продолжение || $1 == --повторить-принятое ]]; then
                [[ ! -L $accepted && ! -e $accepted/.git ]] || exit 2
                if [[ $1 == --повторить-принятое ]]; then
                    read_acceptance "$2" "$3" "$4"
                else
                    acceptance_record "$2" "$3" "$4" "$5" "$6" "$expected" > proposed.record
                    if [[ -e $decision || -L $decision ]]; then
                        [[ -f $decision && ! -L $decision ]] && cmp -s proposed.record "$decision" ||
                            { echo 'Уже принято другое продолжение' >&2; exit 1; }
                    fi
                fi
            fi
            [[ -f $sessions/$4 && ! -L $sessions/$4 ]] || exit 1
            cp "$sessions/$4" confirmed.raw
            session=$(shasum -a 256 < confirmed.raw)
            session=${session%% *}
            [[ $session == "$4" ]] || { echo 'Изменён снимок сеанса' >&2; exit 1; } ;;
        *) exit 2 ;;
    esac
    [[ $(wc -c < confirmed.raw) -eq 8192 ]] || exit 1
    profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=2)
    build_lookup "$2" "$3"
    lookup_address > lookup.log
    if [[ $1 == --сохранить-сеанс ]]; then
        bind_choice "$5" replay > durable.fuma
        actual=$(shasum -a 256 < choice.json)
        [[ ${actual%% *} == "$address" ]] || { echo 'Граф не соответствует сеансу' >&2; exit 1; }
    else
        restore_choice
        bind_choice restored.fuma replay > durable.fuma
    fi
    cp confirmed.raw durable.raw
    apply_session "$2" "$3" > replay.log
    if [[ $1 == --сохранить-сеанс ]]; then
        publish_snapshot choice.json "$archive" "$address"
        publish_snapshot confirmed.raw "$sessions" "$session"
    elif [[ $1 == --проверить-цепочку || $1 == --закрепить-цепочку || $1 == --проверить-границу ]]; then
        verify_chain "$2" "$3" "$limit" "$target"
        if [[ $1 == --закрепить-цепочку ]]; then save_boundary "$2" "$3" "$4"; fi
    elif [[ $1 != --повторить-сеанс ]]; then
        advance_session "$2" "$3"
        if [[ $1 == --продолжить-сеанс ]]; then
            publish_snapshot durable.raw "$sessions" "$session"
        else
            verify_child
            if [[ $1 == --принять-продолжение ]]; then
                if [[ ! -e $accepted ]]; then mkdir "$accepted"; fi
                publish_snapshot proposed.record "$accepted" "$4"
            fi
        fi
    fi
    echo "Сеанс $session граф $address"
    exit 0
fi
# Ошибка любого этапа должна дойти до вызывающего условия даже без errexit.
(
    profile=()
    (
        node() { [[ $fault != emit ]]; }
        compile_graph() { [[ $fault != compile ]]; }
        build() { [[ $fault != link ]]; }
        timeout() {
            case $fault in
                launch|damaged) printf FQR1 | dd of="$7" conv=notrunc 2>/dev/null ;;
            esac
            if [[ $fault == damaged ]]; then
                printf x | dd of="$7" bs=1 seek=4095 conv=notrunc 2>/dev/null
            fi
            printf 'FUMA:VZ:PSCI:OFF\n'
            [[ $fault != launch ]]
        }
        for fault in emit compile link launch missing damaged; do
            if check_graph "$root/fuma/packages/типизация/динамический-выход.fuma" "$root/fuma/packages/типизация/динамический-выход.проверки.json" probe; then exit 1; fi
        done
    )
    p="$root/fuma/packages"
    check_graph "$p/обратная-связь/исправить-адрес-журнала.fuma" "$p/обратная-связь/исправить-адрес-журнала.проверки.json" journal-address
    folds="$p/текстовый-буфер/бустрофедон.fuma"
    check_graph "$folds" "$here/бустрофедон.json" folds
    jq '.[14]."ожидание"[0][3]=8' "$here/бустрофедон.json" > wrong-fold.json
    if check_graph "$folds" wrong-fold.json wrong-fold 2>wrong-fold.err; then exit 1; fi
    grep -Fxq 'Ошибка графа wrong-fold, код 15' wrong-fold.err
    # Вложенные определения проверяются до запуска, типы значений — в госте.
    nested="$p/самопоставка-ядра-с-определениями/проверки/runtime"
    for i in 03 08; do
        jq -ns --slurpfile input "$nested/$i.вход.json" --slurpfile expected "$nested/$i.ожидание.json" '
            [$expected[0] as $e | {"вход":$input[0]} +
             (if ($e|type)=="object" then {"отказ":($e."код"|rtrimstr("-определения"))}
              else {"ожидание":$e} end)]' > "nested-$i.json"
        check_graph "$nested/$i.программа.json" "nested-$i.json" "nested-$i"
    done
    # В 09 тип известен до выпуска. Для произвольного JSON ответ проверяет гость.
    if node "$here/выпустить-граф-json-a64.mjs" "$nested/09.программа.json" nested-03.json > rejected.c 2> rejected.err; then exit 1; fi
    [[ ! -s rejected.c ]] && grep -Fxq 'Error: Неверный тип выхода определения ["первое",1]' rejected.err || exit 1
    check_graph "$p/типизация/динамический-выход.fuma" "$p/типизация/динамический-выход.проверки.json" nested-09-dynamic
    jq '."определения" |= reverse' "$nested/03.программа.json" > reversed.fuma
    check_graph reversed.fuma nested-03.json nested-reversed
    # По одному вызову на каждый вид, с одинаковым именем и разными версиями.
    jq '
        ["целое","строка","массив","объект","логическое","null","JSON"] as $types |
        ."определения" = [range(7) as $i | ."определения"[0] |
            ."версия" = ($i+1) | ."вход" = $types[$i] | ."выход" = $types[$i] |
            ."граф"."результат" = ["переменная","вход"]] |
        ."шаги"[0]."аргументы"."граф"."результат" =
            (["массив"] + [range(7) as $i | ["вызвать",("вид-"+($i|tostring)),"первое",$i+1,
                ["путь",["переменная","вход"],$i]]])' "$nested/03.программа.json" > typed.fuma
    jq -n '
        [7,"ё",[1],{"поле":0},false,null,{"а":[null]}] as $v |
        [{"вход":$v,"ожидание":$v},
         {"вход":($v|.[0]=true),"отказ":"тип-входа"},
         {"вход":($v|.[4]=0),"отказ":"тип-входа"},
         {"вход":($v|.[5]=false),"отказ":"тип-входа"}]' > typed.json
    check_graph typed.fuma typed.json nested-types
    for i in 04 05 06 07 10 13 14; do
        if node "$here/выпустить-граф-json-a64.mjs" "$nested/$i.программа.json" nested-03.json > rejected.c 2> rejected.err; then exit 1; fi
        [[ ! -s rejected.c ]] || exit 1
        # Конструктор может отвергнуть граф до выпуска. Сверяем код первой
        # диагностики, не принимая совпадение внутри пояснения или стека.
        expected_code=$(jq -er '."код"' "$nested/$i.ожидание.json")
        diagnostic=$(grep -m1 -E '^(Error: |ОшибкаИсполнения\(код: )' rejected.err) || { cat rejected.err >&2; exit 1; }
        case "$diagnostic" in
            "Error: $expected_code"|"Error: $expected_code: "*|"ОшибкаИсполнения(код: \"$expected_code\","*) ;;
            *) printf 'Пример %s, ожидался код %s, получено %s\n' "$i" "$expected_code" "$diagnostic" >&2; exit 1 ;;
        esac
    done
    for i in 11 12; do
        expected=0
        [[ $i != 11 ]] || expected=4
        jq -n --argjson value "$expected" --slurpfile input "$nested/$i.вход.json" \
            '[{"вход":$input[0],"ожидание":$value}]' > "nested-$i.json"
        check_graph "$nested/$i.программа.json" "nested-$i.json" "nested-default-$i"
        jq '."определения" |= reverse' "$nested/$i.программа.json" > reversed.fuma
        for graph in "$nested/$i.программа.json" reversed.fuma; do
            if node "$here/выпустить-граф-json-a64.mjs" "$graph" "nested-$i.json" \
                --пределы-самопоставки > rejected.c 2> rejected.err; then echo "Пропущен предел $i" >&2; exit 1; fi
            [[ ! -s rejected.c ]] || exit 1
            grep -Fxq "Error: $(jq -er '."код"' "$nested/$i.ожидание.json")" rejected.err
        done
    done
    jq '."определения" |= (.[0:3] + [.[3] + {"граф":.[4]."граф"}] | reverse)' "$nested/11.программа.json" > depth-four.fuma
    jq '."определения" |= .[:8]' "$nested/12.программа.json" > count-eight.fuma
    check_graph depth-four.fuma nested-11.json nested-depth-four --пределы-самопоставки
    check_graph count-eight.fuma nested-12.json nested-count-eight --пределы-самопоставки
    echo 'PASS nested-invalid'
    # Арифметика первой схемы на исходных графах каталога.
    arithmetic="$p/три-исполнителя"
    jq -er '.[]."граф"' "$arithmetic/ARM64/эталоны.json" | diff -u - <(cut -f1 "$arithmetic/ARM64/ответы-JSON.tsv")
    while IFS=$'\t' read -r name first second third <&3; do
        file="$arithmetic/ARM64/$name.json"
        if [[ $name == программа ]]; then file="$arithmetic/$name.json"; fi
        jq -n --arg a "$first" --arg b "$second" --arg c "$third" '
            def sample($inputRow;$answer): {"вход":$inputRow} +
                (if $answer=="деление-JSON" then {"отказ":$answer} else {"ожидание":($answer|tonumber)} end);
            [sample([12,3,1];$a),sample([2,3,4];$b),sample([7,0,2];$c)]' > arithmetic.json
        check_graph "$file" arithmetic.json "arithmetic-$name"
    done 3< "$arithmetic/ARM64/ответы-JSON.tsv"
    jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
        ."результат"=["разделить-точно",["путь",["переменная","вход"],0],["путь",["переменная","вход"],1]])' \
        "$arithmetic/программа.json" > exact.fuma
    cat > exact.json <<'JSON'
[
    {"вход":[-12,3],"ожидание":-4},
    {"вход":[null,2],"ожидание":null},
    {"вход":[null,0],"отказ":"деление-JSON"},
    {"вход":[-9223372036854775808,-1],"отказ":"деление-JSON"},
    {"вход":[-9223372036854775808,1],"ожидание":-9223372036854775808},
    {"вход":[-7,2],"отказ":"деление-JSON"},
    {"вход":[4,null],"отказ":"схема"}
]
JSON
    jq '."шаги"[0]."аргументы"."граф"."результат"=["обойти-множество-целых",["множество-целых",1],
        "модуль-целого-затем-целое@1",0,"x","s",["переменная","x"]]' exact.fuma > invalid-set.fuma
    if node "$here/выпустить-граф-json-a64.mjs" invalid-set.fuma exact.json > rejected.c 2> rejected.err; then exit 1; fi
    [[ ! -s rejected.c ]] && grep -Fxq 'Error: множество-тип' rejected.err || exit 1
    check_graph exact.fuma exact.json exact-division
    # Операции наблюдений на исходных примерах и границах формы.
    horizon_graphs=()
    run_horizon() {
        check_graph "$p/горизонты/$1.fuma" "$2" "$3"
        horizon_graphs+=("$1.fuma")
    }
    graph_cases_tsv() {
        # Сохраняем исходные цифры Int64 даже на сборках jq без десятичной арифметики.
        jq -Rsr --argjson count "$2" 'split("\n")|map(select(length>0)|split("\t")|
            if length==2 and all(.[]; fromjson|true) then "{\"вход\":"+.[0]+",\"ожидание\":"+.[1]+"}"
            else error("Ожидались две колонки JSON") end)|
            if length==$count then "["+join(",")+"]" else error("Изменилось число примеров") end' "$1"
    }
    tree_sources=()
    for tree_plan in 15-переход-обхода-дерева 2-порядок-преобразования-дерева 1-подстановка-снизу-вверх 7-согласование-литералов-и-формы 2-сохранность-дерева 1-явные-логические-листья 1-вывод-вложенной-замены 2-вывод-ветвей-листа 2-вывод-вариантов-дерева 8-порядок-свёртки-дерева 5-цели-вызовов; do
        tree_op="$p/обход-дерева/${tree_plan#*-}"
        jq -e --argjson count "${tree_plan%%-*}" '.cases | select(length == $count)' "$tree_op.fuma" > /dev/null
        tree_sources+=("fuma/packages/обход-дерева/${tree_plan#*-}.fuma")
    done
    (cd "$root" && .build/debug/fum-konstruktor проверить-пакет "${tree_sources[@]}")
    graph_cases_tsv "$p/обратная-связь/операция-страницы.tsv" 6 > page-operation.json
    check_graph "$p/обратная-связь/операция-страницы.fuma" page-operation.json page-operation
    jq -n '[range(2) as $changed | range(2) as $failed | range(2) as $main | range(2) as $enabled | range(2) as $installed |
        ([$changed,$failed]|max) as $build |
        {"вход":[$changed,$failed,$main,$enabled,$installed],"ожидание":[$failed,$build,$build*$main*$enabled*$installed]}] +
        [([], [0,1,1,1], [2,0,1,1,1], [1,0,1,1,false], [0,0,0,0,0,1]) | {"вход":.,"отказ":"диапазон-JSON"}]' > build-policy.json
    check_graph "$p/fiksaciya-git/сборка-редактора.json" build-policy.json build-policy
    jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] | ."результат"=["массив",
        (("побитовое-или","побитовое-исключающее-или") as $op |
         [$op,["путь",["переменная","вход"],0],["путь",["переменная","вход"],1]])])' \
        "$p/обратная-связь/операция-страницы.fuma" > bitwise.fuma
    jq -n '[{"вход":[-2,3],"ожидание":[-1,-3]},
        {"вход":[null,0],"ожидание":[null,null]},
        {"вход":[null,false],"отказ":"тип-JSON"},{"вход":["0",null],"отказ":"тип-JSON"}]' > bitwise.json
    check_graph bitwise.fuma bitwise.json bitwise
    check_horizon() {
        graph_cases_tsv "$p/горизонты/$2.tsv" "$3" > "$4.json"
        run_horizon "$1" "$4.json" "$4"
    }
    jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] | ."результат"=["вычесть",["переменная","вход"],"опора"])' \
        "$p/горизонты/баланс.fuma" > delta.template
    for pair in '9223372036854775807 9223372036854775806 -1' '-9223372036854775808 -9223372036854775807 1'; do
        read -r base input delta <<< "$pair"
        sed "s/\"опора\"/$base/" delta.template > delta.fuma
        printf '[{"вход":%s,"ожидание":%s}]\n' "$input" "$delta" > delta.json
        check_graph delta.fuma delta.json "delta-$delta"
    done
    for outside in 9223372036854775808 -9223372036854775809; do
        sed "s/\"опора\"/$outside/" delta.template > outside.fuma
        if node "$here/выпустить-граф-json-a64.mjs" outside.fuma delta.json > rejected.c 2> rejected.err; then exit 1; fi
        [[ ! -s rejected.c ]] && grep -Fxq 'Error: Целое вне диапазона Int64' rejected.err || exit 1
    done
    while read -r name table count <&3; do
        check_horizon "$name" "$table" "$count" "horizon-$name"
    done 3< "$p/горизонты/примеры.txt"
    jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] | ."результат"=["путь-при-совпадении",["переменная","вход"],"a",0,"b"])' "$p/горизонты/баланс.fuma" > match.fuma
    jq -n '[{"вход":{"a":[{"b":false}]},"ожидание":false},
        (null,[],{},{"a":{}},{"a":[]},{"a":[[]]},{"a":[null]},{"a":[{}]} | {"вход":.,"ожидание":null})]' > match.json
    check_graph match.fuma match.json match-path
    jq '."шаги"[0]."аргументы"."граф"."результат"=["массив",["без-элемента",["переменная","вход"],0],["переменная","вход"]]' match.fuma > remove.fuma
    jq -n '[{"вход":[null],"ожидание":[[],[null]]},{"вход":[1,[2]],"ожидание":[[[2]],[1,[2]]]},
        {"вход":[],"отказ":"путь-JSON"}]' > remove.json
    check_graph remove.fuma remove.json remove-item
    jq '."шаги"[0]."аргументы"."граф"."результат"=["индекс-равных",["переменная","вход"]]' match.fuma > indices.fuma
    jq -n '[{"вход":[false,0,{"a":1,"b":[]},[1],{"b":[],"a":1},[1],false,null,null],"ожидание":[0,1,2,3,2,3,0,7,7]},
        {"вход":[],"ожидание":[]}]' > indices.json
    check_graph indices.fuma indices.json first-equal
    # У двух строк различается только третий признак. Его надо спросить
    # сразу или на ветви нулевого ответа на первый вопрос.
    jq -n '[{"вход":[],"ожидание":[]},
        {"вход":[[0,0,0,3],[0,0,0,9]],"ожидание":[range(27)|0]},
        {"вход":[[0,0,0,3],[0,0,1,9]],"ожидание":[range(27)|if .>=18 or .%9>=6 then 1 else 0 end]}]' > plans.json
    run_horizon выбрать-наблюдения plans.json observation-plans
    jq -n '[[[3,-1],[2,-1],[1,-1],[0,-1]],0,0,0] as $base |
        [[[3,-1],[2,9],[1,-1],[0,-1]],2,2,1] as $fixed |
        [{"вход":[$base,[1,0,1],9],"ожидание":$fixed},
         {"вход":[$fixed,[1,0,1],-1],"ожидание":[$fixed[0],9,3,0]}]' > refine.json
    run_horizon уточнить-наблюдение refine.json refine
    jq -n '[3,9,9,9,2,9,1,0] as $t |
        [range(8) as $i | {"вход":[($i/4|floor),($i/2|floor)%2,$i%2],
            "ожидание":[$t[$i],(if $t[$i]==9 then 2 else 3 end)]}]' > order.json
    run_horizon проверить-порядок order.json order
    jq -n --slurpfile cases order.json '
        def branch($i;$a;$b): ["если",["равно",["потребовать-диапазон",["путь",["переменная","вход"],$i],0,1],0],$a,$b];
        def leaf($i): ["массив"]+$cases[0][$i]."ожидание";
        branch(1;branch(2;branch(0;leaf(0);leaf(4));leaf(1));branch(0;leaf(2);branch(2;leaf(6);leaf(7)))) as $tree |
        [{"вход":[[],[]],"ожидание":[]},
         {"вход":[[range(27)|if .==15 then 1 else 0 end],[$cases[0][]."ожидание"[0]]],
          "ожидание":{"схема":"fum.определение-оператора.2","версия":1,"идентификатор":"синтез-наблюдения",
           "правила":[],"определения":[],"шаги":[{"идентификатор":"ответ","оператор":"вычислить-JSON",
           "аргументы":{"граф":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":$tree}}}]}}]' > builder.json
    run_horizon построить-наблюдение builder.json builder
    check_remaining_plans() (
        local package=$1 name key
        local -a sources=()
        # Для сверки приводим имена macOS к общей форме, для открытия сохраняем исходные.
        (cd "$root/$package" && printf '%s\n' *.fuma) > plan-names
        iconv -f UTF-8-MAC -t UTF-8 plan-names > plan-keys
        LC_ALL=C sort plan-keys | uniq -d > plan-collisions
        [[ ! -s plan-collisions ]] || { cat plan-collisions >&2; exit 1; }
        iconv -f UTF-8-MAC -t UTF-8 "$2" > plan-checked
        while IFS= read -r name && IFS= read -r key <&3; do
            if ! grep -Fxq -- "$key" plan-checked; then
                sources+=("$package/$name")
            fi
        done < plan-names 3< plan-keys
        if (( ${#sources[@]} )); then
            (cd "$root" && "${FUMA_CONSTRUCTOR:-.build/debug/fum-konstruktor}" проверить-пакет "${sources[@]}")
            printf '%s\n' "${sources[@]##*/}" | iconv -f UTF-8-MAC -t UTF-8 >> plan-checked
        fi
        (cd "$root/$package" && printf '%s\n' *.fuma) | iconv -f UTF-8-MAC -t UTF-8 | LC_ALL=C sort > plan-after
        LC_ALL=C sort plan-checked | diff -u plan-after -
    )
    printf '%s\n' "${horizon_graphs[@]}" > horizons-names
    check_remaining_plans fuma/packages/горизонты horizons-names
    echo 'PASS horizons'
    # Общие зависимости и примеры внимания.
    (
        attention="$p/внимание"
        source "$attention/состав.sh.inc"
        source "$attention/примеры-прогноза.sh.inc"
        source "$attention/примеры-внимания.sh.inc"
        out="$d"
        check() { printf '%s\t%s\n' "$1" "$2" >> attention.tsv; }
        run_attention() {
            if [[ -n ${3:-} ]]; then
                jq -ces --argjson count "$2" "select(length == \$count)" "$3" > attention.json
            else
                graph_cases_tsv attention.tsv "$2" > attention.json
            fi
            check_graph attention.fuma attention.json "attention-$1"
            printf '%s\n' "$1" >> attention-ran
            : > attention.tsv
        }
        check_attention() {
            attention_graph "$attention" "$1" > attention.fuma
            run_attention "$@"
        }
        : > attention-ran
        : > attention.tsv
        check '[[17,[1,4120,7],5],[8,10],[0,[1,4120,7],1,71]]' '[1,9,[8,17,[1,4120,7],1,71]]'
        check '[[17,[1,4120,7],5],[8,10],[0,[],1,71]]' '[3,8,[]]'
        check_attention ссылка 2
        check '[7,[4,0],[8,2,0,10,11]]' '[8]'
        check '[7,[4,0],[7,2,0,10,11]]' '[]'
        # При открытой границе запаса на два пути по 2 уже не хватает.
        check '[7,[4,1],[8,2,0,10,11]]' '[]'
        check_attention допустить-пробу 3
        check '[3,1,0,1,2,0,0]' '[3,1,0,0,1]'
        check '[3,1,0,3,3,0,0]' '[3,1,0,0,0]'
        check_attention путь-разделения 2
        forecast_probe
        check_attention выбрать-пробу 63
        forecast_split
        check_attention выбрать-разделение 263
        forecast_transition
        check_attention продолжить-прогноз 41
        forecast_recovery
        check_attention восстановить-прогноз 45
        forecast_history
        check_attention сверить-историю-прогноза 17
        publication_cases 1
        publication_cases 2
        check_attention опубликовать 30
        append_cases 1
        append_cases 2
        check_attention добавить 22
        recovery_cases
        check_attention восстановить 13
        receipt_cases "$(jq -cn '[range(64)|48]')" "$(jq -cn '[range(64)|49]')"
        check_attention согласовать 6
        range_cases
        check_attention диапазон 52
        threshold_cases 0
        threshold_cases 1
        invalid_threshold_cases
        check_attention порог-после-ответа 15
        split_result_cases
        check_attention итог-разделения 267
        encode_table() { check "[82,$1]" "[82,9,$2]"; }
        split_tables encode_table
        invalid_encoder_cases "$plan"
        check_attention сжать-разделение 55
        decode_table() {
            local index digits=$3
            for index in 0 1 2 3; do
                check "[[82,9,$2],[82,9,$index]]" "[${digits:$index:1},[82,9]]"
            done
        }
        split_tables decode_table
        invalid_decoder_cases
        check_attention прочитать-разделение 228
        probe_result_cases
        check_attention итог-пробы 90
        probe_choice_cases
        check_attention выбор-после-пробы 14
        probe_channel_cases
        check_attention канал-после-пробы 29
        context='[[17,[1,100,7],13],[50,4,8]]'
        split_channel_cases
        check_attention канал-разделения 413
        reservation_cases verify
        check_attention сверить-резерв 28
        reservation_cases use
        check_attention использовать-резерв 31
        publish_split_cases
        check_attention публикация-разделения 434
        archive=$(mktemp -d "$out/возвраты.XXXXXXXX")
        return_fixtures "$archive"
        return_cases "$archive"
        check_attention сверить-возврат 18
        return_history_cases "$archive"
        check_attention сверить-историю-возврата 49
        revision_cases
        check_attention пересмотреть-прогноз 12
        reference_windows
        check_attention обновить-окно 136
        observation_cases
        check_attention принять-наблюдение 15
        source_cases
        check_attention принять-из-источника 25
        verify_forecast() {
            local measured
            case $2 in
                "$middle") measured=$prior_hash ;;
                "$full") measured=$full_hash ;;
                "$prefix") measured=$changed_hash ;;
                *) return 1 ;;
            esac
            check "[$1,$measured,[7,$request,$2,$3,1]]" "$4"
        }
        forecast_snapshot_cases прогноз-из-диапазона
        check_attention прогноз-из-диапазона 26
        forecast_snapshot_cases подтвердить-прогноз
        check_attention подтвердить-прогноз 16
        forecast_snapshot_cases согласовать-прогноз
        check_attention согласовать-прогноз 16
        forecast_snapshot_cases следующий-снимок-прогноза
        check_attention следующий-снимок-прогноза 24
        forecast_snapshot_cases опубликовать-прогноз
        check_attention опубликовать-прогноз 10
        direction_cases
        check_attention направить-внимание 60
        distinction_cases
        check_attention продолжить-различение 38
        plans=()
        reading_plans
        reading_cases
        check_attention продолжить-два-чтения 228
        check_attention шаг-программы 16 "$attention/шаг-программы.jsonl"
        check_attention связать-шаги 45 "$attention/связать-шаги.jsonl"
        # Каждый граф с вызовами должен пройти проверку ровно один раз.
        jq -r 'select(any(."шаги"[]?."аргументы"."граф" | .. | arrays; .[0]=="вызвать"))
            | input_filename | split("/")[-1] | rtrimstr(".fuma")' "$attention"/*.fuma |
            LC_ALL=C sort > attention-all
        LC_ALL=C sort attention-ran | diff -u attention-all -
        # Самостоятельные графы исполняются без добавления определений.
        check_standalone() {
            cp "$attention/$1.fuma" attention.fuma
            run_attention "$1" "$2"
        }
        allocation_cases
        check_standalone выделить 13
        orientation_cases
        check_standalone ориентация-тройки 7
        signature_cases
        check_standalone плоскость-и-время 10
        separate_sources_cases
        check_standalone разнести-источники 15
        capacity_cases
        check_standalone вместимость-обзора 15
        recover_pair_cases
        check_standalone восстановить-пару 33
        check_route_stream
        dimension_cases
        check_standalone размерность-метки 97
        joint_read_cases
        check_standalone совместное-чтение 126
        switch_channels_cases
        check_standalone переключить-каналы 9
        read_bounds_cases
        check_standalone границы-чтения 43
        two_read_plan_cases
        check_standalone план-двух-чтений 133
        selection_cases
        check_standalone отобрать 38
        limit_cases
        check_standalone предел-обзора 46
        compare_forecasts_cases
        check_standalone сверить-прогнозы 4
        two_observations_cases
        check_standalone два-наблюдения 128
        divide_cases
        check_standalone разделить-исходы 262
        reference_windows meeting_cases
        check_standalone прогноз-встречи 16
        reference_windows choose_reading_cases
        check_standalone выбрать-чтение 81
        weaken_cases
        check_standalone ослабить-чтение 162
        three_channel_cases
        check_standalone три-канала 343
        rotation_cases
        check_standalone оборот-настройки 128
        attention_bit_cases
        check_standalone бит-внимания 25
        channel_sign_cases
        check_standalone знаки-каналов 20
        next_sign_cases
        check_standalone следующий-знак 144
        bit_transfer_cases() {
            local bit link
            for bit in 0 1; do
                for link in 00 01 10 11; do
                    check "[[$bit,0,1],[${link:0:1},${link:1:1}]]" "[${link:bit:1},${link:0:1},${link:1:1}]"
                done
            done
        }
        bit_transfer_cases
        check_standalone передать-бит 8
        for bit in 0 1; do
            for flip in 0 1; do
                check "[[0,0,$bit],$flip]" "[[1,1,$bit],[0,2,$((bit^flip))]]"
            done
        done
        check_standalone петля-на-прямой 4
        digest_bytes=$(jq -cn '[range(64)|48]')
        check "[[82,$digest_bytes],[82,$digest_bytes]]" '[1,82]'
        check "[[81,$digest_bytes],[82,$digest_bytes]]" '[3]'
        check '[[82,[]],[82,[]]]' '[3]'
        check_standalone подтвердить 3
        for bit in 2 4; do
            for light in 49 50 51; do
                check "[50,[1,81,[80,17,[1,100,7,101],$bit,$light]]]" "[$((100-light))]"
            done
        done
        check '[50,[]]' '[]'
        check_standalone регулятор 7
        check '[[],[],[]]' 0
        record='[[0,4294967295],[0,255]]'
        check "[[[0,4294967295]],[$record],[$record]]" 1
        check "[[[0,4294967295]],[$record],[]]" 0
        check "[[[0,4294967295],[0,4294967295]],[$record,$record],[$record,$record]]" 0
        check_standalone сверить-повтор 4
        tables=''
        collect_table() {
            tables="$tables[${3:0:1},${3:1:1},${3:2:1},${3:3:1}],"
        }
        split_tables collect_table
        [[ $count == 50 ]]
        check '[]' "[${tables%,}]"
        check_standalone таблицы-разделения 1
        # На Apple VM большие наборы из опытов чтения исполняются частями.
        for sample in "$attention"/примеры/*.jsonl; do
            spec=${sample##*/}
            graph=${spec#*-}
            graph=${graph%.jsonl}
            jq -es --argjson count "${spec%%-*}" "select(length == \$count)" "$sample" > /dev/null
            split -l 256 "$sample" attention-part-
            for batch in attention-part-*; do
                jq -cs . "$batch" > attention.json
                check_graph "$attention/$graph.fuma" attention.json "$graph-$batch"
                mv "$batch" "done-$batch"
            done
            printf '%s\n' "$graph" >> attention-ran
        done
        jq -e '.cases | select(length == 4)' "$attention/пороги-двух-чтений.fuma" > /dev/null
        sed 's/$/.fuma/' attention-ran > attention-names
        check_remaining_plans fuma/packages/внимание attention-names
        [[ ! -s attention.tsv ]]
    )
    echo 'PASS attention'
    # Общие примеры хоста и гостя без запуска клиента.
    jq -e 'length==8 and all(.[]; has("ожидание"))' "$p/браузер/ответ.json" >/dev/null
    check_graph "$p/браузер/ответ.fuma" "$p/браузер/ответ.json" browser
    jq -e 'length==3 and all(.[]; has("ожидание"))' "$p/браузер/запрос.json" >/dev/null
    check_graph "$p/браузер/запрос.fuma" "$p/браузер/запрос.json" request
    jq -e 'length==10 and (map(select(has("отказ")))|length)==7' "$p/браузер/статус.json" >/dev/null
    check_graph "$p/браузер/статус.fuma" "$p/браузер/статус.json" status
    bash "$p/браузер/примеры-границ.sh" > framing.json
    check_graph "$p/браузер/границы.fuma" framing.json framing
    bash "$p/браузер/примеры-заголовка.sh" > title.json
    bash "$p/браузер/примеры-блоков.sh" > blocks.json
    (
        bash "$p/браузер/примеры-границ.sh" --байты | node "$p/браузер/диск-ответа.mjs"
        build_http
        for disk in http-*.raw; do
            timeout -s KILL 8 "$vz" --проверить-arm64 "$d/http.Image" "$d/$disk" --запись |
                cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
            cmp "$disk" "${disk%.raw}.expected"
        done
        echo 'PASS http-disk'
        bash "$p/браузер/примеры-блоков.sh" --страницы > pages.json
        for i in {0..7}; do
            jq -ej ".[${i}].\"страница\"|join(\"\\n\")" pages.json |
                node "$p/браузер/канал-ответа.mjs" "$vz" "$d/http.Image" --html |
                jq -se --slurpfile cases pages.json --argjson i "$i" '.==[$cases[0][$i]."ожидание"]' >/dev/null
        done
        echo 'PASS http-html'
        printf 'HTTP/1.1 200 OK\r\nContent-Length: 7\r\n\r\nё\n🙂' |
            node "$p/браузер/канал-ответа.mjs" "$vz" "$d/http.Image" |
            jq -se '.==[["HTTP/1.1 200 OK",["ё","🙂"]]]' >/dev/null
        if printf 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nx' |
            node "$p/браузер/канал-ответа.mjs" "$vz" "$d/http.Image" > bad.out 2> bad.err; then exit 1; fi
        [[ ! -s bad.out ]] && grep -Fxq 'Отказ FUMOS HTTP 7' bad.err || exit 1
        echo 'PASS http-stdin'
        printf 'HTTP/1.1 200 OK\r\nContent-Length: 7\r\n\r\nё\n🙂' |
            node "$p/браузер/канал-ответа.mjs" "$vz" "$d/http.Image" --наблюдение |
            jq -se '.==[[200,["ё","🙂"],[1,[1,1,200,0,"ё"]]]]' >/dev/null
        echo 'PASS http-observation'
        # При чтении готового ответа на macOS хостовый исполнитель не нужен.
        printf 'HTTP/1.1 200 OK\r\nContent-Length: 7\r\n\r\nё\n🙂' |
            bash "$p/браузер/пример.sh" /usr/bin/false "$d/http-record.json" --из-потока
        jq -se '.==[[1,1,200,0,"ё"]]' http-record.json >/dev/null
        if printf 'HTTP/1.1 404 Missing\r\n\r\nhidden' |
            bash "$p/браузер/пример.sh" /usr/bin/false "$d/http-hidden.json" --из-потока; then exit 1; fi
        [[ ! -e http-hidden.json ]]
        echo 'PASS http-client'
        bash "$here/проверить-поток-vz.sh" --запрос-http example.com / |
            jq -se --slurpfile cases "$p/браузер/запрос.json" '.==[$cases[0][0]."ожидание"]' >/dev/null
        node "$p/браузер/канал-ответа.mjs" "$vz" "$d/http.Image" --запрос-http localhost / |
            jq -se '.==[""]' >/dev/null
        echo 'PASS http-request'
        # Подменяем только TLS. Обёртки считают реальные сборки и запуски.
        (
            export FUM_TEST_DIR="$d" FUM_TEST_VZ="$vz" FUM_TEST_LLD="${link[0]}"
            cat > "$d/vz-count" <<'EOF'
#!/bin/bash
printf '%s\n' "$2" >> "$FUM_TEST_DIR/images"
exec "$FUM_TEST_VZ" "$@"
EOF
            mkdir "$d/linker"
            cat > "$d/linker/${link[0]##*/}" <<'EOF'
#!/bin/bash
echo link >> "$FUM_TEST_DIR/builds"
exec "$FUM_TEST_LLD" "$@"
EOF
            export FUMA_VZ="$d/vz-count" FUMA_LLD="$d/linker/${link[0]##*/}"
            chmod 700 "$FUMA_VZ" "$FUMA_LLD"
            client="$p/браузер/пример.sh"
            sed -e 's@^        /usr/bin/perl .*@        transport |@' -e '/^            -quiet -verify_return_error/d' "$client" > local-client
            grep -Fxq '        transport |' local-client
            ! grep -Eq 'openssl|/usr/bin/perl' local-client || exit 1
            bash -c 'transport(){ cat > sent; printf "HTTP/1.1 200 OK\\r\\nContent-Length: 2\\r\\n\\r\\nё"; }; source ./local-client' "$client" /usr/bin/false local-record
            jq -jr '.[0]."ожидание"' "$p/браузер/запрос.json" | cmp - sent
            jq -se '.==[[1,1,200,0,"ё"]]' local-record >/dev/null
            cmp builds <(printf 'link\n')
            [[ $(wc -l < images) -eq 2 && $(sort -u images | wc -l) -eq 1 ]] || exit 1
            [[ ! -e $(head -1 images) ]]
            bash -c 'transport(){ cat > sent-title; printf "HTTP/1.1 200 OK\\r\\n\\r\\n<title>ё &amp; 🙂</title>"; }; source ./local-client' "$client" /usr/bin/false title-record --заголовок
            jq -se '.==[[1,1,200,"title","ё & 🙂"]]' title-record >/dev/null
            [[ $(wc -l < images) -eq 4 && $(tail -2 images | sort -u | wc -l) -eq 1 ]] || { cat images >&2; exit 1; }
            [[ ! -e $(tail -1 images) ]]
            export FUM_TEST_VZ=/usr/bin/false
            if bash -c 'transport(){ touch called; }; source ./local-client' "$client" /usr/bin/false failed-record 2> failed.err; then exit 1; fi
            grep -Fxq 'Нет подтверждения остановки Apple VM' failed.err
            [[ ! -e called && ! -e failed-record && $(wc -l < images) -eq 5 ]] || exit 1
            [[ ! -e $(tail -1 images) ]]
            echo 'PASS http-exchange'
        )
    )
    jq '.[0]."ожидание"=201' "$p/браузер/статус.json" > wrong-status.json
    node "$here/выпустить-граф-json-a64.mjs" "$p/браузер/статус.fuma" wrong-status.json > graph.c
    compile_graph
    build wrong-status -DFUMA_GRAPH_REJECTION=1
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/wrong-status.Image" | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
    echo 'Подмена статуса PASS'
    jq '."шаги"[0]."аргументы"."граф" |= (."результат"=."переменные"[0]."значение" | ."переменные"=[])' \
        "$p/браузер/статус.fuma" > scalars.fuma
    echo '[{"вход":"","ожидание":[]},{"вход":"A\u0000ёе\u0301€🌍","ожидание":[65,0,1105,1077,769,8364,127757]},{"вход":7,"отказ":"значение"}]' > scalars.json
    check_graph scalars.fuma scalars.json scalars
    check_graph "$p/браузер/заголовок.fuma" title.json title
    jq -e 'length==14 and (map(select(has("отказ")))|length)==3' blocks.json >/dev/null
    check_graph "$p/браузер/заголовок.fuma" blocks.json blocks
    bash "$p/браузер/примеры-серии.sh" > series.json
    jq -e 'length==14 and (map(select(has("отказ")))|length)==9' series.json >/dev/null
    check_graph "$p/браузер/заголовок.fuma" series.json series
    bash "$p/браузер/примеры-сеанса.sh" > session.json
    jq -e 'length==12 and (map(select(."ожидание"[0]==false))|length)==7' session.json >/dev/null
    check_graph "$p/браузер/заголовок.fuma" session.json session
    bash "$p/браузер/примеры-байтов.sh" > session-bytes.json
    jq -e 'length==19 and (map(select(."ожидание"[0]==false))|length)==10' session-bytes.json >/dev/null
    check_graph "$p/браузер/заголовок.fuma" session-bytes.json session-bytes
    bash "$p/браузер/пределы-сеанса.sh" > session-limits.json
    jq -e 'length==10 and (map(select(."ожидание"[0]==false))|length)==3' session-limits.json >/dev/null
    check_graph "$p/браузер/заголовок.fuma" session-limits.json session-limits
    # Пять графов проверены через check_graph, метки входят в образ HTTP.
    printf '%s\n' {ответ,запрос,статус,границы,заголовок,метки}.fuma > browser-names
    check_remaining_plans fuma/packages/браузер browser-names
    # У заголовка уже упорядоченные индексы. Отдельно проверяем знаки, повторы и типы.
    jq '."шаги"[0]."аргументы"."граф" |= (
        ."результат"=["обойти-множество-целых",["множество-целых",2,-1,0,-2,1,-1,["путь",["переменная","вход"],0]],
            "модуль-целого-затем-целое@1",["путь",["переменная","вход"],1],"x","s",
            ["сложить",["умножить",["переменная","s"],10],["переменная","x"]]] | ."переменные"=[]
    )' "$p/браузер/заголовок.fuma" > fold.fuma
    echo '[{"вход":[2,0],"ожидание":-918},{"вход":[3,1],"ожидание":990823},{"вход":["x",0],"отказ":"значение"},{"вход":[0,[]],"отказ":"значение"}]' > fold.json
    check_graph fold.fuma fold.json fold
    jq '."шаги"[0]."аргументы"."граф"."результат" |=
        ["упорядочить-множество-целых",.[1],.[2]]' fold.fuma > ordered.fuma
    cat > ordered.json <<'JSON'
[
    {"вход":[2],"ожидание":[0,-1,1,-2,2]},
    {"вход":[-9223372036854775808],"ожидание":[0,-1,1,-2,2,-9223372036854775808]},
    {"вход":[false],"отказ":"значение"}
]
JSON
    check_graph ordered.fuma ordered.json ordered
    scalar_dir="$p/ядро-доступа-к-юникод-скаляру"
    feedback="$p/обратная-связь"
    check_region_host() {
        local row
        jq -c '.[]' "$2" | while IFS= read -r row; do
            if jq -j 'if has("входJSON") then ."входJSON" else (."вход"|tojson) end' <<< "$row" |
                "$FUMA_MESH_PROBE" исполнить --определение "$1" --вход текст > region-out.json 2> region-err.json; then
                jq -e --argjson row "$row" '($row|has("ожидание")) and (."результат"."значение"|fromjson)==$row."ожидание"' region-out.json >/dev/null
            else
                jq -e --argjson row "$row" '($row|has("отказ")) and ."код"==$row."отказ"' region-err.json >/dev/null
            fi
        done
    }
    check_region() {
        check_region_host "$1" "$2"
        check_graph "$@"
    }
    # Проверка структуры минимума до подстановки краткого имени.
    jq '
      (."шаги"[0]."аргументы"."граф"."переменные"[] |
        select(."имя"=="нечётное-совпадение") | ."значение") as $expr |
      ["путь",["переменная","вход"],0,0,1] as $a |
      ["путь",["переменная","вход"],1,0,1] as $b |
      ["меньше",$a,$b] as $lt |
      [{"вход":$expr,"ожидание":[$a,$b]},
       {"вход":["если",["меньше",$b,$a],$b,$a],"ожидание":[$b,$a]},
       {"вход":["если",["меньше",$a,$a],$a,$a],"ожидание":[$a,$a]},
       ((["если",$lt,$b,$a],["если",$lt,$a,$a],["если",$lt,$a,$b,0],
         ["если",["равно",$a,$b],$a,$b],["если",$lt,$a],["если",$lt,$a,($b|.[4]=0)],
         ["если",["меньше",null,null],null,null],[],0,null) |
          {"вход":.,"ожидание":[]})]' "$contributions/свести-цепочку.fuma" > minimum.json
    jq -es 'length==1 and (.[0]|length)==13' minimum.json >/dev/null
    check_region "$p/свёртка/распознать-минимум.fuma" minimum.json minimum-pattern
    # Формы двух уровней с разной арностью и порядком ссылок.
    jq '
      (."шаги"[0]."аргументы"."граф"."переменные" |
       map(select(."имя"=="нечётное-совпадение" or ."имя"=="нечётное-различие") | ."значение")) as $real |
      [{"вход":$real,"ожидание":[[0,0],[["если","меньше",2,[0,1,0,1]],["если","меньше",2,[0,1,0,1]]]]},
       {"вход":[["если",["меньше",1,2],1,2],["если",["меньше",1,2],2,1],["если",["меньше",3,4],3,4],
                ["если",["равно",3,4],3,4],["если",["меньше",5,5],5,5]],
        "ожидание":[[0,1,0,3,4],[["если","меньше",2,[0,1,0,1]],["если","меньше",2,[0,1,1,0]],
          ["если","меньше",2,[0,1,0,1]],["если","равно",2,[0,1,0,1]],["если","меньше",2,[0,0,0,0]]]]},
       {"вход":[["массив",["массив",1],2,1],["массив",["массив",1,2],1],["массив",["массив",7],6,7]],
        "ожидание":[[0,1,0],[["массив","массив",1,[0,1,0]],["массив","массив",2,[0,1,0]],["массив","массив",1,[0,1,0]]]]},
       {"вход":[],"ожидание":[[],[]]}]' "$contributions/свести-цепочку.fuma" > forms.json
    check_region "$p/свёртка/вывести-форму.fuma" forms.json infer-forms
    # Прямой обход сохраняет число детей и границы параметров.
    jq -n '
      def nodes:
        if type=="array" and (.[0]!="путь" and .[0]!="переменная")
        then [length-1,.[0]], (.[1:][]|nodes) else [-1,.] end;
      def tree($a;$b): ["если",["меньше",$a,$b],["сложить",$a,["умножить",$b,$a]],$b];
      [[3,"если"],[2,"меньше"],[],[],[2,"сложить"],[],[2,"умножить"],[],[],[]] as $body |
      [([1,2],["а","б"],[["переменная","а"],["путь",["переменная","вход"],1]]) as $args |
       {"вход":[tree($args[0];$args[1])|nodes],"ожидание":[$body,[0,1,2,3,4,2,6,3,2,3]]}] +
      [{"вход":[tree(1;1)|nodes],"ожидание":[$body,[0,1,2,2,4,2,6,2,2,2]]},
       {"вход":[[0,"массив"]],"ожидание":[[[0,"массив"]],[0]]},
       {"вход":[[-1,0]],"ожидание":[[[]],[0]]},
       {"вход":[],"ожидание":[]},
       {"вход":[[1,"а"]],"ожидание":[]},
       {"вход":[[-1,1],[0,"а"]],"ожидание":[]},
       {"вход":[[-1,1],[1,"а"]],"ожидание":[]}]' > tree-form.json
    check_region "$p/свёртка/форма-дерева.fuma" tree-form.json tree-form
    # Два минимума с разным выбором при равенстве и контрольный максимум.
    jq -n '[range(-16;17) as $a | range(-16;17) as $b |
        ([$a,$b]|min) as $lo | ([$a,$b]|max) as $hi |
        {"вход":[$a,$b],"ожидание":[
          [[$lo,([$a,$b]|rindex($lo))],[$lo,([$a,$b]|index($lo))],[$hi,([$a,$b]|index($hi))]],
          (if $a==$b then [0,0,0] else [0,0,2] end),
          (if $a==$b then [0,1,1] else [0,0,2] end)]}]' > observed.json
    jq '[.[0],.[1],.[33],.[544],.[1088]]' observed.json > observed-sample.json
    check_region "$p/свёртка/наблюдать-минимум.fuma" observed-sample.json observed-minimum
    # Одинаковые отказы для короткого минимума и составного графа.
    jq -L "$root/fuma" 'include "запись"; ."шаги"[0]."аргументы"."граф" |=
      (."переменные"=[] | ."результат"=("(минимум вход.0 вход.1)"|fuma_read))' \
      "$p/свёртка/наблюдать-минимум.fuma" > min-input.fuma
    jq -n '
      [("9223372036854775808","-9223372036854775809","1.0","1e0","01","null","false","\"1\"") as $v |
        ("["+$v+",0]","[0,"+$v+"]") | {"входJSON":.,"отказ":"схема"}] +
      [("[]","[1]") | {"входJSON":.,"отказ":"путь-JSON"}] +
      [{"входJSON":"[0,1,2]","ожидание":[[[0,0],[0,0],[1,1]],[0,0,2],[0,0,2]]},
       {"входJSON":"[-0,0]","ожидание":[[[0,1],[0,0],[0,0]],[0,0,0],[0,1,1]]}]' > min-full.json
    jq 'map(if has("ожидание") then ."ожидание"=0 else . end)' min-full.json > min-input.json
    check_region "$p/свёртка/наблюдать-минимум.fuma" min-full.json min-full
    check_region min-input.fuma min-input.json min-input
    jq -n '[([0,1,63,64,4095,4096][] as $n | (true,false) as $left |
        ["переменная","вход"] as $x |
        {"вход":{"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],
          "результат":(if $left then ["сложить",$x,$n] else ["сложить",$n,$x] end)}} +
        (if $n>4095 then {"отказ":"диапазон-JSON"}
         else {"ожидание":[0,($n*4%256),($n/64|floor),17,192,3,95,214]} end))]' > sum-bytes.json
    check_region "$feedback/выпустить-сумму-arm64.fuma" sum-bytes.json sum-bytes
    jq -n '[([1,0,[1]],[1,1,[7,1]],[2,0,[6,2,5]],[2,2,[2,5]],[8,0,[]],[8,3,[8]],[255,3,[]]) |
        {"вход":.[0:2],"ожидание":.[2]}]' > packet-bytes.json
    check_region "$feedback/пакет-записи-журнала.fuma" packet-bytes.json packet-bytes
    jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[
        {"имя":"а","значение":["область-записи",8,1,["переменная","вход"]]},
        {"имя":"б","значение":["дописать-байты",["переменная","а"],8,["переменная","вход"]]}] |
        ."результат"=["опубликовать-область",["переменная","б"]])' "$feedback/пакет-записи-журнала.fuma" > region.fuma
    printf '%s\n' '[{"вход":255,"ожидание":[263,[255]]},{"вход":256,"отказ":"диапазон-JSON"},{"вход":-1,"отказ":"диапазон-JSON"}]' > region.json
    check_region region.fuma region.json shifted-region
    jq '."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
        ."результат"=["допустимый-граф-JSON",["переменная","вход"]])' region.fuma > valid.fuma
    jq -n --slurpfile region region.fuma --slurpfile sum "$feedback/выпустить-сумму-arm64.fuma" '
      def graph: ."шаги"[0]."аргументы"."граф";
      ($region[0]|graph) as $r | ($sum[0]|graph) as $s |
      ($r|."переменные"=[]|."результат"=["переменная","вход"]) as $g |
      [$s,$r,$g,($g|."схема"="fuma.граф-JSON.1"),
       ($g|."результат"=["вызвать","узел","имя",1,2]),
       ($g|."результат"=["отобразить",["массив"],"э",["переменная","э"]]),
       ($g|."результат"=["упорядочить-множество-целых",["множество-целых",1],"модуль-целого-затем-целое@1"])] as $yes |
      [null,{},[],true,($g|.extra=0),($g|."числа"="нет"),
       ($g|."результат"=(true,[],["неизвестно"],["сложить",0],["переменная","нет"],["множество-целых"],
         ["отобразить",0,"вход",0],["вызвать","узел","имя",0,2],["вызвать","\u200b","имя",1,2])),
       ($r|."переменные"[1]."значение"[2]=9),($r|."результат"=0),
       ($s|."переменные"[0]."имя"="вход")] as $no |
      [$yes[]|{"вход":.,"ожидание":true}]+[$no[]|{"вход":.,"ожидание":false}]' > valid.json
    check_region valid.fuma valid.json graph-validity
    jq '.[2]."вход" as $g | [64,65] | map(. as $n |
        {"вход":($g|."переменные"=[range($n)|{"имя":tostring,"значение":.}]),"ожидание":($n==64)})' valid.json > graph-size.json
    check_region valid.fuma graph-size.json graph-size
    jq '.[2]."вход" as $g |
      ["обойти-множество-целых",["множество-целых",1],"модуль-целого-затем-целое@1",0,"э","с",
        ["сложить",["переменная","э"],["переменная","с"]]] as $fold |
      [$fold,($fold|.[5]="э"),($fold|.[2]="нет"),["массив",$fold,["переменная","с"]]] |
      map(. as $expr | {"вход":($g|."результат"=$expr),"ожидание":($expr==$fold)})' valid.json > graph-scope.json
    check_region valid.fuma graph-scope.json graph-scope
    jq '.[0]."вход" as $s |
        ($s|."переменные" |= (.[2:] | .[0]."значение"=64 | .[1]."значение"=["истина"] |
          .[4]."значение"+=[["переменная","вход"]])) as $bound |
        [{"вход":[$s,64],"ожидание":$bound},
         {"вход":[($s|."переменные"[7]."значение"[2]=1),64],"ожидание":null}]' valid.json > bind-sum.json
    check_region "$feedback/привязать-сумму.fuma" bind-sum.json bind-sum
    if [[ -n ${FUMA_MESH_PROBE:-} ]]; then
        (
        mkdir graph-chain
        cd graph-chain
        # Один и тот же вход получает интерпретатор и граф гостя.
        graph_case() {
            local name=$1 rule=$2 input=$3
            "$FUMA_MESH_PROBE" исполнить --определение "$rule" --вход текст < "$input" |
                jq -ce '."результат"."значение"|fromjson' > "$name.out"
            jq -ne --slurpfile x "$input" --slurpfile y "$name.out" 'select(($x|length)==1 and ($y|length)==1) | [{"вход":$x[0],"ожидание":$y[0]}]' > "$name.test"
            (cd "$d" && check_graph "$rule" "graph-chain/$name.test" "$name")
        }
        extract_graph() { jq -cj '."шаги"[0]."аргументы"."граф"' "$1"; }
        extract_graph "$feedback/выпустить-сумму-arm64.fuma" > add.graph
        extract_graph "$feedback/сократить-вычитание.fuma" > step.graph
        graph_case inline-step "$feedback/встроить-условие-шага.fuma" step.graph
        graph_case inline-field "$feedback/встроить-поле-графа.fuma" inline-step.out
        "$FUMA_MESH_PROBE" исполнить --определение "$feedback/вывести-вычитание-arm64.fuma" --вход текст < add.graph |
            jq -cej '."результат"."значение"|fromjson' > full-sub.graph
        graph_case optimize "$feedback/упростить-поле-транслятора.fuma" full-sub.graph
        graph_case reduce-first "$feedback/сократить-вычитание.fuma" optimize.out
        graph_case reduce-next "$feedback/сократить-вычитание.fuma" reduce-first.out
        graph_case inline-result "$feedback/встроить-результат.fuma" reduce-next.out
        graph_case fuse "$feedback/объединить-дописывания.fuma" inline-result.out
        # Вход гостя содержит только исходный граф. Ожидание берём из раздельной серии.
        jq -se -f "$feedback/собрать-вычитание.jq" \
            "$feedback/вывести-вычитание-arm64.fuma" "$feedback/упростить-поле-транслятора.fuma" \
            "$feedback/сократить-вычитание.fuma" "$feedback/встроить-результат.fuma" \
            "$feedback/объединить-дописывания.fuma" > chain.fuma
        jq -ns --slurpfile x add.graph --slurpfile y fuse.out \
            '[{"вход":$x[0],"ожидание":$y[0]}]' > chain.json
        (cd "$d" && check_region graph-chain/chain.fuma graph-chain/chain.json sub-chain)
        # Удаляем второе сокращение только в контрольной копии и замыкаем разрыв.
        jq '."шаги"[0]."аргументы"."граф"."переменные" |=
            (map(select(."имя"!="второе")) | map(if ."имя"=="подстановка" then
             ."значение"[4]=["переменная","первое"] else . end))' chain.fuma > shorter.fuma
        graph_case sub-short "$d/graph-chain/shorter.fuma" add.graph
        jq -e --slurpfile full fuse.out '.!=$full[0] and (."переменные"|length)>7' sub-short.out >/dev/null
        if jq -se -f "$feedback/собрать-вычитание.jq" "$feedback/сократить-вычитание.fuma" > incomplete.json 2> incomplete.err; then exit 1; fi
        grep -q 'Изменился состав или версия' incomplete.err
        [[ ! -s incomplete.json ]]
        jq -se 'map(."переменные"|length)==[14,13,10,9,8,7]' \
            inline-step.out inline-field.out reduce-first.out reduce-next.out inline-result.out fuse.out >/dev/null
        jq --slurpfile graph fuse.out '."шаги"[0]."аргументы"."граф"=$graph[0]' "$feedback/выпустить-сумму-arm64.fuma" > fused.fuma
        jq -e '[.[] | select(."вход"."результат"[1]==["переменная","вход"]) |
            ."вход"."результат"[0]="вычесть" | if ."ожидание" then ."ожидание"[3]=81 else . end] |
            select(length==6 and .[-1]."отказ"=="диапазон-JSON") | . + [.[4]]' ../sum-bytes.json > fused.json
        (cd "$d" && check_region graph-chain/fused.fuma graph-chain/fused.json fused-code)
        if [[ -n ${FUMA_SWIFTC:-} ]]; then (
            repo=$root source_dir=$here llvm_bin=$llvm output=$PWD
            # Профиль Embedded Swift использует собственный ld.lld.
            unset FUMA_LLD
            source "$source_dir/профиль-интерпретатора.sh.inc"
            "$FUMA_MESH_PROBE" исполнить --определение chain.fuma --вход текст < add.graph |
                jq -erj '."результат"."значение"' > expected.graph
            jq -e --slurpfile ref fuse.out '.==$ref[0]' expected.graph >/dev/null
            size=$(wc -c < expected.graph | tr -d ' ')
            ((size>0 && size<=65536))
            cases="$output/chain.S"
            count=$(jq length fused.json)
            {
                printf '.quad .LchainProgram\n.word %d,%d,0,%d\n' "$(wc -c < chain.fuma)" "$(wc -c < add.graph)" "$size"
                printf '.incbin "%s/add.graph"\n.incbin "%s/expected.graph"\n.balign 8\n' "$output" "$output"
                for ((i=0; i<count; i++)); do
                    jq -cj ".[$i].\"вход\"" fused.json > "operand-$i"
                    jq -ecjr ".[$i] | .\"отказ\" // .\"ожидание\"" fused.json > "bytes-$i"
                    status=$(jq ".[$i] | if .\"отказ\" then 1 else 0 end" fused.json)
                    printf '.quad .LbuiltGraph\n.word %d,%d,%d,%d\n' "$size" "$(wc -c < "operand-$i")" "$status" "$(wc -c < "bytes-$i")"
                    printf '.incbin "%s/operand-%d"\n.incbin "%s/bytes-%d"\n.balign 8\n' "$output" "$i" "$output" "$i"
                done
                printf '.LchainProgram:\n.incbin "%s/chain.fuma"\n' "$output"
                printf '.balign 4\n.LchainResults:\n'
                jq -r '.[] | select(."ожидание") | (32768 - ."вход"."результат"[2]) | ".word \(.)"' fused.json
                printf '.LchainResultsEnd:\n'
                printf '.section .bss.probe,"aw",%%nobits\n.balign 16\n.LbuiltGraph: .space %d\n' "$size"
            } > "$cases"
            [[ $(grep -Fc '.quad .LbuiltGraph' "$cases") == "$count" ]] || {
                echo 'Пропущены входы построенного графа' >&2
                exit 1
            }
            # Меняем только эталоны. Входы и программа одинаковы во всех четырёх загрузках.
            { printf '!'; tail -c +2 expected.graph; } > wrong.graph
            jq -cj '.[0]=1' bytes-0 > wrong-0
            for probe in runtime graph bytes result; do
                case "$probe" in
                    runtime) pattern='' ;;
                    graph) pattern='s|/expected.graph"|/wrong.graph"|' ;;
                    bytes) pattern='s|/bytes-0"|/wrong-0"|' ;;
                    result) pattern='s/^\.word 32768$/.word 32767/' ;;
                esac
                sed "$pattern" "$cases" > "$output/probe.S"
                if [[ $probe != runtime ]] && cmp -s "$cases" "$output/probe.S"; then exit 1; fi
                "$llvm_bin/clang" --target=aarch64-none-elf -I "$shared/ARM64" -I "$source_dir" \
                    "${guest_args[@]}" -DFUMA_VZ_EVALUATOR_SUITE "-DFUMA_GUEST_COUNT=$((count+1))" "-DFUMA_CHAIN_SIZE=$size" \
                    "-DFUMA_PROBE_$probe" "-DFUMA_GUEST_CASES=\"$output/probe.S\"" -c "$source_dir/загрузка.S" -o "$output/vz-evaluator-boot.o"
                source "$output/link.sh"
                timeout -s KILL 15 "$output/vz" --проверить-arm64 "$image" | cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
                echo "PASS sub-chain-$probe"
            done
        ); fi
        jq -cj '[.,.]' reduce-next.out > same.graph
        graph_case continuation "$feedback/сверить-продолжение.fuma" same.graph
        for plan in страницы-программы разделить-страницы; do extract_graph "$feedback/$plan.fuma"; echo; done | jq -scj . > plan.graph
        graph_case page-join "$feedback/связать-заявку-программы.fuma" plan.graph
        jq -cj '{"собрать":true,"программа":.,"замена":["истина"]}' "$feedback/страницы-программы.fuma" > journal.input
        graph_case develop "$feedback/развить-журнал.json" journal.input
        graph_case translate "$p/три-исполнителя/переводчик.json" "$p/три-исполнителя/программа.json"
        jq -e '.==1' continuation.out >/dev/null
        jq -e '(."переменные"|length)==3' page-join.out >/dev/null
        jq -e '."шаги"[0]."аргументы"."граф"."результат"==["истина"]' develop.out >/dev/null
        jq -j '.arm64' translate.out | cmp - "$p/три-исполнителя/Вычисление.s"
        jq -j '.swift' translate.out | cmp - "$p/три-исполнителя/Вычисление.swift"
        )
    fi
    for edit in '.[0]."значение"[2]=2' '.[1]."значение"[2]=7' '.[1]."значение"[3]=256' \
        '.[1]."значение"[3]=["переменная","а"]' '.+=[(.[1]|."имя"="в")]' \
        '.+=[(.[0]|."имя"="в")]' '.+=[(.[0]|."имя"="в"|."значение"[1]=9)]'; do
        jq ".\"шаги\"[0].\"аргументы\".\"граф\".\"переменные\" |= ($edit)" region.fuma > invalid-region.fuma
        if node "$here/выпустить-граф-json-a64.mjs" invalid-region.fuma region.json > invalid-region.c 2> invalid-region.err; then exit 1; fi
        grep -Fxq 'Error: право-записи' invalid-region.err
        [[ ! -s invalid-region.c ]]
    done
    literal_dir="$p/ограниченный-свифт-литерал"
    jq -e '[."случаи"[] | {"вход":(."входJSON"|fromjson)} +
        (."ожидается" | if .exit==0 then {"ожидание":."значение"} else {"отказ":."код"} end)]
        | select(length==11)' "$literal_dir/ожидания.json" > literals.json
    check_graph "$literal_dir/определение.json" literals.json scalar-literal
    cat > literal-array.json <<'JSON'
[
    {"вход":[],"ожидание":"\"\""},
    {"вход":[65,0,34,92],"ожидание":"\"\\u{000041}\\u{000000}\\u{000022}\\u{00005c}\""},
    {"вход":[101,769,128512],"ожидание":"\"\\u{000065}\\u{000301}\\u{01f600}\""},
    {"вход":[55295,57344,1114111],"ожидание":"\"\\u{00d7ff}\\u{00e000}\\u{10ffff}\""},
    {"вход":[-1],"отказ":"диапазон-JSON"},
    {"вход":[65,55296],"отказ":"диапазон-JSON"},
    {"вход":[57343],"отказ":"диапазон-JSON"},
    {"вход":[1114112],"отказ":"диапазон-JSON"}
]
JSON
    check_graph "$literal_dir/литерал-из-скаляров.json" literal-array.json translator-scalars
    join_dir="$p/соединение-строк-для-транслятора"
    jq -e '[."случаи"[] | {"вход":."вход"} +
        (if .exit==0 then {"ожидание":(.stdout|fromjson)}
         elif .exit==1 then {"отказ":(.stderr|fromjson|."код")}
         else error("Неизвестный исход") end)] | select(length==9)' "$join_dir/ожидания.json" > join.json
    check_graph "$join_dir/определение.json" join.json translator-join
    jq -es '.[1] as $e | .[2] as $l | .[0] | ."определения" +=
        [($e | {"идентификатор","версия","вход":"объект","выход":"строка","граф":."шаги"[0]."аргументы"."граф"}), $l."определения"[]]' \
        "$join_dir/программа-swift.json" "$join_dir/выражение-swift.json" "$literal_dir/литерал-из-скаляров.json" > program.fuma
    cat > program-body.json <<'JSON'
[
    {"вид":"вход","тело":"вход"},
    {"вид":"строка","значение":"A😀","тело":"try машина.строка(\"\\u{000041}\\u{01f600}\")"}
]
JSON
    jq '[.[] | {"вход":{"последовательность":[(del(."тело") + {"номер":0})],"результат":0,"определения":[]},
        "ожидание":("import FUMStructuringOperatorMemory\nfunc выполнитьГраф(_ вход: String, пределы: ПределыИсполнения = .init()) throws -> String {\n  try МашинаГрафаSwift.исполнить(вход, пределы: пределы) { машина, вход in\n    let элементы: [ЗначениеГрафаJSON] = []\n    func узел0(_ элементы: [ЗначениеГрафаJSON]) throws -> ЗначениеГрафаJSON { try машина.узел { " + ."тело" + " } }\n    return try узел0(элементы)\n  }\n}\n")}]' program-body.json > program.json
    check_graph program.fuma program.json translator-program
    jq -ces '.[1] as $m | .[0] |
        ."определения" += [$m."определения"[], ($m | {"идентификатор","версия","вход":"объект","выход":"объект","граф":."шаги"[0]."аргументы"."граф"}),
            {"идентификатор":"выпуск-функции","версия":1,"вход":"объект","выход":"строка","граф":."шаги"[0]."аргументы"."граф"}] |
        ."шаги"[0]."аргументы"."граф" |= (."переменные"=[] | ."результат"=
            ["вызвать","выпуск","выпуск-функции",1,["вызвать","разбор","разметка-листа",1,["переменная","вход"]]])' \
        program.fuma "$join_dir/разметка.json" > source.fuma
    jq 'def graph($r): {"схема":"fuma.граф-JSON.2","числа":"целые64-без-дробей","переменные":[],"результат":$r};
        [(.[0] | ."вход"=graph(["переменная","вход"])), (.[1] | ."вход"=graph("A😀")),
         {"вход":graph(["переменная","нет"]),"отказ":"схема"},
         {"вход":(graph("A") | ."переменные"=[{"имя":"вход","значение":"B"}]),"отказ":"диапазон-JSON"},
         {"вход":(graph("A") | ."схема"="иная"),"отказ":"диапазон-JSON"}]' program.json > source.json
    check_graph source.fuma source.json translator-source
    jq '.[0]."вход" as $g | [
        {"вход":($g | ."переменные"=[{"имя":"x","значение":["переменная","вход"]}] |
            ."результат"=["соединить",["переменная","x"],":",["переменная","x"]]),
         "план":{"определения":[],"результат":5,"последовательность":[
            {"номер":0,"вид":"вход"},{"номер":1,"вид":"связь","ссылка":0},
            {"номер":2,"вид":"переменная","ссылка":1},{"номер":3,"вид":"строка","значение":":"},
            {"номер":4,"вид":"переменная","ссылка":1},
            {"номер":5,"вид":"операция","вызов":{"операция":"соединить","ссылки":[2,3,4],"с-окружением":true}}]}}
        ]' source.json > bindings.json
    jq '.[0]."вход" as $g | ($g | ."переменные"+=[{"имя":"y","значение":["переменная","x"]}] |
        ."результат"=["переменная","y"]) as $chain |
        [ {"вход":$g,"ожидание":.[0]."план"},
          {"вход":$chain,"ожидание":{"определения":[],"результат":4,"последовательность":[
            {"номер":0,"вид":"вход"},{"номер":1,"вид":"связь","ссылка":0},
            {"номер":2,"вид":"переменная","ссылка":1},{"номер":3,"вид":"связь","ссылка":2},
            {"номер":4,"вид":"переменная","ссылка":3}]}},
          {"вход":($g | ."переменные"[0]."имя"="" | ."результат"="A"),"отказ":"диапазон-JSON"},
          {"вход":($chain | ."переменные" |= reverse),"отказ":"диапазон-JSON"},
          {"вход":($chain | ."переменные"[1]."имя"="x" | ."результат"="A"),"отказ":"диапазон-JSON"},
          {"вход":($g | ."результат"=["соединить"]),"отказ":"диапазон-JSON"}]' bindings.json > layout.json
    check_graph "$join_dir/разметка.json" layout.json translator-bindings
    jq -s '.[0][0]."ожидание" as $base | [ {"вход":.[1][0]."вход","ожидание":(
        ($base | split("    return")[0]) +
        "    let значение1 = try узел0(элементы)\n" +
        (["значение1","try машина.строка(\"\\u{00003a}\")","значение1",
          "try машина.применить(\"соединить\", [try узел2(элементы), try узел3(элементы), try узел4(элементы)])"]
         | to_entries | map("    func узел\(.key+2)(_ элементы: [ЗначениеГрафаJSON]) throws -> ЗначениеГрафаJSON { try машина.узел { \(.value) } }\n") | join("")) +
        "    return try узел5(элементы)\n  }\n}\n")} ]' program.json bindings.json > composed.json
    check_graph source.fuma composed.json translator-composed
    # Оба самостоятельных графа должны принимать одинаковые имена и арности.
    jq -es 'def bounds: [.. | objects | select(has("соединить-строки") and has("если"))] |
            select(length==1) | .[0];
        (.[0] | bounds) == (.[1] | bounds)' "$join_dir/разметка.json" "$join_dir/выражение-swift.json" >/dev/null
    jq 'def op($n;$name;$refs): {"номер":$n,"вид":"операция","вызов":{"операция":$name,"ссылки":$refs,"с-окружением":true}};
        def s($n;$v): {"номер":$n,"вид":"строка","значение":$v};
        def test($r;$nodes): {"вход":(.[0]."вход" | ."результат"=$r),
            "ожидание":{"последовательность":$nodes,"результат":(($nodes|length)-1),"определения":[]}};
        [test(["соединить-строки",":",["массив","a","b"]];
            [s(0;":"),s(1;"a"),s(2;"b"),op(3;"массив";[1,2]),op(4;"соединить-строки";[0,3])]),
         test(["равно",["соединить","a","b"],["соединить","b","a"]];
            [s(0;"a"),s(1;"b"),op(2;"соединить";[0,1]),s(3;"b"),s(4;"a"),op(5;"соединить";[3,4]),op(6;"равно";[2,5])]),
         test(["соединить-строки","",["массив"]];[s(0;""),op(1;"массив";[]),op(2;"соединить-строки";[0,1])]),
         test(["если",["истина"],"да","нет"];[op(0;"истина";[]),s(1;"да"),s(2;"нет"),op(3;"если";[0,1,2])]),
         test(["соединить","a","b","c","d"];[s(0;"a"),s(1;"b"),s(2;"c"),s(3;"d"),op(4;"соединить";[0,1,2,3])]),
         {"вход":(.[0]."вход" | ."результат"=["равно","a"]),"отказ":"диапазон-JSON"}
        ]' source.json > nested.json
    check_graph "$join_dir/разметка.json" nested.json translator-nested
    jq -s '.[0][0]."ожидание" as $base | [ {"вход":.[1][0]."вход","ожидание":(
        ($base | split("    func узел0")[0]) +
        (["try машина.строка(\"\\u{00003a}\")","try машина.строка(\"\\u{000061}\")","try машина.строка(\"\\u{000062}\")",
          "try машина.применить(\"массив\", [try узел1(элементы), try узел2(элементы)])",
          "try машина.применить(\"соединить-строки\", [try узел0(элементы), try узел3(элементы)])"]
         | to_entries | map("    func узел\(.key)(_ элементы: [ЗначениеГрафаJSON]) throws -> ЗначениеГрафаJSON { try машина.узел { \(.value) } }\n") | join("")) +
        "    return try узел4(элементы)\n  }\n}\n")} ]' program.json nested.json > nested-program.json
    check_graph source.fuma nested-program.json translator-nested-program
    jq 'def op($n;$name;$refs): {"номер":$n,"вид":"операция","вызов":{"операция":$name,"ссылки":$refs,"с-окружением":true}};
        def s($n;$v): {"номер":$n,"вид":"строка","значение":$v};
        def x($n;$r): {"номер":$n,"вид":"переменная","ссылка":$r};
        def bind($n): {"номер":$n,"вид":"связь","ссылка":($n-1)};
        (.[0]."вход" | ."переменные"=[
          {"имя":"x","значение":["соединить","a","b"]},
          {"имя":"y","значение":["соединить-строки",":",["массив",["переменная","x"],"c"]]}] |
          ."результат"=["соединить",["переменная","y"],["переменная","x"]]) as $g |
        [{"вход":$g,"ожидание":{"определения":[],"результат":12,"последовательность":[
          s(0;"a"),s(1;"b"),op(2;"соединить";[0,1]),bind(3),
          s(4;":"),x(5;3),s(6;"c"),op(7;"массив";[5,6]),op(8;"соединить-строки";[4,7]),bind(9),
          x(10;9),x(11;3),op(12;"соединить";[10,11])]}},
         {"вход":($g | ."переменные"[0]."значение"[1]=["переменная","x"]),"отказ":"диапазон-JSON"},
         {"вход":($g | ."переменные"[0]."значение"[2]=["переменная","y"]),"отказ":"диапазон-JSON"}]' source.json > bound.json
    check_graph "$join_dir/разметка.json" bound.json translator-bound
    jq '.[0]."вход" as $g | [8,9,64,65] | map(. as $n |
        {"вход":($g | ."переменные"=[] | ."результат"=["массив"]+[range($n)|["истина"]])} +
        (if $n>64 then {"отказ":"диапазон-JSON"} else
         {"ожидание":{"определения":[],"результат":$n,"последовательность":
         ([range($n)|{"номер":.,"вид":"операция","вызов":{"операция":"истина","ссылки":[],"с-окружением":true}}]+
          [{"номер":$n,"вид":"операция","вызов":{"операция":"массив","ссылки":[range($n)],"с-окружением":true}}])}} end))' bound.json > wide.json
    check_graph "$join_dir/разметка.json" wide.json translator-wide
    jq '.[0]."вход" as $g | [9,64,65] | map(. as $n |
        {"вход":($g | ."переменные"=[range($n)|{"имя":"x\(.)","значение":"A"}] | ."результат"=["переменная","x\($n-1)"])} +
        (if $n>64 then {"отказ":"диапазон-JSON"} else
         {"ожидание":{"определения":[],"результат":($n*2),"последовательность":
          ([range($n)|{"номер":(.*2),"вид":"строка","значение":"A"},{"номер":(.*2+1),"вид":"связь","ссылка":(.*2)}]+
          [{"номер":($n*2),"вид":"переменная","ссылка":($n*2-1)}])}} end))' bound.json > many.json
    check_graph "$join_dir/разметка.json" many.json translator-many
    jq 'def op($n;$name;$refs): {"номер":$n,"вид":"операция","вызов":{"операция":$name,"ссылки":$refs,"с-окружением":true}};
        def s($n;$v): {"номер":$n,"вид":"строка","значение":$v};
        .[0]."вход" as $g |
        [{"вход":($g | ."результат"=["равно",["соединить","a",["соединить","b","c"]],["соединить",["соединить","a","b"],"c"]]),
          "ожидание":{"определения":[],"результат":10,"последовательность":[
            s(0;"a"),s(1;"b"),s(2;"c"),op(3;"соединить";[1,2]),op(4;"соединить";[0,3]),
            s(5;"a"),s(6;"b"),op(7;"соединить";[5,6]),s(8;"c"),op(9;"соединить";[7,8]),op(10;"равно";[4,9])]}},
         {"вход":($g | ."результат"=(reduce range(15) as $i ("x"; ["в-строку",.]))),
          "ожидание":{"определения":[],"результат":15,"последовательность":
            ([s(0;"x")]+[range(1;16)|op(.;"в-строку";[.-1])])}},
         {"вход":($g | ."результат"=["массив"]+[range(64)|["в-строку","x"]]),
          "ожидание":{"определения":[],"результат":128,"последовательность":
            ([range(64)|s(.*2;"x"),op(.*2+1;"в-строку";[.*2])]+[op(128;"массив";[range(64)|.*2+1])])}},
         {"вход":($g | ."переменные"=[{"имя":"x","значение":["соединить",["соединить",["соединить","a","b"],"c"],"d"]}] |
            ."результат"=["переменная","x"]),
          "ожидание":{"определения":[],"результат":8,"последовательность":[
            s(0;"a"),s(1;"b"),op(2;"соединить";[0,1]),s(3;"c"),op(4;"соединить";[2,3]),s(5;"d"),
            op(6;"соединить";[4,5]),{"вид":"связь","номер":7,"ссылка":6},{"вид":"переменная","номер":8,"ссылка":7}]}},
         ((14,15) as $n | {"вход":($g | ."результат"=(reduce range($n) as $i (["истина"]; ["не-null",.]))),
          "ожидание":{"определения":[],"результат":$n,"последовательность":
            ([op(0;"истина";[])]+[range(1;$n+1)|op(.;"не-null";[.-1])])}}),
         {"вход":($g | ."результат"="A"),"ожидание":{"определения":[],"последовательность":[s(0;"A")],"результат":0}},
         {"вход":($g | ."результат"=["массив",["массив",["равно","a"]]]),"отказ":"диапазон-JSON"}]' source.json > deep.json
    check_graph "$join_dir/разметка.json" deep.json translator-deep
    jq -s 'def call($n): "try узел\($n)(элементы)";
        def literal($code): "try машина.строка(\"\\u{\($code)}\")";
        def apply($name;$refs): "try машина.применить(\"\($name)\", [\($refs|map(call(.))|join(", "))])";
        def line: if .value==null then "    let значение\(.key) = \(call(.key-1))\n"
            else "    func узел\(.key)(_ элементы: [ЗначениеГрафаJSON]) throws -> ЗначениеГрафаJSON { try машина.узел { \(.value) } }\n" end;
        def functionText($body):
          (.[0][0]."ожидание" | split("    func узел0")[0]) +
          ($body | to_entries | map(line) | join("")) +
          "    return try узел\(($body|length)-1)(элементы)\n  }\n}\n";
        [{"вход":.[1][0]."вход","ожидание":functionText([literal("000061"),literal("000062"),apply("соединить";[0,1]),null,
            literal("00003a"),"значение3",literal("000063"),apply("массив";[5,6]),apply("соединить-строки";[4,7]),null,
            "значение9","значение3",apply("соединить";[10,11])])},
         {"вход":.[2][1]."вход","ожидание":functionText([literal("000078")]+[range(15)|apply("в-строку";[.])])},
         ((11,12,15) as $n |
          {"вход":(.[2][1]."вход" | ."результат"=(reduce range($n) as $i ("x";["массив",.]))),
           "ожидание":functionText([literal("000078")]+[range($n)|apply("массив";[.])])}),
         {"вход":.[2][-3]."вход","ожидание":functionText([apply("истина";[])]+[range(15)|apply("не-null";[.])])}]' program.json bound.json deep.json > bound-program.json
    check_graph source.fuma bound-program.json translator-bound-program
    jq '."определения"=[] | ."шаги"[0]."аргументы"."граф" |=
        (."переменные"=[] | ."результат"=["длина",["путь",["переменная","вход"],"ряд"]])' \
        "$join_dir/разметка.json" > count.fuma
    # Корневой объект и массив занимают два узла. Ключ «ряд» не занимает узел.
    jq -n '[8190,8191,8192,0] | map(. as $n | {"вход":{"ряд":[range($n)|0]}} +
        {"ожидание":$n})' > count.json
    check_graph count.fuma count.json translator-node-count
    # В одном образе проверяем полное заполнение, нехватку и следующий вход.
    cat > raw-cells.json <<'JSON'
[
  {"входJSON":"{\"ряд\":[0,1,2]}","ожидание":3},
  {"входJSON":"{\"ряд\":[[0,1],2]}","отказ":"нехватка-ячеек"},
  {"входJSON":"{\"ряд\":[[[[0]]]]}","отказ":"нехватка-ячеек"},
  {"входJSON":"{\"ряд\":[{\"x\":0}]}","ожидание":1},
  {"входJSON":"{\"ряд\":[[0],]}","отказ":"схема"},
  {"входJSON":"{\"ряд\":[]}","ожидание":0}
]
JSON
    (profile=(-DFUMA_GRAPH_CELL_LIMIT=5); check_graph count.fuma raw-cells.json translator-raw-cells)
    # Вход остаётся строкой до разбора байтов в госте.
    jq 'map({"входJSON":(."вход"|tojson),"ожидание"})' bound-program.json > raw-program.json
    check_graph source.fuma raw-program.json translator-raw
    jq '."шаги"[0]."аргументы"."граф"."результат"=["переменная","вход"]' count.fuma > identity.fuma
    cat > raw.json <<'JSON'
[
  {"входJSON":" \n{\"a\": [true, false, null, {}, [], -0],\"строка\":\"\\uD83D\\uDE00\\u0000\\n\"}\r","ожидание":{"a":[true,false,null,{},[],0],"строка":"😀\u0000\n"}},
  {"входJSON":"-9223372036854775808","ожидание":-9223372036854775808},
  {"входJSON":"9223372036854775807","ожидание":9223372036854775807},
  {"входJSON":"9223372036854775808","отказ":"схема"},
  {"входJSON":"-9223372036854775809","отказ":"схема"},
  {"входJSON":"01","отказ":"схема"},
  {"входJSON":"1.0","отказ":"схема"},
  {"входJSON":"1e2","отказ":"схема"},
  {"входJSON":"{}[]","отказ":"схема"},
  {"входJSON":"{\"a\":1,\"\\u0061\":2}","отказ":"повтор-поля"},
  {"входJSON":"[1,]","отказ":"схема"},
  {"входJSON":"{\"x\":}","отказ":"схема"},
  {"входJSON":"\"\\ud800\"","отказ":"схема"},
  {"входJSON":"\"\\udc00\"","отказ":"схема"},
  {"входJSON":"\"\\u005c\\\"\"","ожидание":"\\\""}
]
JSON
    check_graph identity.fuma raw.json graph-json-bytes
    jq -n '[("{\"é\":1,\"e\\u0301\":2}","{\"й\":1,\"и\\u0306\":2}","{\"각\":1,\"각\":2}","{\"a\\u0315\\u0300\":1,\"à\\u0315\":2}") | {"входJSON":.,"отказ":"повтор-поля"}]' > keys.json
    jq '. + [{"входJSON":"{\"ﬁ\":1,\"fi\":2,\"e\\u0301\":{\"é\":3}}","ожидание":{"ﬁ":1,"fi":2,"é":{"é":3}}},
        {"входJSON":"{\"a\\u0301\\u0300\":1,\"a\\u0300\\u0301\":2}","ожидание":{"á̀":1,"à́":2}}]' keys.json > unicode-keys.json
    check_region identity.fuma unicode-keys.json canonical-keys
    jq '."шаги"[0]."аргументы"."граф"."результат"=["массив",["путь-или-null",["переменная","вход"],"é"],["путь-или-null",["переменная","вход"],"e\u0301"]]' identity.fuma > lookup.fuma
    jq -n '[{"входJSON":"{\"e\\u0301\":7}","ожидание":[null,7]},{"входJSON":"{\"é\":8}","ожидание":[8,null]}]' > lookup.json
    check_region lookup.fuma lookup.json lookup-key
    jq '."шаги"[0]."аргументы"."граф"."результат"=["индекс-равных",["переменная","вход"]]' identity.fuma > group.fuma
    jq -n '[{"входJSON":"[{\"é\":1},{\"e\\u0301\":1},{\"\\u00e9\":1},{\"é\":1}]","ожидание":[0,1,0,1]},
        {"входJSON":"[\"é\",\"e\\u0301\",\"\\u00e9\",\"é\",{\"a\":1,\"b\":2},{\"b\":2,\"a\":1},true,1,null,false,0]","ожидание":[0,1,0,1,4,4,6,7,8,9,10]},
        (("{}","null","1","false","\"a\"") | {"входJSON":.,"отказ":"схема"})]' > group.json
    check_region group.fuma group.json group-key
    jq '["переменная","вход"] as $x |
        ."шаги"[0]."аргументы"."граф"."результат"=["массив",
            ["без-элемента",["путь",$x,0],["путь",$x,1]],["путь",$x,0]]' identity.fuma > remove-at.fuma
    jq -n '[[null,{"a":[1]},false] as $a |
        {"вход":[$a,0],"ожидание":[[{"a":[1]},false],$a]},
        {"вход":[$a,1],"ожидание":[[null,false],$a]},
        {"вход":[$a,2],"ожидание":[[null,{"a":[1]}],$a]},
        ([$a,-1],[$a,3],[[],0] | {"вход":.,"отказ":"путь-JSON"}),
        ((null,false,1,"",{}) | {"вход":[.,0],"отказ":"схема"}),
        ((null,false,"1",{},[]) | {"вход":[$a,.],"отказ":"схема"})]' > remove-at.json
    check_region remove-at.fuma remove-at.json remove-at
    jq '["переменная","вход"] as $x |
        ."шаги"[0]."аргументы"."граф"."результат"=["соединить-массивы",["путь",$x,0],["путь",$x,1],["путь",$x,2]]' identity.fuma > concat.fuma
    jq -n '[{"вход":[[1],[],[null,[2]]],"ожидание":[1,null,[2]]},
        (range(3) as $i | (null,false,1,"",{}) as $bad |
            {"вход":([[1],[2],[3]] | .[$i]=$bad),"отказ":"схема"})]' > concat.json
    check_region concat.fuma concat.json concat-types
    jq '["переменная","вход"] as $x |
        ."шаги"[0]."аргументы"."граф"."результат"=["соединить",["путь",$x,0],["путь",$x,1],["путь",$x,2]]' identity.fuma > join-parts.fuma
    jq -n '[{"вход":["ё","","字"],"ожидание":"ё字"},
        (range(3) as $i | (null,false,1,[],{}) as $bad |
            {"вход":(["a","b","c"] | .[$i]=$bad),"отказ":"тип-строки"})]' > join-parts.json
    # Эталон ядра для нестроки в scalar-literal отличается от диагностики интерпретатора.
    jq 'map(if has("отказ") then ."отказ"="схема" else . end)' join-parts.json > join-host.json
    check_region_host join-parts.fuma join-host.json
    check_graph join-parts.fuma join-parts.json join-parts
    jq '."шаги"[0]."аргументы"."граф"."результат"=["массив",
        ["соединить-массивы"],(["соединить-массивы"] + [range(64) | ["массив",.]]),
        ["массив"],(["массив"] + [range(64)]),
        ["соединить","a"],(["соединить"] + [range(64) | tostring])]' identity.fuma > concat-bounds.fuma
    jq -n '[{"вход":null,"ожидание":[[],[range(64)],[],[range(64)],"a",
        "0123456789101112131415161718192021222324252627282930313233343536373839404142434445464748495051525354555657585960616263"]}]' > concat-bounds.json
    check_region concat-bounds.fuma concat-bounds.json concat-bounds
    reject_arity() {
        local op=$1
        shift
        if [[ -n ${FUMA_MESH_PROBE:-} ]]; then
            if printf null | "$FUMA_MESH_PROBE" исполнить --определение arity.fuma --вход текст > arity-host.out 2> arity-host.err; then exit 1; fi
            jq -e '."код"=="граф"' arity-host.err >/dev/null
        fi
        if node "$here/выпустить-граф-json-a64.mjs" arity.fuma concat-bounds.json "$@" > arity.c 2> arity.err; then exit 1; fi
        grep -Fxq "Error: Арность $op" arity.err
        [[ ! -s arity.c ]]
    }
    for op in соединить-массивы массив соединить; do
        for n in 65 0; do
            if [[ $n == 0 && $op != соединить ]]; then continue; fi
            jq --arg op "$op" --argjson n "$n" '
                ."шаги"[0]."аргументы"."граф"."результат"=([$op] +
                    [range($n) | if $op=="соединить-массивы" then ["массив"] else "a" end])' identity.fuma > arity.fuma
            reject_arity "$op"
        done
    done
    echo "PASS collection-arity"
    jq '."шаги"[0]."аргументы"."граф"."результат"=["массив",["заменить-графемы","abc",0,1,"x"],["заменить-графемы-с-правкой","abc",0,1,"x"],["заменить-графемы-с-правкой","abc",0,1,"x",1]]' identity.fuma > edit-arity.fuma
    jq -n '{"текст":"xbc","позиция":1} as $x |
        ($x + {"правка":{"началоБайт":0,"конецБайт":1,"байтовВставки":1}}) as $y |
        [{"вход":null,"ожидание":[$x,$y,($y + {"конецВыделения":1})]}]' > edit-arity.json
    (
        repo=$root
        graph_options=()
        editor_flags=()
        source "$p/правила-unicode/профиль-редактора.sh"
        source_dir=$here
        llvm_bin=$llvm
        source "$here/собрать-графемы.sh"
        build_editor_ucd "$d"
        link+=(-pie --no-dynamic-linker --gc-sections "$d/графемы.o" "$d/байты.o")
        profile+=(-DFUMA_EDITOR_PIE -ffunction-sections -fdata-sections "${editor_flags[@]}")
        check_region edit-arity.fuma edit-arity.json edit-arity "${graph_options[@]}"
    )
    jq '."шаги"[0]."аргументы"."граф"."результат" |= (.[1] + [1])' edit-arity.fuma > arity.fuma
    reject_arity заменить-графемы --профиль-редактора
    echo "PASS edit-arity-rejection"
    jq '."шаги"[0]."аргументы"."граф"."результат"=(["разбить-диапазон-после-замены"]+[range(5)|["путь",["переменная","вход"],.]])' identity.fuma > split.fuma
    jq -n 'def part($a;$b;$c):{"начало":$a,"конец":$b,"началоДоЗамены":$c};
        [{"вход":[0,10,3,7,2],"ожидание":[part(0;3;0),part(3;5;null),part(5;10;7)]},
         {"вход":[1,6,2,2,3],"ожидание":[part(1;2;1),part(2;5;null),part(5;6;2)]},
         {"вход":[0,5,2,4,0],"ожидание":[part(0;2;0),part(2;5;4)]},
         {"вход":[4,6,2,3,5],"ожидание":[part(4;6;null)]},
         {"вход":[7,9,1,4,2],"ожидание":[part(7;9;8)]},
         {"вход":[1,2,3,4,2],"ожидание":[part(1;2;1)]},
         {"вход":[4,4,3,7,2],"ожидание":[]},
         {"вход":[0,2,1,2,false],"отказ":"схема"},
         (([-1,2,1,2,1],[2,1,0,1,1],[0,2,-1,1,1],[0,2,2,1,1],[0,2,1,2,-1])|{"вход":.,"отказ":"диапазон-JSON"}),
         {"входJSON":"[0,2,1,9223372036854775807,0]","отказ":"диапазон-JSON"},
         {"входJSON":"[0,0,1,1,9223372036854775807]","отказ":"диапазон-JSON"}]' > split.json
    check_region split.fuma split.json split-after-replace
    # Эталон перебирает раскраски целиком, не объединяя частичные минимумы.
    node <<'PROPERTIES'
const fs = require('node:fs');
const edges = [[0,1],[0,2],[1,2],[0,3],[1,3],[2,3]];
const select = (list,mask) => list.filter((_,i)=>mask & (1<<i));
function direct(n,links,last=1) {
    const rows = Array.from({length:n===8?16:4},()=>[Infinity,Infinity]);
    for (let x=0;x<2**n;x++) {
        const bits = Array.from({length:n},(_,i)=>(x>>i)&1);
        const row = rows[n===8 ? (x&3)|((x>>2)&12) : bits[0]+2*bits[last]];
        const parity = bits.reduce((a,b)=>a^b);
        const cost = links.filter(([a,b])=>bits[a]!==bits[b]).length;
        row[parity] = Math.min(row[parity],cost);
    }
    return rows;
}
const groups = Array.from({length:64},(_,i)=>({вход:i,ожидание:direct(4,select(edges,i))}));
if (new Set(groups.map(x=>JSON.stringify(x.ожидание))).size!==19) throw Error('Классы групп');
fs.writeFileSync('properties.json',JSON.stringify(groups));
function permutations(xs) {
    if(!xs.length) return [[]];
    return xs.flatMap(x=>permutations(xs.filter(y=>y!==x)).map(p=>[x,...p]));
}
const tables4=groups.map(g=>g.ожидание.flat());
const catalog=new Set(tables4.map(t=>t.join()));
let fixed=0, family=0;
for(const perm of permutations([0,1,2,3,4,5,6,7])) {
    if(tables4.every(t=>perm.every((j,i)=>t[i]===t[j]))) fixed++;
    if(tables4.every(t=>catalog.has(perm.map(j=>t[j]).join()))) family++;
}
if(fixed!==16 || family!==32) throw Error('Симметрии таблиц четырёх точек');
for(const [mask,t] of tables4.entries()) {
    const swapped=edges.reduce((m,[a,b],i)=>m|(((mask>>i)&1)<<edges.findIndex(
        ([u,v])=>(u===(a^2)&&v===(b^2))||(v===(a^2)&&u===(b^2)))),0);
    if(!t.every((cost,i)=>cost===tables4[swapped][i^((i&1)<<1)]))
        throw Error('Обмен пар на графе '+mask);
}
// Номер класса задаёт первая маска в порядке перебора.
function distinguish(tables,edgeCount,expected) {
    const initial=new Map();
    let labels=tables.map((t,m)=>{
        const key=JSON.stringify(t);
        if(!initial.has(key)) initial.set(key,m);
        return initial.get(key);
    });
    for(const [step,count] of expected.entries()) {
        const classes=new Map();
        const next=labels.map((label,m)=>{
            const signature=JSON.stringify([label,...Array.from({length:edgeCount},(_,i)=>labels[m&~(1<<i)])]);
            if(!classes.has(signature)) classes.set(signature,m);
            return classes.get(signature);
        });
        if(classes.size!==count) throw Error('Классы после отзывов');
        if(step===expected.length-1 && next.some((v,i)=>v!==labels[i]))
            throw Error('Смена представителей');
        labels=next;
    }
    const zero=tables.map(t=>t.flat().map(c=>c===0));
    const essential=new Int32Array(tables.length);
    const costs=[];
    for(const [m,allowed] of zero.entries()) {
        const row=allowed.map(ok=>ok?0:Infinity);
        for(let bits=m;bits;bits&=bits-1) {
            const edge=bits&-bits, sub=m^edge;
            essential[m]|=essential[sub];
            if(allowed.some((v,i)=>v!==zero[sub][i])) essential[m]|=edge;
            for(let i=0;i<row.length;i++) row[i]=Math.min(row[i],1+costs[sub][i]);
        }
        costs.push(row);
        if(essential[m]!==labels[m]) throw Error('Существенные связи '+m);
        if(tables[m].flat().some((c,i)=>c!==row[i])) throw Error('Цена по достижимости '+m);
    }
    // Дополняем до полного графа, оставляя ровно одно ребро неизвестным.
    const n=(1+Math.sqrt(1+8*edgeCount))/2, full=tables.length-1;
    for(let m=0;m<=full;m++) {
        let recovered=0;
        for(let bit=1;bit<=full;bit*=2) {
            const table=tables[m|(full^bit)];
            const cost=table[bit===1?1:0][1];
            if(cost===n-1) recovered|=bit;
            else if(cost!==n-2) throw Error('Цена неполного графа');
        }
        if(recovered!==m) throw Error('Восстановление добавлениями '+m);
    }
    return labels;
}
const representatives=distinguish(groups.map(g=>g.ожидание),6,[48,48]);
const withdrawals=[];
for(let m=0;m<64;m++) for(let remove=0;remove<64;remove++) {
    const rest=m&~remove;
    if(representatives[representatives[m]&~remove]!==representatives[rest]) throw Error('Переход класса');
    withdrawals.push({вход:[m,remove],ожидание:[representatives[rest],groups[rest].ожидание]});
}
fs.writeFileSync('withdrawals.json',JSON.stringify(withdrawals));
const edits=[];
for(let m=0;m<64;m++) for(let add=0;add<64;add++) {
    for(let remove=0;remove<64;remove++) {
        if((remove&add) && remove!==63) continue;
        const next=edges.reduce((mask,_,i)=>{
            const bit=1<<i;
            return (add&bit)||((m&bit)&&!(remove&bit)) ? mask+bit : mask;
        },0);
        edits.push({вход:[m,remove,add],ожидание:[next,groups[next].ожидание]});
    }
}
fs.writeFileSync('edits.json',JSON.stringify(edits));
// Любая история правок для каждого ребра оставляет последнее действие.
const policies=[];
const observations=groups.map(g=>JSON.stringify(g.ожидание));
for(let allowed=0;allowed<64;allowed++) {
    const seen=new Map();
    for(let m=0;m<64;m++) {
        const answers=[];
        for(let add=allowed;;add=(add-1)&allowed) {
            for(let remove=0;remove<64;remove++) if(!(remove&add))
                answers.push(observations[(m&~remove)|add]);
            if(!add) break;
        }
        const signature=answers.join(',');
        if(!seen.has(signature)) seen.set(signature,m);
        const minimum=seen.get(signature);
        if(minimum!==(m&representatives[m|allowed])) throw Error('Представитель при ограниченных добавлениях');
        policies.push({вход:[m,allowed],ожидание:minimum});
    }
    const cross=allowed&30;
    if(seen.size!==(cross===0?48:(cross&(cross-1))===0?60:64)) throw Error('Число состояний');
    const keep=m=>policies[64*allowed+m].ожидание;
    for(let m=0;m<64;m++) for(let bit=1;bit<64;bit*=2) {
        if(keep(keep(m)&~bit)!==keep(m&~bit)) throw Error('Отзыв после свёртки');
        if((allowed&bit) && keep(keep(m)|bit)!==keep(m|bit)) throw Error('Добавление после свёртки');
    }
}
fs.writeFileSync('policies.json',JSON.stringify(policies));
const changes=[],encodeCases=[],decodeCases=[],counts={};
let ambiguous=0;
for(let before=0;before<64;before++) for(let after=0;after<64;after++) {
    const targets=new Map();
    for(let m=0;m<64;m++) {
        const state=policies[64*before+m].ожидание;
        if(!targets.has(state)) targets.set(state,new Set());
        targets.get(state).add(policies[64*after+m].ожидание);
    }
    for(const [state,options] of targets) {
        if(options.size>1) ambiguous++;
        if(options.size>1) {
            counts[options.size]=(counts[options.size]??0)+1;
            const ordered=[...options].sort((a,b)=>a-b);
            for(const [index,value] of ordered.entries())
                decodeCases.push({вход:[state,before,after,index],ожидание:value});
            for(let m=0;m<64;m++) if(policies[64*before+m].ожидание===state)
                encodeCases.push({вход:[state,before,after,m],ожидание:ordered.indexOf(policies[64*after+m].ожидание)});
        }
        changes.push({вход:[state,before,after],ожидание:options.size===1?[...options][0]:null});
    }
}
if(ambiguous!==4544) throw Error('Неоднозначные переходы '+ambiguous);
fs.writeFileSync('changes.json',JSON.stringify(changes));
if(JSON.stringify(counts)!=='{"2":3584,"4":256,"5":704}') throw Error('Размеры уточнений');
fs.writeFileSync('encode.json',JSON.stringify(encodeCases));
fs.writeFileSync('decode.json',JSON.stringify(decodeCases));
const pairs=[];
for(let m=0;m<16;m++) {
    const left=11, right=13;
    const links=[...select(edges,left),...select(edges,right).map(([a,b])=>[a+4,b+4]),
        ...select([[0,4],[0,5],[1,4],[1,5]],m)];
    pairs.push({вход:[groups[left].ожидание,groups[right].ожидание,m],ожидание:direct(8,links)});
}
fs.writeFileSync('pairs.json',JSON.stringify(pairs));
// Одна граница цепочки: B слева и A справа либо свободны, либо равны.
function series(left,right,link) {
    const out=Array.from({length:4},()=>[Infinity,Infinity]);
    for(let i=0;i<4;i++) for(let j=0;j<4;j++) {
        const row=out[(i&1)|(j&2)];
        const cut=link*((i>>1)^(j&1));
        for(let p=0;p<2;p++) for(let q=0;q<2;q++)
            row[p^q]=Math.min(row[p^q],left[i][p]+right[j][q]+cut);
    }
    return out;
}
const key=JSON.stringify;
// Прямой разрез на двенадцати вершинах без свёртки промежуточных таблиц.
const tripleEdges=edges.slice(0,3);
const leaves=Array.from({length:8},(_,m)=>direct(3,select(tripleEdges,m)));
const chainEdges=Array.from({length:4},(_,i)=>tripleEdges.map(([a,b])=>[a+3*i,b+3*i]))
    .flat().concat([[1,3],[4,6],[7,9]]);
const pop=new Uint8Array(32768);
for(let i=1;i<pop.length;i++) pop[i]=pop[i>>1]+(i&1);
const cuts=Array.from({length:8},()=>new Set());
for(let x=0;x<4096;x++) {
    const row=(x&1)|((x>>9)&2);
    const cut=chainEdges.reduce((m,[a,b],i)=>m|((((x>>a)^(x>>b))&1)<<i),0);
    cuts[2*row+(pop[x]&1)].add(cut);
}
const cutLists=cuts.map(set=>[...set]);
const paths=[];
for(let m=0;m<32768;m++) {
    const costs=cutLists.map(list=>{
        let best=16;
        for(const cut of list) best=Math.min(best,pop[m&cut]);
        return best;
    });
    const root=[0,2,4,6].map(i=>costs.slice(i,i+2));
    const leaf=[0,3,6,9].map(k=>leaves[(m>>k)&7]);
    const joins=[12,13,14].map(k=>(m>>k)&1);
    const halves=[0,2].map(i=>series(leaf[i],leaf[i+1],joins[i]));
    for(let i=0;i<4;i++) {
        const side=i>>1;
        paths.push({вход:[leaf[i],[i&1,leaf[i^1],joins[2*side]],[side,halves[side^1],joins[1]]],
            ожидание:[halves[side],root]});
    }
}
fs.writeFileSync('paths.json',key(paths));
// Второе изменение использует сводки, возвращённые первым вызовом FUMA.
const sequential=[];
for(let first=0;first<8;first++) for(let second=0;second<8;second++) {
    const row=Array.from({length:8},(_,i)=>leaves[(i+first+second)%8]);
    const joins=Array.from({length:7},(_,i)=>(i+first+second)&1);
    function fullChain(start,end) {
        let t=row[start];
        for(let i=start+1;i<end;i++) t=series(t,row[i],joins[i-1]);
        return t;
    }
    function branch(index) {
        return [1,2,4].map(width=>{
            const start=index&~(2*width-1), side=Number(!!(index&width));
            const other=start+(1-side)*width;
            return [side,fullChain(other,other+width),joins[start+width-1]];
        });
    }
    const a=branch(first), b=branch(second);
    row[first]=leaves[(2*first+second+1)%8];
    const input=[row[first],...a], intermediate=fullChain(0,8);
    row[second]=leaves[(first+2*second+2)%8];
    const level=31-Math.clz32(first^second);
    if(level>0) b[level][1]=null;
    else if(level===0) b[0][1]=input[0];
    sequential.push({вход:[input,[row[second],...b]],ожидание:[intermediate,fullChain(0,8)]});
}
fs.writeFileSync('sequential.json',key(sequential));
// Строим сводки соседей снизу вверх, эталон отдельно идёт слева направо.
function deepPath(depth) {
    const size=2**depth, index=0xaaaaa&(size-1);
    const leaf=i=>groups[1+2*(i%2)+8*((i>>1)%2)+32*((i>>2)%2)].ожидание;
    const replacement=groups[32].ожидание;
    const path=[replacement], expected=[], original=[];
    function subtree(start,width) {
        if(width===1) return leaf(start);
        const half=width/2;
        return series(subtree(start,half),subtree(start+half,half),1);
    }
    for(let width=1;width<size;width*=2) {
        const start=index&~(2*width-1), side=Number(!!(index&width));
        path.push([side,subtree(start+(1-side)*width,width),1]);
        let t,old;
        for(let i=start;i<start+2*width;i++) {
            const item=i===index?replacement:leaf(i);
            t=t?series(t,item,1):item;
            old=old?series(old,leaf(i),1):leaf(i);
        }
        if(Math.min(...t[1])!==0 || Math.min(...old[1])!==1) throw Error('Разрыв пути потерян');
        expected.push(t);
        original.push(old);
    }
    return [{вход:path,ожидание:expected},{вход:[leaf(index),...path.slice(1)],ожидание:original}];
}
for(const depth of [10,20]) fs.writeFileSync('deep-'+depth+'.json',key(deepPath(depth)));
const classes=new Map(groups.map(g=>[key(g.ожидание),g]));
const seeds=[...classes.values()], examples=[];
for(const a of seeds) for(const b of seeds) for(const link of [0,1]) {
    const links=[...select(edges,a.вход),...select(edges,b.вход).map(([i,j])=>[i+4,j+4])];
    if(link) links.push([1,4]);
    const full=direct(8,links);
    const table=[0,1,8,9].map(i=>[0,1].map(p=>Math.min(...[0,2,4,6].map(d=>full[i+d][p]))));
    if(key(table)!==key(series(a.ожидание,b.ожидание,link))) throw Error('Разрез цепочки');
    if(!classes.has(key(table))) {
        classes.set(key(table),{ожидание:table});
        examples.push({вход:[a.вход,b.вход,4*link],ожидание:table});
    }
}
if(classes.size!==25) throw Error('Классы цепочек');
const reductions=[];
for(const a of classes.values()) for(const b of classes.values()) for(const link of [0,1]) {
    const table=series(a.ожидание,b.ожидание,link);
    if(!classes.has(key(table))) throw Error('Незамкнутая таблица');
    reductions.push({вход:[a.ожидание,b.ожидание,link],ожидание:table});
}
if(reductions.length!==1250) throw Error('Пары классов цепочек');
const sixEdges=[];
for(let i=1;i<6;i++) for(let j=0;j<i;j++) sixEdges.push([i,j]);
const six=new Map(), sixTables=[];
for(let m=0;m<32768;m++) {
    const table=direct(6,select(sixEdges,m));
    sixTables.push(table);
    six.set(key(table),table);
}
if(six.size!==59) throw Error('Классы шести точек');
distinguish(sixTables,15,[21692,27064,27580,27604,27604]);
const differences=[0,0,0,0,0];
for(let mask=0;mask<sixTables.length;mask++) {
    const size=mask.toString(2).split('1').length-1;
    if(size<=4 && key(sixTables[830&~mask])!==key(sixTables[12350&~mask])) differences[size]++;
}
if(key(differences)!=='[0,0,0,0,8]' || key(sixTables[830&~300])===key(sixTables[12350&~300]))
    throw Error('Различение четырьмя отзывами');
for(const a of six.values()) for(const b of six.values()) for(const link of [0,1])
    reductions.push({вход:[a,b,link],ожидание:series(a,b,link)});
const oddTables=[];
const witnesses=[];
const triangle=edges.slice(0,3);
for(const size of [3,4]) {
    const observed=[];
    for(const mask of [0,1,4,2,5,7]) {
        const links=[];
        let left=direct(3,triangle);
        for(let i=0;i<size;i++) {
            const block=select(triangle,i===size-1?mask:7);
            links.push(...block.map(([a,b])=>[a+3*i,b+3*i]));
            if(i) links.push([3*i-2,3*i]);
            if(i && i<size-1) left=series(left,direct(3,block),1);
        }
        const full=direct(3*size,links,3*size-2);
        observed.push([full[0][1],...full[2]]);
        witnesses.push({вход:[left,direct(3,select(triangle,mask)),1,(size-1)%2,1],ожидание:full});
    }
    if(key(observed)!==key([[0,0,0],[0,1,1],[1,0,1],[1,1,0],[1,1,1],[2,1,1]]))
        throw Error('Представители шести классов');
}
fs.writeFileSync('odd.json',key(witnesses));
for(const n of [3,5]) {
    const all=sixEdges.slice(0,n*(n-1)/2);
    const seed=new Map(), tables=[];
    for(let m=0;m<2**all.length;m++) {
        const t=direct(n,select(all,m));
        tables.push(t);
        seed.set(key(t),t);
    }
    if(seed.size!==(n===3?8:50)) throw Error('Классы нечётных звеньев');
    distinguish(tables,all.length,n===3?[8,8]:[710,794,794]);
    oddTables.push(...seed.values());
    for(const links of [[1],[0,1]]) {
        let current=seed;
        const sets=[];
        for(let length=2;length<=5;length++) {
            const next=new Map();
            for(const a of current.values()) for(const b of seed.values()) for(const d of links) {
                const t=series(a,b,d);
                next.set(key(t),t);
            }
            if(length>=3 && next.size!==6) throw Error('Классы нечётной цепочки');
            sets[length]=[...next.keys()].sort().join(';');
            current=next;
        }
        if(sets[3]!==sets[5] || sets[3]===sets[4]) throw Error('Чередование таблиц');
    }
}
const mixed=[...oddTables.map(t=>[t,1]),...seeds.map(g=>[g.ожидание,0])];
for(const [a,i] of mixed) for(const [b,j] of mixed) for(const link of [0,1])
    reductions.push({вход:[a,b,link,i,j],ожидание:series(a,b,link)});
// Замыкание без передачи размера, включая повторное применение результата.
const combined=new Map([...oddTables,...seeds.map(g=>g.ожидание),...six.values()].map(t=>[key(t),t]));
if(combined.size!==105) throw Error('Исходные таблицы разных размеров');
const initial=[...combined.values()];
for(const a of initial) for(const b of initial) for(const d of [0,1]) {
    const table=series(a,b,d);
    combined.set(key(table),table);
}
if(combined.size!==125) throw Error('Смешанные цепочки');
// Проверяем действие на каталоге и на упорядоченном соединении отдельно.
function catalogActions(catalogue) {
    const items=[...catalogue.keys()].map(k=>JSON.parse(k));
    const actions=[];
    for(const perm of permutations([0,1,2,3,4,5,6,7])) {
        const apply=t=>t.map((_,i)=>[0,1].map(p=>{
            const j=perm[2*i+p];
            return t[j>>1][j&1];
        }));
        if(items.every(t=>catalogue.has(key(apply(t))))) actions.push(perm.join(''));
    }
    return actions;
}
const exchange=t=>t.map(([even],i)=>[even,t[i^1][1]]);
const chains=[...classes.values()].map(g=>g.ожидание);
if(catalogActions(classes).length!==32 || chains.filter(t=>key(exchange(t))===key(t)).length!==11)
    throw Error('Симметрии чётных цепочек');
for(const a of chains) for(const b of chains) for(const d of [0,1])
    if(key(exchange(series(a,b,d)))!==key(series(exchange(a),exchange(b),d)))
        throw Error('Обмен пар при соединении');
if(catalogActions(combined).join()!=='01234567,01452367') throw Error('Перестановки смешанных цепочек');
const reflect=t=>[t[0],t[2],t[1],t[3]];
let orderMatters=false;
// Восстанавливаем простой граф и перебираем его раскраски независимо от свёртки.
function construct([odd,e,b,a]) {
    const k=2*(1+Math.floor(Math.max(e,b,a)/2));
    const links=[];
    function clique(points) {
        points.forEach((v,i)=>points.slice(0,i).forEach(w=>links.push([v,w])));
    }
    const hub=Array.from({length:k},(_,i)=>3+i);
    clique(hub);
    if(!odd) clique([0,...hub.slice(1).map(i=>i+k-1)]);
    [e,b,a].forEach((degree,i)=>{
        for(let j=0;j<degree;j++) links.push([i,3+j]);
    });
    return [3+k+(odd?0:k-1),links];
}
const reconstruct=spec=>direct(...construct(spec));
const constructions=[];
for(let e=0;e<=2;e++) for(let b=0;b<=2;b++) for(let a=0;a<=2;a++) for(const odd of [0,1]) {
    const row=[e,b], base=[0,a], flip=x=>odd?[...x].reverse():x;
    const table=[base,flip(row),row,flip(base)];
    const spec=[a===0?0:odd,e,b,a];
    const possible=key(reconstruct([odd,e,b,a]))===key(table);
    constructions.push({вход:table,ожидание:possible?spec:null});
}
constructions.push({вход:[[0,1],[1,1],[1,1],[1,1]],ожидание:null});
if(constructions.filter(x=>x.ожидание!==null).length!==30) throw Error('Малые таблицы');
for(const t of combined.values()) {
    const spec=[Number(t[3][0]!==0),...t[2],t[0][1]];
    if(key(reconstruct(spec))!==key(t)) throw Error('Восстановление графа');
    constructions.push({вход:t,ожидание:spec});
}
fs.writeFileSync('constructions.json',key(constructions));
const adjacency=[];
for(const {вход:table,ожидание:spec} of constructions) {
    if(!spec) continue;
    const [n,links]=construct(spec);
    const matrix=Array.from({length:n},()=>Array(n).fill(0));
    for(const [a,b] of links) matrix[a][b]=matrix[b][a]=1;
    matrix.forEach((row,i)=>row.forEach((v,j)=>adjacency.push({вход:[table,i,j],ожидание:[n,v]})));
}
fs.writeFileSync('adjacency.json',key(adjacency));
for(const a of combined.values()) for(const b of combined.values()) for(const d of [0,1]) {
    const table=series(a,b,d);
    if(!combined.has(key(table))) throw Error('Незамкнутая смешанная цепочка');
    if(key(reflect(table))!==key(series(reflect(b),reflect(a),d))) throw Error('Отражение цепочки');
    if(key(reflect(table))!==key(series(reflect(a),reflect(b),d))) orderMatters=true;
    reductions.push({вход:[a,b,d],ожидание:table});
}
if(!orderMatters) throw Error('Не различён порядок звеньев');
fs.writeFileSync('reductions.json',JSON.stringify(reductions));
const orbits=new Set(), oriented=[];
function orient(t) {
    const r=reflect(t), reverse=key(r)<key(t);
    const base=reverse?r:t;
    orbits.add(key(base));
    return [base,Number(reverse)];
}
for(const a of combined.values()) for(const b of combined.values()) for(const d of [0,1])
    oriented.push({вход:[orient(a),orient(b),d],ожидание:series(a,b,d)});
if(orbits.size!==105) throw Error('Представители с точностью до отражения');
const bases=[...orbits].sort().map(s=>JSON.parse(s));
const paired=bases.filter(t=>key(t)!==key(reflect(t)));
const dictionary=paired.concat(bases.filter(t=>key(t)===key(reflect(t))));
const codes=[], decoded=new Set();
for(const flag of [0,1]) for(const [index,t] of (flag?paired:dictionary).entries()) {
    const code=decoded.size;
    decoded.add(key(flag?reflect(t):t));
    codes.push({вход:[code],ожидание:[index,flag]},{вход:[index,flag],ожидание:code});
}
if(decoded.size!==125 || [...combined.keys()].some(k=>!decoded.has(k))) throw Error('Покрытие кодов');
for(const input of [[-1],[125],[126],[127],[128],[-1,0],[105,0],[0,-1],[0,2],[],[0,0,0]])
    codes.push({вход:input,отказ:'диапазон-JSON'});
for(let i=20;i<105;i++) codes.push({вход:[i,1],отказ:'диапазон-JSON'});
fs.writeFileSync('codes.json',key(codes));
// Независимый эталон раскладывает каждый код по отдельным битам.
function packDirections(values) {
    const bytes=Array(7).fill(0);
    values.forEach((v,i)=>{
        for(let j=0;j<7;j++) {
            const bit=7*i+j;
            bytes[bit>>3]|=((v>>j)&1)<<(bit&7);
        }
    });
    return bytes;
}
const blocks=[], blockErrors=[];
for(let i=0;i<8;i++) for(let v=0;v<128;v++) {
    const values=Array.from({length:8},(_,j)=>(37*j+v*11+i)%125);
    values[i]=v;
    const bytes=packDirections(values);
    if(v<125) blocks.push([values,bytes],[bytes,values]);
    else blockErrors.push(values,bytes);
}
for(const size of [7,8]) for(const bad of [-1,size===7?256:128])
    for(let i=0;i<size;i++) blockErrors.push(Array.from({length:size},(_,j)=>j===i?bad:0));
blockErrors.push([],Array(6).fill(0),Array(9).fill(0));
const blockCases=blocks.map(([вход,ожидание])=>({вход,ожидание}));
fs.writeFileSync('blocks.json',key(blockCases));
const tails=[], tailErrors=[];
for(let n=0;n<=8;n++) {
    const size=Math.ceil(n*7/8);
    for(let v=0;v<125;v++) {
        const values=Array.from({length:n},(_,i)=>(v+17*i)%125);
        const bytes=packDirections(values).slice(0,size);
        tails.push({вход:[0,n,values],ожидание:bytes},{вход:[1,n,bytes],ожидание:values});
        if(!n) break;
    }
    for(let bit=n*7;bit<size*8;bit++) {
        const bad=Array(size).fill(0);
        bad[size-1]=1<<(bit%8);
        tailErrors.push([1,n,bad]);
    }
    for(const mode of [0,1]) {
        const len=mode?size:n;
        if(len) tailErrors.push([mode,n,Array(len-1).fill(0)]);
        tailErrors.push([mode,n,Array(len+1).fill(0)]);
    }
}
tailErrors.push([2,0,[]],[0,9,[]],[1,-1,[]],[0,1,[125]],[1,1,[127]],[1,1,[],0]);
fs.writeFileSync('tails.json',key(tails));
fs.writeFileSync('tail-tests.json',key([...tails.filter((_,i)=>i<2||i%250<4),
    ...tailErrors.map(вход=>({вход,отказ:'диапазон-JSON'}))]));
fs.writeFileSync('block-tests.json',key([
    ...blockCases.slice(0,8),
    ...blockErrors.map(вход=>({вход,отказ:'диапазон-JSON'}))
]));
fs.writeFileSync('direction.json',key([...combined.values()].flatMap(t=>[
    {вход:[t,0],ожидание:t},{вход:[t,1],ожидание:reflect(t)}
])));
fs.writeFileSync('oriented.json',key(oriented));
fs.writeFileSync('examples.json',JSON.stringify(examples));
for(const [alphabet,links,count] of [
    [seeds,[0,1],13],[seeds,[1],11],
    [[...six.values()].map(ожидание=>({ожидание})),[0,1],21],
    [[...six.values()].map(ожидание=>({ожидание})),[1],17]
]) {
    function extend(tables) {
        const next=new Set();
        for(const t of tables) for(const b of alphabet) for(const link of links)
            next.add(key(series(JSON.parse(t),b.ожидание,link)));
        return next;
    }
    const two=extend(alphabet.map(g=>key(g.ожидание))), three=extend(two);
    if(two.size!==count || three.size!==count || [...two].some(t=>!three.has(t)))
        throw Error('Изменился набор при добавлении звена');
}
const triples=[];
for(const masks of [[11,13,63],[0,63,0],[7,38,19],[63,63,63],[13,11,0]]) {
    for(const first of [0,4]) for(const second of [0,4]) {
        const links=masks.flatMap((m,i)=>select(edges,m).map(([a,b])=>[a+4*i,b+4*i]));
        if(first) links.push([1,4]);
        if(second) links.push([5,8]);
        triples.push({вход:[...masks,first,second],ожидание:direct(12,links,9)});
    }
}
fs.writeFileSync('triples.json',JSON.stringify(triples));
PROPERTIES
    check_region "$contributions/стоимость-свойств.fuma" properties.json properties
    check_region "$contributions/соединить-свойства.fuma" pairs.json property-pairs
    jq -s 'def arg($i): ["путь",["переменная","вход"],$i];
        map({"идентификатор","версия","вход":(if ."идентификатор"=="стоимость-свойств" then "целое" else "массив" end),
             "выход":"массив","граф":."шаги"[0]."аргументы"."граф"}) as $defs |
        .[0] | ."идентификатор"="пара-групп" | ."определения"=$defs |
        ."шаги"[0]."аргументы"."граф" |= (."переменные"=[] | ."результат"=
          ["вызвать","пара","соединить-свойства",1,["массив",
            ["вызвать","звезда","стоимость-свойств",1,arg(0)],
            ["вызвать","цепочка","стоимость-свойств",1,arg(1)],arg(2)]])' \
        "$contributions/стоимость-свойств.fuma" "$contributions/соединить-свойства.fuma" > composition.fuma
    jq 'map(."вход"=[11,13,."вход"[2]])' pairs.json > composition.json
    check_region composition.fuma composition.json property-composition
    node "$here/выпустить-граф-json-a64.mjs" composition.fuma composition.json > graph.c
    echo '#include "проверить-свойства.h"' >> graph.c
    run_guest_check property-all check_all_properties
    jq -s '.[1] as $op | .[0] | ."идентификатор"="края-пары" |
        ."определения" += [($op | {"идентификатор","версия","вход":"массив","выход":"массив","граф":."шаги"[0]."аргументы"."граф"})] |
        ."шаги"[0]."аргументы"."граф"."результат" |= ["вызвать","края","оставить-крайние-контакты",1,.]' \
        composition.fuma "$contributions/оставить-крайние-контакты.fuma" > ends.fuma
    check_region ends.fuma examples.json property-new-classes
    check_region "$contributions/свести-цепочку.fuma" odd.json property-odd
    check_region "$contributions/реализовать-свойства.fuma" constructions.json property-constructions
    jq 'map(."вход" |= .[:3])' odd.json > implicit.json
    check_region "$contributions/свести-цепочку.fuma" implicit.json property-implicit
    jq '[.[5] | ."вход"[3]=1 | del(."ожидание") | ."отказ"="диапазон-JSON"]' odd.json > contradictory.json
    check_region "$contributions/свести-цепочку.fuma" contradictory.json property-contradiction
    check_property_rows() (
    jq '.[0:2] | map({"входJSON":(."вход"|tojson),"ожидание"})' "$2" > reduce-first.json
    node "$here/выпустить-граф-json-a64.mjs" "$1" reduce-first.json > graph.c
    echo "#define PROPERTY_COUNT $4" >> graph.c
    echo "#define ROW_WIDTH ${5:-128}" >> graph.c
    # Один цикл вместо развёртки всех копий проверки компилятором.
    cat >> graph.c <<'REDUCE'
static int check_all_properties(void) {
    int status = fuma_check_graph();
    if (status) return status;
    static const char rows[][ROW_WIDTH] = {
REDUCE
    jq -r '.[] | [."вход",."ожидание"] | tojson | @json + ","' "$2" >> graph.c
    cat >> graph.c <<'REDUCE'
    };
    _Static_assert(sizeof(rows)/sizeof(rows[0]) == PROPERTY_COUNT, "property cases");
    for (unsigned i=0; i<sizeof(rows)/sizeof(rows[0]); ++i) {
        cursor = failed = 0;
        unsigned n=0;
        while (n<sizeof(rows[i]) && rows[i][n]) ++n;
        Value pair = graph_json_input(text(rows[i],n));
        if (failed || pair.kind!=ARRAY || pair.count!=2) return 3;
        Value result = graph_main(cells[pair.data]);
        if (failed || !equal(result,cells[pair.data+1])) return 4+i;
    }
    return 0;
}
REDUCE
    run_guest_check "$3" check_all_properties
    )
    check_property_rows "$p/свёртка/наблюдать-минимум.fuma" observed.json observed-all 1089 160
    # Все границы между четырьмя позициями и все разбиения по равенству.
    node <<'FORM_ROWS'
const rows = [];
for (let n=0; n<256; ++n) {
    const values = [0,1,2,3].map(i => (n >> (2*i)) & 3);
    const refs = values.map(v => values.indexOf(v));
    for (let k=0; k<=4; ++k) {
        const node = a => ["массив", ["массив", ...a.slice(0,k)], ...a.slice(k)];
        const signature = ["массив","массив",k,refs];
        rows.push({вход:[node(values),node(values.map(v => v+10))],
                   ожидание:[[0,0],[signature,signature]]});
    }
}
require("fs").writeFileSync("form-rows.json",JSON.stringify(rows));
FORM_ROWS
    check_property_rows "$p/свёртка/вывести-форму.fuma" form-rows.json form-rows 1280 320
    # На гостя идёт восстановленный граф. Сравнение сохраняет независимую проверку исходника.
    jq -L "$root/fuma" -a 'include "запись"; include "свёртка";
      (fuma_text|utf8bytelength) as $before | fold_compact |
      if (.["формы"]|length)>0 and (fuma_text|utf8bytelength)<$before
      then fuma_text else error("Нет выигрыша от свёртки") end' \
      "$contributions/свести-цепочку.fuma" > compact-source.json
    jq -e 'contains("(минимум вход.0.0.1 вход.1.0.1)")' compact-source.json >/dev/null
    jq -L "$root/fuma" -c 'include "запись"; include "свёртка"; fuma_read|unfold' compact-source.json > compact-reduction.fuma
    jq -c . "$contributions/свести-цепочку.fuma" > source-reduction.json
    cmp compact-reduction.fuma source-reduction.json
    check_property_rows compact-reduction.fuma reductions.json property-reduction 51320
    jq '. + [(-1,2) as $d | {"вход":[.[0]."ожидание",$d],"отказ":"диапазон-JSON"}]' direction.json > direction-tests.json
    check_region "$contributions/направить-цепочку.fuma" direction-tests.json property-direction
    check_region "$contributions/код-направления.fuma" codes.json property-code
    jq -n -f "$contributions/блок-направлений.jq" > block.fuma
    check_region block.fuma block-tests.json property-block-errors
    check_property_rows block.fuma blocks.json property-blocks 2000
    jq -n --argjson counted true -f "$contributions/блок-направлений.jq" > counted.fuma
    check_region counted.fuma tail-tests.json property-tail-errors
    check_property_rows counted.fuma tails.json property-tails 2002
    jq -s 'def arg($i): ["путь",["переменная","вход"],$i];
        map({"идентификатор","версия","вход":"массив","выход":"JSON","граф":."шаги"[0]."аргументы"."граф"}) as $defs |
        .[0] | ."идентификатор"="соединить-направленные" | ."определения"=$defs |
        ."шаги"[0]."аргументы"."граф" |= (
          ."переменные"=[] |
          ."результат"=["вызвать","стык","свести-цепочку",3,["массив",
            ["вызвать","слева","направить-цепочку",1,arg(0)],
            ["вызвать","справа","направить-цепочку",1,arg(1)],arg(2)]])' \
        "$contributions/направить-цепочку.fuma" "$contributions/свести-цепочку.fuma" > oriented.fuma
    check_property_rows oriented.fuma oriented.json property-oriented 31250
    jq -s 'def arg($i): ["путь",["переменная","вход"],$i];
        map({"идентификатор","версия","вход":"массив","выход":"JSON","граф":."шаги"[0]."аргументы"."граф"}) as $defs |
        .[0] | ."идентификатор"="восстановить-связь" | ."определения"=$defs |
        ."шаги"[0]."аргументы"."граф" |= (
          ."переменные"=[{"имя":"граф","значение":["вызвать","описание","реализовать-свойства",1,arg(0)]}] |
          ."результат"=["если",["не-null",["переменная","граф"]],
            ["вызвать","связь","связь-по-свойствам",1,["массив",["переменная","граф"],arg(1),arg(2)]],["null"]])' \
        "$contributions/реализовать-свойства.fuma" "$contributions/связь-по-свойствам.fuma" > edge.fuma
    jq '.[0] as $x | [.[0],.[-1],.[1],.[3],
        {"вход":[[[0,1],[1,1],[1,1],[1,1]],0,1],"ожидание":null},
        {"вход":[$x."вход"[0],-1,0],"отказ":"диапазон-JSON"},
        {"вход":[$x."вход"[0],0,$x."ожидание"[0]],"отказ":"диапазон-JSON"}]' adjacency.json > edge-tests.json
    check_region edge.fuma edge-tests.json property-edge
    check_property_rows edge.fuma adjacency.json property-adjacency 17724
    make_change_graph() {
        jq -s --arg name "$1" 'map({"идентификатор","версия","вход":(if ."идентификатор"=="стоимость-свойств" then "целое" else "массив" end),
            "выход":"JSON","граф":."шаги"[0]."аргументы"."граф"}) as $defs |
        .[0] | ."идентификатор"=$name | ."определения"=$defs |
        ."шаги"[0]."аргументы"."граф" |= (
          ."переменные"=[{"имя":"остаток","значение":["вызвать","изменение",$defs[1]."идентификатор",1,["переменная","вход"]]}] |
          ."результат"=["массив",["переменная","остаток"],
            ["вызвать","таблица","стоимость-свойств",1,["переменная","остаток"]]])' \
            "$contributions/стоимость-свойств.fuma" "$contributions/$2.fuma"
    }
    make_change_graph после-отзыва отозвать-связи > withdraw.fuma
    jq '[.[65],.[192],.[194],.[384],.[386],.[-1]]' withdrawals.json > witness.json
    check_region withdraw.fuma witness.json property-witness
    check_property_rows withdraw.fuma withdrawals.json property-withdraw 4096
    make_change_graph после-изменения изменить-связи > edit.fuma
    jq '[.[] | select(."вход"==[0,0,4] or ."вход"==[2,0,4])] +
        [.[-1], (([-1,0,0],[0,64,0],[0,0,64])|{"вход":.,"отказ":"диапазон-JSON"})]' edits.json > edit-tests.json
    check_region edit.fuma edit-tests.json property-edit
    check_property_rows edit.fuma edits.json property-edits 50688
    jq -f "$contributions/сохранить-связи.jq" "$contributions/отозвать-связи.fuma" > policy.fuma
    jq '[.[2],.[130],.[258],.[-1], (([-1,0],[0,64])|{"вход":.,"отказ":"диапазон-JSON"})]' policies.json > policy-tests.json
    check_region policy.fuma policy-tests.json property-policy
    check_property_rows policy.fuma policies.json property-policies 4096
    jq -f "$contributions/сменить-разрешения.jq" policy.fuma > change.fuma
    jq -n '[{"вход":[0,0,4],"ожидание":null},{"вход":[0,2,2],"ожидание":0},
            {"вход":[2,4,0],"ожидание":0},{"вход":[6,0,63],"ожидание":6},
            (([2,0,4],[0,-1,0],[0,0,64],[64,0,0])|{"вход":.,"отказ":"диапазон-JSON"})]' > change-tests.json
    check_region change.fuma change-tests.json property-change
    check_property_rows change.fuma changes.json property-changes 253952
    jq --arg operation encode -f "$contributions/сменить-разрешения.jq" policy.fuma > encode.fuma
    jq --arg operation decode -f "$contributions/сменить-разрешения.jq" policy.fuma > decode.fuma
    jq -n '[{"вход":[0,0,2,2],"ожидание":0},{"вход":[0,0,2,4],"ожидание":1},
        (([0,0,2,6],[0,2,4,4],[0,0,0,0])|{"вход":.,"отказ":"диапазон-JSON"})]' > encode-tests.json
    jq -n '[{"вход":[0,0,2,1],"ожидание":4},{"вход":[0,0,6,4],"ожидание":16},
        (([0,2,4,2],[0,0,2,4],[0,0,6,5],[0,0,6,-1],[0,0,0,0])|{"вход":.,"отказ":"диапазон-JSON"})]' > decode-tests.json
    check_region encode.fuma encode-tests.json property-answer
    check_region decode.fuma decode-tests.json property-resolve
    check_property_rows encode.fuma encode.json property-encode 11968
    check_property_rows decode.fuma decode.json property-decode 11712
    jq --argjson depth 2 -f "$contributions/пересчитать-путь.jq" "$contributions/свести-цепочку.fuma" > path.fuma
    jq '.[12340:12344] + [(.[0] | (."вход"[1][0]=2, del(."вход"[2])) |
        del(."ожидание") | ."отказ"="диапазон-JSON")]' paths.json > path-tests.json
    check_region path.fuma path-tests.json property-path
    check_property_rows path.fuma paths.json property-paths 131072 192
    jq --argjson depth 3 -f "$contributions/пересчитать-путь.jq" "$contributions/свести-цепочку.fuma" |
      jq 'def v($n): ["переменная",$n];
          def next($i;$j): ["путь",v("вход"),1,$i,$j];
          ."определения"+=[{"идентификатор","версия","вход":"массив","выход":"массив",
            "граф":."шаги"[0]."аргументы"."граф"}] |
          ."идентификатор"="два-пересчёта" |
          ."шаги"[0]."аргументы"."граф" |= (
            ."переменные"=[
              {"имя":"первый","значение":["вызвать","первый","пересчитать-путь-3",1,["путь",v("вход"),0]]},
              {"имя":"второй","значение":["вызвать","второй","пересчитать-путь-3",1,
                (["массив",["путь",v("вход"),1,0],["путь",v("вход"),1,1]]+
                 [range(2;4) as $i | ["массив",next($i;0),["если",["не-null",next($i;1)],
                  next($i;1),["путь",v("первый"),$i-2]],next($i;2)]])]}] |
            ."результат"=["массив",["путь",v("первый"),2],["путь",v("второй"),2]])' > sequential.fuma
    check_region sequential.fuma sequential.json property-sequential
    check_deep_path() {
        jq -c --argjson depth "$1" -f "$contributions/пересчитать-путь.jq" "$contributions/свести-цепочку.fuma" > deep.fuma
        check_region deep.fuma "deep-$1.json" "property-deep-$1"
    }
    check_deep_path 10
    check_deep_path 20
    jq -s 'def arg($i): ["путь",["переменная","вход"],$i];
      map({"идентификатор","версия","вход":(if ."идентификатор"=="стоимость-свойств" then "целое" else "массив" end),
           "выход":"массив","граф":."шаги"[0]."аргументы"."граф"}) as $ops |
      .[0] | ."идентификатор"="узел-дерева" | ."определения"=$ops |
      ."шаги"[0]."аргументы"."граф" |= (."переменные"=[] |
        ."результат"=["если",["равно",["длина",["переменная","вход"]],1],
          ["вызвать","лист","стоимость-свойств",1,arg(0)],
          ["вызвать","узел","свести-цепочку",3,["переменная","вход"]]])' \
      "$contributions/стоимость-свойств.fuma" "$contributions/свести-цепочку.fuma" > tree.fuma
    jq '.[0:2] | map(."вход"=[."вход"])' properties.json > tree-tests.json
    node "$here/выпустить-граф-json-a64.mjs" tree.fuma tree-tests.json > graph.c
    jq -r '"static const unsigned char expected_path[2][20][8] = " +
      (map(."ожидание"|map(flatten))|tojson|gsub("\\[";"{")|gsub("\\]";"}")) + ";"' deep-20.json >> graph.c
    echo '#include "проверить-дерево-сводок.h"' >> graph.c
    run_guest_check property-tree check_all_properties
    for side in left right; do
        jq -s --arg side "$side" '
            def arg($i): ["путь",["переменная","вход"],$i];
            def group($i): ["вызвать","группа-\($i)","стоимость-свойств",1,arg($i)];
            def pair($a;$b;$i): ["вызвать","края-\($i)","оставить-крайние-контакты",1,
                ["вызвать","пара-\($i)","соединить-свойства",1,["массив",$a,$b,arg($i)]]];
            .[0] | ."идентификатор"="три-группы" |
            ."шаги"[0]."аргументы"."граф"."результат" =
              (if $side=="left" then pair(pair(group(0);group(1);3);group(2);4)
               else pair(group(0);pair(group(1);group(2);4);3) end)' \
            ends.fuma > triple.fuma
        check_region triple.fuma triples.json "property-triple-$side"
        jq -s '.[1] as $op | .[0] |
            ."определения" |= (map(select(."идентификатор"=="стоимость-свойств")) +
                [($op | {"идентификатор","версия","вход":"массив","выход":"массив","граф":."шаги"[0]."аргументы"."граф"})]) |
            ."шаги"[0]."аргументы"."граф"."результат" |= walk(
                if type=="array" and .[0]=="вызвать" and .[2]=="оставить-крайние-контакты"
                then ["вызвать",.[1],$op."идентификатор",$op."версия",
                    (.[4][4] | .[3]=["разделить-точно",.[3],4])]
                else . end)' triple.fuma "$contributions/свести-цепочку.fuma" > reduced.fuma
        check_region reduced.fuma triples.json "property-repeated-$side"
    done
    jq -n '[[34,192,175,34],[34,237,160,128,34],[34,244,144,128,128,34],[34,240,159,34],[34,0,34],[]] |
        to_entries | map({"входJSON":.value,"отказ":(if .key<4 then "тип-входа" else "схема" end)}) + [{"входJSON":[34,240,159,152,128,34],"ожидание":"😀"}]' > bad-utf8.json
    check_graph identity.fuma bad-utf8.json graph-json-utf8
    jq 'map({"входJSON":(."вход"|tojson)} + (if has("отказ") then {"отказ":."отказ"} else {"ожидание":."ожидание"} end))' \
        deep.json > raw-depth.json
    check_graph "$join_dir/разметка.json" raw-depth.json translator-raw-depth
    jq --slurpfile cases raw-program.json '
        . as $definition | [range(2;5) as $i |
        ($definition | ."определения"=[] |
         ."шаги"[0]."аргументы"."граф"=($cases[0][$i]."входJSON"|fromjson)) as $full |
        {"входJSON":($full|tojson)} + {"ожидание":$full}]' \
        source.fuma > wrapped.json
    check_graph identity.fuma wrapped.json translator-definition-depth
    if [[ -n ${FUMA_MESH_PROBE:-} ]]; then
        for index in 2 3 4; do
            jq -j --argjson i "$index" '.[$i]."входJSON"' raw-program.json |
                "$FUMA_MESH_PROBE" исполнить --определение source.fuma --вход текст |
                jq -j '."результат"."значение"|fromjson' > host-source.txt
            jq -j --argjson i "$index" '.[$i]."ожидание"' raw-program.json | cmp - host-source.txt
            jq -j --argjson i "$index" '.[$i-2]."входJSON"' wrapped.json > full.input
            "$FUMA_MESH_PROBE" исполнить --определение identity.fuma --вход текст < full.input > full.out 2> full.err
            jq -e --slurpfile full full.input '(."результат"."значение"|fromjson)==$full[0]' full.out >/dev/null
            echo "PASS translator-same-input-$index"
        done
    fi
    node "$here/выпустить-граф-json-a64.mjs" source.fuma --диск-транслятора > graph.c
    compile_graph
    build translator -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=2
    node <<'JS'
const fs = require('fs');
function page(tag, data, status = 0) {
    const bytes = Buffer.from(data);
    if (bytes.length > 8180) throw Error('Слишком длинная проверка');
    const disk = Buffer.alloc(8192);
    disk.write(tag);
    disk.writeUInt32LE(bytes.length, 4);
    disk.writeUInt32LE(status, 8);
    bytes.copy(disk, 12);
    return disk;
}
function sample(name, input, output, status = 0) {
    fs.writeFileSync(name+'.disk', page('FJQ1', input));
    fs.writeFileSync(name+'.expected', page('FJR1', output, status));
}
require('./raw-program.json').forEach((row,i) => sample('swift'+i,row.входJSON,row.ожидание));
const identity = require('./source.json')[0];
sample('swift6',JSON.stringify(identity.вход),identity.ожидание);
sample('duplicate','{"a":1,"a":2}','',20);
sample('utf8',[34,192,175,34],'',2);
sample('suffix','{}[]','',14);
for (const offset of [0,5,8,8191]) {
    const bad = page('FJQ1','{}');
    bad[offset] = 255;
    fs.writeFileSync('bad'+offset+'.disk', bad);
    fs.writeFileSync('bad'+offset+'.expected', bad);
}
JS
    # Один запуск на семь запросов, включая повреждённый конверт между ответами.
    batch=(swift0 duplicate utf8 bad8191 swift5 suffix swift1)
    for part in disk expected; do
        for sample in "${batch[@]}"; do cat "$sample.$part"; done > "batch.$part"
    done
    build translator-batch -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=$((${#batch[@]} * 2))
    build translator-live -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=6 -DFUMA_VZ_TRANSLATOR_LIVE
    build translator-loop -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=2 -DFUMA_VZ_TRANSLATOR_LIVE -DFUMA_VZ_TRANSLATOR_LOOP
    for mode in live loop; do
    node - "$vz" "$d" "$mode" <<'JS'
const fs = require('node:fs');
const {spawn} = require('node:child_process');
const [vz, dir, mode] = process.argv.slice(2);
const loop = mode === 'loop';
const names = loop ? ['swift0','duplicate','swift1','swift1','swift5','utf8','suffix','swift0'] : ['swift0','duplicate','swift1'];
const requests = names.map(name => fs.readFileSync(name+'.disk'));
const expected = names.map(name => fs.readFileSync(name+'.expected'));
const disk = dir+'/translator-live.disk';
const size = requests[0].length;
const end = Buffer.alloc(size);
end.write('FJE1');
if (loop) requests.push(end);
const initial = Buffer.alloc(loop ? size : size*names.length);
requests[0].copy(initial);
fs.writeFileSync(disk, initial);
const vm = spawn(vz, ['--проверить-arm64',dir+'/translator-'+mode+'.Image',disk,'--запись'],
    {stdio:['ignore','pipe','inherit'],timeout:8000,killSignal:'SIGKILL'});
let sent = 1, output = '', resume = 0;
const badEnd = Buffer.from(end);
badEnd[size-1] = 1;
vm.stdout.on('data', chunk => output += chunk);
const poll = setInterval(() => {
    const offset = loop ? 0 : sent * size;
    const inject = loop && sent === 1 && !resume;
    const recovering = loop && sent === 1 && resume;
    if (recovering && Date.now() < resume) return;
    const reply = fs.readFileSync(disk).subarray(loop ? 0 : offset-size,loop ? size : offset);
    if (!reply.equals(recovering ? badEnd : expected[sent-1])) return;
    const fd = fs.openSync(disk,'r+');
    try {
        const request = inject ? badEnd : requests[sent];
        if (loop) {
            if (fs.writeSync(fd,Buffer.alloc(4),0,4,0) !== 4) throw Error('Сброс метки');
            fs.fsyncSync(fd);
        }
        for (const [start,count] of [[4,size-4],[0,4]]) {
            if (fs.writeSync(fd,request,start,count,offset+start) !== count) throw Error('Неполная запись');
            fs.fsyncSync(fd);
        }
    } finally { fs.closeSync(fd); }
    if (inject) { resume = Date.now()+100; return; }
    if (++sent === requests.length) clearInterval(poll);
}, loop ? 150 : 10);
vm.on('close', code => {
    clearInterval(poll);
    if (code !== 0 || output !== 'FUMA:VZ:PSCI:OFF\n' || sent !== requests.length ||
        !fs.readFileSync(disk).equals(loop ? end : Buffer.concat(expected))) throw Error('Сеанс прерван, отправлено '+sent+', '+output);
    console.log('PASS translator-disk-'+mode);
});
JS
    done
    # При исчезновении хоста ответ остаётся доступен, пока хост не начал новую публикацию.
    cp swift0.disk idle.disk
    cp swift0.expected idle.expected
    # Сбой после сброса метки и записи только начала следующего тела.
    cp idle.expected partial.disk
    dd if=/dev/zero of=partial.disk bs=4 count=1 conv=notrunc 2>/dev/null
    dd if=swift1.disk of=partial.disk bs=4 skip=1 seek=1 count=32 conv=notrunc 2>/dev/null
    cp partial.disk partial.expected
    for sample in idle partial recovered; do
        if [[ $sample == recovered ]]; then
            # Хост восстанавливает всё тело из сохранённого запроса и последней публикует метку.
            cp partial.disk recovered.disk
            dd if=swift1.disk of=recovered.disk bs=4 skip=1 seek=1 conv=notrunc 2>/dev/null
            dd if=swift1.disk of=recovered.disk bs=4 count=1 conv=notrunc 2>/dev/null
            cp swift1.expected recovered.expected
        fi
        timeout -s KILL 8 "$vz" --проверить-arm64 "$d/translator-loop.Image" "$d/$sample.disk" --запись |
            cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$sample.disk" "$sample.expected"
        echo "PASS translator-disk-$sample"
    done
    # При IOERR следующая команда должна остаться нетронутой даже при видимой FJR1.
    for phase in 1 2 3; do
        build translator-ioerr -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=4 \
            -DFUMA_VZ_TRANSLATOR_LIVE -DFUMA_TRANSLATOR_TEST_IOERR=$phase
        cat swift1.disk swift0.disk > ioerr.disk
        cat swift1.expected swift0.disk > ioerr.expected
        if [[ $phase != 3 ]]; then
            if [[ $phase == 1 ]]; then cp ioerr.disk ioerr.expected; fi
            dd if=/dev/zero of=ioerr.expected bs=4 count=1 conv=notrunc 2>/dev/null
        fi
        timeout -s KILL 8 "$vz" --проверить-arm64 "$d/translator-ioerr.Image" "$d/ioerr.disk" --запись |
            cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp ioerr.disk ioerr.expected
        echo "PASS translator-flush-ioerr-$phase"
    done
    # Остановка после каждого промежуточного FLUSH, затем повторная загрузка без публикации.
    for phase in 1 2; do
        build translator-cut -DFUMA_VZ_STREAM -DFUMA_VZ_WRITE -DFUMA_VZ_STREAM_PAGES=2 \
            -DFUMA_VZ_TRANSLATOR_LIVE -DFUMA_VZ_TRANSLATOR_LOOP -DFUMA_TRANSLATOR_TEST_STOP=$phase
        cp swift1.disk cut.disk
        if [[ $phase == 1 ]]; then cp swift1.disk cut.expected; else cp swift1.expected cut.expected; fi
        dd if=/dev/zero of=cut.expected bs=4 count=1 conv=notrunc 2>/dev/null
        for image in translator-cut translator-loop; do
            timeout -s KILL 8 "$vz" --проверить-arm64 "$d/$image.Image" "$d/cut.disk" --запись |
                cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
            cmp cut.disk cut.expected
            echo "PASS $image-interrupted-$phase"
        done
        cp cut.disk "phase$phase.disk"
    done
    # Модель обрыва посередине тела. Эталон длиннее одной страницы.
    { head -c 4096 phase2.disk; tail -c 4096 phase1.disk; } > mixed-response.disk
    if cmp -s mixed-response.disk phase2.disk; then exit 1; fi
    cp mixed-response.disk mixed-response.expected
    timeout -s KILL 8 "$vz" --проверить-arm64 "$d/translator-loop.Image" "$d/mixed-response.disk" --запись |
        cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
    cmp mixed-response.disk mixed-response.expected
    echo "PASS translator-disk-mixed-response"
    for sample in bad0 bad5 bad8 bad8191 swift0 duplicate utf8 swift6 suffix swift1 swift2 swift3 swift4 swift5 batch; do
        image=translator
        if [[ $sample == batch ]]; then image=translator-batch; fi
        timeout -s KILL 8 "$vz" --проверить-arm64 "$d/$image.Image" "$d/$sample.disk" --запись |
            cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
        cmp "$sample.disk" "$sample.expected"
        echo "PASS translator-disk-$sample"
    done
    if [[ -n ${FUMA_MESH_PROBE:-} ]]; then
        modules=$(dirname "$FUMA_MESH_PROBE")
        compiler="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh"
        printf '%s\n' '["null","0","{\"a\":1}","\"😀\"","[]","{"]' > arguments.json
        jq -s '.[0]+[.[1][0]]' bound-program.json source.json > functions.json
        for index in 0 1 2 3 4 5 6; do
            sample=swift$index
            jq -j --argjson i "$index" '.[$i]."ожидание"' functions.json > expected.txt
            node - "$sample.disk" > guest.txt <<'JS'
const disk = require('fs').readFileSync(process.argv[2]);
if (disk.toString('utf8',0,4)!=='FJR1' || disk.readUInt32LE(8)!==0) throw Error('Нет функции');
process.stdout.write(disk.subarray(12,12+disk.readUInt32LE(4)));
JS
            bash "$compiler" "$modules" "$d/$sample" "$d/guest.txt" --из-образа "$d/expected.txt"
            "$d/$sample/граф" < arguments.json > compiled.json
            jq --slurpfile cases functions.json --argjson i "$index" '."определения"=[] |
                ."шаги"[0]."аргументы"."граф" = $cases[0][$i]."вход"' source.fuma > "$sample.fuma"
            if [[ $index == 2 || $index == 3 || $index == 4 ]]; then
                levels=(11 12 15)
                jq -e --argjson n "${levels[index-2]}" '
                    (reduce range($n) as $i ("x";[.])|tojson) as $nested |
                    . == ([range(5)|$nested]+["\"схема\""])' compiled.json >/dev/null
            fi
            if [[ $index == 1 ]]; then
                jq -e 'length==6 and all(.[]; .=="\"схема\"")' compiled.json >/dev/null
            fi
            bash "$compiler" "$modules" "$d/native$index" "$d/$sample.fuma"
            "$d/native$index/граф" < arguments.json > native.json
            cmp native.json compiled.json
            jq -r '.[]' arguments.json | while IFS= read -r input; do
                if printf %s "$input" | "$FUMA_MESH_PROBE" исполнить --определение "$sample.fuma" --вход текст > out.json 2> err.json; then
                    jq -ec '."результат"."значение"' out.json
                else
                    jq -ec '."код"|tojson' err.json
                fi
            done | jq -s '.' > interpreted.json
            jq -e --slurpfile reference interpreted.json '. == $reference[0]' compiled.json >/dev/null
            echo "PASS translator-compiled-$sample"
        done
    fi
    # Вставляем исходный JSON без округления границ Int64 в jq.
    jq -er '[."случаи"[] | select(."имя"!="дробь") |
        "{\"вход\":" + ."входJSON" + "," +
        (."ожидается" | if .exit==0 then {"ожидание":."значение"} else {"отказ":."код"} end | tojson | .[1:])]
        | select(length==16) | "[" + join(",") + "]"' "$scalar_dir/ожидания.json" > scalar.json
    check_graph "$scalar_dir/программа-проверки.json" scalar.json scalar-at
    jq '."шаги"[0]."аргументы"."граф"."результат"=["длина",["переменная","вход"]]' \
        "$scalar_dir/программа-проверки.json" > length.fuma
    cat > length.json <<'JSON'
[
    {"вход":"e\u0301😀","ожидание":3},
    {"вход":"é","ожидание":1},
    {"вход":{"a":1,"b":2},"ожидание":2},
    {"вход":[0,1,2],"ожидание":3},
    {"вход":null,"отказ":"тип-JSON"}
]
JSON
    check_graph length.fuma length.json scalar-length
    jq -n '
        def example($roots;$edges;$answer):
            {"вход":{"выбор":$roots,"связи":$edges}} +
            (if ($answer|type)=="string" then {"отказ":$answer}
             else {"ожидание":{"достигнуты":$answer[0],"недоступны":$answer[1]}} end);
        ("ё"*128) as $limit |
        [example([];{"x":42};[[],[]]),
         example(["c","c","a"];{"c":["b","a","b"],"b":["a"],"a":[],"x":["x"]};[["a","b","c"],[]]),
         example(["z","x","y"];{"x":["z","a","b","z"],"a":["b","c"],"bad":0};[["a","x"],["b","c","y","z"]]),
         example(["ё","é","e\u0301","я","A"];{"é":[],"A":[],"я":[],"ё":[]};[["A","é","я","ё"],["e\u0301"]]),
         example([$limit];{};[[],[$limit]]),
         example(["x"];{"x":["x"]};"цикл-зависимостей"),
         example(["x"];{"x":["y"],"y":["z"],"z":["x"]};"цикл-зависимостей"),
         example(["x"];{"x":null};"тип-JSON"),
         example(["x"];{"x":["x",1]};"тип-JSON"),
         example(["x"];{"x":[""]};"тип-JSON"),
         example([$limit+"a"];{};"тип-JSON"),
         example([false];{};"тип-JSON"),
         example(null;{};"тип-JSON"),
         example([];[];"тип-JSON")]' > closure.json
    check_graph "$p/замыкание-зависимостей/определение.json" closure.json closure
    jq '[.[] | select(."вход"."выбор"|type=="array" and length>0) |
        select(."вход"."выбор"[0]=="x" or ."вход"."выбор"[0]=="c") |
        {"вход":{"раздел":"причины","состояние":{"ревизия":7,"корень":."вход"."выбор"[0],"связи":."вход"."связи"}}} +
        (if has("отказ") then {"отказ":."отказ"} else
            {"ожидание":{"ревизия":7,"статус":"доступно","значение":."ожидание"}} end)] |
        if length==6 then . else error("Потерян пример чтения причин") end' closure.json > causes.json
    check_graph "$p/история-версий/чтение-состояния.json" causes.json causes
    cat > lookup-closure.json <<'JSON'
[
  {"вход":{"выбор":["r","b","r"]},"снимокСвязей":{"r":["b","a","b"],"b":["c","x"],"a":["x","c"],"c":[],"посторонний":["посторонний"]},
   "запросыСвязей":["r","b","c","x","a"],"ожидание":{"достигнуты":["a","b","c","r"],"недоступны":["x"]}},
  {"вход":{"выбор":["a"]},"снимокСвязей":{"a":["b","c"],"b":["a"],"c":[]},"запросыСвязей":["a","b"],"отказ":"цикл-зависимостей"},
  {"вход":{"выбор":["é","e\u0301","é"]},"снимокСвязей":{"é":[]},"запросыСвязей":["é","e\u0301"],
   "ожидание":{"достигнуты":["é"],"недоступны":["e\u0301"]}},
  {"вход":{"выбор":[]},"снимокСвязей":{"a":["a"]},"запросыСвязей":[],"ожидание":{"достигнуты":[],"недоступны":[]}}
]
JSON
    check_graph "$p/замыкание-зависимостей/определение.json" lookup-closure.json lookup-closure
    # Те же примеры FUMA через внешний источник с одним буфером ответов.
    (cd "$root" && "${FUMA_CONSTRUCTOR:-.build/debug/fum-konstruktor}" развернуть-исходник fuma/packages/типизация/пример-сохранения-ответов.fuma --без-вм) > lookup-values.fuma
    jq '[.cases[] | ."снимокСвязей" = ."вход"."связи" | ."вход" = {} | ."запросыСвязей" = ["а","б"]]' \
        "$p/типизация/пример-сохранения-ответов.fuma" > lookup-values.json
    check_graph lookup-values.fuma lookup-values.json lookup-values
    jq '[{"вход":{"раздел":"причины","состояние":{"ревизия":8,"корень":"r"}},
          "снимокСвязей":.[0]."снимокСвязей","запросыСвязей":.[0]."запросыСвязей",
          "ожидание":{"ревизия":8,"статус":"доступно","значение":.[0]."ожидание"}},
        {"вход":{"раздел":"обращение","состояние":{"ревизия":9,"обращение":"a"}},
          "снимокСвязей":{"a":["a"]},"запросыСвязей":[],
          "ожидание":{"ревизия":9,"статус":"доступно","значение":"a"}}]' lookup-closure.json > lookup-causes.json
    check_graph "$p/история-версий/чтение-состояния.json" lookup-causes.json lookup-causes
    (
        # 16 ячеек входа и проверки запросов, 20 для пар, 10 для закрытия адресов.
        jq -n '[range(10)|tostring] as $keys |
            [{"вход":{"выбор":["0"]},"запросыСвязей":$keys,
              "снимокСвязей":(reduce range(10) as $i ({}; .[$keys[$i]]=$keys[$i+1:$i+2])),
              "ожидание":{"достигнуты":$keys,"недоступны":[]}}]' > chain.json
        profile=(-DFUMA_GRAPH_CELL_LIMIT=46)
        check_graph "$p/замыкание-зависимостей/определение.json" chain.json lookup-fit
        jq '.[0] |= (del(."ожидание") | ."отказ"="значение")' chain.json > exhausted.json
        profile=(-DFUMA_GRAPH_CELL_LIMIT=45)
        check_graph "$p/замыкание-зависимостей/определение.json" exhausted.json lookup-exhausted
    )
    (
        profile=(-DFUMA_VZ_STREAM)
        jq '.[0:1] | .[0]."снимокСвязей"="диск"' lookup-causes.json > disk-causes.json
        node "$here/выпустить-граф-json-a64.mjs" "$p/история-версий/чтение-состояния.json" disk-causes.json > graph.c
        compile_graph
        build disk-links
        printf 'FLK1\001\0a\002\0\001\0x\001\0c\001\0b\002\0\001\0c\001\0x\001\0c\0\0\001\0r\003\0\001\0b\001\0a\001\0b' > links.raw
        truncate -s 4096 links.raw
        check_readonly links disk-links
        build changed-links -DFUMA_GRAPH_REJECTION=255
        LC_ALL=C tr x y < links.raw > changed.raw
        check_readonly changed changed-links
        build bad-links -DFUMA_GRAPH_REJECTION=254
        for bad in 'FLK2' 'FLK1\001\0\377\0\0' 'FLK1\001\0a\0\0\001\0a' 'FLK1\0\0x' 'FLK1\001\0a\377\377' 'FLK1\001\001'; do
            printf '%b' "$bad" > invalid.raw
            truncate -s 4096 invalid.raw
            check_readonly invalid bad-links
        done
    )
    # Архив вызовов
    (
        profile=(-DFUMA_VZ_STREAM)
        umask 077
        package="$root/Приложения/FUMA/Packages/ИсторияВерсий"
        swift build --package-path "$package" --product fum-history >/dev/null
        cli="$package/.build/debug/fum-history"
        archive=$(cd "$(mktemp -d)" && pwd -P)
        trap 'unlink "$archive/сегмент.fumobs" && rmdir "$archive"' EXIT
        "$cli" --история-вызовов начать "$archive" "$p/история-версий/переход.json" >/dev/null
        "$cli" --история-вызовов сохранить "$archive" "$p/диапазоны-fumos/определение.json" >/dev/null
        jq '.[0]."вход"' "$p/диапазоны-fumos/примеры.json" > call.json
        "$cli" --история-вызовов вызвать "$archive" "$d/call.json" > ref.json
        "$cli" --история-вызовов вызвать "$archive" "$d/call.json" > ref.json
        "$cli" --история-вызовов причины "$archive" "$d/ref.json" > causes.json
        cp "$archive/сегмент.fumobs" original.fumobs
        head -c 100 original.fumobs > truncated.fumobs
        if node "$here/связи-вызовов.mjs" truncated.fumobs ref.json causes.json > rejected.json 2> rejected.log; then
            exit 1
        fi
        [[ ! -e archive-links.raw && ! -s rejected.json ]]
        node "$here/связи-вызовов.mjs" original.fumobs ref.json causes.json > archive-links.json
        jq -e '.[0]."ожидание"."значение" | (."достигнуты"|length)==4 and ."недоступны"==[]' archive-links.json >/dev/null
        node "$here/выпустить-граф-json-a64.mjs" "$p/история-версий/чтение-состояния.json" archive-links.json > graph.c
        compile_graph
        build archive-links
        check_readonly archive-links archive-links
        # Тот же граф на исходных кадрах FUMOBS01.
        prepare_segment_disk() {
            local bytes
            bytes=$(wc -c < "$1")
            ((bytes > 0 && bytes <= segment_capacity)) || return 1
            cp "$1" "$2.raw"
            truncate -s "$segment_capacity" "$2.raw"
        }
        check_call_segment() {
            local bytes pages
            bytes=$(wc -c < "$1")
            pages=$(((bytes+4095)/4096))
            if ((pages < ${3:-1})); then pages=$3; fi
            segment_capacity=$((pages*4096))
            profile=(-DFUMA_VZ_STREAM -DFUMA_OBS_INPUT "-DFUMA_VZ_STREAM_PAGES=$pages" -I "$root/Зависимости/libgit2/src/util/hash/rfc6234")
            jq -n --slurpfile ref ref.json --slurpfile result causes.json '
              $ref[0] as $r | $result[0] as $expected |
              [{"вход":{"раздел":"причины","состояние":{"ревизия":$r."номер",
                 "корень":"версия:\($r."номер"):\($r."хэшЗаписи")"}},
                "снимокСвязей":"FUMOBS01","запросыСвязей":($expected."достигнуты"|map(select(startswith("версия:")))|sort_by(split(":")[1]|tonumber)|reverse),
                "ожидание":{"ревизия":$r."номер","статус":"доступно","значение":$expected}}]' > segment.json
            if [[ -n ${4:-} ]]; then
                jq --slurpfile links "$4" '.[0]."прямыеСвязи"=$links[0]' segment.json > checked.json
                mv checked.json segment.json
            fi
            if [[ -n ${5:-} ]]; then
                jq --rawfile program "$5" '.[0] |= (."программаПреобразования"=$program |
                  ."ожидание"."значение"."достигнуты" as $a |
                  ."запросыСвязей"=[$a[4],$a[3],$a[2],$a[1],$a[0],$a[5]])' segment.json > checked.json
                mv checked.json segment.json
            fi
            node "$here/выпустить-граф-json-a64.mjs" "$p/история-версий/чтение-состояния.json" segment.json > graph.c
            compile_graph
            # Загрузчик этого профиля не исправляет абсолютные указатели.
            "$llvm/llvm-readelf" -r graph.o > segment-relocations.txt
            if grep -q 'R_AARCH64_ABS' segment-relocations.txt; then
                cat segment-relocations.txt >&2
                exit 1
            fi
            if [[ -n ${6:-} ]]; then
                build "$2" "-DFUMA_GRAPH_REJECTION=$6"
            else
                build "$2"
            fi
            prepare_segment_disk "$1" "$2"
            check_readonly "$2" "$2"
        }
        # Дополнительное место для повторной упаковки с тремя фрагментами.
        check_call_segment original.fumobs segment 16
        build broken-segment -DFUMA_GRAPH_REJECTION=254
        # Целый префикс с верной цепочкой, но без последнего вызова.
        node -e 'const b=require("node:fs").readFileSync("original.fumobs");
          let i=8;
          for(let k=0;k<9;k++) i+=88+b.readUInt32BE(i+8)+b.readUInt32BE(i+12);
          process.stdout.write(b.subarray(0,i))' > prefix.raw
        truncate -s "$segment_capacity" prefix.raw
        check_readonly prefix broken-segment
        for offset in 0 16 64 640 "$((segment_capacity-1))"; do
            cp segment.raw broken.raw
            printf '\377' | dd of=broken.raw bs=1 seek="$offset" conv=notrunc 2>/dev/null
            check_readonly broken broken-segment
        done
        (
            mkdir fragments
            cd fragments
            node "$here/связи-вызовов.mjs" ../original.fumobs ../ref.json ../causes.json --фрагменты >/dev/null
            sample=$(cd "$(mktemp -d)" && pwd -P)
            trap 'unlink "$sample/сегмент.fumobs" && rmdir "$sample"' EXIT
            for mode in целый номер смещение число; do
                cp "$mode.fumobs" "$sample/сегмент.fumobs"
                image=broken-segment
                if "$cli" --история-вызовов причины "$sample" "$d/ref.json" > answer.json 2> error.log; then
                    [[ $mode == целый ]]
                    cmp answer.json ../causes.json
                    image=segment
                else
                    [[ $mode != целый ]]
                fi
                prepare_segment_disk "$mode.fumobs" "$d/$mode"
                (cd "$d" && check_readonly "$mode" "$image")
            done
        )
        cmp original.fumobs "$archive/сегмент.fumobs"
        (
            long=$(cd "$(mktemp -d)" && pwd -P)
            trap 'unlink "$long/сегмент.fumobs" && rmdir "$long"' EXIT
            definition="$p/сверка-результата-теста/определение.json"
            "$cli" --история-вызовов начать "$long" "$p/история-версий/переход.json" >/dev/null
            "$cli" --история-вызовов сохранить "$long" "$definition" >/dev/null
            printf '%s\n' '{"ожидание":1,"наблюдение":1}' > compare.json
            for i in {2..9}; do
                "$cli" --история-вызовов вызвать "$long" "$d/compare.json" >/dev/null
            done
            jq '."версия"=2' "$definition" > updated.json
            "$cli" --история-вызовов сохранить "$long" "$d/updated.json" >/dev/null
            "$cli" --история-вызовов вызвать "$long" "$d/compare.json" > ref.json
            jq -e '."номер"==11' ref.json >/dev/null
            "$cli" --история-вызовов причины "$long" "$d/ref.json" > causes.json
            jq -e '(."достигнуты"|length)==12 and ."недоступны"==[]' causes.json >/dev/null
            check_call_segment "$long/сегмент.fumobs" long-segment
            # Крупная запись пересекает границу 16-битного счётчика байтов.
            printf '%70000s' '' > wide.json
            cat compare.json >> wide.json
            "$cli" --история-вызовов вызвать "$long" "$d/wide.json" > ref.json
            "$cli" --история-вызовов причины "$long" "$d/ref.json" > causes.json
            jq -e '(."достигнуты"|length)==13 and ."недоступны"==[]' causes.json >/dev/null
            size=$(wc -c < "$long/сегмент.fumobs")
            ((size > 65536))
            check_call_segment "$long/сегмент.fumobs" wide-segment
            ((segment_capacity == (size+4095)/4096*4096))
            check_call_segment "$long/сегмент.fumobs" max-segment 256
            build wrong-size -DFUMA_GRAPH_REJECTION=4
            check_readonly wide-segment wrong-size
            for invalid in -DFUMA_VZ_STREAM_PAGES=257 -DFUMA_VZ_WRITE; do
                if "$llvm/clang" --target=aarch64-none-elf -DFUMA_VZ_STREAM -DFUMA_OBS_INPUT "$invalid" \
                    -c "$here/загрузка-графа-json-a64.S" -o rejected.o 2> invalid-profile.log; then
                    exit 1
                fi
                grep -q 'Expected a read-only observation segment' invalid-profile.log
            done
            for i in {1..3}; do
                "$cli" --история-вызовов вызвать "$long" "$d/wide.json" > ref.json
            done
            "$cli" --история-вызовов причины "$long" "$d/ref.json" > causes.json
            jq -e '(."достигнуты"|length)==16 and ."недоступны"==[]' causes.json >/dev/null
            size=$(wc -c < "$long/сегмент.fumobs")
            ((size > 262144))
            check_call_segment "$long/сегмент.fumobs" paged-segment
            build broken-paged -DFUMA_GRAPH_REJECTION=254
            cp paged-segment.raw late.raw
            printf '\377' | dd of=late.raw bs=1 seek=270000 conv=notrunc 2>/dev/null
            check_readonly late broken-paged
        )
        history_call() {
            "$cli" --история-вызовов "$1" "$sample" "$2" "${@:3}"
        }
        (
            sample=$(cd "$(mktemp -d)" && pwd -P)
            trap 'unlink "$sample/сегмент.fumobs" && rmdir "$sample"' EXIT
            history_call начать "$p/история-версий/переход.json" >/dev/null
            history_call сохранить "$root/Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/Определения/UTF-8-в-UTF-32LE.json" >/dev/null
            printf 'ё🌍' > utf8.bin
            history_call вызвать "$d/utf8.bin" --тип-входа байты > source.json
            cat > pack.json <<'JSON'
{"схема":"fum.определение-оператора.1","идентификатор":"сериализация-скаляров","версия":1,
 "правила":[],"шаги":[{"идентификатор":"упаковка","оператор":"упаковать-слова",
 "аргументы":{"ширина":4,"порядок":"BE"}}]}
JSON
            history_call сохранить "$d/pack.json" >/dev/null
            printf '[1105,127757]' > scalars.json
            history_call вызвать "$d/scalars.json" --тип-входа скаляры > direct.json
            printf '[55296]' > invalid-scalar.json
            history_call вызвать-с-записью-отказа "$d/invalid-scalar.json" --тип-входа скаляры > refusal.json
            history_call вызвать "$d/source.json" --тип-входа скаляры-из-вызова > ref.json
            history_call причины "$d/ref.json" > causes.json
            jq -e '(."достигнуты"|length)==7 and ."недоступны"==[]' causes.json >/dev/null
            jq '."достигнуты" | {(.[6]):[.[5],.[3],.[2]], (.[5]):[.[4],.[3]], (.[2]):[.[1]]}' causes.json > parents.json
            check_call_segment "$sample/сегмент.fumobs" typed-segment 1 parents.json
        )
        (
            sample=$(cd "$(mktemp -d)" && pwd -P)
            trap 'unlink "$sample/сегмент.fumobs" && rmdir "$sample"' EXIT
            history_call начать "$p/история-версий/переход.json" >/dev/null
            jq '."шаги"[0]."аргументы"."граф"."результат"=["умножить",["переменная","вход"],2]
                | ."идентификатор"="удвоение"' "$p/сверка-результата-теста/определение.json" > double.json
            history_call сохранить "$d/double.json" >/dev/null
            printf 7 > seven.txt
            history_call вызвать "$d/seven.txt" > original-call.json
            node "$here/связи-вызовов.mjs" "$sample/сегмент.fumobs" --ветвь
            history_call преобразовать "$d/original-call.json" "$p/история-версий/преобразовать-оператор.json" > transformed.json
            history_call вызвать "$d/seven.txt" > ref.json
            history_call причины "$d/ref.json" > causes.json
            jq -e '(."достигнуты"|length)==6 and ."недоступны"==[]' causes.json >/dev/null
            jq '."достигнуты" | {(.[3]):[.[2],.[1],.[5]], (.[5]):[]}' causes.json > transformed-parents.json
            jq -cjS . "$p/история-версий/преобразовать-оператор.json" > transform.json
            check_call_segment "$sample/сегмент.fumobs" transform-segment 1 transformed-parents.json transform.json
            jq -cjS '."версия" += 1' transform.json > other-transform.json
            check_call_segment "$sample/сегмент.fumobs" other-transform 1 transformed-parents.json other-transform.json 254
            cp branch.fumobs "$sample/сегмент.fumobs"
            cp branch.json ref.json
            history_call причины "$d/ref.json" > causes.json
            jq -e '([."достигнуты"[] | split(":")[1]]==["0","1","4"]) and ."недоступны"==[]' causes.json >/dev/null
            jq '."достигнуты" | {(.[2]):[.[1]]}' causes.json > branch-parents.json
            check_call_segment "$sample/сегмент.fumobs" branch-segment 1 branch-parents.json
            cp noop.fumobs "$sample/сегмент.fumobs"
            if history_call причины "$d/ref.json" > invalid.json 2> invalid.log; then exit 1; fi
            check_call_segment "$sample/сегмент.fumobs" noop 1 branch-parents.json "" 254
            cp undo.fumobs "$sample/сегмент.fumobs"
            check_call_segment "$sample/сегмент.fumobs" stale-root 1 branch-parents.json "" 254
            cp original-call.json ref.json
            history_call причины "$d/ref.json" > causes.json
            jq -e '([."достигнуты"[] | split(":")[1]]==["0","1","2"]) and ."недоступны"==[]' causes.json >/dev/null
            check_call_segment "$sample/сегмент.fumobs" after-undo 1
            for mode in selected preferred wrong; do
                cp "$mode.fumobs" "$sample/сегмент.fumobs"
                if [[ $mode == preferred ]]; then cp branch.json ref.json; else cp original-call.json ref.json; fi
                if [[ $mode == wrong ]]; then
                    if history_call причины "$d/ref.json" > invalid.json 2> invalid.log; then exit 1; fi
                    cp selected-causes.json causes.json
                    check_call_segment "$sample/сегмент.fumobs" wrong-redo 1 selected-parents.json "" 254
                    continue
                fi
                history_call причины "$d/ref.json" > causes.json
                jq -e --slurpfile ref ref.json '([."достигнуты"[] | split(":")[1]|tonumber]==[0,1,$ref[0]."номер"]) and ."недоступны"==[]' causes.json >/dev/null
                cp causes.json "$mode-causes.json"
                jq '."достигнуты" | {(.[2]):[.[1]]}' causes.json > "$mode-parents.json"
                check_call_segment "$sample/сегмент.fumobs" "$mode-redo" 1 "$mode-parents.json"
            done
            cp local.fumobs "$sample/сегмент.fumobs"
            cp local.json ref.json
            history_call причины "$d/ref.json" > causes.json
            jq -e '([."достигнуты"[] | split(":")[1]]==["0","7","8"]) and ."недоступны"==[]' causes.json >/dev/null
            check_call_segment "$sample/сегмент.fumobs" local-definition 1
            cp sibling.fumobs "$sample/сегмент.fumobs"
            cp sibling.json ref.json
            if history_call причины "$d/ref.json" > invalid.json 2> invalid.log; then exit 1; fi
            grep -q 'недоступноеОпределение' invalid.log
            jq --slurpfile ref ref.json '{"версия:8:\($ref[0]."хэшЗаписи")":[."достигнуты"[1]]}' causes.json > sibling-parents.json
            check_call_segment "$sample/сегмент.fumobs" sibling-definition 1 sibling-parents.json "" 254
        )
    )
    # Конец проверки диска связей.
    # На трёх адресах любой достижимый адрес и любой цикл видны за три шага.
    jq -n '
        ["a","b","c"] as $names |
        def bit($mask;$pos): ($mask / pow(2;$pos) | floor)%2;
        [range(512) as $mask |
            [range(3) as $i | [range(3) as $j | bit($mask;3*$i+$j)]] as $edges |
            (reduce range(3) as $k ($edges;
                . as $m | [range(3) as $i | [range(3) as $j |
                    ([$m[$i][$j],($m[$i][$k]*$m[$k][$j])]|max)]])) as $paths |
            [range(3) | select(.==0 or $paths[0][.]==1)] as $seen |
            {"вход":{"выбор":["a"],"связи":(reduce range(3) as $i ({};
                .[$names[$i]]=[range(3) as $j | select($edges[$i][$j]==1) | $names[$j]]))}} +
            (if any($seen[]; $paths[.][.]==1) then {"отказ":"цикл-зависимостей"}
             else {"ожидание":{"достигнуты":[$seen[] as $i | $names[$i]],"недоступны":[]}} end)]' > directed.json
    jq -e 'length==512 and ([.[] | select(has("отказ"))]|length)==427' directed.json >/dev/null
    for offset in 0 64 128 192 256 320 384 448; do
        jq --argjson start "$offset" '.[$start:$start+64]' directed.json > directed-part.json
        check_graph "$p/замыкание-зависимостей/определение.json" directed-part.json "closure-$offset"
    done
    jq -e '[."случаи"[] | select(."имя"=="дробь") | {"вход":(."входJSON"|fromjson),"ожидание":null}]
        | select(length==1)' "$scalar_dir/ожидания.json" > fractional.json
    if node "$here/выпустить-граф-json-a64.mjs" "$scalar_dir/программа-проверки.json" fractional.json > rejected.c 2> rejected.err; then exit 1; fi
    [[ ! -s rejected.c ]] && grep -Fxq 'Error: Ожидалось точное целое JSON' rejected.err || exit 1
    jq -n '[{"вход":{"ширина":10,"длина":8,"толщина":2,"отверстия":[]},
        "ожидание":{"единица":"мм","вершины":[(0,2) as $z | (0,8) as $y | (0,10) as $x | [$x,$y,$z]],
        "треугольники":[[0,2,3],[0,3,1],[4,5,7],[4,7,6],[0,1,5],[0,5,4],
                         [1,3,7],[1,7,5],[3,2,6],[3,6,7],[2,0,4],[2,4,6]]}}]' > panel.json
    check_graph "$p/параметрическая-сетка/выдавить-панель.json" panel.json panel
    if [[ -n ${FUMA_MESH_PROBE:-} ]]; then
        mesh="$p/параметрическая-сетка"
        swiftc "$mesh/проверить-сетку.swift" -o ./mesh-check
        ./mesh-check связать "$mesh/собрать-панель-с-вкладышем.json" "$mesh/выдавить-панель.json" "$mesh/разбить-квадратичный-профиль.json" > mesh-assembly.json
        mesh_cases() {
            local mode=$1 program=$2
            ./mesh-check "$mesh/эталоны.json" "$mode" вход > mesh-input.json
            jq -r '.[]' mesh-input.json | while IFS= read -r input; do
                if printf %s "$input" | "$FUMA_MESH_PROBE" исполнить --определение "$program" --вход текст > mesh-result.json 2> mesh-error.json; then
                    jq -ce '{"наблюдение":{"результат":."результат"}}' mesh-result.json
                else
                    jq -ce 'select(."код"=="диапазон-JSON") | {"ошибка":."код"}' mesh-error.json
                fi
            done | jq -s '{"результаты":.}' > mesh-output.json
            ./mesh-check "$mesh/эталоны.json" "$mode" mesh-output.json
            jq -ne --slurpfile inputs mesh-input.json --slurpfile outputs mesh-output.json '
                $inputs[0] as $i | $outputs[0]."результаты" as $o |
                select(($i|length)>0 and ($i|length)==($o|length)) |
                [range($i|length) as $k | {"вход":($i[$k]|fromjson)} +
                    (if $o[$k]."ошибка" then {"отказ":$o[$k]."ошибка"}
                     else {"ожидание":($o[$k]."наблюдение"."результат"."значение"|fromjson)} end)]' > mesh-cases.json
            check_graph "$program" mesh-cases.json "mesh-$mode"
        }
        mesh_cases панель "$mesh/выдавить-панель.json"
        mesh_cases кривая "$mesh/разбить-квадратичный-профиль.json"
        mesh_cases сборка "$d/mesh-assembly.json"
    fi
)
gesture="$root/fuma/packages/текстовый-буфер/перелистнуть.fuma"
truncate -s 4096 state.raw
reference_page '[1,3,1,20,1]' > expected.raw
graph save --сохранить-поток
build save -DFUMA_VZ_WRITE
run save state --запись
cmp expected.raw state.raw
truncate -s 4096 repeat.raw
run save repeat --запись
cmp state.raw repeat.raw
# Исполнитель видит только состояние с диска и продолжение. Все снимки
# записаны гостем и отличаются только накопленным смещением.
for x in 18 19; do
    jq --argjson x "$x" '.[0]."поток"[1][1]=($x-2) | .[0]."ожидание"[3]=$x' save.json > shorter.json
    graph shorter --сохранить-поток
    build shorter -DFUMA_VZ_WRITE
    truncate -s 4096 "state$x.raw"
    run shorter "state$x" --запись
    reference_page "[1,3,1,$x,1]" | cmp - "state$x.raw"
done
jq '.[0] | {"длина": (."вход"|length), "поток": ."поток"}' resume.json > continuation.json
graph continuation --продолжить-снимок
build continuation -DFUMA_VZ_WRITE
probe_continuation() {
    cp "$1.raw" probe.raw
    run continuation probe --запись
    reference_page "[1,3,1,$2,1,$3,3,3,0,0]" | cmp - probe.raw
}
probe_continuation state 20 0
probe_continuation state19 19 1
probe_continuation state 20 0
probe_continuation state18 18 1
# Один и тот же лист при добавке 40, разные листы при 41.
jq '."поток"[0][1]=41' continuation.json > shifted.json
graph shifted --продолжить-снимок
build continuation -DFUMA_VZ_WRITE
probe_continuation state18 18 1
probe_continuation state19 19 0
build occupied_answer -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=3
cp probe.raw occupied_answer.raw
run occupied_answer occupied_answer --запись
cmp probe.raw occupied_answer.raw
jq '. + {"ожидание":[0,3,3,0,0]}' continuation.json > leaked.json
if graph leaked --продолжить-снимок 2>leaked.log; then
    echo "Исполнитель принял встроенный ответ" >&2
    exit 1
fi
grep -q 'Нужны длина состояния' leaked.log
# Дальнейшие отрицательные проверки используют исходный граф записи.
graph save --сохранить-поток
build occupied -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=3
run occupied state --запись
cmp expected.raw state.raw
# Ошибочный результат не должен попасть на диск даже при разрешённой записи.
jq '.[0]."ожидание"[3] = 21' save.json > wrong.json
graph wrong --сохранить-поток
build mismatch -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=1
truncate -s 4096 empty.raw
cp empty.raw candidate.raw
run mismatch candidate --запись
cmp empty.raw candidate.raw
graph resume --продолжить-поток
build resume
run resume state
cmp expected.raw state.raw
build reject -DFUMA_GRAPH_REJECTION=3
for offset in 24 4095; do
    cp state.raw bad.raw
    printf '\025' | dd of=bad.raw bs=1 seek="$offset" conv=notrunc 2>/dev/null
    cp bad.raw original.raw
    echo "Подмена байта $offset"
    run reject bad
    cmp original.raw bad.raw
done

# Один объектный файл выбора письма проверяем с диагностикой и без диска.
profile=()
forms="$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки"
node "$forms/граф.mjs" --глифы | cmp - "$forms/глифы.fuma"
check_graph "$forms/глифы.fuma" "$forms/глифы.json" forms-report
build forms
timeout -s KILL 8 "$vz" --проверить-arm64 "$d/forms.Image" |
    cmp - <(printf 'FUMA:VZ:PSCI:OFF\n')
echo 'PASS forms'
typography="$root/Приложения/FUMA/Операторы/Лингвистика/Типографика"
check_graph "$typography/разметка.fuma" "$typography/примеры.json" typography
machine="$root/fuma/packages/машина"
check_graph "$machine/узел.fuma" "$machine/узел.json" node
check_graph "$machine/баланс.fuma" "$machine/сценарии.json" budget
check_graph "$machine/время-путей.fuma" "$machine/пути.json" timing

# Прерывание после первого пути. Второй путь меняет минимум удержания.
profile=(-DFUMA_VZ_STREAM)
timing="$machine/время-путей.fuma"
checkpoint='[2000,1025,1,1400,1,130,1,600,714285,2050000,1]'
jq --argjson state "$checkpoint" '.[0:1] | .[0]."сИсторией"=true | .[0] |= (."поток" |= .[:1] | ."ожидание"=$state)' "$machine/пути.json" > first.json
# В образ продолжения входят начальное состояние, полный поток и граница повтора.
jq '.[0:1] | .[0]."сИсторией"=true | .[0]."послеСобытий"=1' "$machine/пути.json" > second.json
mkdir previous
if [[ -n "$previous_kernel" ]]; then
    cp "$previous_kernel" previous/граф-json-a64.h
else
    # Эквивалентная реализация на неотрицательных аргументах после проверки знака.
    sed 's@numerator.data / denominator.data@(int64_t)((uint64_t)numerator.data / (uint64_t)denominator.data)@' \
        "$here/граф-json-a64.h" > previous/граф-json-a64.h
fi
if cmp -s "$here/граф-json-a64.h" previous/граф-json-a64.h; then
    echo "Прежнее ядро совпадает с текущим" >&2
    exit 1
fi
replay_across_kernels() {
    local disk=$1 operator=$2 prefix=$3 continuation=$4
    kernel_dir=previous graph "$prefix" --сохранить-поток "$operator"
    build "store_$disk" -DFUMA_VZ_WRITE
    truncate -s 4096 "$disk.raw"
    run "store_$disk" "$disk" --запись
    graph "$continuation" --продолжить-поток "$operator"
    build "resume_$disk"
    check_readonly "$disk" "resume_$disk"
}
jq '.[0]."сИсторией"=true' save.json > gesture_save.json
jq -s '.[0][0] as $a | .[1][0] as $b |
    if $a."ожидание" != $b."вход" then error("Разрыв жеста") else
    [$a + {"поток": ($a."поток" + $b."поток"), "ожидание": $b."ожидание",
        "сИсторией": true, "послеСобытий": ($a."поток" | length)}] end' save.json resume.json > gesture_resume.json
(
    profile=()
    jq '.[0] |= del(."сИсторией", ."послеСобытий")' gesture_resume.json > uninterrupted.json
    check_graph "$gesture" uninterrupted.json uninterrupted
)
replay_across_kernels gesture "$gesture" gesture_save gesture_resume
# Голый снимок имеет те же пять слов, но не подтверждает события.
build reject_bare -DFUMA_GRAPH_REJECTION=3
check_readonly state reject_bare
# Суммарное смещение остаётся 20 при иной последовательности.
jq '.[0]."поток"[0][1]=3 | .[0]."поток"[1][1]=17' gesture_resume.json > redistributed.json
graph redistributed --продолжить-поток "$gesture"
build reject_gesture -DFUMA_GRAPH_REJECTION=3
check_readonly gesture reject_gesture
# Из той же истории меняем только фазу третьего события. После отмены
# повторяем исходное продолжение и проверяем отказ при чужом ожидании.
jq '.[0]."поток"[2][0]=3 | .[0]."ожидание"=[1,3,3,0,0]' gesture_resume.json > cancel_gesture.json
graph cancel_gesture --продолжить-поток
build cancel_gesture
check_readonly gesture cancel_gesture
check_readonly gesture resume_gesture
jq '.[0]."ожидание"[0]=0' cancel_gesture.json > wrong_cancel.json
graph wrong_cancel --продолжить-поток
build wrong_cancel -DFUMA_GRAPH_REJECTION=1
check_readonly gesture wrong_cancel
# Порог уже пройден. Остаток того же жеста не должен сдвинуть лист повторно.
jq '.[0:1] | .[0] += {"сИсторией":true,"послеСобытий":2}' "$here/перелистнуть.json" > turned_resume.json
jq '.[0] |= (del(."послеСобытий") | ."поток" |= .[:2] | ."ожидание"=[1,3,3,0,0])' turned_resume.json > turned_save.json
replay_across_kernels turned "$gesture" turned_save turned_resume
replay_across_kernels path "$timing" first second
history='[844318790,11,1,10,1,11,1074,1088,1077,1084,1103,45,1087,1091,1090,1077,1081,2000,1025,0,0,0,0,0,0,0,0,0,250,1200,100,100,200,250,100,80,0,50]'
reference_page "$(jq -cn --argjson a "$checkpoint" --argjson b "$history" '$a+$b')" > path-reference.raw
put_source_digest() {
    shasum -a 256 "$1" | cut -d" " -f1 | xxd -r -p | dd of="$2" bs=1 seek=392 conv=notrunc 2>/dev/null
}
put_source_digest "$timing" path-reference.raw
cmp path-reference.raw path.raw
# Даже если новый минимум скрыл бы подмену старого, исходный снимок обязан совпасть.
build reject_path -DFUMA_GRAPH_REJECTION=3
cp path.raw stale.raw
printf '\203' | dd of=stale.raw bs=1 seek=40 conv=notrunc 2>/dev/null
check_readonly stale reject_path
# Ошибка деления на первом пути скрывается вторым минимумом.
(
    mkdir candidate
    sed 's@numerator.data / denominator.data@numerator.data / denominator.data + (numerator.data == 10000 \&\& denominator.data == 1000)@' \
        "$here/граф-json-a64.h" > candidate/граф-json-a64.h
    if cmp -s "$here/граф-json-a64.h" candidate/граф-json-a64.h; then exit 1; fi
    kernel_dir=candidate
    jq '.[0:1]' "$machine/пути.json" > continuous.json
    profile=()
    check_graph "$timing" continuous.json masked_error
    profile=(-DFUMA_VZ_STREAM)
    graph second --продолжить-поток "$timing"
    build reject_kernel -DFUMA_GRAPH_REJECTION=3
    check_readonly path reject_kernel
)

# Снимок верный, но для другого первого события. Итоговый минимум был бы тот же.
jq '.[0]."поток"[0][0]+=1' second.json > other.json
graph other --продолжить-поток "$timing"
build reject_history -DFUMA_GRAPH_REJECTION=3
check_readonly path reject_history
# 100 × 100 и 101 × 100 дают одинаковые 10 пс после округления вниз.
jq '.[0]."поток"[0][2]=101' second.json > same.json
graph same --продолжить-поток "$timing"
build reject_same -DFUMA_GRAPH_REJECTION=3
check_readonly path reject_same
# Нижняя граница периода меняется, но 2000 пс допустимы в обоих графах.
jq '."шаги"[0]."аргументы"."граф"."переменные"[0]."значение"[2]=2' "$timing" > revised.fuma
graph second --продолжить-поток revised.fuma
build reject_revision -DFUMA_GRAPH_REJECTION=3
check_readonly path reject_revision
# Контрольный образ с изменённым графом успешно читает собственный лист.
cp path.raw revised.raw
put_source_digest revised.fuma revised.raw
build revised_ok
check_readonly revised revised_ok
# FHS1 не содержит отпечатка и не может автоматически стать FHS2.
cp path.raw legacy.raw
printf '1' | dd of=legacy.raw bs=1 seek=91 conv=notrunc 2>/dev/null
dd if=/dev/zero of=legacy.raw bs=1 seek=392 count=32 conv=notrunc 2>/dev/null
check_readonly legacy reject_path
# Теперь меняем только само устройство. Состояние оставляем побайтно прежним.
for offset in 120 328 392 4095; do
    cp path.raw changed.raw
    printf '\145' | dd of=changed.raw bs=1 seek="$offset" conv=notrunc 2>/dev/null
    echo "Подмена истории или заполнения по смещению $offset"
    check_readonly changed reject_path
done
# При 48 путях нужно 523 слова. Усечение истории запрещено.
jq '.[0]."поток" |= (.[0] as $path | [range(48) | $path])' first.json > overflow.json
if graph overflow --сохранить-поток "$timing" 2>overflow.log; then exit 1; fi
grep -Fq 'История потока не помещается в лист' overflow.log
echo "PASS history overflow"
# Если граница совпала с концом потока, продолжение не повторяет последнее событие.
jq '.[0]."послеСобытий"=1' first.json > full.json
graph full --продолжить-поток "$timing"
build full_prefix
run full_prefix path
cmp path-reference.raw path.raw
for boundary in 0 -1 1.5 3 null; do
    jq --argjson n "$boundary" '.[0]."послеСобытий"=$n' second.json > invalid.json
    if graph invalid --продолжить-поток "$timing" 2>invalid.log; then exit 1; fi
    expected_error='Недопустимая граница повтора потока'
    if [[ $boundary == 1.5 ]]; then expected_error='Ожидалось точное целое JSON'; fi
    [[ ! -s graph.c ]] && grep -Fxq "Error: $expected_error" invalid.log || exit 1
done
echo "PASS invalid boundaries"

# Два независимых логических адреса. Эталон хранится вне диска гостя.
jq '[.[0], (.[4] | ."адрес"=[0,9] | ."эталон"[0][0]=[0,9])]' "$here/снимок-повтора.json" > pages.json
node "$here/выпустить-граф-json-a64.mjs" "$root/fuma/packages/внимание/сверить-повтор.fuma" pages.json --страница-повтора > graph.c
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=2 -DFUMA_CAPTURE_PAGE)
# Захват на прежнем ядре, повтор и запись результата на текущем.
kernel_dir=previous compile_graph
build capture -DFUMA_VZ_WRITE
truncate -s 8192 pages.raw
run capture pages --запись
node -e 'const b=Buffer.alloc(8192); b.write("FUM1"); b.set([3,3,0,7,0,1,1],4); b.write("FUM1",4096); b.set([3,2,0,9,1,1,1],4100); process.stdout.write(b)' > reference.raw
cmp reference.raw pages.raw
# Проверяем размер диска и при записи.
build oversized_capture -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=4
truncate -s 12288 large.raw
cp large.raw large-before.raw
run oversized_capture large --запись
cmp large-before.raw large.raw
# Запрещаем частичную публикацию, если занята только последняя страница.
build busy -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=2
truncate -s 8192 busy.raw
printf '\001' | dd of=busy.raw bs=1 seek=8191 conv=notrunc 2>/dev/null
cp busy.raw busy-before.raw
run busy busy --запись
cmp busy-before.raw busy.raw
profile=(-DFUMA_VZ_STREAM -DFUMA_REPLAY_PAGE)
compile_graph
# Ёмкость совпадает с буфером загрузчика, но граф требует две страницы.
build undersized -DFUMA_GRAPH_REJECTION=2
dd if=pages.raw of=short.raw bs=4096 count=1 2>/dev/null
cp short.raw short-before.raw
run undersized short
cmp short-before.raw short.raw
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=2 -DFUMA_REPLAY_PAGE)
compile_graph
# Ошибочная пара объектов должна быть отклонена ещё до запуска гостя.
if (set -e; build unsafe -DFUMA_VZ_WRITE) 2>unsafe.log; then
    echo "Граф повтора связан с записывающим загрузчиком" >&2
    exit 1
fi
grep -Fq 'undefined symbol: fuma_check_graph_write' unsafe.log
echo "PASS replay read-only"
build replay
run replay pages
cmp reference.raw pages.raw
build different -DFUMA_GRAPH_REJECTION=1
build missing -DFUMA_GRAPH_REJECTION=2
build substitution -DFUMA_GRAPH_REJECTION=3
cp pages.raw altered.raw
printf '\000' | dd of=altered.raw bs=1 seek=4104 conv=notrunc 2>/dev/null
check_readonly altered different
dd if=pages.raw of=absent.raw bs=4096 count=1 2>/dev/null
truncate -s 8192 absent.raw
check_readonly absent missing
cp pages.raw duplicate.raw
printf '\007' | dd of=duplicate.raw bs=1 seek=4103 conv=notrunc 2>/dev/null
check_readonly duplicate missing
cp pages.raw padding.raw
printf '\001' | dd of=padding.raw bs=1 seek=8191 conv=notrunc 2>/dev/null
check_readonly padding substitution
# Согласованная подмена входа и результата сохраняет адрес и проходит обычный пересчёт.
cp pages.raw forged.raw
printf '\003\003\000\011\000\001\001' | dd of=forged.raw bs=1 seek=4100 conv=notrunc 2>/dev/null
check_readonly forged substitution

# Ёмкость устройства обязана совпасть с областью повтора до первого чтения.
build capacity -DFUMA_GRAPH_REJECTION=4
cp pages.raw extra.raw
truncate -s 12288 extra.raw
check_readonly extra capacity
check_readonly short capacity

# Две исходные страницы и отдельная свободная страница результата.
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=3 -DFUMA_REPLAY_PAGE -DFUMA_REPLAY_OUTPUT)
compile_graph
build output -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=2
cp pages.raw output.raw
truncate -s 12288 output.raw
run output output --запись
node -e 'const b=Buffer.alloc(4096); b.write("FUR1"); b.set([2,0,7,0,1,1,0,9,1,1,1],4); process.stdout.write(b)' > result.raw
cat reference.raw result.raw | cmp - output.raw
reject_output() {
    cp "$1.raw" rejected.raw
    truncate -s 12288 rejected.raw
    cp rejected.raw unchanged.raw
    build refused -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=2 -DFUMA_GRAPH_REJECTION="$2"
    run refused rejected --запись
    cmp unchanged.raw rejected.raw
}
reject_output output 2
cp pages.raw occupied.raw
printf '\001' | dd of=occupied.raw bs=1 seek=12287 conv=notrunc 2>/dev/null
reject_output occupied 2
reject_output absent 2
reject_output altered 1
reject_output forged 3
if build overwrite -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 2>overwrite.log; then exit 1; fi
grep -q 'Replay output requires the last page' overwrite.log
echo 'Отдельная страница повтора PASS'
(
    for n in 1 14; do
        jq --argjson n "$n" '.[0] as $base | [range($n) as $i | $base | ."адрес"=[0,$i] | ."эталон"[0][0]=[0,$i]]' "$here/снимок-повтора.json" > sample.json
        profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=$((n+1)) -DFUMA_REPLAY_PAGE -DFUMA_REPLAY_OUTPUT)
        graph sample --страница-повтора "$root/fuma/packages/внимание/сверить-повтор.fuma"
        build result -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=$n
        node -e 'const fs=require("fs"),n=+process.argv[1],b=Buffer.alloc(4096*(n+1));for(let i=0;i<n;i++){b.write("FUM1",i*4096);b.set([3,3,0,i,0,1,1],i*4096+4)}fs.writeFileSync("test.raw",b);b.write("FUR1",n*4096);b[n*4096+4]=n;for(let i=0;i<n;i++)b.set([0,i,0,1,1],4096*n+5+5*i);fs.writeFileSync("expected.raw",b)' "$n"
        run result test --запись
        cmp expected.raw test.raw
        echo "Граница страниц повтора PASS $n"
    done
)

# Два вклада и один бит памяти. Единственное событие — такт без данных.
profile=(-DFUMA_VZ_STREAM)
echo '{"длина":2,"поток":[[0]]}' > merge_bits.json
echo '{"длина":1,"поток":[[0]]}' > choose_bit.json
graph merge_bits --продолжить-снимок "$contributions/объединить.fuma"
build merge_bits -DFUMA_VZ_WRITE
graph choose_bit --продолжить-снимок "$contributions/выбрать.fuma"
build choose_bit -DFUMA_VZ_WRITE
# Порядок пар не кодирует правильный ответ. Исполнители заново загружаются на каждом такте.
for mode in full no_a no_b erase invert; do
    hits=0
    while read -r a b expected merged; do
        case $mode in
            no_a) a=0; merged=$b ;;
            no_b) b=0; merged=$a ;;
        esac
        reference_page "[$a,$b]" > pair.raw
        run merge_bits pair --запись
        bit=$(od -An -tu1 -j16 -N1 pair.raw | tr -d '[:space:]')
        [[ $bit == "$merged" ]] || exit 1
        reference_page "[$a,$b,$bit,0]" | cmp - pair.raw
        # Во второй диск переносим только третье слово. Все остальные байты нулевые.
        cp empty.raw choice.raw
        dd if=pair.raw of=choice.raw bs=8 skip=2 count=1 conv=notrunc 2>/dev/null
        case $mode in
            erase) bit=0; cp empty.raw choice.raw ;;
            invert) bit=$((1-bit)); reference_page "[$bit]" > choice.raw ;;
        esac
        reference_page "[$bit]" | cmp - choice.raw
        run choose_bit choice --запись
        command_id=$(od -An -tu1 -j8 -N1 choice.raw | tr -d '[:space:]')
        [[ $command_id == $((7+2*bit)) ]] || exit 1
        reference_page "[$bit,$command_id]" | cmp - choice.raw
        if [[ $command_id == "$expected" ]]; then hits=$((hits+1)); fi
    done <<'PAIRS'
0 1 9 1
1 0 9 1
0 0 7 0
1 1 7 0
PAIRS
    case $mode in
        full) target=4 ;;
        invert) target=0 ;;
        *) target=2 ;;
    esac
    echo "Два вклада $mode $hits/4"
    [[ $hits == "$target" ]] || exit 1
done

# Прогноз для 11 по ответам на 00, 01 и 10. Значение 2 означает отсутствие ответа.
echo '{"длина":3,"поток":[[0]]}' > predict.json
graph predict --продолжить-снимок "$contributions/предсказать.fuma"
build predict -DFUMA_VZ_WRITE
echo '{"длина":6,"поток":[[0]]}' > feedback.json
graph feedback --продолжить-снимок "$contributions/сверить.fuma"
build feedback -DFUMA_VZ_WRITE
echo '{"длина":4,"поток":[[0]]}' > transform.json
graph transform --продолжить-снимок "$contributions/преобразовать.fuma"
build transform -DFUMA_VZ_WRITE
echo '{"длина":10,"поток":[[0]]}' > decide.json
graph decide --продолжить-снимок "$contributions/решить.fuma"
build decide -DFUMA_VZ_WRITE
# Один снимок и один образ. Меняется только девятое слово с целью.
reference_page '[2,1,0,2]' > shared.raw
run transform shared --запись
while read -r goal request answer; do
    cp shared.raw targeted.raw
    printf '%b' "\\0$goal" | dd of=targeted.raw bs=1 seek=64 conv=notrunc 2>/dev/null
    run decide targeted --запись
    reference_page "[2,1,0,2,2,2,2,2,$goal,0,2,2,2,2,0,$request,$answer,0,$goal,0]" | cmp - targeted.raw
    echo "Цель $goal $request $answer"
    if [[ $answer == 2 ]]; then
        index=$(od -An -tu1 -j120 -N1 targeted.raw | tr -d '[:space:]')
        dd if=targeted.raw of=filled.raw bs=8 count=4 2>/dev/null
        truncate -s 4096 filled.raw
        printf '\001' | dd of=filled.raw bs=1 seek=$((8*index)) conv=notrunc 2>/dev/null
        run transform filled --запись
        dd if=targeted.raw of=filled.raw bs=8 skip=18 seek=8 count=1 conv=notrunc 2>/dev/null
        run decide filled --запись
        case "$goal" in
            1) state=1,1,0,2,1,0,1,2 ;;
            4) state=2,1,0,1,2,2,2,2 ;;
            *) exit 1 ;;
        esac
        reference_page "[$state,$goal,0,2,2,2,2,0,4,1,0,$goal,0]" | cmp - filled.raw
    fi
done <<'GOALS'
0 0 0
1 0 2
2 4 1
3 4 0
4 3 2
GOALS
# Сохраняем исходную историю отдельно от условного вывода.
echo '{"длина":6,"поток":[[0]]}' > symmetry.json
graph symmetry --продолжить-снимок "$contributions/симметрия.fuma"
build symmetry -DFUMA_VZ_WRITE
check_history() {
    local history=$1 enabled=$2 derived=$3 source=$4 goal=$5 decision=$6 status
    run symmetry evidence --запись
    reference_page "[$history,$enabled,$goal,$derived,$source,$goal]" | cmp - evidence.raw
    status=$(od -An -tu1 -j80 -N1 evidence.raw | tr -d '[:space:]')
    echo "Симметрия $history $enabled $status"
    if [[ $status == 3 ]]; then return 0; fi
    dd if=evidence.raw of=inferred.raw bs=8 skip=6 count=4 2>/dev/null
    truncate -s 4096 inferred.raw
    run transform inferred --запись
    dd if=evidence.raw of=inferred.raw bs=8 skip=11 seek=8 count=1 conv=notrunc 2>/dev/null
    dd if=evidence.raw of=inferred.raw bs=8 skip=4 seek=9 count=1 conv=notrunc 2>/dev/null
    run decide inferred --запись
    dd if=inferred.raw bs=8 skip=10 count=10 2>/dev/null |
        cmp - <(reference_page "[$decision,0,$goal,$enabled]" | dd bs=8 count=10 2>/dev/null)
}
while read -r history enabled derived source goal decision; do
    reference_page "[$history,$enabled,$goal]" > evidence.raw
    check_history "$history" "$enabled" "$derived" "$source" "$goal" "$decision"
done <<'SYMMETRY'
0,1,2,0 0 0,1,2,0 0 3 2,2,2,2,0,2,2
0,1,2,0 1 0,1,1,0 2 3 2,2,2,2,0,4,1
0,2,0,1 1 0,0,0,1 1 2 2,2,2,2,0,4,0
0,1,2,0 0 0,1,2,0 0 0 2,2,2,2,0,2,0
0,1,2,0 1 0,1,1,0 2 0 0,1,1,0,3,4,0
0,2,2,1 1 0,2,2,1 0 2 2,2,2,2,0,1,2
0,1,1,0 1 0,1,1,0 0 3 2,2,2,2,0,4,1
0,1,0,0 1 0,1,0,0 3 3 -
0,1,0,0 0 0,1,0,0 0 3 2,2,2,2,0,4,0
0,2,2,1 1 0,2,2,1 0 0 2,2,2,2,0,1,0
0,2,2,1 1 0,2,2,1 0 5 2,2,2,2,0,4,1
0,2,2,1 0 0,2,2,1 0 5 2,2,2,2,0,1,2
1,2,2,1 1 1,2,2,1 0 5 2,2,2,2,0,4,0
1,2,2,2 1 1,2,2,2 0 5 2,2,2,2,0,3,2
2,2,2,1 1 2,2,2,1 0 5 2,2,2,2,0,0,2
1,1,1,0 0 1,1,1,0 0 5 2,2,2,2,0,4,1
SYMMETRY
# Один диск на всю последовательность. Хост только сверяет результат каждого запуска.
jq -s -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать,решить}.fuma > resume.fuma
echo '{"длина":22,"поток":[[0]]}' > price.json
node "$here/выпустить-граф-json-a64.mjs" resume.fuma price.json --обновить-снимок > decision.c
cat > graph.c <<'PRICE'
#define fuma_check_graph_write decide_once
#include "decision.c"
#undef fuma_check_graph_write
#include "цена-ответа.c.inc"
PRICE
compile_graph
build price -DFUMA_VZ_WRITE
truncate -s 4096 price.raw
run price price --запись
# Независимый эталон выбирает лучшую развилку среди всех допустимых запросов.
node <<'JS'
const result = require('node:fs').readFileSync('price.raw');
const assert = require('node:assert/strict');
const bit = (f,i) => (f>>i)&1;
function oracle(width) {
    const pairs = Array.from({length:width},(_,i)=>i);
    const tables = Array.from({length:1<<width},(_,i)=>i);
    function answer(f,g) {
        if (g===0) return f;
        if (g===width+1) return pairs.reduce((a,i)=>a^bit(f,i),0);
        return bit(f,g-1);
    }
    function cost(fs,g) {
        if (fs.every(f=>answer(f,g)===answer(fs[0],g))) return 0;
        let best = Infinity;
        for (const i of pairs) {
            const zero = fs.filter(f=>!bit(f,i)), one = fs.filter(f=>bit(f,i));
            if (zero.length && one.length)
                best = Math.min(best,1+Math.max(cost(zero,g),cost(one,g)));
        }
        return best;
    }
    function firstCost(fs,g,q) {
        const branches = [0,1].map(v=>fs.filter(t=>bit(t,q)===v));
        if (branches.some(xs=>!xs.length)) return Infinity;
        return 1+Math.max(...branches.map(xs=>cost(xs,g)));
    }
    return {pairs,tables,answer,cost,firstCost};
}
const {pairs,tables,answer,cost,firstCost}=oracle(4);
// Сопоставляем решения при одинаковых наблюдениях, включая неизвестные биты.
const histories = new Map();
let pos=0, queries=0, first=2304;
for (const family of [tables,tables.filter(f=>bit(f,1)===bit(f,2))])
    for (const f of family) for (const mask of tables) for (let g=0;g<=5;g++) {
        const possible = family.filter(t=>((t^f)&mask)===0);
        const n = cost(possible,g);
        if (bit(f,1)===bit(f,2)) {
            const q = result[first++];
            if (!n) assert.equal(q,4);
            else {
                assert.ok(q<4 && !(mask & (1<<q)));
                assert.equal(firstCost(possible,g,q),n);
            }
            const key = [mask,f&mask,g].join('/');
            if (!histories.has(key)) histories.set(key, new Map());
            const pair = histories.get(key);
            if (pair.has(family.length)) assert.deepEqual(pair.get(family.length),[q,n]);
            pair.set(family.length,[q,n]);
        }
        assert.equal(result[pos++],16*n+answer(f,g),JSON.stringify({size:family.length,f,mask,g}));
        queries+=n;
    }
assert.equal(pos,2304);
assert.equal(queries,2016);
assert.equal(first,3840);
assert.deepEqual(result.subarray(first),Buffer.alloc(4096-first));
const counts = [0,0,0,0];
let stable=0, fragile=0;
const referenceOrder = Buffer.alloc(4096);
const allowed = Buffer.alloc(4096);
for (const [key,pair] of histories) {
    const [before,a] = pair.get(8), [after,b] = pair.get(16);
    assert.ok(b>=a);
    const [mask,values,g] = key.split('/').map(Number);
    if (before!==4) {
        const all = tables.filter(t=>(t&mask)===values);
        const symmetric = all.filter(t=>bit(t,1)===bit(t,2));
        const optimal = pairs.filter(q=>firstCost(symmetric,g,q)===a);
        assert.ok(optimal.includes(before));
        const lost = optimal.filter(q=>firstCost(all,g,q)!==b);
        // Только косвенный запрос бита через его зеркальную пару теряет ценность.
        const indirect = (g===2 || g===3) && !(mask&6);
        assert.deepEqual(lost,indirect ? [4-g] : [],key);
        assert.ok(!lost.includes(before),key);
        stable+=optimal.length-lost.length;
        fragile+=lost.length;
        let index = g;
        for (let i=3;i>=0;i--) index = index*3 + ((mask>>i)&1 ? bit(values,i) : 2);
        referenceOrder[index]=1+before+4*after;
        for (const reply of [0,1]) {
            const fs = tables.filter(t=>(t&mask)===values && bit(t,before)===reply);
            const remaining = cost(fs,g);
            assert.equal(remaining,b-1);
            const slot = 512+2*index+reply;
            if (!remaining && !g) {
                // Коэффициенты полной таблицы через суммы по подмножествам.
                const coefficients = pairs.map(i=>pairs.reduce((x,j)=>
                    (i&j)===j ? x^bit(fs[0],j) : x,0));
                allowed[slot] = 16+coefficients.reduce((v,x,i)=>v|(x<<i),0);
            } else if (!remaining) allowed[slot] = 16+answer(fs[0],g);
            else for (const q of pairs) {
                if (firstCost(fs,g,q)===remaining) allowed[slot] |= 1<<q;
            }
            assert.ok(allowed[slot]);
        }
    }
    counts[before===after ? (a===b ? 0 : 1) : before===4 ? 2 : 3]++;
}
assert.deepEqual(counts,[252,36,72,18]);
assert.deepEqual([stable,fragile],[162,18]);
console.log('Устойчивость выбора PASS',stable,fragile);
assert.equal(referenceOrder.filter(Boolean).length,134);
require('node:fs').writeFileSync('order.expected',referenceOrder);
require('node:fs').writeFileSync('order.allowed',allowed);
console.log('Пересмотр вопроса PASS',...counts);
// Два равенства между адресами. Снимаем по одному в каждом из двух вариантов.
function permutations(xs) {
    if (!xs.length) return [[]];
    return xs.flatMap(x=>permutations(xs.filter(y=>y!==x)).map(rest=>[x,...rest]));
}
function classify(width) {
    const {pairs,tables,cost,firstCost}=oracle(width);
    const edges = pairs.flatMap(i=>pairs.filter(j=>i<j).map(j=>[i,j]));
    const suite = new Map(), parity=width+1;
    const names=permutations(pairs);
    const classes=[new Map(),new Map(),new Map()];
    let scenarios=0, conflicts=0;
    function best(fs,g) {
        const n=cost(fs,g);
        return pairs.filter(q=>firstCost(fs,g,q)===n);
    }
    for (const [k,e] of edges.entries()) for (const h of edges.slice(k+1))
    for (const mask of tables) for (const values of tables) {
        if ((values&mask)!==values) continue;
        const all=tables.filter(t=>(t&mask)===values);
        const holds=([i,j])=>t=>bit(t,i)===bit(t,j);
        const left=all.filter(holds(e)), right=all.filter(holds(h));
        const both=left.filter(holds(h));
        if (!both.length) continue;
        for (let g=0;g<=parity;g++) {
            const now=best(both,g);
            if (!now.length) continue;
            const a=best(left,g), b=best(right,g);
            const common=now.filter(q=>a.includes(q)&&b.includes(q));
            scenarios++;
            const linked=new Set([...e,...h]);
            const unknown=pairs.filter(q=>!bit(mask,q));
            assert.equal(!common.length,g===parity && linked.size===3 &&
                unknown.length===3 && unknown.every(q=>linked.has(q)));
            if (!common.length) conflicts++;
            const encode=xs=>xs.reduce((v,i)=>v+(1<<i),0);
            const input=[now,a,b].map(encode);
            suite.set(input.join(),{вход:input,ожидание:encode(common)});
            // Представитель определяется только входом. Проверяем и все его симметрии.
            for (const [mode,groups] of classes.entries()) {
                let least;
                for (const p of names) for (let flip=0;flip<=(mode===1 ? 1 : 0);flip++) {
                    const rename=xs=>encode(xs.map(i=>p[i]));
                    const links=[[rename(e),rename(a)],[rename(h),rename(b)]].sort((x,y)=>x[0]-y[0]);
                    const observed=pairs.filter(i=>bit(mask,i));
                    const goal=g===0 || g===parity ? g : 1+p[g-1];
                    const key=[links[0][0],links[1][0],rename(observed),
                        mode===2 ? 0 : rename(observed.filter(i=>bit(values,i)!==flip)),goal].join('/');
                    const prediction=[rename(now),links[0][1],links[1][1],rename(common)];
                    if (!least || key<least.key) least={key,prediction};
                    else if (key===least.key) assert.deepEqual(prediction,least.prediction);
                }
                if (groups.has(least.key)) assert.deepEqual(least.prediction,groups.get(least.key));
                else groups.set(least.key,least.prediction);
            }
        }
    }
    const sizes=classes.map(groups=>[groups.size,[...groups.values()].filter(row=>!row[3]).length]);
    assert.equal(conflicts,width*(width-1)*(width-2)/2*2**(width-3));
    return {scenarios,conflicts,suite,sizes,classes};
}
const {scenarios,conflicts,suite,sizes}=classify(4);
assert.deepEqual([scenarios,conflicts,suite.size],[819,24,151]);
assert.deepEqual(sizes,[[53,2],[30,1],[30,1]]);
console.log('Классы вопросов PASS',scenarios,conflicts,sizes);
const tests=[...suite.values()];
for (const i of [0,1,2]) for (const invalid of [0,16]) {
    const input=[1,1,1];
    input[i]=invalid;
    tests.push({вход:input,отказ:'диапазон-JSON'});
}
require('node:fs').writeFileSync('choices.json',JSON.stringify(tests));
const five=classify(5);
assert.deepEqual([five.scenarios,five.conflicts,five.sizes],[12105,120,[[187,3],[103,2],[71,1]]]);
console.log('Пять адресов PASS',five.scenarios,five.conflicts,five.sizes);
const cases=Array.from(five.classes[2],([key,row])=>{
    const [e,h,mask,,goal]=key.split('/').map(Number);
    return {вход:[e,h,31^mask,goal],ожидание:Number(!row[3])};
});
// Перенести единственный конфликт на каждую разметку адресов в обоих порядках.
const conflict=cases.find(t=>t.ожидание===1);
const variants=new Map();
for (const p of permutations([0,1,2,3,4])) {
    const rename=m=>p.reduce((x,j,i)=>x|(bit(m,i)<<j),0);
    const [e,h,unknown]=conflict.вход.map(rename);
    variants.set([e,h].join(),[e,h,unknown,6]);
}
assert.equal(variants.size,60);
for (const вход of variants.values()) {
    cases.push({вход,ожидание:1});
    cases.push({вход:[вход[0],вход[1],31,6],ожидание:0});
}
for (const вход of [[1,6,7,6],[3,7,7,6],[3,3,7,6],[3,32,7,6],[3,6,0,6],[3,6,32,6],[3,6,7,7]])
    cases.push({вход,отказ:'диапазон-JSON'});
require('node:fs').writeFileSync('forecast.json',JSON.stringify(cases));
// Все простые графы на пяти адресах, включая циклы и изолированные вершины.
function checkCuts() {
    const {pairs,tables,cost,firstCost}=oracle(5);
    const edges=pairs.flatMap(i=>pairs.filter(j=>i<j).map(j=>[i,j]));
    const cache=new Map(), samples=new Map();
    function optimal(fs,g) {
        const key=g+'/'+fs.join();
        if (!cache.has(key)) {
            const n=cost(fs,g);
            cache.set(key,pairs.filter(q=>firstCost(fs,g,q)===n));
        }
        return cache.get(key);
    }
    function component(links,q) {
        let group=1<<q, previous;
        do {
            previous=group;
            for (const [i,j] of links) {
                const edge=(1<<i)|(1<<j);
                if (group&edge) group|=edge;
            }
        } while (group!==previous);
        return group;
    }
    const size=m=>pairs.filter(i=>bit(m,i)).length;
    const counts=Array.from({length:11},()=>[0,0]);
    for (let code=0;code<1024;code++) {
        const links=edges.filter((_,i)=>bit(code,i));
        const variants=[links,...links.map(e=>links.filter(f=>f!==e))];
        const allowed=variants.map(es=>tables.filter(t=>es.every(([i,j])=>bit(t,i)===bit(t,j))));
        const groups=pairs.map(q=>component(links,q));
        const cuts=links.map(([i,j],k)=>{
            const a=component(variants[k+1],i);
            return bit(a,j) ? [0,0] : [a,groups[i]^a];
        });
        for (const mask of tables) for (const values of new Set(allowed[0].map(t=>t&mask))) {
            const fs=allowed.map(ts=>ts.filter(t=>(t&mask)===values));
            for (let g=0;g<=6;g++) {
                const now=optimal(fs[0],g);
                if (!now.length) continue;
                let common=now;
                for (const ts of fs.slice(1)) {
                    const next=optimal(ts,g);
                    common=common.filter(q=>next.includes(q));
                }
                counts[links.length][0]++;
                if (!common.length) counts[links.length][1]++;
                if (g!==6) {
                    assert.ok(common.length);
                    continue;
                }
                const start=groups.reduce((v,m)=>v|((mask&m)||!(size(m)%2) ? 0 : m),0);
                const expected=common.reduce((v,i)=>v|(1<<i),0);
                const stable=cuts.reduce((v,[a,b])=>v&~(size(a)%2 ? b : a),start);
                assert.equal(stable,expected);
                if (!links.length) continue;
                const key=[links.length,size(start),size(expected),cuts.filter(([a])=>a).length].join();
                if (!samples.has(key)) samples.set(key,{вход:[start],поток:cuts,ожидание:[expected]});
            }
        }
    }
    assert.deepEqual(counts,[[827,0],[5170,0],[12105,120],[13680,210],[9690,125],
        [4764,150],[1970,0],[840,0],[315,0],[70,0],[7,0]]);
    assert.equal(samples.size,31);
    console.log('Разрывы PASS',JSON.stringify(counts),samples.size);
    const runs=[...samples.values()].flatMap(t=>[t,{...t,поток:t.поток.map(([a,b])=>[b,a]).reverse()}]);
    // Отдельно проверяем все разбиения неизвестной нечётной группы на две части.
    for (const a of tables) for (const b of tables) {
        if (!a || !b || (a&b) || !(size(a|b)%2)) continue;
        const ts=tables.filter(t=>[a,b].every(m=>!(t&m) || (t&m)===m) && !(t&~(a|b)));
        const expected=optimal(ts,6).reduce((v,i)=>v|(1<<i),0);
        runs.push({вход:[a|b],поток:[[a,b]],ожидание:[expected]});
    }
    assert.equal(runs.length,152);
    require('node:fs').writeFileSync('cuts.json',JSON.stringify(runs));
}
checkCuts();
// По два независимых основания для AB, BC и AC. Эталон перебирает заполнения.
function checkSupport() {
    const {tables,pairs,cost,firstCost}=oracle(3);
    const edges=[[0,1],[1,2],[0,2]];
    const sources=Array.from({length:6},(_,i)=>i);
    const models=active=>tables.filter(t=>active.every(i=>{
        const [u,v]=edges[i%3];
        return bit(t,u)===bit(t,v);
    }));
    const best=active=>{
        const fs=models(active);
        return pairs.filter(q=>firstCost(fs,4,q)===cost(fs,4));
    };
    const encode=xs=>xs.reduce((v,i)=>v|(1<<i),0);
    const states=Array.from({length:64},(_,mask)=>{
        const active=sources.filter(i=>bit(mask,i)), fs=models(active);
        const closure=edges.flatMap(([u,v],i)=>fs.every(t=>bit(t,u)===bit(t,v))?[i]:[]);
        let stable=best(active);
        for (const i of active) {
            const next=best(active.filter(j=>i!==j));
            stable=stable.filter(q=>next.includes(q));
        }
        return [mask,encode(active.map(i=>i%3)),encode(closure),encode(stable)];
    });
    for (const i of sources) {
        const tests=states.flatMap(вход=>[0,1].map(on=>{
            const next=on ? вход[0]|(1<<i) : вход[0]&~(1<<i);
            return {вход,поток:[[i,on]],ожидание:states[next]};
        }));
        require('node:fs').writeFileSync('support'+i+'.json',JSON.stringify(tests));
    }
    const snapshot=marks=>[
        ...states[encode(sources.filter(i=>marks[i]%2===0))],7,
        ...marks.flatMap(m=>[m,2147483648-m])
    ];
    const versioned=[];
    for (const i of sources) for (const old of [3,4,5,6,2147483647])
    for (const next of [3,4,5,6,2147483646,2147483647]) {
        const marks=sources.map(j=>j===i ? old : 8+j);
        const вход=snapshot(marks);
        marks[i]=Math.max(old,next);
        versioned.push({вход,поток:[[i,next,2147483648-next,7]],ожидание:snapshot(marks)});
    }
    assert.equal(versioned.length,180);
    require('node:fs').writeFileSync('versions.json',JSON.stringify(versioned));
}
checkSupport();
JS
jq -s -f "$contributions/версии-оснований.jq" "$contributions"/{основания,версия-условия}.fuma > support.fuma
(
    profile=()
    check_graph "$contributions/устойчивость.fuma" choices.json choices
    check_graph "$contributions/предсказать-конфликт.fuma" forecast.json forecast
    check_graph "$contributions/общие-адреса.fuma" cuts.json cuts
    for i in {0..5}; do
        check_graph "$contributions/основания.fuma" "support$i.json" "support$i"
    done
    check_graph support.fuma versions.json versions
)
echo 'Цена ответа PASS 2304 2016'
for action in resume revoke; do
    event=0
    if [[ $action == revoke ]]; then event=1; fi
    echo "{\"длина\":22,\"поток\":[[$event]]}" > "$action.json"
    graph "$action" --обновить-снимок resume.fuma
    build "$action" -DFUMA_VZ_WRITE
    build "reject_$action" -DFUMA_VZ_WRITE -DFUMA_GRAPH_REJECTION=1
    reference_page '[0,1,2,0,9,3]' > invalid.raw
    cp invalid.raw invalid_before.raw
    run "reject_$action" invalid --запись
    cmp invalid_before.raw invalid.raw
done
check_interrupted() {
    # cmp нумерует байты с единицы. Между отличиями результат копирования неизменен.
    local cut expected count=0 first=$1 second=$2
    cmp -l "$first.raw" "$second.raw" > changes.txt || [[ $? == 1 ]]
    while read -r cut _; do
        cp "$first.raw" interrupted.raw
        dd if="$second.raw" of=interrupted.raw bs=1 count="$cut" conv=notrunc 2>/dev/null
        expected=$first
        if (( cut >= 33 )); then expected=$second; fi
        run resume interrupted --запись
        cmp "$expected.raw" interrupted.raw
        count=$((count+1))
    done < changes.txt
    (( count > 0 ))
    echo "Префиксы $history $first $count"
}
check_resume() {
    local action=$1 enabled=$2 derived=$3 source=$4 expected=$5
    run "$action" memory --запись
    local result="$expected,0,$goal,$enabled"
    if [[ $source == 3 ]]; then result=0,0,0,0,0,0,0,0,0,0; fi
    reference_page "[$history,$enabled,$goal,$derived,$source,$goal,$result]" | cmp - memory.raw
}
while read -r history derived source goal accepted withdrawn; do
    reference_page "[$history,1,$goal]" > memory.raw
    check_resume resume 1 "$derived" "$source" "$accepted"
    check_resume resume 1 "$derived" "$source" "$accepted"
    cp memory.raw previous.raw
    check_resume revoke 0 "$history" 0 "$withdrawn"
    cp memory.raw updated.raw
    check_resume resume 0 "$history" 0 "$withdrawn"
    check_interrupted previous updated
    check_interrupted updated previous
    echo "Отзыв $history $goal"
done <<'REVOKE'
0,1,2,0 0,1,1,0 2 3 2,2,2,2,0,4,1 2,2,2,2,0,2,2
0,1,1,0 0,1,1,0 0 3 2,2,2,2,0,4,1 2,2,2,2,0,4,1
0,2,2,1 0,2,2,1 0 5 2,2,2,2,0,4,1 2,2,2,2,0,1,2
0,1,0,0 0,1,0,0 3 3 - 2,2,2,2,0,4,0
REVOKE
# Скрытая таблица 0100. Сначала гость спрашивает 11, после отзыва — 01.
goal=5
history=0,2,0,2
reference_page "[$history,1,$goal]" > memory.raw
check_resume resume 1 0,0,0,2 1 2,2,2,2,0,3,2
cp memory.raw pending.raw
printf '\000' | dd of=memory.raw bs=1 seek=24 conv=notrunc 2>/dev/null
history=0,2,0,0
check_resume resume 1 0,0,0,0 1 2,2,2,2,0,4,0
check_resume revoke 0 "$history" 0 2,2,2,2,0,1,2
cp memory.raw early.raw
# Тот же ответ поступает уже после отзыва.
cp pending.raw memory.raw
history=0,2,0,2
check_resume revoke 0 "$history" 0 2,2,2,2,0,1,2
cp memory.raw waiting.raw
printf '\000' | dd of=memory.raw bs=1 seek=24 conv=notrunc 2>/dev/null
history=0,2,0,0
check_resume resume 0 "$history" 0 2,2,2,2,0,1,2
cmp early.raw memory.raw
printf '\001' | dd of=memory.raw bs=1 seek=8 conv=notrunc 2>/dev/null
history=0,1,0,0
check_resume resume 0 "$history" 0 2,2,2,2,0,4,1
# Отрицательный контроль. Ошибочно записываем ответ на 11 по новому адресу 01.
cp waiting.raw memory.raw
printf '\000' | dd of=memory.raw bs=1 seek=8 conv=notrunc 2>/dev/null
history=0,0,0,2
check_resume resume 0 "$history" 0 2,2,2,2,0,3,2
printf '\000' | dd of=memory.raw bs=1 seek=24 conv=notrunc 2>/dev/null
history=0,0,0,0
check_resume resume 0 "$history" 0 2,2,2,2,0,4,0
echo 'Запоздалый ответ PASS'
# Адрес хранит граф FUMA. Хост меняет только страницу события.
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=2)
prepare_pending() {
    jq --argjson session "$1" -f "$contributions/ожидать-ответ.jq" resume.fuma > pending.fuma
    prepare_snapshot pending.fuma "$2" "$3"
}
pending_step() {
    local event=$1
    reference_page "[$event]" > message.raw
    cat state.raw message.raw > pending.raw
    if [[ $# == 1 ]]; then
        run reject_pending pending --запись
        cat state.raw message.raw | cmp - pending.raw
    else
        run pending pending --запись
        reference_page "[$2]" > expected_state.raw
        cat expected_state.raw message.raw | cmp - pending.raw
        dd if=pending.raw of=state.raw bs=4096 count=1 2>/dev/null
    fi
}
prepare_snapshot "$contributions/основания.fuma" 4 2
reference_page '[0,0,0,7]' > state.raw
pending_step 0,1 1,1,1,4
pending_step 1,1 3,3,7,0
cp state.raw chain-state.raw
pending_step 3,1 11,3,7,4
pending_step 0,0 10,3,7,0
pending_step 0,0 10,3,7,0
pending_step 3,0 2,2,2,1
cp chain-state.raw state.raw
pending_step 2,1 7,7,7,7
pending_step 6,1
pending_step 1,2
pending_step 2,0 3,3,7,0
cmp state.raw chain-state.raw
echo 'Память оснований PASS'
prepare_snapshot support.fuma 17 4
support_state() {
    local result="$1,7" m
    shift
    for m in "$@"; do result="$result,$m,$((2147483648-m))"; done
    echo "$result"
}
support_event() {
    pending_step "$1,$2,$((2147483648-$2)),7" "$3"
}
reference_page "[$(support_state 0,0,0,7 3 3 3 3 3 3)]" > state.raw
support_event 0 10 "$(support_state 1,1,1,4 10 3 3 3 3 3)"
support_event 1 4 "$(support_state 3,3,7,0 10 4 3 3 3 3)"
support_event 2 4 "$(support_state 7,7,7,7 10 4 4 3 3 3)"
revoked_support=$(support_state 3,3,7,0 10 4 5 3 3 3)
support_event 2 5 "$revoked_support"
cp state.raw withdrawn.raw
support_event 2 4 "$revoked_support"
support_event 2 5 "$revoked_support"
pending_step 2,6,2147483642,8
pending_step 2,6,2147483643,7
cmp withdrawn.raw state.raw
reference_page "[63,7,7,7,${revoked_support#3,3,7,0,}]" > state.raw
support_event 2 4 "$revoked_support"
cmp withdrawn.raw state.raw
printf '\000' | dd of=state.raw bs=1 seek=128 conv=notrunc 2>/dev/null
pending_step 2,6,2147483642,7
cp withdrawn.raw state.raw
support_event 2 6 "$(support_state 7,7,7,7 10 4 6 3 3 3)"
support_event 3 4 "$(support_state 15,7,7,7 10 4 6 4 3 3)"
support_event 0 11 "$(support_state 14,7,7,7 11 4 6 4 3 3)"
support_event 2 7 "$(support_state 10,3,7,0 11 4 7 4 3 3)"
echo 'Версии оснований PASS'
prepare_pending false 23 3
reference_page '[0,2,0,2,1,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,4]' > state.raw
cp state.raw initial.raw
pending_step 3,3,0
pending_step 0,1,0
pending_step 2,0,0 '0,2,0,2,1,5,0,0,0,2,1,5,2,2,2,2,0,3,2,0,5,1,3'
cp state.raw sent.raw
pending_step 1,0,0 '0,2,0,2,0,5,0,2,0,2,0,5,2,2,2,2,0,1,2,0,5,0,3'
pending_step 2,0,0
pending_step 3,1,0
pending_step 3,3,2
answered='0,2,0,0,0,5,0,2,0,0,0,5,2,2,2,2,0,1,2,0,5,0,4'
pending_step 3,3,0 "$answered"
pending_step 3,3,0
cp state.raw late_answer.raw
cp sent.raw state.raw
pending_step 3,3,0 '0,2,0,0,1,5,0,0,0,0,1,5,2,2,2,2,0,4,0,0,5,1,4'
pending_step 1,0,0 "$answered"
cmp late_answer.raw state.raw
pending_step 2,0,0 "${answered%,4},1"
pending_step 3,3,0
pending_step 3,1,1 '0,1,0,0,0,5,0,1,0,0,0,5,2,2,2,2,0,4,1,0,5,0,4'
pending_step 2,0,0
cp initial.raw state.raw
projection='0,2,0,2,0,5,0,2,0,2,0,5,2,2,2,2,0,1,2,0,5,0'
pending_step 1,0,0 "$projection,4"
pending_step 3,1,0
pending_step 2,0,0 "$projection,1"
pending_step 0,0,0 "$projection,1"
pending_step 3,3,0
reference_page '[0,2,0,2,1,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]' > state.raw
pending_step 3,0,1
echo 'Адрес ответа PASS'
# Для полной таблицы без симметрии очередной адрес равен длине
# известного префикса. Ноль в ожидании обозначает пару 00.
prefix_state() {
    local count=$1 waiting=$2 values=(2 2 2 2) i degree=0 coefficients=2,2,2,2
    local IFS=,
    for ((i=0;i<count;i++)); do values[i]=0; done
    if ((count==4)); then degree=3; coefficients=0,0,0,0; fi
    echo "${values[*]},0,0,${values[*]},0,0,$coefficients,$degree,$count,0,0,0,0,$waiting"
}
reference_page "[$(prefix_state 0 4)]" > state.raw
for address in 0 1 2 3; do
    pending_step 2,0,0 "$(prefix_state "$address" "$address")"
    if ((address==0)); then cp state.raw first_request.raw; fi
    if ((address>0)); then pending_step 3,0,0; fi
    pending_step "3,$address,0" "$(prefix_state "$((address+1))" 4)"
    if ((address==0)); then cp state.raw first_result.raw; fi
    pending_step "3,$address,0"
done
pending_step 2,0,0
# Возврат к ожидающему снимку снова делает прежний ответ допустимым.
cp first_request.raw state.raw
pending_step 3,0,0 "$(prefix_state 1 4)"
cmp first_result.raw state.raw
echo 'Повтор адреса PASS'
# Номер действующего сеанса приходит независимо от снимка и ответа.
prepare_pending true 24 5
(
profile=(-DFUMA_VZ_STREAM)
mv graph.c pending.c
cat > graph.c <<'ORDER'
#define fuma_check_graph_write pending_once
#include "pending.c"
#undef fuma_check_graph_write
#include "порядок-ответа.c.inc"
ORDER
compile_graph
build order -DFUMA_VZ_WRITE
truncate -s 4096 order.raw
run order order --запись
node <<'JS'
const fs = require('node:fs'), assert = require('node:assert/strict');
const actual = fs.readFileSync('order.raw'), expected = fs.readFileSync('order.expected');
const allowed = fs.readFileSync('order.allowed');
let ready=0, pending=0;
for (const [i,value] of allowed.entries()) {
    if (!value) continue;
    if (value>=16) {
        ready++;
        expected[i]=value;
    } else {
        pending++;
        const q=actual[i]-1;
        assert.ok(q>=0 && q<4 && (value & (1<<q)), 'Адрес в ячейке '+i);
        expected[i]=actual[i];
    }
}
assert.deepEqual([ready,pending],[152,116]);
assert.deepEqual(actual,expected);
console.log('Повторный расчёт PASS',ready,pending);
JS
)
echo 'Порядок ответа PASS'
reference_page "[$(prefix_state 0 4),7]" > state.raw
pending_step 2,0,0,7,0 "$(prefix_state 0 0),7"
cp state.raw session7.raw
pending_step 3,0,0,7,7 "$(prefix_state 1 4),7"
reference_page "[$(prefix_state 0 4),8]" > state.raw
pending_step 2,0,0,8,7
pending_step 2,0,0,8,0 "$(prefix_state 0 0),8"
pending_step 3,0,0,8,7
pending_step 3,0,0,8,0
pending_step 3,1,0,8,8
pending_step 3,0,0,8,8 "$(prefix_state 1 4),8"
cp session7.raw state.raw
pending_step 3,0,0,8,7
pending_step 3,0,0,8,8
pending_step 0,0,0,8,0
pending_step 3,0,0,7,7 "$(prefix_state 1 4),7"
reference_page "[$(prefix_state 0 4),0]" > state.raw
pending_step 2,0,0,0,0
reference_page "[$(prefix_state 0 4),65535]" > state.raw
pending_step 2,0,0,65535,0 "$(prefix_state 0 0),65535"
reference_page "[$(prefix_state 0 4),65536]" > state.raw
pending_step 2,0,0,65536,0
# A и B обозначают ответы 01 и 10. C — внешний свидетель равенства.
combine_support
jq -e '(."шаги"[0]."аргументы"."граф"."переменные"|length)<=64 and ([paths|length]|max)<=16' combined.fuma >/dev/null
prepare_snapshot combined.fuma 41 5
triangle=$(support_state 7,7,7,7 4 4 4 3 3 3)
via_c=$(support_state 6,6,7,0 5 4 4 3 3 3)
only_bc=$(support_state 2,2,2,1 5 4 5 3 3 3)
waiting='0,2,0,2,1,5,0,0,0,2,1,5,2,2,2,2,0,3,2,0,5,1,3,7'
cp state.raw prior-session.raw
reference_page "[$triangle,0,2,0,2,0,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,4,7]" > state.raw
pending_step 2,0,0,7,0 "$triangle,$waiting"
pending_step 1,0,5,7,2147483643 "$via_c,$waiting"
pending_step 1,2,5,8,2147483643
pending_step 1,2,5,7,2147483643 "$only_bc,$projection,3,7"
cp state.raw saved-support.raw
pending_step 1,2,4,7,2147483644 "$only_bc,$projection,3,7"
pending_step 3,1,0,7,7
pending_step 3,3,0,7,8
pending_step 3,3,0,7,7 "$only_bc,$answered,7"
(
    export FUM_MEMORY_ROOT
    FUM_MEMORY_ROOT=$(mktemp -d /tmp/fuma-support.XXXXXXXX)
    trap 'rm -rf -- "$FUM_MEMORY_ROOT"' EXIT
    unset FUM_WITNESS_ROOT
    snapshot() { bash "$here/проверить-поток-vz.sh" "$@"; }
    ln -s "$d/state.raw" "$FUM_MEMORY_ROOT/linked"
    if publish_snapshot state.raw "$FUM_MEMORY_ROOT" linked; then exit 1; fi
    unlink "$FUM_MEMORY_ROOT/linked"
    parent=$(snapshot --сохранить-основания 7 "$d/saved-support.raw")
    expected=$(snapshot --сохранить-основания 7 "$d/state.raw")
    [[ $parent != "$expected" ]] || exit 1
    resume_support() { snapshot --продолжить-основания 7 "$parent" "$@"; }
    [[ $(resume_support 1 2 4 2147483644) == "$parent" ]] || exit 1
    expect_rejection() {
        local rc=0
        resume_support "$@" > reply.out 2> reply.err || rc=$?
        [[ $rc == 3 && ! -s reply.out ]] || { cat reply.err >&2; exit 1; }
        printf 'FUMA: отказ графа, состояние сохранено без изменений\n' | cmp - reply.err
    }
    expect_rejection 3 1 0 7
    expect_rejection 3 3 0 8
    rc=0
    FUMA_VZ=/usr/bin/false resume_support 3 3 0 7 > reply.out 2> reply.err || rc=$?
    [[ $rc != 0 && $rc != 3 && ! -s reply.out ]] || exit 1
    [[ $(resume_support 3 3 0 7) == "$expected" ]] || exit 1
    alternative=$(resume_support 3 3 1 7)
    [[ $alternative != "$expected" ]] || exit 1
    current_support() { snapshot --актуальные-основания 7; }
    no_selection() {
        local rc=0
        "$@" > selection.out 2> selection.err || rc=$?
        [[ $rc == 2 && ! -s selection.out ]] || exit 1
    }
    no_selection current_support
    (
        export FUM_WITNESS_ROOT
        FUM_WITNESS_ROOT=$(mktemp -d /tmp/fuma-witness.XXXXXXXX)
        trap 'rm -rf -- "$FUM_WITNESS_ROOT"' EXIT
        original=$FUM_MEMORY_ROOT
        FUM_MEMORY_ROOT=$(mktemp -d /tmp/fuma-guarded.XXXXXXXX)
        trap 'rm -rf -- "$FUM_WITNESS_ROOT" "$FUM_MEMORY_ROOT"' EXIT
        cp -R "$original/FUMOS" "$FUM_MEMORY_ROOT/"
        (export FUM_WITNESS_ROOT="$FUM_MEMORY_ROOT/FUMOS"; no_selection snapshot --начать-основания 7 "$parent")
        [[ $(snapshot --начать-основания 7 "$parent") == "0 $parent" ]] || exit 1
        cp -R "$FUM_MEMORY_ROOT/FUMOS" "$FUM_MEMORY_ROOT/old"
        [[ $(snapshot --принять-основания 7 0 "$parent" "$expected" 3 3 0 7) == "1 $expected" ]] || exit 1
        [[ $(current_support) == "1 $expected" ]] || exit 1
        mv "$FUM_MEMORY_ROOT/FUMOS" "$FUM_MEMORY_ROOT/new"
        mv "$FUM_MEMORY_ROOT/old" "$FUM_MEMORY_ROOT/FUMOS"
        no_selection current_support
        no_selection snapshot --принять-основания 7 0 "$parent" "$alternative" 3 3 1 7
        finish_support() { snapshot --завершить-принятие-оснований 7 0 "$parent" "$1" 3 3 "$2" 7; }
        cp "$FUM_WITNESS_ROOT/support-7" witness-before.record
        no_selection finish_support "$alternative" 1
        no_selection finish_support "$expected" 1
        (unset FUM_WITNESS_ROOT; no_selection finish_support "$expected" 0)
        no_selection current_support
        [[ $(finish_support "$expected" 0) == "1 $expected" ]] || exit 1
        no_selection finish_support "$expected" 0
        cmp witness-before.record "$FUM_WITNESS_ROOT/support-7"
        cmp "$FUM_MEMORY_ROOT"/{new,FUMOS}/support/session-7
        [[ $(current_support) == "1 $expected" ]] || exit 1
        echo 'Завершение принятия PASS'
        (unset FUM_WITNESS_ROOT; no_selection current_support)
        mv "$FUM_WITNESS_ROOT/support-7" "$FUM_WITNESS_ROOT/saved"
        no_selection current_support
        ln -s saved "$FUM_WITNESS_ROOT/support-7"
        no_selection current_support
        echo 'Граница оснований PASS'
    )
    initial=$(snapshot --начать-основания 7 "$parent")
    [[ $initial == "0 $parent" && $(current_support) == "$initial" ]] || exit 1
    no_selection snapshot --начать-основания 7 "$alternative"
    choose_support() { snapshot --принять-основания 7 0 "$parent" "$1" 3 3 "$2" 7; }
    no_selection choose_support "$alternative" 0
    [[ $(current_support) == "$initial" ]] || exit 1
    [[ $(choose_support "$expected" 0) == "1 $expected" ]] || exit 1
    no_selection choose_support "$alternative" 1
    [[ $(current_support) == "1 $expected" ]] || exit 1
    [[ $(resume_support 3 3 1 7) == "$alternative" ]] || exit 1
    latest=$(snapshot --продолжить-основания 7 "$expected" 1 2 6 2147483642)
    next_support() { snapshot --принять-основания 7 "$1" "$expected" "$latest" 1 2 6 2147483642; }
    no_selection next_support 0
    [[ $(next_support 1) == "2 $latest" && $(current_support) == "2 $latest" ]] || exit 1
    pointer="$FUM_MEMORY_ROOT/FUMOS/support/session-7"
    cp "$pointer" intact.record
    printf 'x' >> "$pointer"
    no_selection current_support
    cp intact.record "$pointer"
    printf 'x' >> "$FUM_MEMORY_ROOT/FUMOS/support/$latest"
    no_selection current_support
    echo 'Выбор снимка оснований PASS'
    printf 'x' >> "$FUM_MEMORY_ROOT/FUMOS/support/$parent"
    rc=0
    resume_support 3 3 0 7 > reply.out || rc=$?
    [[ $rc == 2 && ! -s reply.out ]] || exit 1
    echo 'Возврат к основаниям PASS'
)
pending_step 1,2,6,7,2147483642 "$(support_state 6,6,7,0 5 4 6 3 3 3),0,2,0,0,1,5,0,0,0,0,1,5,2,2,2,2,0,4,0,0,5,1,4,7"
cp prior-session.raw state.raw
echo 'Связь оснований с выбором PASS'
echo 'Граница сеанса PASS'
jq -c -f "$contributions/страница-сеанса.jq" pending.fuma > durable.fuma
session_step() {
    local epoch=$1 code=$2 flags=(-DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_SINGLE_STEP)
    printf '{"длина":%s,"длинаСобытия":%s,"команда":[%s,%s]}\n' "${snapshot_words:-24}" "${session_words:-2}" "$epoch" "$code" > durable.json
    graph durable --согласовать-страницы durable.fuma
    if [[ $# == 2 ]]; then
        flags+=(-DFUMA_GRAPH_REJECTION=1)
        cp durable.raw expected.raw
    else
        reference_page "[$3]" > expected.raw
        if [[ ${session_words:-2} -ge 74 ]]; then
            mirrored_page "$4,$4,$5" >> expected.raw
        else
            reference_page "[$4,$4${5:+,$5}]" >> expected.raw
        fi
    fi
    build durable "${flags[@]}"
    run durable durable --запись
    cmp expected.raw durable.raw
}
empty_session="$(prefix_state 0 4)"
waiting_session="$(prefix_state 0 0)"
reference_page "[$waiting_session,7]" > durable.raw
reference_page '[14,14]' >> durable.raw
session_step 9 0
session_step 8 0 "$waiting_session,7" 17
session_step 8 12
session_step 7 3
session_step 8 3
session_step 8 11 "$empty_session,8" 17
session_step 8 1
session_step 8 12 "$empty_session,8" 16
session_step 8 1 "$waiting_session,8" 16
session_step 7 3
session_step 8 11
session_step 8 3 "$(prefix_state 1 4),8" 16
reference_page "[$waiting_session,7]" > rollback.raw
dd if=rollback.raw of=durable.raw bs=4096 count=1 conv=notrunc 2>/dev/null
session_step 7 3
session_step 8 3
session_step 8 11
session_step 9 0 "$waiting_session,7" 19
session_step 9 11 "$empty_session,9" 19
session_step 9 12 "$empty_session,9" 18
reference_page "[$waiting_session,7]" > durable.raw
reference_page '[14,16]' >> durable.raw
session_step 7 3
session_step 8 0
reference_page "[$waiting_session,65535]" > durable.raw
reference_page '[131070,131070]' >> durable.raw
session_step 65536 0
session_step 1 0
echo 'Страница сеанса PASS'
# Повтор ответа после отката внутри сеанса.
session_words=10
jq -c --argjson history true -f "$contributions/страница-сеанса.jq" pending.fuma > durable.fuma
before_reply='2,2,2,2,0,0,0,7'
after_reply='0,2,2,2,0,0,4,7'
reference_page "[$waiting_session,7]" > durable.raw
reference_page "[14,14,$before_reply]" >> durable.raw
session_step 7 3 "$waiting_session,7" 14 "$after_reply"
session_step 7 3
session_step 7 4
session_step 7 13 "$(prefix_state 1 4),7" 14 "$after_reply"
cp durable.raw published.raw
dd if=rollback.raw of=durable.raw bs=4096 count=1 conv=notrunc 2>/dev/null
session_step 7 3
session_step 7 13 "$(prefix_state 1 4),7" 14 "$after_reply"
cmp published.raw durable.raw
session_step 7 1 "$(prefix_state 1 4),7" 14 '0,2,2,2,0,0,1,7'
session_step 7 13 "$(prefix_state 1 1),7" 14 '0,2,2,2,0,0,1,7'
session_step 8 0 "$(prefix_state 1 1),7" 17 '0,2,2,2,0,0,1,7'
session_step 8 12
session_step 8 11 "$(prefix_state 1 1),7" 17 '2,2,2,2,0,0,4,8'
session_step 8 12 "$(prefix_state 1 1),7" 16 '2,2,2,2,0,0,4,8'
session_step 7 13
session_step 8 13 "$empty_session,8" 16 '2,2,2,2,0,0,4,8'
unset session_words
echo 'Откат внутри сеанса PASS'
# Две записи по 80 байт в разных секторах страницы.
mirrored_page() {
    local pad
    pad=$(printf ',0%.0s' $(seq 1 "$((128-session_words))"))
    reference_page "[$1$pad,${2:-$1}]"
}
session_words=74
jq -c --argjson history true --argjson mirror true -f "$contributions/страница-сеанса.jq" pending.fuma > durable.fuma
reference_page "[$waiting_session,7]" > durable.raw
mirrored_page "14,14,$before_reply" >> durable.raw
cp durable.raw unsaved.raw
session_step 7 3 "$waiting_session,7" 14 "$after_reply"
cp durable.raw saved_reply.raw
session_step 7 13 "$(prefix_state 1 4),7" 14 "$after_reply"
for sector in 8 9; do
    cp unsaved.raw durable.raw
    dd if=saved_reply.raw of=durable.raw bs=512 skip="$sector" seek="$sector" count=1 conv=notrunc 2>/dev/null
    session_step 7 13
    session_step 7 3
    session_step 8 0
done
cp saved_reply.raw durable.raw
printf '\001' | dd of=durable.raw bs=1 seek=4112 conv=notrunc 2>/dev/null
session_step 7 13
cp saved_reply.raw durable.raw
session_step 8 0 "$waiting_session,7" 17 "$after_reply"
session_step 8 11 "$waiting_session,7" 17 '2,2,2,2,0,0,4,8'
session_step 8 12 "$waiting_session,7" 16 '2,2,2,2,0,0,4,8'
unset session_words
echo 'Разрыв записи PASS'
# В отдельном образе первая страница отведена подтверждению.
session_words=74
cp durable.fuma observations.fuma
jq -cn -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
receipt="14,14,$after_reply,14,14,$after_reply"
reference_page '[]' > durable.raw
dd if=saved_reply.raw bs=4096 skip=1 count=1 2>/dev/null >> durable.raw
session_step 7 0 "$receipt" 14 "$after_reply"
cp durable.raw confirmed.raw
session_step 7 0
dd if=confirmed.raw of=receipt.raw bs=4096 count=1 2>/dev/null
for sector in 8 9; do
    cp confirmed.raw durable.raw
    dd if=unsaved.raw of=durable.raw bs=512 skip="$sector" seek="$sector" count=1 conv=notrunc 2>/dev/null
    session_step 7 0
    session_step 8 1
    session_step 7 1 "$receipt" 14 "$after_reply"
    cmp confirmed.raw durable.raw
done
cp durable.raw repaired.raw
cp receipt.raw durable.raw
mirrored_page "14,14,$before_reply" '14,14,1,2,2,2,0,0,4,7' >> durable.raw
session_step 7 1
cp receipt.raw durable.raw
mirrored_page "14,14,$before_reply" >> durable.raw
session_step 7 1
cp confirmed.raw durable.raw
dd if=unsaved.raw of=durable.raw bs=512 skip=8 seek=8 count=1 conv=notrunc 2>/dev/null
printf '\001' | dd of=durable.raw bs=1 seek=16 conv=notrunc 2>/dev/null
session_step 7 1
# Возвращаем восстановленные копии к старому снимку ожидания.
cp observations.fuma durable.fuma
cp unsaved.raw durable.raw
dd if=repaired.raw of=durable.raw bs=4096 skip=1 seek=1 count=1 conv=notrunc 2>/dev/null
session_step 7 3
session_step 7 13 "$(prefix_state 1 4),7" 14 "$after_reply"
unset session_words
echo 'Подтверждение сеанса PASS'
# Два подтверждения одного сеанса в обоих порядках.
session_words=74
jq -cn -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
old_receipt="14,14,$before_reply,14,14,$before_reply"
reference_page '[]' > durable.raw
mirrored_page "14,14,$before_reply" >> durable.raw
session_step 7 0 "$old_receipt" 14 "$before_reply"
dd if=durable.raw of=older.raw bs=192 count=1 2>/dev/null
dd if=receipt.raw of=newer.raw bs=192 count=1 2>/dev/null
snapshot_words=48
jq -cn --argjson ordered true -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
for sequence in 'older newer' 'newer older'; do
    read -r first second <<< "$sequence"
    cat "$first.raw" "$second.raw" > durable.raw
    truncate -s 4096 durable.raw
    mirrored_page "14,14,$before_reply" "14,14,$after_reply" >> durable.raw
    pair="$old_receipt,0,0,0,0,$receipt"
    if [[ $first == newer ]]; then pair="$receipt,0,0,0,0,$old_receipt"; fi
    session_step 7 2 "$pair" 14 "$after_reply"
done
reference_page "[$pair]" > durable.raw
mirrored_page "14,14,$before_reply" >> durable.raw
session_step 7 2
other='14,14,1,2,2,2,0,0,4,7'
reference_page "[$receipt,0,0,0,0,$other,$other]" > durable.raw
mirrored_page "14,14,$after_reply" "$other" >> durable.raw
session_step 7 2
reference_page "[$pair]" > durable.raw
mirrored_page "14,14,$after_reply" >> durable.raw
printf '\001' | dd of=durable.raw bs=1 seek=208 conv=notrunc 2>/dev/null
session_step 7 2
echo 'Порядок подтверждений PASS'
# Ранги 1, 2, 3 — пустая таблица без симметрии, запрос и ответ.
jq -cn --argjson adjacent true -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
blank='14,14,2,2,2,2,0,0,4,7'
start_receipt="$blank,$blank"
adjacent_input() {
    reference_page "[$1,0,0,0,0,$2]" > durable.raw
    mirrored_page "14,14,$before_reply" "14,14,$after_reply" >> durable.raw
}
adjacent_input "$old_receipt" "$receipt"
session_step 7 3 "$old_receipt,0,0,0,0,$receipt" 14 "$after_reply"
adjacent_input "$start_receipt" "$receipt"
session_step 7 3
adjacent_input "$start_receipt" "$old_receipt"
session_step 7 3
session_step 7 2 "$start_receipt,0,0,0,0,$old_receipt" 14 "$before_reply"
adjacent_input "$receipt" "$old_receipt"
session_step 7 3
adjacent_input "$receipt" "$receipt"
session_step 7 3
echo 'Соседство подтверждений PASS'
# Проверка адреса в момент отправки.
wrong='14,14,2,2,2,2,0,0,3,7'
adjacent_input "$start_receipt" "$wrong,$wrong"
mirrored_page "$blank" "$wrong" > wrong.raw
dd if=wrong.raw of=durable.raw bs=4096 seek=1 conv=notrunc 2>/dev/null
cp durable.raw candidate.raw
session_step 7 2 "$start_receipt,0,0,0,0,$wrong,$wrong" 14 '2,2,2,2,0,0,3,7'
jq -cn --argjson adjacent true --slurpfile replay resume.fuma -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
cp candidate.raw durable.raw
session_step 7 2
adjacent_input "$start_receipt" "$old_receipt"
session_step 7 2 "$start_receipt,0,0,0,0,$old_receipt" 14 "$before_reply"
adjacent_input "$old_receipt" "$receipt"
session_step 7 3 "$old_receipt,0,0,0,0,$receipt" 14 "$after_reply"
# На цели 5 отзыв меняет рекомендацию с 11 на 01.
choice_step() {
    local a="14,14,$1" b="14,14,$2" history
    history="$a,$a,0,0,0,0,$b,$b"
    reference_page "[$history]" > durable.raw
    mirrored_page "$a" "$b" >> durable.raw
    if [[ $4 == accept ]]; then
        session_step 7 "$3" "$history" 14 "$2"
    else
        session_step 7 "$3"
    fi
}
choice_step 0,2,0,2,1,5,4,7 0,2,0,2,1,5,3,7 5 accept
choice_step 0,2,0,2,1,5,4,7 0,2,0,2,1,5,1,7 5 reject
choice_step 0,2,0,2,1,5,3,7 0,2,0,2,0,5,3,7 6 accept
choice_step 0,2,0,2,0,5,3,7 0,2,0,0,0,5,4,7 7 accept
choice_step 0,2,0,2,0,5,4,7 0,2,0,2,0,5,3,7 6 reject
choice_step 0,2,0,2,0,5,4,7 0,2,0,2,0,5,1,7 6 accept
choice_step 0,2,2,2,0,1,4,7 0,2,2,2,0,1,1,7 4 reject
choice_step 2,0,1,2,1,0,4,7 2,0,1,2,1,0,0,7 5 reject
unset session_words snapshot_words
echo 'Повтор выбора PASS'
# Одинаковый выбор при разных версиях правила.
snapshot_words=24
session_words=75
rule="$contributions/решить.fuma"
revision=$(jq -r '."версия"' "$rule")
jq '."версия" += 1' "$rule" > next.fuma
for source in "$rule" next.fuma; do
    jq -sc --argjson tagged true -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать}.fuma "$source" > "rule-$(basename "$source")"
done
jq -c --argjson session true -f "$contributions/ожидать-ответ.jq" rule-решить.fuma > tagged.fuma
jq -c --argjson history true --argjson mirror true -f "$contributions/страница-сеанса.jq" tagged.fuma > durable.fuma
first="2,2,2,2,0,0,4,8,$revision"
sent="2,2,2,2,0,0,0,8,$revision"
reference_page '[0]' > durable.raw
mirrored_page "17,17,2,2,2,2,0,0,4,7,0" >> durable.raw
session_step 8 11 0 17 "$first"
session_step 8 12 0 16 "$first"
session_step 8 1 0 16 "$sent"
cp durable.raw tagged.raw
reference_page '[0]' > durable.raw
mirrored_page "16,16,$sent" "16,16,2,2,2,2,0,0,0,8,0" >> durable.raw
session_step 8 3
cp tagged.raw durable.raw
jq -cn --argjson revision "$revision" -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
a="16,16,$first"
b="16,16,$sent"
session_step 8 0 "$b,$b,0,0" 16 "$sent"
snapshot_words=48
history="$a,$a,0,0,$b,$b,0,0"
reference_page "[$history]" > durable.raw
mirrored_page "$a" "$b" >> durable.raw
for source in rule-next.fuma rule-решить.fuma; do
    jq -cn --argjson adjacent true --slurpfile replay "$source" -f "$contributions/подтверждение-сеанса.jq" > durable.fuma
    if [[ $source == rule-next.fuma ]]; then session_step 8 2
    else session_step 8 2 "$history" 16 "$sent"; fi
done
echo 'Версия выбора PASS'
# Изменение адреса для цели 5 сохраняет выбор таблицы на цели 0.
jq '."шаги"[0]."аргументы"."граф"."результат"[3][6][2] = 4' "$rule" > altered.fuma
jq -sc --argjson tagged true -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать}.fuma altered.fuma > altered-resume.fuma
mkdir archive
words=$(jq -cS . rule-решить.fuma | node -e '
  const hash=require("crypto").createHash("sha256").update(require("fs").readFileSync(0)).digest("hex")
  console.log(hash.match(/.{8}/g).map(x=>parseInt(x,16)).join(","))')
snapshot_words=40
session_words=83
reference_page '[0]' > durable.raw
mirrored_page "17,17,2,2,2,2,0,0,4,7,0,0,0,0,0,0,0,0,0" >> durable.raw
bind_choice rule-решить.fuma page > durable.fuma
session_step 8 11 0 17 "$first,$words"
session_step 8 12 0 16 "$first,$words"
bind_choice altered-resume.fuma page > durable.fuma
session_step 8 1
bind_choice rule-решить.fuma page > durable.fuma
session_step 8 1 0 16 "$sent,$words"
bind_choice altered-resume.fuma receipt > durable.fuma
session_step 8 0
bind_choice rule-решить.fuma receipt > durable.fuma
a="$a,$words"
b="$b,$words"
session_step 8 0 "$b,$b,0,0" 16 "$sent,$words"
snapshot_words=80
history="$a,$a,0,0,$b,$b,0,0"
reference_page "[$history]" > durable.raw
mirrored_page "$a" "$b" >> durable.raw
for source in altered-resume.fuma rule-решить.fuma; do
    bind_choice "$source" replay > durable.fuma
    if [[ $source == altered-resume.fuma ]]; then session_step 8 2
    else session_step 8 2 "$history" 16 "$sent,$words"; fi
done
echo 'Содержимое выбора PASS'
# Поиск выполняется на копии. Источник решения выбирает граф FUMA.
cp durable.raw confirmed.raw
build_lookup 8 2
build reject_lookup -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_SINGLE_STEP -DFUMA_GRAPH_REJECTION=1
reference_page "[$a,$a,0,0,$b,$b,0,1]" > invalid_lookup.raw
reference_page '[0]' >> invalid_lookup.raw
cp invalid_lookup.raw unchanged.raw
run reject_lookup invalid_lookup --запись
cmp unchanged.raw invalid_lookup.raw
lookup_address
reference_page "[$history]" > expected.raw
reference_page "[$words]" >> expected.raw
cmp expected.raw lookup.raw
mv "archive/$address" original.fuma
if restore_choice 2>missing.log; then exit 1; fi
grep -qx 'Нет определения графа' missing.log
cp altered-resume.fuma "archive/$address"
if restore_choice 2>changed.log; then exit 1; fi
grep -qx 'Изменено определение графа' changed.log
mv original.fuma "archive/$address"
restore_choice
bind_choice restored.fuma replay > durable.fuma
# Согласованный, но ошибочный запрос всё равно обязан пройти повтор решения.
wrong="16,16,2,2,2,2,0,0,1,8,$revision,$words"
reference_page "[$a,$a,0,0,$wrong,$wrong,0,0]" > durable.raw
mirrored_page "$a" "$wrong" >> durable.raw
session_step 8 2
cp confirmed.raw durable.raw
session_step 8 2 "$history" 16 "$sent,$words"
cmp confirmed.raw durable.raw
echo 'Адрес графа PASS'
# Две независимые сборки и холодный повтор из внешней памяти.
memory=$(mktemp -d /tmp/fuma-restart.XXXXXXXX)
trap 'rm -rf -- "$d" "$memory"' EXIT
restart() {
    FUM_MEMORY_ROOT="$memory" bash "$here/проверить-поток-vz.sh" "$@"
}
reject_restart() {
    local reason=$1
    shift
    if restart "$@" 2>restart.err; then exit 1; fi
    grep -qx "$reason" restart.err
}
session_key=$(shasum -a 256 < confirmed.raw)
session_key=${session_key%% *}
reject_restart 'Граф не соответствует сеансу' --сохранить-сеанс 8 2 "$d/confirmed.raw" "$d/altered-resume.fuma"
[[ ! -e $memory/FUMOS/sessions/$session_key ]] || exit 1
restart --сохранить-сеанс 8 2 "$d/confirmed.raw" "$d/restored.fuma" > saved.log
grep -qx "Сеанс $session_key граф $address" saved.log
cmp confirmed.raw "$memory/FUMOS/sessions/$session_key"
cmp restored.fuma "$memory/FUMOS/graphs/$address"
restart --повторить-сеанс 8 2 "$session_key" > replayed.log
cmp saved.log replayed.log
mv "$memory/FUMOS/graphs/$address" original-graph
reject_restart 'Нет определения графа' --повторить-сеанс 8 2 "$session_key"
cp altered-resume.fuma "$memory/FUMOS/graphs/$address"
reject_restart 'Изменено определение графа' --повторить-сеанс 8 2 "$session_key"
mv original-graph "$memory/FUMOS/graphs/$address"
cmp confirmed.raw "$memory/FUMOS/sessions/$session_key"
mv "$memory/FUMOS/sessions/$session_key" original-session
cp invalid_lookup.raw "$memory/FUMOS/sessions/$session_key"
reject_restart 'Изменён снимок сеанса' --повторить-сеанс 8 2 "$session_key"
mv original-session "$memory/FUMOS/sessions/$session_key"
echo 'Холодный повтор PASS'
# Ответ на сохранённый запрос и следующая отправка после перезапуска.
bind_choice restored.fuma page > durable.fuma
cp confirmed.raw durable.raw
session_step 7 3
session_step 8 5
answered="0,2,2,2,0,0,4,8,$revision,$words"
next_request="0,2,2,2,0,0,1,8,$revision,$words"
resume_transition() {
    local rank=$1 parent=$2 command=$3 left=$4 right=$5 expected
    session_step 8 "$command" "$history" 16 "$right"
    reference_page "[$left,$left,0,0,16,16,$right,16,16,$right,0,0]" > continuous.raw
    dd if=durable.raw bs=4096 skip=1 count=1 2>/dev/null >> continuous.raw
    expected=$(shasum -a 256 < continuous.raw)
    expected=${expected%% *}
    restart --продолжить-сеанс 8 "$rank" "$parent" 8 "$command" > continued.log
    grep -qx "Сеанс $expected граф $address" continued.log
    cmp continuous.raw "$memory/FUMOS/sessions/$expected"
    child=$expected
}
resume_transition 2 "$session_key" 3 "$b" "$answered"
answer_key=$child
resume_transition 3 "$answer_key" 1 "16,16,$answered" "$next_request"
restart --повторить-сеанс 8 4 "$child" > replayed.log
cmp continued.log replayed.log
cmp confirmed.raw "$memory/FUMOS/sessions/$session_key"
echo 'Продолжение выбора PASS'
# Две допустимые истории, но одно явно принятое продолжение.
restart --продолжить-сеанс 8 2 "$session_key" 8 4 > alternative.log
alternative=$(awk '/^Сеанс / {print $2}' alternative.log)
[[ $alternative =~ ^[0-9a-f]{64}$ && $alternative != "$answer_key" ]] || exit 1
restart --продолжить-сеанс 8 3 "$alternative" 8 1 > other-next.log
other_next=$(awk '/^Сеанс / {print $2}' other-next.log)
[[ $other_next =~ ^[0-9a-f]{64}$ && $other_next != "$child" ]] || exit 1
reject_restart 'Нет принятого продолжения' --повторить-принятое 8 2 "$session_key"
reject_restart 'Получен другой снимок' --принять-продолжение 8 2 "$session_key" 8 4 "$answer_key"
decision="$memory/FUMOS/accepted/$session_key"
[[ ! -e $decision ]] || exit 1
restart --принять-продолжение 8 2 "$session_key" 8 4 "$alternative" > accepted.log
cmp alternative.log accepted.log
cp "$decision" accepted.before
restart --принять-продолжение 8 2 "$session_key" 8 4 "$alternative" > repeated.log
cmp accepted.log repeated.log
reject_restart 'Не совпадает сеанс или ранг' --повторить-принятое 8 3 "$session_key"
reject_restart 'Уже принято другое продолжение' --принять-продолжение 8 2 "$session_key" 8 3 "$answer_key"
cmp accepted.before "$decision"
restart --повторить-принятое 8 2 "$session_key" > accepted-again.log
cmp alternative.log accepted-again.log
mv "$memory/FUMOS/sessions/$alternative" missing-child
reject_restart 'Нет точной копии продолжения' --повторить-принятое 8 2 "$session_key"
mv missing-child "$memory/FUMOS/sessions/$alternative"
cmp accepted.before "$decision"
printf '\n' >> "$decision"
reject_restart 'Повреждена запись принятия' --повторить-принятое 8 2 "$session_key"
cmp confirmed.raw "$memory/FUMOS/sessions/$session_key"
echo 'Принятое продолжение PASS'
# Независимая граница истории отличает потерю хвоста от завершения.
cp accepted.before "$decision"
export FUM_WITNESS_ROOT
FUM_WITNESS_ROOT=$(mktemp -d /tmp/fuma-boundary.XXXXXXXX)
trap 'rm -rf -- "$d" "$memory" "$FUM_WITNESS_ROOT"' EXIT
cp -R "$memory/FUMOS" prior-archive
reject_restart 'Нет границы истории' --проверить-границу 8 2 "$session_key"
restart --закрепить-цепочку 8 2 "$session_key" 3 "$alternative" > previous.log
cmp alternative.log previous.log
restart --принять-продолжение 8 3 "$alternative" 8 1 "$other_next" > second.log
cmp other-next.log second.log
restart --проверить-цепочку 8 2 "$session_key" 4 "$other_next" > chain.log
cmp other-next.log chain.log
reject_restart 'Конечный снимок не совпадает' --проверить-цепочку 8 2 "$session_key" 4 "$child"
reject_restart 'Есть запись за ожидаемой границей' --проверить-цепочку 8 2 "$session_key" 3 "$alternative"
mv "$memory/FUMOS/sessions/$alternative" intermediate.raw
reject_restart 'Нет точной копии продолжения' --проверить-цепочку 8 2 "$session_key" 4 "$other_next"
mv intermediate.raw "$memory/FUMOS/sessions/$alternative"
last="$memory/FUMOS/accepted/$alternative"
mv "$last" tail.record
reject_restart 'Нет принятого продолжения' --проверить-цепочку 8 2 "$session_key" 4 "$other_next"
cp accepted.before "$last"
reject_restart 'Повреждена запись принятия' --проверить-цепочку 8 2 "$session_key" 4 "$other_next"
mv tail.record "$last"
mv "$decision" head.record
reject_restart 'Нет принятого продолжения' --проверить-цепочку 8 2 "$session_key" 4 "$other_next"
mv head.record "$decision"
cmp accepted.before "$decision"
cmp confirmed.raw "$memory/FUMOS/sessions/$session_key"
echo 'Цепочка принятий PASS'
# Для проверки отката сохраняем внешнюю границу независимо от архива.
boundary="$FUM_WITNESS_ROOT/$session_key"
restart --закрепить-цепочку 8 2 "$session_key" 4 "$other_next" > pinned.log
cmp chain.log pinned.log
cp "$boundary" bound.before
restart --проверить-границу 8 2 "$session_key" > current.log
cmp chain.log current.log
mv "$memory/FUMOS" complete-archive
cp -R prior-archive "$memory/FUMOS"
restart --проверить-цепочку 8 2 "$session_key" 3 "$alternative" > previous.log
cmp alternative.log previous.log
reject_restart 'Нет принятого продолжения' --проверить-границу 8 2 "$session_key"
reject_restart 'Нельзя отступить за принятую границу' --закрепить-цепочку 8 2 "$session_key" 3 "$alternative"
cmp bound.before "$boundary"
mv "$memory/FUMOS" rolled-back
mv complete-archive "$memory/FUMOS"
restart --проверить-границу 8 2 "$session_key" > current.log
cmp chain.log current.log
printf '\n' >> "$boundary"
reject_restart 'Повреждена граница истории' --проверить-границу 8 2 "$session_key"
echo 'Внешняя граница PASS'
# Вторая страница хранит один необратимый для этого опыта отзыв.
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=2)
echo '{"длина":22,"длинаСобытия":1}' > recover.json
graph recover --применить-событие resume.fuma
build recover -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0
build reject_event -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 -DFUMA_GRAPH_REJECTION=1
build reject_tail -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 -DFUMA_GRAPH_REJECTION=3
for event in 0 1; do
    echo "{\"длина\":1,\"поток\":[[$event]]}" > record.json
    graph record --обновить-снимок "$contributions/отзыв.fuma"
    build "record_$event" -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=1 -DFUMA_VZ_INPUT_PAGE=1
done
build reject_record -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=1 -DFUMA_VZ_INPUT_PAGE=1 -DFUMA_GRAPH_REJECTION=1
reference_page '[0,1,2,0,1,3]' > initial.raw
reference_page '[1]' > event.raw
reference_page '[9]' > malformed.raw
reference_page '[0,1,2,0,1,3,0,1,1,0,2,3,2,2,2,2,0,4,1,0,3,1]' > active.raw
reference_page '[0,1,2,0,0,3,0,1,2,0,0,3,2,2,2,2,0,2,2,0,3,0]' > revoked.raw
cat initial.raw empty.raw > journal.raw
run recover journal --запись
cat active.raw empty.raw | cmp - journal.raw
run record_1 journal --запись
cat active.raw event.raw | cmp - journal.raw
run record_0 journal --запись
cat active.raw event.raw | cmp - journal.raw
# Событие уже записано, снимок ещё старый. При повторе эффект тот же.
for attempt in 1 2; do
    run recover journal --запись
    cat revoked.raw event.raw | cmp - journal.raw
done
cat active.raw malformed.raw > damaged.raw
for image in reject_event reject_record; do
    run "$image" damaged --запись
    cat active.raw malformed.raw | cmp - damaged.raw
done
reference_page '[1,1]' > tail.raw
cat active.raw tail.raw > damaged.raw
run reject_tail damaged --запись
cat active.raw tail.raw | cmp - damaged.raw
echo 'Восстановление отзыва PASS'
# Для одной гипотезы 2 и 4 — два принятия, 3 и 5 — соответствующие отзывы.
marker=linked.fuma
jq -f "$contributions/связать-байты.jq" "$contributions/версия-условия.fuma" > "$marker"
# Независимый эталон с явным порядком пар.
marker_words() {
    local m=$1 a=$(($1&255)) b=$(($1>>8&255)) c=$(($1>>16&255)) high=$(($1>>24&255))
    local w=$(( (1<<48) | ((a+b)&255) | (((a+c)&255)<<8) | (((a+high)&255)<<16) | (((b+c)&255)<<24) | (((b+high)&255)<<32) | (((c+high)&255)<<40) ))
    echo "[$m,$((2147483648-m)),$w]"
}
for code in 2 3 4 5; do
    echo "{\"длина\":3,\"поток\":[$(marker_words "$code")]}" > mark.json
    graph mark --обновить-снимок "$marker"
    build "mark_$code" -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=1 -DFUMA_VZ_INPUT_PAGE=1
done
build reject_mark -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=1 -DFUMA_VZ_INPUT_PAGE=1 -DFUMA_GRAPH_REJECTION=1
jq -s -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать,решить}.fuma "$marker" > versioned.fuma
echo '{"длина":25,"длинаСобытия":3}' > restore.json
graph restore --применить-событие versioned.fuma
build restore -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0
build reject_version -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 -DFUMA_GRAPH_REJECTION=1
marker_page() {
    reference_page "$(marker_words "$1")"
}
version_page() {
    cp "$1.raw" version.raw
    marker_page "$2" > marker.raw
    dd if=marker.raw of=version.raw bs=8 seek=22 count=3 conv=notrunc 2>/dev/null
}
version_page active 2
marker_page 2 > latest.raw
cat version.raw latest.raw > versions.raw
while read -r code latest state; do
    run "mark_$code" versions --запись
    marker_page "$latest" > latest.raw
    cat version.raw latest.raw | cmp - versions.raw
    run restore versions --запись
    version_page "$state" "$latest"
    cat version.raw latest.raw | cmp - versions.raw
    echo "Версия $code $latest $state"
done <<'VERSIONS'
3 3 revoked
4 4 active
2 4 active
3 4 active
4 4 active
5 5 revoked
4 5 revoked
5 5 revoked
VERSIONS
# Откат только страницы событий не должен воскресить отозванное условие.
marker_page 4 > stale.raw
cat version.raw stale.raw > versions.raw
run restore versions --запись
cat version.raw stale.raw | cmp - versions.raw
cat active.raw latest.raw > versions.raw
run reject_version versions --запись
cat active.raw latest.raw | cmp - versions.raw
version_page active 2147483646
marker_page 2147483647 > latest.raw
cat version.raw latest.raw > versions.raw
run restore versions --запись
version_page revoked 2147483647
cat version.raw latest.raw | cmp - versions.raw
for invalid in 1 2147483648; do
    marker_page "$invalid" > bad_marker.raw
    cat version.raw bad_marker.raw > versions.raw
    run reject_version versions --запись
    cat version.raw bad_marker.raw | cmp - versions.raw
done
# Младший байт прежней метки 255 поверх 256 даёт допустимое число 511.
marker_page 255 > old_marker.raw
marker_page 256 > torn_marker.raw
dd if=old_marker.raw of=torn_marker.raw bs=1 count=1 conv=notrunc 2>/dev/null
test "$(od -An -tu8 -N8 torn_marker.raw | tr -d ' ')" = 511
cat version.raw torn_marker.raw > versions.raw
for image in reject_version reject_mark; do
    run "$image" versions --запись
    cat version.raw torn_marker.raw | cmp - versions.raw
done
dd if=torn_marker.raw of=version.raw bs=8 seek=22 count=3 conv=notrunc 2>/dev/null
cat version.raw latest.raw > versions.raw
run reject_version versions --запись
cat version.raw latest.raw | cmp - versions.raw
# Смешанная пара 511 имеет верное дополнение. Смешиваем и байты связей.
version_page revoked 257
marker_page 257 > mixed.raw
for offset in 0 8 16 18; do
    dd if=old_marker.raw of=mixed.raw bs=1 skip="$offset" seek="$offset" count=1 conv=notrunc 2>/dev/null
done
marker_page 511 > valid.raw
cmp <(head -c 16 valid.raw) <(head -c 16 mixed.raw)
cat version.raw mixed.raw > versions.raw
for image in reject_version reject_mark; do
    run "$image" versions --запись
    cat version.raw mixed.raw | cmp - versions.raw
done
dd if=mixed.raw of=version.raw bs=8 seek=22 count=3 conv=notrunc 2>/dev/null
cat version.raw valid.raw > versions.raw
run reject_version versions --запись
cat version.raw valid.raw | cmp - versions.raw
version_page revoked 257
cat version.raw valid.raw > versions.raw
run restore versions --запись
version_page revoked 511
cat version.raw valid.raw | cmp - versions.raw
echo 'Оборванная метка PASS'
# Повтор восстановления меняет только приёмник. Без целого источника — отказ.
jq --arg repair snapshot -f "$contributions/связать-байты.jq" "$contributions/версия-условия.fuma" > repair.fuma
jq -s -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать,решить}.fuma repair.fuma > rebuild.fuma
cp restore.json rebuild.json
graph rebuild --применить-событие rebuild.fuma
build rebuild -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0
build reject_rebuild -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=0 -DFUMA_GRAPH_REJECTION=1
marker_page 257 > current.raw
version_page revoked 255
dd if=mixed.raw of=version.raw bs=8 seek=22 count=3 conv=notrunc 2>/dev/null
cp version.raw broken.raw
cat broken.raw current.raw > versions.raw
version_page revoked 257
for pass in 1 2; do
    run rebuild versions --запись
    cat version.raw current.raw | cmp - versions.raw
done
jq --arg repair event -f "$contributions/связать-байты.jq" "$contributions/версия-условия.fuma" > mirror.fuma
echo '{"длина":3,"длинаСобытия":25}' > mirror.json
graph mirror --обновить-вторую-страницу mirror.fuma
build mirror -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=1
build reject_mirror -DFUMA_VZ_WRITE -DFUMA_VZ_WRITE_PAGE=1 -DFUMA_GRAPH_REJECTION=1
version_page revoked 255
cat version.raw mixed.raw > versions.raw
for pass in 1 2; do
    run mirror versions --запись
    cat version.raw old_marker.raw | cmp - versions.raw
done
cat broken.raw mixed.raw > versions.raw
for image in reject_rebuild reject_mirror; do
    run "$image" versions --запись
    cat broken.raw mixed.raw | cmp - versions.raw
done
cat version.raw current.raw > versions.raw
run mirror versions --запись
cat version.raw current.raw | cmp - versions.raw
run rebuild versions --запись
version_page revoked 257
cat version.raw current.raw | cmp - versions.raw
# Целая метка с оборванными производными данными и устаревшим соседом.
version_page active 256
cat version.raw old_marker.raw > versions.raw
run rebuild versions --запись
cat version.raw old_marker.raw | cmp - versions.raw
run mirror versions --запись
marker_page 256 > accepted.raw
cat version.raw accepted.raw | cmp - versions.raw
dd if=current.raw of=version.raw bs=8 seek=22 count=3 conv=notrunc 2>/dev/null
cat version.raw current.raw > versions.raw
run rebuild versions --запись
version_page revoked 257
cat version.raw current.raw | cmp - versions.raw
# Отказ при повреждённом источнике даже с целым приёмником.
cat version.raw mixed.raw > versions.raw
run reject_rebuild versions --запись
cat version.raw mixed.raw | cmp - versions.raw
cat broken.raw current.raw > versions.raw
run reject_mirror versions --запись
cat broken.raw current.raw | cmp - versions.raw
echo 'Повтор восстановления PASS'
# Один образ получает только две страницы, без указания повреждённой стороны.
jq --arg repair auto -f "$contributions/связать-байты.jq" "$contributions/версия-условия.fuma" > choose.fuma
jq -s -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать,решить}.fuma choose.fuma > auto.fuma
cp restore.json auto.json
graph auto --согласовать-страницы auto.fuma
build auto -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE
build one_step -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_SINGLE_STEP
build mismatch -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_TEST_READBACK_MISMATCH -DFUMA_VZ_EXPECT_REQUESTS=4
for requests in 1 4 7; do
    build "expect_$requests" -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_EXPECT_REQUESTS="$requests"
done
build unchanged_auto -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_GRAPH_REJECTION=10
build reject_auto -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_GRAPH_REJECTION=1
cp version.raw final.raw
check_auto() {
    cat "$1.raw" "$2.raw" > versions.raw
    run expect_4 versions --запись
    cat "$3.raw" "$4.raw" | cmp - versions.raw
    run unchanged_auto versions --запись
    cat "$3.raw" "$4.raw" | cmp - versions.raw
}
check_auto broken current final current
check_auto final mixed final current
check_auto final old_marker final current
version_page active 256
check_auto version current final current
dd if=current.raw of=version.raw bs=8 seek=22 count=3 conv=notrunc 2>/dev/null
check_auto version current final current
cat version.raw old_marker.raw > versions.raw
run one_step versions --запись
cat version.raw current.raw | cmp - versions.raw
run auto versions --запись
cat final.raw current.raw | cmp - versions.raw
run unchanged_auto versions --запись
# Те же две записи за один запуск и затем запуск на согласованных данных.
cat version.raw old_marker.raw > versions.raw
for pass in 1 2; do
    run auto versions --запись
    cat final.raw current.raw | cmp - versions.raw
done
cat version.raw old_marker.raw > versions.raw
run expect_7 versions --запись
cat final.raw current.raw | cmp - versions.raw
run expect_1 versions --запись
cat final.raw current.raw | cmp - versions.raw
cat version.raw old_marker.raw > versions.raw
run mismatch versions --запись
cat version.raw current.raw | cmp - versions.raw
run expect_4 versions --запись
cat final.raw current.raw | cmp - versions.raw
echo 'Согласование за запуск PASS'
cat broken.raw mixed.raw > versions.raw
run reject_auto versions --запись
cat broken.raw mixed.raw | cmp - versions.raw
echo 'Выбор страницы PASS'
# Стенд задаёт только основание и желаемое состояние условия.
jq --arg repair transition -f "$contributions/связать-байты.jq" "$contributions/версия-условия.fuma" > next.fuma
jq -s -f "$contributions/возобновить.jq" "$contributions"/{симметрия,преобразовать,решить}.fuma next.fuma > change.fuma
transition() {
    local name=$1 expected=$2 desired=$3
    shift 3
    echo "{\"длина\":25,\"длинаСобытия\":3,\"команда\":[$expected,$desired]}" > change.json
    graph change --согласовать-страницы change.fuma
    build "$name" -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE "$@"
}
transition accept 255 1 -DFUMA_VZ_EXPECT_REQUESTS=7
build interrupted_accept -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_SINGLE_STEP
build resume_accept -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_EXPECT_REQUESTS=4
build repeat_accept -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_EXPECT_REQUESTS=1
build reject_accept -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_GRAPH_REJECTION=1
version_page revoked 255
cat version.raw old_marker.raw > before.raw
cat version.raw mixed.raw > versions.raw
run reject_accept versions --запись
cat version.raw mixed.raw | cmp - versions.raw
cat broken.raw old_marker.raw > versions.raw
run reject_accept versions --запись
cat broken.raw old_marker.raw | cmp - versions.raw
cp before.raw versions.raw
run interrupted_accept versions --запись
cat version.raw accepted.raw | cmp - versions.raw
run resume_accept versions --запись
version_page active 256
cat version.raw accepted.raw | cmp - versions.raw
cp before.raw versions.raw
run accept versions --запись
run repeat_accept versions --запись
cat version.raw accepted.raw | cmp - versions.raw
transition withdraw 256 0 -DFUMA_VZ_EXPECT_REQUESTS=7
run withdraw versions --запись
cat final.raw current.raw | cmp - versions.raw
run reject_accept versions --запись
cat final.raw current.raw | cmp - versions.raw
for command in '254 0' '258 0' '257 0' '257 2'; do
    transition reject_change $command -DFUMA_GRAPH_REJECTION=1
    run reject_change versions --запись
    cat final.raw current.raw | cmp - versions.raw
done
version_page active 2147483646
marker_page 2147483646 > penultimate.raw
cat version.raw penultimate.raw > versions.raw
transition last 2147483646 0 -DFUMA_VZ_EXPECT_REQUESTS=7
run last versions --запись
version_page revoked 2147483647
marker_page 2147483647 > end.raw
cat version.raw end.raw | cmp - versions.raw
transition overflow 2147483647 1 -DFUMA_GRAPH_REJECTION=1
run overflow versions --запись
cat version.raw end.raw | cmp - versions.raw
echo 'Назначение версии PASS'
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=3)
cp restore.json inbox.json
graph inbox --поток-команд change.fuma
build inbox -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_INBOX
build inbox_repeat -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_INBOX -DFUMA_VZ_EXPECT_REQUESTS=13
build inbox_reject -DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_INBOX -DFUMA_GRAPH_REJECTION=1
version_page active 256
cat version.raw accepted.raw > after_accept.raw
cat final.raw current.raw > after_withdraw.raw
reference_page '[255,1,1,255,1,1,256,0,1,0,0,2]' > commands.raw
cat before.raw commands.raw > live.raw
run inbox_repeat live --запись
cat after_withdraw.raw commands.raw | cmp - live.raw
reference_page '[255,1,1,0,0,2]' > commands.raw
cat after_withdraw.raw commands.raw > live.raw
run inbox_reject live --запись
cat after_withdraw.raw commands.raw | cmp - live.raw
reference_page '[255,1,1]' > commands.raw
cat before.raw commands.raw > live.raw
node - "$vz" "$d" <<'JS'
const fs = require('node:fs');
const { spawn } = require('node:child_process');
const [vz, dir] = process.argv.slice(2);
const disk = dir + '/live.raw';
const expected = fs.readFileSync('after_accept.raw');
const vm = spawn(vz, ['--проверить-arm64', dir + '/inbox.Image', disk, '--запись'],
  {stdio: ['ignore', 'pipe', 'inherit'], timeout: 8000, killSignal: 'SIGKILL'});
let sent = false, response = '';
vm.stdout.on('data', chunk => response += chunk);
const poll = setInterval(() => {
  if (!fs.readFileSync(disk).subarray(0, 8192).equals(expected)) return;
  clearInterval(poll);
  const fd = fs.openSync(disk, 'r+');
  try {
    function publish(offset, words) {
      const b = Buffer.alloc(8 * words.length);
      words.forEach((v, i) => b.writeBigInt64LE(BigInt(v), i * 8));
      if (fs.writeSync(fd, b, 0, b.length, 8192 + offset) !== b.length) throw Error('Короткая запись');
      fs.fsyncSync(fd);
    }
    publish(24, [256, 0]);
    publish(40, [1]);
    publish(64, [2]);
    sent = true;
  } finally { fs.closeSync(fd); }
}, 5);
vm.on('close', code => {
  clearInterval(poll);
  if (code !== 0 || !sent || response !== 'FUMA:VZ:PSCI:OFF\n') process.exitCode = 1;
});
JS
reference_page '[255,1,1,256,0,1,0,0,2]' > commands.raw
cat after_withdraw.raw commands.raw | cmp - live.raw
echo 'Команда во время работы PASS'
profile=(-DFUMA_VZ_STREAM -DFUMA_VZ_STREAM_PAGES=4)
graph inbox --продолжить-команды change.fuma
checkpoint=(-DFUMA_VZ_WRITE -DFUMA_VZ_SELECT_PAGE -DFUMA_VZ_INBOX -DFUMA_VZ_RECEIPTS)
for requests in 1 4 7 10 13 22; do
    build "continue_$requests" "${checkpoint[@]}" -DFUMA_VZ_EXPECT_REQUESTS="$requests"
done
build invalid_prefix "${checkpoint[@]}" -DFUMA_GRAPH_REJECTION=5
reference_page '[255,1,1,255,1,1,256,0,1,0,0,2]' > input.raw
reference_page '[255,1,1]' > first.raw
reference_page '[255,1,1,255,1,1]' > two.raw
reference_page '[255,1,1,255,1,1,256,0,1]' > complete.raw
cat after_withdraw.raw input.raw complete.raw > finished.raw
continue_commands() {
    cat "$1.raw" input.raw "$2.raw" > stream.raw
    run "continue_$3" stream --запись
    cmp finished.raw stream.raw
}
continue_commands before empty 22
run continue_1 stream --запись
cmp finished.raw stream.raw
continue_commands after_accept first 13
continue_commands after_accept two 10
continue_commands after_withdraw two 4
continue_commands after_withdraw complete 1
version_page active 256
cat version.raw current.raw > interrupted.raw
continue_commands interrupted two 7
for bad in '[254,0,1]' '[0,0,0,255,1,1]' '[255,1,0]'; do
    reference_page "$bad" > invalid.raw
    cat after_accept.raw input.raw invalid.raw > stream.raw
    run invalid_prefix stream --запись
    cat after_accept.raw input.raw invalid.raw | cmp - stream.raw
done
reference_page '[253,1,1,255,1,1,256,0,1,0,0,2]' > replaced.raw
cat after_withdraw.raw replaced.raw complete.raw > stream.raw
run invalid_prefix stream --запись
cat after_withdraw.raw replaced.raw complete.raw | cmp - stream.raw
echo 'Продолжение списка PASS'
# При состоянии 256 каждая доставка принятия меняет только подтверждения.
repeated_page() {
    reference_page "$(jq -cn --argjson count "$1" --argjson end "$2" '[range($count) | 255,1,1] + $end')"
}
repeated_page 169 '[0,0,2]' > repeated_input.raw
repeated_page 169 '[]' > repeated_complete.raw
cat after_accept.raw repeated_input.raw repeated_complete.raw > repeated_expected.raw
for confirmed in 0 1 127 128 168 169; do
    requests=$((1 + 3 * (169 - confirmed)))
    build "boundary_$confirmed" "${checkpoint[@]}" -DFUMA_VZ_EXPECT_REQUESTS="$requests"
    repeated_page "$confirmed" '[]' > repeated_prefix.raw
    cat after_accept.raw repeated_input.raw repeated_prefix.raw > stream.raw
    run "boundary_$confirmed" stream --запись
    cmp repeated_expected.raw stream.raw
done
echo 'Границы позиции PASS'
profile=(-DFUMA_VZ_STREAM)
check_decision() {
    local snapshot=$1 decision_words=$2
    run decide table --запись
    reference_page "[$snapshot,0,0,$decision_words,0,0,0,0]" | cmp - table.raw
    model_size=$(od -An -tu1 -j112 -N1 table.raw | tr -d '[:space:]')
    echo "Размер правила $model_size"
}
# Ответ на 11 ещё не получен. Проверяем запрос до поступления обратной связи.
reference_page '[0,1,1,2]' > table.raw
run transform table --запись
check_decision '0,1,1,2,0,1,1,2' '2,2,2,2,0,3'
while read -r rule first second third expected; do
    reference_page "[$first,$second,$third]" > examples.raw
    run predict examples --запись
    reference_page "[$first,$second,$third,$expected,0]" | cmp - examples.raw
    echo "Прогноз $rule $expected"
    # Обе развилки получают один и тот же уже записанный прогноз.
    for observed in 0 1; do
        cp examples.raw feedback.raw
        printf '%b' "\\0$observed" | dd of=feedback.raw bs=1 seek=32 conv=notrunc 2>/dev/null
        case "$expected$observed" in
            00|11) verdict=0 ;;
            01|10) verdict=1 ;;
            20|21) verdict=2 ;;
            *) exit 1 ;;
        esac
        run feedback feedback --запись
        evidence="$first,$second,$third,$expected,$observed"
        reference_page "[$evidence,0,$evidence,$verdict]" | cmp - feedback.raw
        echo "Сверка $rule $observed $verdict"
        # Из результата сверки берём только наблюдения, без прогноза и оценки.
        dd if=feedback.raw of=table.raw bs=8 skip=6 count=3 2>/dev/null
        dd if=feedback.raw of=table.raw bs=8 skip=10 seek=3 count=1 2>/dev/null
        truncate -s 4096 table.raw
        run transform table --запись
        case "$rule" in
            zero|one) linear=0,0 ;;
            a|not_a) linear=0,1 ;;
            b|not_b) linear=1,0 ;;
            different|same) linear=1,1 ;;
            missing_00|empty) linear=2,2 ;;
            missing_01) linear=2,1 ;;
            missing_10) linear=1,2 ;;
            *) exit 1 ;;
        esac
        values="$first,$second,$third,$observed"
        coefficients="$first,$linear,$verdict"
        reference_page "[$values,$coefficients]" | cmp - table.raw
        case "$rule" in
            missing_00|empty) decision=2,2,2,2,0,0 ;;
            missing_01) decision=2,2,2,2,0,1 ;;
            missing_10) decision=2,2,2,2,0,2 ;;
            *) decision="$coefficients,$((3+verdict)),4" ;;
        esac
        check_decision "$values,$coefficients" "$decision"
        if [[ $model_size != 0 ]]; then
            dd if=table.raw of=model.raw bs=8 skip=10 count="$model_size" 2>/dev/null
            truncate -s 4096 model.raw
            run transform model --запись
            reference_page "[$coefficients,$values]" | cmp - model.raw
            echo "Модель $rule $observed $coefficients"
        fi
    done
done <<'RULES'
zero 0 0 0 0
one 1 1 1 1
a 0 0 1 1
b 0 1 0 1
not_a 1 1 0 0
not_b 1 0 1 0
different 0 1 1 0
same 1 0 0 1
missing_00 2 1 1 2
missing_01 0 2 1 2
missing_10 0 1 2 2
empty 2 2 2 2
RULES

# Два мира совпадают до последнего ответа. Запрашиваемую пару выбирает граф.
for world in 0000 0001; do
    reference_page '[2,2,2,2]' > history.raw
    for step in 0 1 2 3 4; do
        cp history.raw table.raw
        run transform table --запись
        run decide table --запись
        request=$(od -An -tu1 -j120 -N1 table.raw | tr -d '[:space:]')
        size=$(od -An -tu1 -j112 -N1 table.raw | tr -d '[:space:]')
        [[ $request == "$step" ]] || exit 1
        if [[ $request == 4 ]]; then
            case "$world" in
                0000) [[ $size == 3 ]] || exit 1 ;;
                0001) [[ $size == 4 ]] || exit 1 ;;
            esac
            echo "Запросы $world $size"
            break
        fi
        [[ $size == 0 ]] || exit 1
        answer=${world:request:1}
        printf '%b' "\\0$answer" | dd of=history.raw bs=1 seek=$((8*request)) conv=notrunc 2>/dev/null
    done
done
