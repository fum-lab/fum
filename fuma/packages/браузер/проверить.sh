#!/bin/bash
set -euo pipefail
probe=${1:?Нужен FUMStructuringOperatorMemoryProbe}
graph="$(dirname "$0")/ответ.fuma"
run() {
    printf '%s' "$1" | "$probe" исполнить --определение "$graph" --вход текст |
        jq -ce '."результат"."значение"|fromjson'
}
check() {
    local actual
    actual=$(run "$1")
    [[ "$actual" == "$2" ]] || { echo "$actual != $2" >&2; exit 1; }
}
check '[[3,8],[3,7],200,1,0,["old"]]' '[0,[]]'
check '[[3,8],[2,8],200,1,0,["other"]]' '[0,[]]'
check '[[3,8],[3,8],200,0,99,["off"]]' '[1,[]]'
check '[[3,8],[3,8],200,1,1,["a","б"]]' '[1,[3,8,200,1,"б"]]'
check '[[3,8],[3,8],200,1,2,["a","б"]]' '[1,[]]'
check '[[3,8],[3,8],302,1,0,["hidden"]]' '[2,[]]'
check '[[3,8],[3,8],404,1,0,["hidden"]]' '[3,[]]'
check '[[3,8],[3,8],304,1,0,[]]' '[3,[]]'
echo 'Сеть FUMA 8/8'
