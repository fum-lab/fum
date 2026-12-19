#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$here/../../.." && pwd -P)
arm="$root/Приложения/FUMA/Симуляторы/ARM64"
source "$here/../горизонты/сверить-шаг.sh.inc"
graph="$here/удержание-кадра.fuma"
initial='[17,8,0,[1],0,[[[1,1],0]]]'
reading='[17,8,1,[1],0,[[[1,1],1]]]'
waiting='[17,8,2,[1],1,[[[1,1],1]]]'
released='[17,8,1,[1],2,[[[1,1],0]]]'
finished='[17,8,3,[1],2,[[[1,1],0]]]'
if [[ ${1:-} == --повтор ]]; then
    cd "$2"
    ../journal > события
    state=$initial
    while IFS= read -r event; do
        [[ ${#event} == 1 ]] || exit 2
        code=$(LC_ALL=C printf '%d' "'$event")
        request=$(graph="$here/намерение-кадра.fuma" step "$code" "$3" "$5")
        [[ $request != '[]' ]] || exit 2
        next=$(step "[$state,$request]" "$3" "$4")
        if [[ $next != '[]' ]]; then state=$next; fi
    done < события
    echo "$state"
    exit 0
fi
probe=$1
out=$2
[[ $out == /* && $probe == /* ]] || exit 2
mkdir "$out"
node "$arm/выпустить-граф-json-a64.mjs" "$here/продолжить-журнал.json" --журнал-unix > "$out/graph.c"
clang -std=gnu11 -O2 -Wall -Wextra -Werror -I "$arm" -I "$here" "$out/graph.c" -o "$out/journal"
for name in кадр намерение; do
    sourceGraph=$graph
    if [[ $name == намерение ]]; then sourceGraph="$here/намерение-кадра.fuma"; fi
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$(dirname "$probe")" "$out/$name" "$sourceGraph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
done
while IFS=$'\t' read -r code expected; do
    actual=$(graph="$here/намерение-кадра.fuma" step "$code" "$probe" "$out/намерение/граф")
    [[ $actual == "$expected" ]] || exit 1
done < "$here/намерение-кадра.tsv"
replay() {
    bash "$here/проверить-гонку-кадра.sh" --повтор "$PWD" "$probe" "$out/кадр/граф" "$out/намерение/граф"
}
for order in A B AB; do
    first=$order
    mkdir "$out/$first"
    cd "$out/$first"
    ../journal A wait 11 > A.address 2> A.events &
    a=$!
    ../journal B wait 12 > B.address 2> B.events &
    b=$!
    for ((i=0;i<200;i++)); do
        [[ -e A.ready && -e B.ready ]] && break
        sleep 0.01
    done
    [[ -e A.ready && -e B.ready && $(replay) == "$initial" ]] || exit 1
    if [[ $order == AB ]]; then
        touch A.go B.go
        wait "$a"
        wait "$b"
        if [[ $(cat A.address) == 1 ]]; then first=A; else first=B; fi
    else
        touch "$first.go"
    fi
    if [[ $first == A ]]; then
        if [[ $order != AB ]]; then wait "$a"; fi
        expected=$reading
        second=B
        loser=$b
    else
        if [[ $order != AB ]]; then wait "$b"; fi
        expected=$released
        second=A
        loser=$a
    fi
    if [[ $order != AB ]]; then
        [[ $(replay) == "$expected" ]] || exit 1
        touch "$second.go"
        wait "$loser"
    fi
    [[ $(cat "$first.address") == 1 && $(cat "$second.address") == 2 ]] || exit 1
    # Проверяем сам конфликт первой публикации и переход на второе место.
    # Значения времени зависят от хоста. Сравниваем только адрес, попытку, фазу и исход.
    trace=
    while IFS=, read -r address attempt phase error conflict duration result; do
        trace="$trace${address},$attempt,$phase,$result"
    done < "$second.events"
    [[ $trace == '[1,1,1,1][2,2,1,2][2,2,2,3]' ]] || exit 1
    [[ $(replay) == "$expected" ]] || exit 1
    printf '%s\n' "$first" "$second" | cmp события -
    if [[ $first == A ]]; then
        ../journal C append 13 > C.address 2> C.events
        [[ $(replay) == "$waiting" ]] || exit 1
        ../journal D append 14 > D.address 2> D.events
        expected=$finished
    else
        ../journal E append 15 > E.address 2> E.events
    fi
    [[ $(replay) == "$expected" ]] || exit 1
    ../journal A append 11 > repeat.address 2> repeat.events
    cmp A.address repeat.address
    [[ $(replay) == "$expected" ]] || exit 1
    if [[ $first == A ]]; then
        printf 'A\nB\nC\nD\n' | cmp события -
    else
        printf 'B\nA\nE\n' | cmp события -
    fi
    echo "$order $first $expected"
done
mkdir "$out/unknown"
cd "$out/unknown"
../journal F append 16 > F.address 2> F.events
status=0
replay > result || status=$?
[[ $status == 2 && ! -s result ]] || exit 1
printf 'F\n' | cmp события -
