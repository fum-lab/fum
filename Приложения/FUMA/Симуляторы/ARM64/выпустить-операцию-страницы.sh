#!/bin/bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd -P)
package="$root/fuma/packages/обратная-связь"
source_graph="$package/операция-страницы.fuma"
table="$root/fuma/packages/три-исполнителя/переводчик.json"
probe=$1
generate() {
    # Замена проверяемого сложения одной инструкцией допустима только
    # для разобранной формы с точными границами Int64 и UInt32.
    local digest
    digest=$(shasum -a 256 < "$1") || return 1
    [[ ${digest%% *} == 8d55a3f9b7088779c2abe07560674ea039ed3000d2aa4b4c81e75c033837dba4 ]] || return 3
    {
        printf '['
        cat "$1"
        printf ','
        jq -ce '[."шаги"[0]."аргументы"."граф"."переменные"[] | select(."имя"=="бинарнаяАрифметика") | ."значение"] | select(length==1) | .[0]' "$table"
        printf ']'
    } | "$probe" исполнить --определение "$package/выпустить-операцию-страницы.fuma" --вход текст |
        jq -er '."результат"."значение" | fromjson | select(type=="string" and length>0)'
}
if [[ $# == 2 ]]; then
    cp "$source_graph" "$2/source.fuma"
    generate "$2/source.fuma" > "$2/operation.s"
    grep -Fxq '    add x9, \word, x15' "$2/operation.s"
    grep -Fxq '    eor \word, \word, x15' "$2/operation.s"
    for mutation in 's/побитовое-исключающее-или/побитовое-или/' 's/4294967295/4294967296/' 's/9223372036854775807/9223372036854775806/g'; do
        sed "$mutation" "$source_graph" > "$2/mutant.fuma"
        rc=0
        generate "$2/mutant.fuma" > "$2/mutant.s" || rc=$?
        [[ $rc == 3 && ! -s $2/mutant.s ]] || exit 1
    done
else
    exit 2
fi
