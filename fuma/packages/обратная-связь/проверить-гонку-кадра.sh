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
        if [[ -e словари ]]; then
            shasum -a 256 словари || exit 1
        fi
        shasum -a 256 начало удержание-кадра.fuma намерение-кадра.fuma journal кадр/граф намерение/граф &&
        shasum -a 256 < "$2"
    } | shasum -a 256 | cut -d ' ' -f1
)
select_program() {
    local key sourceID binaryID extra
    dict=../намерение-кадра.fuma
    executable=../намерение/граф
    [[ -e ../словари ]] || return 0
    while read -r key sourceID binaryID extra; do
        [[ $key == "$version" ]] || continue
        [[ $sourceID =~ ^[0-9a-f]{64}$ && $binaryID =~ ^[0-9a-f]{64}$ && -z $extra ]] || return 3
        dict="../архив/$sourceID.fuma"
        executable="../архив/$binaryID"
        [[ $(shasum -a 256 < "$dict" | cut -d ' ' -f1) == "$sourceID" ]] || return 3
        [[ $(shasum -a 256 < "$executable" | cut -d ' ' -f1) == "$binaryID" ]] || return 3
        return 0
    done < ../словари
    return 3
}
if [[ ${1:-} == --повтор ]]; then
    cd "$2"
    observed=$(fingerprint .. "$3") || exit 3
    [[ -n $observed && $observed == "$4" ]] || exit 3
    graph=../удержание-кадра.fuma
    state=$(cat ../начало)
    version=1
    ../journal > события
    skip=0
    processed=0
    case ${5:-} in
        --продолжить|--следующий)
            [[ $# == 7 ]] || exit 4
            record=$(cat "$6" && printf .) || exit 4
            [[ $(printf '%s' "${record%.}" | shasum -a 256 | cut -d ' ' -f1) == "$7" ]] || exit 4
            read -r base skip prefix version state extra <<< "${record%.}" || exit 4
            [[ $base == "$observed" && $skip =~ ^(0|[1-9][0-9]{0,17})$ && -z $extra ]] || exit 4
            [[ $skip -le $(wc -l < события) ]] || exit 4
            if [[ $skip == 0 ]]; then
                actualPrefix=$(shasum -a 256 < /dev/null | cut -d ' ' -f1) || exit 4
            else
                actualPrefix=$(head -n "$skip" события | shasum -a 256 | cut -d ' ' -f1) || exit 4
            fi
            [[ $actualPrefix == "$prefix" ]] || exit 4
            ;;
        --снимок) [[ $# == 5 ]] || exit 4 ;;
        '') [[ $# == 4 ]] || exit 4 ;;
        *) exit 4 ;;
    esac
    select_program || exit 3
    tail -n "+$((skip+1))" события > остаток
    while IFS= read -r event; do
        [[ ${#event} == 1 ]] || exit 2
        processed=$((processed+1))
        code=$(LC_ALL=C printf '%d' "'$event")
        if [[ -e ../версия-намерения.fuma ]]; then
            route=$(graph=../версия-намерения.fuma step "[$version,$code]" "$3" ../переход/граф)
            [[ $route != '[]' ]] || exit 2
            if [[ $route =~ ^\[([0-9]+)\]$ ]]; then
                version=${BASH_REMATCH[1]}
                select_program || exit 3
                continue
            fi
            [[ $route =~ ^\[([0-9]+),([0-9]+)\]$ ]] || exit 2
            [[ $version == "${BASH_REMATCH[1]}" ]] || exit 2
            code=${BASH_REMATCH[2]}
        fi
        request=$(graph="$dict" step "$code" "$3" "$executable")
        [[ $request != '[]' ]] || exit 2
        next=$(step "[$state,$request]" "$3" ../кадр/граф)
        if [[ $next != '[]' ]]; then state=$next; fi
    done < остаток
    if [[ ${5:-} == --продолжить || ${5:-} == --следующий ]]; then
        echo "$processed" >&2
    fi
    if [[ ${5:-} == --снимок || ${5:-} == --следующий ]]; then
        prefix=$(shasum -a 256 < события | cut -d ' ' -f1)
        printf '%s %s %s %s %s\n' "$observed" "$((skip+processed))" "$prefix" "$version" "$state"
    else
        echo "$state"
    fi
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
cp "$here/возврат-кадра.fuma" "$out/второй.fuma"
for name in кадр намерение переход второй; do
    sourceGraph="$out/удержание-кадра.fuma"
    if [[ $name == намерение ]]; then sourceGraph="$out/намерение-кадра.fuma"; fi
    if [[ $name == переход ]]; then sourceGraph="$out/версия-намерения.fuma"; fi
    if [[ $name == второй ]]; then sourceGraph="$out/второй.fuma"; fi
    bash "$root/Приложения/FUMA/Операторы/Лингвистика/Транслитерация-строки/скомпилировать.sh" \
        "$(dirname "$probe")" "$out/$name" "$sourceGraph" "$root/Приложения/FUMA/Привязки/libtorrent/СверкаГрафа.swift"
done
while IFS=$'\t' read -r code expected; do
    actual=$(graph="$here/намерение-кадра.fuma" step "$code" "$probe" "$out/намерение/граф")
    [[ $actual == "$expected" ]] || exit 1
done < "$here/намерение-кадра.tsv"
mkdir "$out/архив"
archive_program() {
    local src bin
    src=$(shasum -a 256 < "$2" | cut -d ' ' -f1)
    bin=$(shasum -a 256 < "$3" | cut -d ' ' -f1)
    cp "$2" "$out/архив/$src.fuma"
    cp "$3" "$out/архив/$bin"
    printf '%s %s %s\n' "$1" "$src" "$bin" >> "$out/словари"
}
archive_program 1 "$out/намерение-кадра.fuma" "$out/намерение/граф"
archive_program 2 "$out/второй.fuma" "$out/второй/граф"
anchor=$(fingerprint "$out" "$probe")
printf '%s\n' "$anchor" > "$out/версия"
replay() {
    bash "$here/проверить-гонку-кадра.sh" --повтор "$PWD" "$probe" "$anchor" "$@"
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
mkdir "$out/switch"
cd "$out/switch"
../journal A append 31 > a 2> e1
../journal V append 32 > v 2> e2
../journal A append 33 > a2 2> e3
../journal B append 34 > b 2> e4
actual=$(replay)
echo "A V A B $actual"
[[ $actual == "$finished" ]] || exit 1
read -r key src bin < <(tail -1 "$out/словари")
for item in "$src.fuma" "$bin"; do
    mv "../архив/$item" ../оригинал
    printf '\n' > "../архив/$item"
    status=0
    replay > result || status=$?
    [[ $status == 3 && ! -s result ]] || exit 1
    mv ../оригинал "../архив/$item"
done
[[ $(replay) == "$finished" ]] || exit 1

for pathKey in A AV; do
    mkdir "$out/prefix-$pathKey"
    cd "$out/prefix-$pathKey"
    ../journal A append 41 > a 2> e1
    if [[ $pathKey == AV ]]; then ../journal V append 42 > v 2> e2; fi
    [[ $(replay) == "$reading" ]] || exit 1
    replay --снимок > saved
    seal=$(shasum -a 256 < saved | cut -d ' ' -f1)
    ../journal A append 43 > a2 2> e3
    expected=$reading
    if [[ $pathKey == AV ]]; then expected=$waiting; fi
    [[ $(replay) == "$expected" ]] || exit 1
    replay --продолжить saved "$seal" > resumed 2> count
    [[ $(cat resumed) == "$expected" && $(cat count) == 1 ]] || exit 1
done
# Та же длина префикса, но вместо A V опубликованы A A.
cd "$out/prefix-A"
status=0
replay --продолжить ../prefix-AV/saved "$seal" > result || status=$?
[[ $status == 4 && ! -s result ]] || exit 1
cd "$out/prefix-AV"
sed 's/ 2 \[/ 1 [/' saved > changed
status=0
replay --продолжить changed "$seal" > result || status=$?
[[ $status == 4 && ! -s result ]] || exit 1
echo 'FUMA: одинаковые кадры A и AV, разные продолжения, исполнено по одному событию'

mkdir "$out/chain"
cd "$out/chain"
replay --снимок > saved-0
index=0
for event in A V A B; do
    previous=saved-$index
    seal=$(shasum -a 256 < "$previous" | cut -d ' ' -f1)
    index=$((index+1))
    ../journal "$event" append "$((50+index))" > "a$index" 2> "e$index"
    replay --следующий "$previous" "$seal" > "saved-$index" 2> count
    [[ $(cat count) == 1 ]] || exit 1
    replay --снимок > full
    cmp full "saved-$index"
done
seal=$(shasum -a 256 < saved-4 | cut -d ' ' -f1)
replay --следующий saved-4 "$seal" > same 2> count
[[ $(cat count) == 0 ]] || exit 1
cmp saved-4 same
seal=$(shasum -a 256 < saved-1 | cut -d ' ' -f1)
replay --следующий saved-1 "$seal" > batch 2> count
[[ $(cat count) == 3 ]] || exit 1
cmp saved-4 batch
echo 'FUMA: цепочка снимков A V A B, совпали разбиения 1+1+1+1, 1+3 и 4'
seal=$(shasum -a 256 < saved-4 | cut -d ' ' -f1)
../journal F append 55 > a5 2> e5
status=0
replay --следующий saved-4 "$seal" > rejected || status=$?
[[ $status == 2 && ! -s rejected ]] || exit 1
cmp saved-4 same
