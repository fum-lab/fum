#!/bin/bash
set -euo pipefail
export LC_ALL=C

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

case "${1:-}" in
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
    [[ $# == 3 && -x $2 ]] || exit 2
    gen=$2
    work=$3
    d=Приложения/FUMA/Привязки/Foundation/Выпуск-Linux
    b=Приложения/FUMA/Привязки/Библиотеки
    src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
    sim=Приложения/FUMA/Симуляторы
    mkdir "$work"
    printf '{}\n' > "$work/пусто.json"
    "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$work/пусто.json" > "$work/Проба.swift"
    "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$d/отказы-типизации.json" > "$work/Кандидат.swift"
    jq -es 'if (map(length)|add)==(add|length) then add else error("Повтор причины отказа") end' \
        "$d/отказы-типизации.json" "$d/отказы-сборки.json" > "$work/итог.json"
    "$gen" --регистрации-выпуска-sdk "$b" Foundation "$d/импорты.json" "$work/итог.json" > "$work/Foundation.swift"
    COPYFILE_DISABLE=1 tar -cf - -C "$(cd "$work" && pwd -P)" Проба.swift Кандидат.swift Foundation.swift \
        -C "$PWD/$src" КаталогAPI.swift ПотокНативныхВызовов.swift \
        -C "$PWD/$sim" main.swift ПривязкиAPI.swift init.S гость.sh \
        -C "$PWD/$d" проверка.jsonl ожидание.jsonl ожидание-Linux.diff проверить.sh
    exit
fi

[[ $# == 2 && -x $2 && $(uname -s) == Linux && $(uname -m) == aarch64 ]] || exit 2
swiftc=$2
common=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
runner=(-module-name fum "$PWD"/{КаталогAPI,ПотокНативныхВызовов,ПривязкиAPI,main}.swift)
case "$1" in
    --диагностика|--диагностика-объекта)
        mode=(-typecheck)
        if [[ $1 == --диагностика-объекта ]]; then
            mkdir диагностика-объекта
            cp Кандидат.swift диагностика-объекта/Проба.swift
            cd диагностика-объекта
            mode=(-static-executable -emit-object -o Проба.o)
        fi
        rc=0
        diagnostics=$("$swiftc" "${common[@]}" "${mode[@]}" -diagnostic-style llvm -no-color-diagnostics \
            Проба.swift "${runner[@]}" 2>&1) || rc=$?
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
