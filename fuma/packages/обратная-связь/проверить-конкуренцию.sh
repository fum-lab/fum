#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
arm="$here/../../../Приложения/FUMA/Симуляторы/ARM64"
out=$1
[[ $out == /* ]]
mkdir "$out"
node "$arm/выпустить-граф-json-a64.mjs" "$here/продолжить-журнал.json" --журнал-unix > "$out/graph.c"
clang -std=gnu11 -O2 -Wall -Wextra -Werror -I "$arm" -I "$here" "$out/graph.c" -o "$out/journal"
cd "$out"
for first in A B; do
    mkdir "$first"
    cd "$first"
    for producer in A B; do
        printf '%s\n' "$producer" > "$producer.expected"
        ../journal "$producer" wait > "$producer.address" 2> "$producer.events" &
        if [[ $producer == "$first" ]]; then winner=$!; else loser=$!; fi
    done
    for ((i=0;i<200;i++)); do
        [[ -e A.ready && -e B.ready ]] && break
        sleep 0.01
    done
    [[ -e A.ready && -e B.ready ]]
    ../journal > before
    [[ ! -s before ]]
    touch "$first.go"
    wait "$winner"
    ../journal | cmp - "$first.expected"
    touch A.go B.go
    wait "$loser"
    [[ $(cat "$first.address") == 1 ]]
    jq -es 'map([.[0],.[1],.[2],.[6]])==[[1,1,1,2],[1,1,2,3]]' "$first.events"
    other=A
    if [[ $first == A ]]; then other=B; fi
    jq -es 'map([.[0],.[1],.[2],.[6]])==[[1,1,1,1],[2,2,1,2],[2,2,2,3]] and
        .[0][3]==.[0][4] and .[0][3]>0 and all(.[]; .[5]>=0)' "$other.events"
    ../journal > after
    printf 'A\nB\n' | cmp - <(sort after)
    cp after prefix
    if ../journal C stop; then exit 1; else [[ $? == 8 ]]; fi
    ../journal | cmp - prefix
    [[ $(../journal D) == 3 ]]
    ../journal > resumed
    { cat prefix; echo D; } | cmp - resumed
    if ../journal E sync-error > receipt 2> failure; then exit 1; else [[ $? == 7 ]]; fi
    [[ ! -s receipt && -f 4.entry && ! -e 5.entry ]]
    jq -es 'length==2 and .[1][2]==2 and .[1][3]>0 and .[1][6]==0' failure
    : > 5.entry
    if ../journal E; then exit 1; else [[ $? == 4 ]]; fi
    [[ ! -s 5.entry && ! -e 6.entry ]]
    cd ..
done
echo 'FUMA: две очередности, остановка до публикации и холодное продолжение'
