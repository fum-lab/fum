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
fingerprint() (
    cd "$1" || exit 1
    {
        if [[ -e версия-намерения.fuma ]]; then
            shasum -a 256 версия-намерения.fuma переход/граф || exit 1
        fi
        shasum -a 256 начало удержание-кадра.fuma намерение-кадра.fuma journal кадр/граф намерение/граф &&
        shasum -a 256 < "$2"
    } | shasum -a 256 | cut -d ' ' -f1
)
if [[ ${1:-} == --повтор ]]; then
    cd "$2"
    observed=$(fingerprint .. "$3") || exit 3
    [[ -n $observed && $observed == "$4" ]] || exit 3
    graph=../удержание-кадра.fuma
    state=$(cat ../начало)
    version=1
    ../journal > события
    while IFS= read -r event; do
        [[ ${#event} == 1 ]] || exit 2
        code=$(LC_ALL=C printf '%d' "'$event")
        if [[ -e ../версия-намерения.fuma ]]; then
            route=$(graph=../версия-намерения.fuma step "[$version,$code]" "$3" ../переход/граф)
            [[ $route != '[]' ]] || exit 2
            if [[ $route =~ ^\[([0-9]+)\]$ ]]; then
                version=${BASH_REMATCH[1]}
                continue
            fi
            [[ $route =~ ^\[([0-9]+),([0-9]+)\]$ ]] || exit 2
            version=${BASH_REMATCH[1]}
            code=${BASH_REMATCH[2]}
        fi
        request=$(graph=../намерение-кадра.fuma step "$code" "$3" ../намерение/граф)
        [[ $request != '[]' ]] || exit 2
        next=$(step "[$state,$request]" "$3" ../кадр/граф)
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
cp "$graph" "$here/намерение-кадра.fuma" "$here/версия-намерения.fuma" "$out/"
printf '%s\n' "$initial" > "$out/начало"
for name in кадр намерение переход; do
    sourceGraph="$out/удержание-кадра.fuma"
    if [[ $name == намерение ]]; then sourceGraph="$out/намерение-кадра.fuma"; fi
    if [[ $name == переход ]]; then sourceGraph="$out/версия-намерения.fuma"; fi
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$(dirname "$probe")" "$out/$name" "$sourceGraph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
done
while IFS=$'\t' read -r code expected; do
    actual=$(graph="$here/намерение-кадра.fuma" step "$code" "$probe" "$out/намерение/граф")
    [[ $actual == "$expected" ]] || exit 1
done < "$here/намерение-кадра.tsv"
anchor=$(fingerprint "$out" "$probe")
printf '%s\n' "$anchor" > "$out/версия"
replay() {
    bash "$here/проверить-гонку-кадра.sh" --повтор "$PWD" "$probe" "$anchor"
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

# Новая версия словаря уже не знает A. Старый журнал обязан знать.
cd "$out/A"
mkdir -p ../новая/пакет ../новая/горизонты
cp "$here/../горизонты/сверить-шаг.sh.inc" ../новая/горизонты/
cp "$here/проверить-гонку-кадра.sh" "$graph" ../новая/пакет/
sed 's/,65\]/,70]/' "$here/намерение-кадра.fuma" > ../новая/пакет/намерение-кадра.fuma
if cmp -s "$here/намерение-кадра.fuma" ../новая/пакет/намерение-кадра.fuma; then exit 1; fi
old=$(bash ../новая/пакет/проверить-гонку-кадра.sh --повтор "$PWD" "$probe" "$(cat ../версия)")
[[ $old == "$finished" ]] || exit 1
for item in начало удержание-кадра.fuma намерение-кадра.fuma версия-намерения.fuma; do
    mv "../$item" ../оригинал
    printf '\n' > "../$item"
    status=0
    replay > result || status=$?
    [[ $status == 3 && ! -s result ]] || exit 1
    mv ../оригинал "../$item"
done
[[ $(replay) == "$finished" ]] || exit 1
echo 'FUMA: исторический повтор после смены словаря, четыре отказа при подмене'

mkdir "$out/mixed"
cd "$out/mixed"
../journal A append 21 > a1 2> e1
[[ $(replay) == "$reading" ]] || exit 1
../journal V append 22 > v 2> ev
[[ $(replay) == "$reading" ]] || exit 1
../journal A append 23 > a2 2> e2
[[ $(replay) == "$waiting" ]] || exit 1
../journal D append 24 > d 2> ed
[[ $(replay) == "$finished" ]] || exit 1
printf 'A\nV\nA\nD\n' | cmp события -
../journal V append 25 > v2 2> ev2
status=0
replay > result || status=$?
[[ $status == 2 && ! -s result ]] || exit 1
echo 'FUMA: смена версии A V A D и отказ при повторном переходе'
