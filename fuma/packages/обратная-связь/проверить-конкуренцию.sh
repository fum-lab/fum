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
    ../journal --pack > first.pack
    touch A.go B.go
    wait "$loser"
    [[ $(cat "$first.address") == 1 ]] || exit 1
    jq -es 'map([.[0],.[1],.[2],.[6]])==[[1,1,1,2],[1,1,2,3]]' "$first.events"
    other=A
    if [[ $first == A ]]; then other=B; fi
    jq -es 'map([.[0],.[1],.[2],.[6]])==[[1,1,1,1],[2,2,1,2],[2,2,2,3]] and
        .[0][3]==.[0][4] and .[0][3]>0 and all(.[]; .[5]>=0)' "$other.events"
    ../journal --pack > both.pack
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
for winner in A B; do
    mkdir "quota-$winner"
    cd "quota-$winner"
    ../journal R init 100 100 80 4 500 > root
    ../journal A wait 101 60 40 2 300 > a 2> ae &
    left=$!
    ../journal B wait 102 50 50 3 250 > b 2> be &
    right=$!
    await_pair
    if [[ $winner == A ]]; then
        win=$left; lose=$right; expected='40 40 2 200'
    else
        win=$right; lose=$left; expected='50 30 1 250'
    fi
    touch "$winner.go"
    wait "$win"
    touch A.go B.go
    if wait "$lose"; then exit 1; else [[ $? == 11 ]] || exit 1; fi
    [[ ! -e 3.entry && $(../journal --balance) == "$expected" ]] || exit 1
    if ../journal X append 104; then exit 1; else [[ $? == 11 ]] || exit 1; fi
    [[ $(../journal D append 103 $expected) == 3 ]] || exit 1
    [[ $(../journal D append 103 $expected) == 3 ]] || exit 1
    if ../journal D append 103 1 1 1 1; then exit 1; else [[ $? == 9 ]] || exit 1; fi
    [[ $(../journal --balance) == '0 0 0 0' && ! -e 4.entry ]] || exit 1
    ../journal --pack > packed
    ../journal --fork packed 3 branch
    (
        cd branch
        if ../../journal --resume .base 3 E append 105 0 0 0 1; then exit 1; else [[ $? == 11 ]] || exit 1; fi
        [[ ! -e 4.entry ]] || exit 1
        [[ $(../../journal --resume .base 3 D append 103 $expected) == 3 ]] || exit 1
        ../../journal --resume .base 3 --balance
    ) | cmp - <(echo '0 0 0 0')
    cp packed invalid
    printf '\377' | dd of=invalid bs=1 seek=37 conv=notrunc 2>/dev/null
    if ../journal --mapped invalid 3 > partial; then exit 1; else [[ $? == 4 ]] || exit 1; fi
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
cd ..
mkdir causal
cd causal
[[ $(../journal R append 100) == 1 ]] || exit 1
for actor in A B; do
    id=101
    if [[ $actor == B ]]; then id=102; fi
    ../journal "$actor" wait "$id" 1 100 > "$actor.address" 2> "$actor.events" &
    if [[ $actor == A ]]; then left=$!; else right=$!; fi
done
await_pair
../journal | cmp - <(echo R)
touch A.go B.go
wait "$left"
wait "$right"
a=$(cat A.address)
b=$(cat B.address)
[[ "$a$b" == 23 || "$a$b" == 32 ]] || exit 1
../journal --history | sort | cmp - <(printf '100 0 0 R\n101 1 100 A\n102 1 100 B\n')
[[ $(../journal A append 101 1 100) == "$a" ]] || exit 1
for bad in "A append 101" "A append 101 $b 102" "C append 103 1 999" "C append 103 4 100"; do
    if ../journal $bad > receipt; then exit 1; else [[ $? == 9 ]] || exit 1; fi
    [[ ! -s receipt && ! -e 4.entry ]] || exit 1
