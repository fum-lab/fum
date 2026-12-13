#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
arm="$here/../../../Приложения/FUMA/Симуляторы/ARM64"
out=$1
[[ $out == /* ]] || exit 1
mkdir "$out"
node "$arm/выпустить-граф-json-a64.mjs" "$here/продолжить-журнал.json" --журнал-unix > "$out/graph.c"
clang -std=gnu11 -O2 -Wall -Wextra -Werror -I "$arm" -I "$here" "$out/graph.c" -o "$out/journal"
cd "$out"
await_pair() {
    for ((i=0;i<200;i++)); do
        [[ -e A.ready && -e B.ready ]] && return 0
        sleep 0.01
    done
    exit 1
}
for first in A B; do
    mkdir "$first"
    cd "$first"
    for producer in A B; do
        printf '%s\n' "$producer" > "$producer.expected"
        ../journal "$producer" wait > "$producer.address" 2> "$producer.events" &
        if [[ $producer == "$first" ]]; then winner=$!; else loser=$!; fi
    done
    await_pair
    ../journal > before
    [[ ! -s before ]] || exit 1
    touch "$first.go"
    wait "$winner"
    ../journal | cmp - "$first.expected"
    touch A.go B.go
    wait "$loser"
    [[ $(cat "$first.address") == 1 ]] || exit 1
    jq -es 'map([.[0],.[1],.[2],.[6]])==[[1,1,1,2],[1,1,2,3]]' "$first.events"
    other=A
    if [[ $first == A ]]; then other=B; fi
    jq -es 'map([.[0],.[1],.[2],.[6]])==[[1,1,1,1],[2,2,1,2],[2,2,2,3]] and
        .[0][3]==.[0][4] and .[0][3]>0 and all(.[]; .[5]>=0)' "$other.events"
    ../journal > after
    printf 'A\nB\n' | cmp - <(sort after)
    cp after prefix
    if ../journal C stop; then exit 1; else [[ $? == 8 ]] || exit 1; fi
    ../journal | cmp - prefix
    [[ $(../journal D) == 3 ]] || exit 1
    ../journal > resumed
    { cat prefix; echo D; } | cmp - resumed
    if ../journal E sync-error 42 > receipt 2> failure; then exit 1; else [[ $? == 7 ]] || exit 1; fi
    [[ ! -s receipt && -f 4.entry && ! -e 5.entry ]] || exit 1
    jq -es 'length==2 and .[1][2]==2 and .[1][3]>0 and .[1][6]==0' failure
    [[ $(../journal E append 42 2> replay) == 4 && ! -e 5.entry ]] || exit 1
    jq -es 'length==1 and .[0][0:4]==[4,0,2,0]' replay
    if ../journal F append 42 > receipt; then exit 1; else [[ $? == 9 ]] || exit 1; fi
    [[ ! -s receipt && ! -e 5.entry ]] || exit 1
    [[ $(../journal E append 43 2> fresh) == 5 ]] || exit 1
    [[ $(../journal E append 42 2> replay) == 4 && ! -e 6.entry ]] || exit 1
    if ../journal G lost 44 > receipt 2> lost; then exit 1; else [[ $? == 8 ]] || exit 1; fi
    [[ ! -s receipt && $(../journal G append 44 2> replay) == 6 && ! -e 7.entry ]] || exit 1
    { cat resumed; printf 'E\nE\nG\n'; } | cmp - <(../journal)
    cp 4.entry 7.entry
    if ../journal E append 42; then exit 1; else [[ $? == 9 ]] || exit 1; fi
    [[ ! -e 8.entry ]] || exit 1
    : > 8.entry
    if ../journal E; then exit 1; else [[ $? == 4 ]] || exit 1; fi
    [[ ! -s 8.entry && ! -e 9.entry ]] || exit 1
    cd ..
done
mkdir same
cd same
for actor in A B; do
    ../journal K "wait-$actor" 9223372036854775807 > "$actor.address" 2> "$actor.events" &
    if [[ $actor == A ]]; then left=$!; else right=$!; fi
done
await_pair
touch A.go B.go
wait "$left"
wait "$right"
[[ $(cat A.address) == 1 && $(cat B.address) == 1 && ! -e 2.entry ]] || exit 1
../journal | cmp - <(echo K)
jq -es 'map(.[6])|sort==[1,2,3,3]' A.events B.events
echo 'FUMA: две очередности, остановка до публикации и холодное продолжение'
