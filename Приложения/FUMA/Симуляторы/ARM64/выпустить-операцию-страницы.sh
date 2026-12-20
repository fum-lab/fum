#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
package="$root/fuma/packages/обратная-связь"
source_graph="$package/операция-страницы.fuma"
table="$root/fuma/packages/три-исполнителя/переводчик.json"
probe=$1
generator="$package/выпустить-операцию-страницы.fuma"
generate() {
    local input interpreted compiled
    input=$(
        printf '['
        cat "$1" || exit 1
        printf ','
        cat "$out/table.json" || exit 1
        printf ']'
    ) || return 1
    interpreted=$(printf %s "$input" | "$probe" исполнить --определение "$generator" --вход текст |
        jq -er '."результат"."значение" | strings') || return 1
    compiled=$(printf %s "$input" | jq -Rs '[.]' | "$out/compiler/граф" |
        jq -er 'select(length==1) | .[0] | strings') || return 1
    [[ $interpreted == "$compiled" ]] || return 1
    [[ $interpreted != '""' ]] || return 3
    printf %s "$interpreted" | jq -er 'strings | select(length>0)' || return 1
}
if [[ $# == 2 ]]; then
    out=$2
    jq -ce '[."шаги"[0]."аргументы"."граф"."переменные"[] | select(."имя"=="бинарнаяАрифметика") | ."значение"] | select(length==1) | .[0]' "$table" > "$out/table.json"
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "${probe%/*}" "$out/compiler" "$generator"
    cp "$source_graph" "$2/source.fuma"
    generate "$2/source.fuma" > "$2/operation.s"
    grep -Fxq '    add x9, \word, x15' "$2/operation.s"
    grep -Fxq '    eor \word, \word, x15' "$2/operation.s"
    # Меняем пробелы, переносы строк и порядок полей без округления Int64.
    /usr/bin/perl -MJSON::PP -0777 -ne 'print JSON::PP->new->canonical->utf8->encode(decode_json($_)),"\n"' \
        "$2/source.fuma" > "$2/formatted.fuma"
    generate "$2/formatted.fuma" > "$2/formatted.s"
    cmp "$2/operation.s" "$2/formatted.s"
    for mutation in 's/побитовое-исключающее-или/побитовое-или/' 's/4294967295/4294967296/' \
        's/9223372036854775807/9223372036854775806/g' 's/-9223372036854775808/-9223372036854775807/' \
        's/"код"\],1/"код"],2/' 's/"вход"\],2/"вход"],1/' 's/"версия":1/"версия":2/' \
        's/"результат":/"лишнее":0,"результат":/' 's/"побитовое-исключающее-или"/null/' \
        's/"шаги":/"пропущено":/'; do
        sed "$mutation" "$2/formatted.fuma" > "$2/mutant.fuma"
        if cmp -s "$2/formatted.fuma" "$2/mutant.fuma"; then exit 1; fi
        rc=0
        generate "$2/mutant.fuma" > "$2/mutant.s" || rc=$?
        [[ $rc == 3 && ! -s $2/mutant.s ]] || exit 1
    done
else
    exit 2
fi
