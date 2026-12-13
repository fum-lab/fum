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
        ../journal "$producer" wait > "$producer.address" &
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
    ../journal > after
    printf 'A\nB\n' | cmp - <(sort after)
    cp after prefix
    if ../journal C stop; then exit 1; else [[ $? == 8 ]]; fi
    ../journal | cmp - prefix
    [[ $(../journal D) == 3 ]]
    ../journal > resumed
    { cat prefix; echo D; } | cmp - resumed
    : > 4.entry
    if ../journal E; then exit 1; else [[ $? == 4 ]]; fi
    [[ ! -s 4.entry && ! -e 5.entry ]]
    cd ..
done
echo 'FUMA: две очередности, остановка до публикации и холодное продолжение'
