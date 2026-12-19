#!/bin/bash
set -euo pipefail
[[ $# == 2 && -x $1 && -d $2 ]] || exit 2
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
source "$here/сверить-шаг.sh.inc"
journal="$here/../обратная-связь/продолжить-журнал.json"
watch="$here/наблюдать-выбор.fuma"
check="$here/три-истории.fuma"
for graph in "$journal" "$watch" "$check"; do
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$(dirname "$1")" "$2/${graph##*/}" "$graph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
done
run() {
    local graph=$1
    step "$2" "$3" "$4/${graph##*/}/граф"
}
while IFS=$'\t' read -r entry expected; do
    [[ $(run "$watch" "$entry" "$@") == "$expected" ]] || exit 1
done < "$here/наблюдать-выбор.tsv"
for state in 0 -3; do
    for target in 1 19 4096; do
        values=
        for mask in 0 1 2 4 3 5 6 7; do
            input=false; ready=true; address=0
            if ((mask & 1)); then input=true; fi
            if ((mask & 2)); then ready=false; fi
            if ((mask & 4)); then address=$target; fi
            entry=$(printf '{"состояние":%s,"ввод":%s,"результат":%s,"адрес":%s}' "$state" "$input" "$ready" "$address")
            reply=$(run "$journal" "$entry" "$@")
            values="${values:+$values,}$reply"
        done
        raw="[$values]"
        bits=$(run "$watch" "$raw" "$@")
        result=$(run "$check" "$bits" "$@")
        echo "$state $target $raw $bits $result"
        if ((state == 0)); then
            [[ $raw == "[-2,0,-1,-2,-2,0,-1,$target]" && $bits == '[0,0,0,0,0,0,0,1]' && $result == '[0,0,0,0,1,1]' ]] || exit 1
        else
            [[ $raw == '[-2,-2,-3,-2,-2,-2,-3,-2]' && $bits == '[0,0,0,0,0,0,0,0]' && $result == '[0,0,0,0,0,1]' ]] || exit 1
        fi
    done
done