done
[[ $(../journal C append 103 "$a" 101) == 4 ]] || exit 1
../journal --history | tail -1 | cmp - <(echo "103 $a 101 C")
../journal --history > reference
../journal --pack > packed
../journal --mapped packed 4 | cmp - reference
head -c 81 packed > short
if ../journal --mapped short 4; then exit 1; else [[ $? == 4 ]] || exit 1; fi
cp packed corrupt
printf '\377' | dd of=corrupt bs=1 seek=27 conv=notrunc 2>/dev/null
if ../journal --mapped corrupt 4 > partial; then exit 1; else [[ $? == 4 ]] || exit 1; fi
cp packed sealed
[[ $(../journal D append 104 4 103) == 5 ]] || exit 1
../journal --history > extended
../journal --mapped packed 4 | cmp - reference
../journal --resume packed 4 | cmp - extended
mkdir delta
cp 5.entry delta/
(
    cd delta
    ../../journal --resume ../packed 4 | cmp - ../extended
)
../journal --fork packed 4 branch
if ../journal --fork sealed 4 branch; then exit 1; else [[ $? == 4 ]] || exit 1; fi
(
    cd branch
    resume() { ../../journal --resume .base 4 "$@"; }
    [[ .base -ef ../packed && ! -e 1.entry ]] || exit 1
    if ../../journal --resume ../sealed 4 T append 120; then exit 1; else [[ $? == 4 ]] || exit 1; fi
    if ../../journal T append 120; then exit 1; else [[ $? == 4 ]] || exit 1; fi
    [[ $(resume R append 100) == 1 && ! -e 5.entry ]] || exit 1
    resume X wait-A 110 4 103 > x 2> x.events &
    left=$!
    resume Y wait-B 111 4 103 > y 2> y.events &
    right=$!
    await_pair
    resume | cmp - ../reference
    touch A.go B.go
    wait "$left"
    wait "$right"
    x=$(cat x)
    y=$(cat y)
    [[ "$x$y" == 56 || "$x$y" == 65 ]] || exit 1
    resume | tail -2 | sort | cmp - <(printf '110 4 103 X\n111 4 103 Y\n')
    [[ $(resume X append 110 4 103) == "$x" && ! -e 7.entry ]] || exit 1
    if resume Z lost 112 "$x" 110; then exit 1; else [[ $? == 8 ]] || exit 1; fi
    [[ $(resume Z append 112 "$x" 110) == 7 && ! -e 8.entry ]] || exit 1
    resume | tail -1 | cmp - <(echo "112 $x 110 Z")
)
(
    cd branch
    for missing in 7 5; do
        mv "$missing.entry" saved
        for args in "" "W append 120" "R append 100"; do
            if ../../journal --resume .base 4 $args > receipt; then exit 1; else [[ $? == 10 ]] || exit 1; fi
            [[ ! -e "$missing.entry" && ! -e 8.entry ]] || exit 1
        done
        mv saved "$missing.entry"
    done
    ../../journal --resume .base 4 | tail -1 | grep -q '^112 '
)
mkdir interrupted
(
    cd interrupted
    if ../../journal A reserved 1; then exit 1; else [[ $? == 8 ]] || exit 1; fi
    if ../../journal B append 2; then exit 1; else [[ $? == 10 ]] || exit 1; fi
    [[ ! -e 1.entry && ! -e 2.entry ]] || exit 1
)
mkdir gap
(
    cd gap
    printf A > 1.entry
    printf Z > 99.entry
    for args in "--history" "--pack" "T append 120"; do
        if ../../journal $args > receipt; then exit 1; else [[ $? == 10 ]] || exit 1; fi
        [[ ! -e 2.entry && $(cat 99.entry) == Z ]] || exit 1
    done
)
cmp packed sealed
cp 2.entry 1.entry
if ../journal --history > receipt; then exit 1; else [[ $? == 9 ]] || exit 1; fi
[[ ! -s receipt ]] || exit 1
echo 'FUMA: две очередности, остановка до публикации и холодное продолжение'
if [[ ${FUMA_BENCH:-0} == 1 ]]; then
    cd "$out"
    mkdir long
    cd long
    node <<'JS'
const fs = require('node:fs');
for (let i = 1; i <= 4096; ++i) {
    const record = Buffer.alloc(i === 1 ? 10 : 26);
    record[0] = i === 1 ? 255 : 254;
    record.writeBigInt64BE(BigInt(i), 1);
    if (i > 1) {
        record.writeBigInt64BE(BigInt(i - 1), 9);
        record.writeBigInt64BE(BigInt(i - 1), 17);
    }
    record[record.length - 1] = 65;
    fs.writeFileSync(i + '.entry', record, {flag:'wx'});
}
JS
    awk 'BEGIN {for(i=1;i<=4096;i++) print i,i-1,i-1,"A"}' > expected
    case $(uname) in
        Darwin) timer=(/usr/bin/time -l) ;;
        Linux) timer=(/usr/bin/time -v) ;;
        *) exit 2 ;;
    esac
    "${timer[@]}" ../journal --pack > packed 2> pack.time
    [[ $(wc -c < packed) -eq 110592 ]] || exit 1
    for run in 1 2 3 4 5; do
        for mode in history mapped; do
            args=(--history)
            if [[ $mode == mapped ]]; then args=(--mapped packed 4096); fi
            "${timer[@]}" ../journal "${args[@]}" > actual 2> "$mode-$run.time"
            cmp expected actual
        done
    done
    [[ $(../journal B append 4097 4096 4096) == 4097 ]] || exit 1
    mkdir delta
    cp 4097.entry delta/
    [[ $(wc -c < delta/4097.entry) -eq 26 ]] || exit 1
    { cat expected; echo '4097 4096 4096 B'; } > extended
    (cd delta && ../../journal --resume ../packed 4096) | cmp - extended
    for variant in B C; do
        ../journal --fork packed 4096 "$variant"
        (
            cd "$variant"
            [[ .base -ef ../packed && ! -e 1.entry && ! -e 4096.entry ]] || exit 1
            if ../../journal --resume .base 4095 "$variant" append 4097 4096 4096; then
                exit 1
            else
                [[ $? == 4 && ! -e 4097.entry ]] || exit 1
            fi
            [[ $(../../journal --resume .base 4096 "$variant" append 4097 4096 4096) == 4097 ]] || exit 1
            [[ $(wc -c < 4097.entry) -eq 26 ]] || exit 1
        )
    done
    for variant in B C; do
        { cat expected; echo "4097 4096 4096 $variant"; } > expected-branch
        (cd "$variant" && ../../journal --resume .base 4096) | cmp - expected-branch
    done
    ../journal --mapped packed 4096 | cmp - expected
    echo "$PWD"
fi
