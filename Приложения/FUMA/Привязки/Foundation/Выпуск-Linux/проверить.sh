#!/bin/bash
set -euo pipefail
export LC_ALL=C
sendable="does not conform to the 'Sendable' protocol|conformance of .+ to 'Sendable' is unavailable|^converting non-Sendable function value to .+ may introduce data races$"

ключиКаталога() {
    awk -F '"' '/^        добавить(Изменение|Ожидание)?\("Foundation[.]/{ print $2 }' "$1" | sort
}

запросыКаталога() {
    local count
    count=$(printf '%s\n' "$1" | wc -l)
    jq -cn --argjson count "$count" 'range(0;$count;32) |
        {id:tostring,"операция":"каталог-функций","аргументы":{"префикс":"Foundation.","начало":tostring}}'
}

сверитьКаталог() {
    local count
    count=$(printf '%s\n' "$1" | wc -l)
    jq -er --argjson count "$count" '."результат" | fromjson |
        if ."всего"!=$count then error("Состав каталога Foundation Linux")
        else ."функции"[]."операция" end' |
        sort | cmp - <(printf '%s\n' "$1")
    printf 'Каталог Foundation Linux: %d ключей совпали\n' "$count"
}

отборДополнений() {
    jq -e --slurpfile report "$1" --arg sendable "$sendable" '
        ($report[0]."дополнения") as $keys |
        if ($report|length)!=1 or ($keys|length)==0 or ((keys-$keys)|length)>0 then
            error("Диагностика вне кандидатов Foundation Linux")
        else
            {"ключи":(($keys + ($report[0]."несовместимыеПолучатели" // []) +
                       ($report[0]."недоступнаяЗапись" // []) + ($report[0]."невозможныеДополнения" // []))|sort),
             "главныйАктор":([to_entries[] |
                select((.value|length)>0 and all(.value[];test($sendable))) | .key] | sort)}
        end
    ' "$2"
}

отборИзоляции() {
    jq -e --arg sendable "$sendable" '
        [to_entries[] | select((.value|length)>0 and all(.value[]; test($sendable))) | .key] | sort
    ' "$1"
}

пробаКодировок() {
    printf 'import Foundation\nimport CoreFoundation\n'
    jq -er --arg reason "cannot convert value of type '@Sendable () -> String.Encoding' to type '@Sendable () -> UInt' in coercion" '
        [to_entries[] | select(.value == [$reason]) |
            .key | capture("^Foundation\\.(?<name>NS[A-Za-z0-9]+StringEncoding)\\(\\) get$") | .name] |
        sort[] | "print(Foundation." + . + ".rawValue)"
    ' "$1"
    printf '%s\n' 'print(CoreFoundation.kCFStringEncodingASCII)' 'print(CFStringBuiltInEncodings.ASCII.rawValue)'
}

переименованияКодировок() {
    jq -nReS --arg pattern "^Проба\\.swift:[0-9]+:[0-9]+: error: '(?<name>NS[A-Za-z0-9]+StringEncoding)' has been renamed to '(?<property>String\\.Encoding\\.[A-Za-z][A-Za-z0-9_]*)'\$" \
        --arg core "error: module 'CoreFoundation' has no member named 'kCFStringEncodingASCII'" '
        [inputs | select(contains(": error: "))] as $errors |
        [$errors[] | capture($pattern) | {key:("Foundation."+.name+"() get"), value:.property}] as $properties |
        if ($properties|length)==0 or ($properties|length)!=($properties|unique_by(.key)|length) or
           ($errors|length)!=($properties|length)+1 or ([$errors[]|select(endswith($core))]|length)!=1 then
            error("Неизвестная диагностика кандидатов кодировок Foundation")
        else
            ($properties + [{key:"Foundation.kCFStringEncodingASCII() get",value:"CFStringBuiltInEncodings.ASCII"}]) | from_entries
        end
    ' "$1"
}

доступЗаписи() {
    jq -eS '
        .ABIRoot as $root |
        ["Foundation","FoundationEssentials","FoundationInternationalization","FoundationNetworking","FoundationXML"] as $modules |
        if $root.kind != "Root" or $root.json_format_version != 8 or
           ([$modules[] as $name | select(any($root.children[]; .moduleName == $name)) | $name] != $modules) then
            error("Нужен полный снимок swift-api-digester для Foundation Linux")
        else
            [$root | recurse(.children[]?) | select((.usr | type == "string" and startswith("s:")) and
                (.moduleName as $name | $modules | index($name) != null))] as $decls |
            {"схема":"fum.foundation-доступ-записи-linux.1","цель":"aarch64-unknown-linux-gnu",
             "компилятор":"Swift version 6.2.4 (swift-6.2.4-RELEASE)",
             "закрытыеСеттеры":([$decls[] | select(.kind == "Var")] |
                 group_by(.usr) | map(select(
                     any(.[]; (.declAttributes // []) | index("SetterAccess") != null) and
                     all(.[]; ([.accessors[]?.accessorKind] | index("get") != null and index("set") == null))) | .[0].usr)),
             "пустыеПеречисления":([$decls[] | select(.declKind == "Enum")] | group_by(.usr) |
                 map(select(all(.[]; (((.declAttributes // [])|index("Frozen")) != null) and
                     all(.children[]?; .declKind != "EnumElement"))) | .[0].usr))}
        end
    ' "$1"
}

свестиОтказы() {
    jq -es 'if (map(length)|add)==(add|length) then add else error("Повтор причины отказа") end' "$@"
}

case "${1:-}" in
    --доступ-записи)
        [[ $# == 3 && $2 == /* && -x $2 && ! -e $3 && ! -L $3 &&
            $(uname -s) == Linux && $(uname -m) == aarch64 ]] || exit 2
        [[ $("$2" --version) == $'Swift version 6.2.4 (swift-6.2.4-RELEASE)\nTarget: aarch64-unknown-linux-gnu' ]] || exit 2
        "${2%/*}/swift-api-digester" -target aarch64-unknown-linux-gnu -dump-sdk -abort-on-module-fail \
            -module Foundation -module FoundationEssentials -module FoundationInternationalization \
            -module FoundationNetworking -module FoundationXML -o "$3"
        доступЗаписи "$3"
        exit
        ;;
    --отбор-дополнений)
        [[ $# == 3 && -f $2 && -f $3 ]] || exit 2
        отборДополнений "$2" "$3"
        exit
        ;;
    --отбор-изоляции)
        [[ $# == 2 && -f $2 ]] || exit 2
        отборИзоляции "$2"
        exit
        ;;
    --проба-кодировок|--переименования-кодировок)
        [[ $# == 2 && -f $2 ]] || exit 2
        if [[ $1 == --проба-кодировок ]]; then пробаКодировок "$2"
        else переименованияКодировок "$2"
        fi
        exit
        ;;
    --запросы-каталога|--сверить-каталог)
        [[ $# == 2 && -f $2 ]] || exit 2
        keys=$(ключиКаталога "$2")
        [[ -n $keys ]] || exit 1
        if [[ $1 == --запросы-каталога ]]; then запросыКаталога "$keys"
        else сверитьКаталог "$keys"
        fi
        exit
        ;;
esac

if [[ ${1:-} == --исходники ]]; then
    [[ ( $# == 3 || ( $# == 5 && $4 == --дополнения ) ) && -x $2 ]] || exit 2
    gen=$2
    work=$3
    d=Приложения/FUMA/Привязки/Foundation/Выпуск-Linux
    additions=()
    adjustments=()
    fixtures="$PWD/$d"
    if [[ $# == 5 ]]; then
        (
            cd "$5"
            pins="$fixtures/Дополнения/графы.sha256"
            printf '%s\n' *.symbols.json | cmp - <(awk '{print $2}' "$pins")
            shasum -a 256 -c "$pins"
            cmp доступ-записи.json "$fixtures/Дополнения/доступ-записи.json"
        ) >&2
        additions=(--дополнения-linux "$5" "$work/отбор.json")
    fi
    b=Приложения/FUMA/Привязки/Библиотеки
    src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
    sim=Приложения/FUMA/Симуляторы
    mkdir "$work"
    printf '{}\n' > "$work/пусто.json"
    jq -e --argjson argc "$#" '
        if type == "object" and keys == ["восстановить","проверить"] and all(.[];type=="array" and all(.[];type=="string"))
        then .["проверить"] + (if $argc == 5 then .["восстановить"] else [] end)
        else error("Неверный профиль вызовов Foundation Linux") end
    ' "$d/вызовы.json" > "$work/вызовы.json"
    adjustments=(--вызовы-linux "$work/вызовы.json")
    "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$work/пусто.json" > "$work/Проба.swift"
    "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$d/отказы-типизации.json" > "$work/Кандидат.swift"
    свестиОтказы "$d/отказы-типизации.json" "$d/отказы-сборки.json" > "$work/итог.json"
    exclusions="$work/итог.json"
    probe=()
    if [[ $# == 5 ]]; then
        extra="$d/Дополнения"
        # В совмещённом выпуске отказы с пустым результатом определяет генератор из графов.
        exclusions="$work/отказы-общего-выпуска.json"
        adjustments+=(--главный-актор-linux "$d/главный-актор.json" --коды-кодировок-linux "$d/коды-кодировок.json"
            --локали-linux "$d/локали.json")
        jq -e --slurpfile actor "$d/главный-актор.json" --slurpfile encodings "$d/коды-кодировок.json" \
            --slurpfile locales "$d/локали.json" --slurpfile calls "$d/вызовы.json" '
            ($actor[0] + ($encodings[0]|keys) + ($locales[0]|keys) + $calls[0]["восстановить"]) as $restored |
            if ($restored - keys | length)>0 then error("Восстановленный ключ без отказа типизации")
            else delpaths($restored|map([.])) end
        ' "$d/отказы-типизации.json" > "$exclusions"
        отборДополнений "$extra/сверка.json" "$work/пусто.json" | jq -e '."ключи"' > "$work/ключи-без-изоляции.json"
        отборДополнений "$extra/сверка.json" "$extra/диагностика-без-изоляции.json" > "$work/отбор.json"
        "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$exclusions" \
            --дополнения-linux "$5" "$work/ключи-без-изоляции.json" "${adjustments[@]}" > "$work/Проба-без-изоляции.swift"
        "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$exclusions" "${additions[@]}" \
            "${adjustments[@]}" > "$work/Проба-дополнения.swift"
        свестиОтказы "$exclusions" "$extra/отказы-типизации.json" > "$work/отказы-кандидата.json"
        "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$work/отказы-кандидата.json" "${additions[@]}" \
            "${adjustments[@]}" > "$work/Кандидат-дополнения.swift"
        свестиОтказы "$work/отказы-кандидата.json" "$extra/отказы-объекта.json" > "$work/все-отказы.json"
        exclusions="$work/все-отказы.json"
        probe=(Проба-без-изоляции.swift Проба-дополнения.swift Кандидат-дополнения.swift)
    fi
    "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$exclusions" \
        ${additions[@]+"${additions[@]}"} ${adjustments[@]+"${adjustments[@]}"} \
        --календари-linux "$d/календари.json" > "$work/Foundation.swift"
    work=$(cd "$work" && pwd -P)
    if [[ $# == 5 ]]; then
        for file in проверка.jsonl ожидание.jsonl; do
            cat "$d/$file" "$d/Дополнения/$file" > "$work/$file"
        done
        fixtures="$work"
    fi
    COPYFILE_DISABLE=1 tar -cf - -C "$work" Проба.swift Кандидат.swift Foundation.swift ${probe[@]+"${probe[@]}"} \
        -C "$PWD/$src" КаталогAPI.swift ПотокНативныхВызовов.swift \
        -C "$PWD/$sim" main.swift ПривязкиAPI.swift init.S гость.sh \
        -C "$fixtures" проверка.jsonl ожидание.jsonl \
        -C "$PWD/$d" ожидание-Linux.diff проверить.sh
    exit
fi

[[ $# == 2 && -x $2 && $(uname -s) == Linux && $(uname -m) == aarch64 ]] || exit 2
swiftc=$2
common=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
runner=(-module-name fum "$PWD"/{КаталогAPI,ПотокНативныхВызовов,ПривязкиAPI,main}.swift)
case "$1" in
    --диагностика|--диагностика-объекта|--диагностика-без-изоляции|--диагностика-дополнений|--диагностика-объекта-дополнений)
        mode=(-typecheck)
        source=Проба.swift
        case "$1" in
            --диагностика-объекта)
                source=Кандидат.swift
                mode=(-static-executable -emit-object -o Проба.o)
                ;;
            --диагностика-без-изоляции) source=Проба-без-изоляции.swift ;;
            --диагностика-дополнений) source=Проба-дополнения.swift ;;
            --диагностика-объекта-дополнений)
                source=Кандидат-дополнения.swift
                mode=(-emit-object -o Проба.o)
                ;;
        esac
        if [[ $source != Проба.swift ]]; then
            scratch=${1#--}
            test -s "$source"
            mkdir "$scratch"
            cp "$source" "$scratch/Проба.swift"
            cd "$scratch"
        fi
        rc=0
        diagnostics=$("$swiftc" "${common[@]}" "${mode[@]}" -diagnostic-style llvm -no-color-diagnostics \
            Проба.swift "${runner[@]}" 2>&1) || rc=$?
        if [[ ( $1 == --диагностика-дополнений || $1 == --диагностика-объекта-дополнений ) && $rc == 0 && -z $diagnostics ]]; then
            exit 0
        fi
        if [[ $rc != 1 || -z $diagnostics ]]; then
            printf '%s\n' "$diagnostics" >&2
            exit 1
        fi
        printf '%s\n' "$diagnostics"
        exit
        ;;
    --исполнить) ;;
    *) exit 2 ;;
esac
"$swiftc" "${common[@]}" -typecheck Foundation.swift "${runner[@]}"
собрать() {
    local executable=$1 object=$2
    shift 2
    "$swiftc" "${common[@]}" -emit-object "$@" -o "$object"
    "$swiftc" "$object" -o "$executable"
}
собрать fum fum.o Foundation.swift "${runner[@]}"
keys=$(ключиКаталога Foundation.swift)
[[ -n $keys ]]
запросыКаталога "$keys" |
    ./fum --поток-нативных-вызовов |
    сверитьКаталог "$keys"

expected=$(patch --silent --fuzz=0 --output=- ожидание.jsonl < ожидание-Linux.diff)
./fum --поток-нативных-вызовов < проверка.jsonl | jq -cS 'del(."процесс")' | cmp <(printf '%s\n' "$expected") -
./fum --перевести-вызовы-в-swift < проверка.jsonl > перевод.swift
grep -qx 'import FoundationNetworking' перевод.swift
grep -qx 'import FoundationXML' перевод.swift
собрать перевод перевод.o -module-name translated перевод.swift
./перевод < проверка.jsonl | jq -cS 'del(."процесс")' | cmp <(printf '%s\n' "$expected") -
printf 'Ответов у каждого исполнителя: %d\n' "$(wc -l < проверка.jsonl)"
sha256sum Проба.swift Foundation.swift проверка.jsonl ожидание.jsonl ожидание-Linux.diff перевод.swift
printf '%s\n' "$expected" | sha256sum
