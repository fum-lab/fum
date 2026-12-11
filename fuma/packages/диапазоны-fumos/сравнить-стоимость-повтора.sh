#!/bin/bash
set -euo pipefail
umask 077
export LC_ALL=C

[[ $# == 2 && $1 == /* && $2 == /* && -x $1 && -x $2 ]]
history=$1
probe=$2
package=$(cd "$(dirname "$0")" && pwd -P)
root=$(git -C "$package" rev-parse --show-toplevel)
scratch=$(cd "$(mktemp -d)" && pwd -P)
printf 'Измерения и входы: %s\n' "$scratch" >&2
plan="$root/fuma/packages/история-версий/переход.json"
definition=fuma/packages/диапазоны-fumos/определение.json
commits=(e9f05b297f3df199cf60263abfed5f2cbd128f49 4a0b79a5c4f8ab7295b0887d3d24dcb9bac65205)
TIMEFORMAT='%R'

measure() {
    local label=$1
    shift
    if ! { time "$@"; } 2>"$scratch/$label.time"; then
        cat "$scratch/$label.time" >&2
        return 1
    fi
    tail -1 "$scratch/$label.time"
}

prepare_cases() {
    local revision
    for revision in 0 1; do
        git -C "$root" show "${commits[$revision]}:$definition" > "$scratch/graph-$revision.json"
    done
    jq -cn '
      def pair: [(./4294967296|floor),(. % 4294967296)];
      [range(0;12) as $i |
        (if $i%2==0 then 4294967290 else 8589934592+19*$i end) as $a |
        ($a+3+$i) as $b | ($b+5) as $c | ($c+2) as $d |
        ($d+($i%3)-1) as $limit |
        {"вход":{"начало":($a|pair),"aarch64":[0,3+$i],"rv64":[0,5],"данные":[0,2],
                 "верхняя-граница":($limit|pair)},
         "принят":{"статус":"принят","диапазоны":{
           "aarch64":{"начало":($a|pair),"конец":($b|pair)},
           "rv64":{"начало":($b|pair),"конец":($c|pair)},
           "данные":{"начало":($c|pair),"конец":($d|pair)}}},
         "отказ":($limit<$d)}]
    ' > "$scratch/случаи.json"
    for index in {0..11}; do
        jq -ce --argjson i "$index" '.[$i]."вход"' "$scratch/случаи.json" > "$scratch/input-$index.json"
        jq -ceS --argjson i "$index" '.[$i]."принят"' "$scratch/случаи.json" > "$scratch/expected-0-$index.json"
        jq -ceS --argjson i "$index" '.[$i] | if ."отказ" then {"статус":"отказ","диапазоны":null} else ."принят" end' \
            "$scratch/случаи.json" > "$scratch/expected-1-$index.json"
    done
}

direct() {
    "$probe" исполнить --определение "$1" --вход текст < "$2" | jq -ceS .
}

verify_result() {
    jq -ceS '."результат"."значение"|fromjson' "$1" | cmp "$2" -
}

prepare_history() {
    local archive=$1 revision index
    mkdir "$archive" "$archive/refs"
    "$history" --история-вызовов начать "$archive" "$plan" >/dev/null
    for revision in 0 1; do
        "$history" --история-вызовов сохранить "$archive" "$scratch/graph-$revision.json" >/dev/null
        for index in {0..11}; do
            "$history" --история-вызовов вызвать "$archive" "$scratch/input-$index.json" \
                > "$archive/refs/$revision-$index.json"
        done
    done
}

prepare_files() {
    local files=$1 revision index
    mkdir "$files"
    cp "$scratch"/{graph-?,input-*}.json "$files/"
    for revision in 0 1; do
        for index in {0..11}; do
            direct "$files/graph-$revision.json" "$files/input-$index.json" > "$files/observation-$revision-$index.json"
        done
    done
}

replay_history() {
    local archive=$1 revision index
    for revision in 0 1; do
        for index in {0..11}; do
            "$history" --история-вызовов повторить "$archive" "$archive/refs/$revision-$index.json" > "$scratch/current.json"
            verify_result "$scratch/current.json" "$scratch/expected-$revision-$index.json"
        done
    done
}

replay_files() {
    local files=$1 revision index
    for revision in 0 1; do
        for index in {0..11}; do
            direct "$files/graph-$revision.json" "$files/input-$index.json" > "$scratch/current.json"
            cmp "$scratch/current.json" "$files/observation-$revision-$index.json"
            verify_result "$scratch/current.json" "$scratch/expected-$revision-$index.json"
        done
    done
}

size() { find "$1" -type f -exec wc -c {} \; | awk '{sum += $1} END {print sum}'; }

common=$(measure common prepare_cases)
printf 'общаяПодготовкаСек\t%s\n' "$common"
printf 'повтор\tспособ\tзаписьСек\tповторСПроверкойСек\tбайты\n'
for run in {1..5}; do
    if ((run % 2)); then methods=(history files); else methods=(files history); fi
    for method in "${methods[@]}"; do
        directory="$scratch/$run-$method"
        write=$(measure "$run-$method-write" "prepare_$method" "$directory")
        replay=$(measure "$run-$method-replay" "replay_$method" "$directory")
        printf '%s\t%s\t%s\t%s\t%s\n' "$run" "$method" "$write" "$replay" "$(size "$directory")"
    done
done
