#!/bin/bash
set -euo pipefail
old=${1:?Передайте путь к исходному диспетчеру}
new=${2:?Передайте путь к новому диспетчеру}
uuid=$(uuidgen)
mkdir -p .fum-sdk
base="$PWD/.fum-sdk/dispatch-$uuid"
fixture=Инструменты/fum-dispetcher-processov/perenesti-dispetcher-na-fuma.json
step() {
    local expected=$1 input=$2 a b rc
    shift 2
    rc=0
    a=$("$old" "$base-old" "$@" <<<"$input" 2>&1) || rc=$?
    [[ "$rc" == "$expected" ]] || { echo "Прежний диспетчер $* → $rc" >&2; exit 1; }
    rc=0
    b=$("$new" "$base-new" "$@" <<<"$input" 2>&1) || rc=$?
    [[ "$rc" == "$expected" && "$a" == "$b" ]] || { echo "Различие $*" >&2; exit 1; }
    cmp "$base-old" "$base-new"
}
block() {
    jq --arg id "$1" '.["блок"]["номерПроцесса"]=$id | .["блок"]["команды"] |= .[:1]' "$fixture"
}
a=$(block a)
b=$(block b)
h=$(block h | jq '.["блок"] | .["вид"]="обработчикПрерывания" | .["команды"][0]["исполнитель"]="человек"')
step 0 "" инициализировать очередь
step 1 "" 0 диспетчеризовать
step 0 "$a" 0 создать
step 1 "$a" 1 создать
step 0 "$b" 1 создать
step 0 "$(jq '.["блок"]|.["ревизия"]=2' <<<"$b")" 2 обновить
step 0 '["a"]' 3 зависимости b
step 1 '["b"]' 4 зависимости a
step 0 '[]' 4 зависимости b
step 0 "" 5 диспетчеризовать
step 1 "" 6 диспетчеризовать
step 1 "старое" 5 контекст a
step 0 "место" 6 контекст a
step 0 "" 7 начать-команду a "$uuid"
step 0 "" 8 переключить b
step 0 "$h" 9 прервать
step 0 "ответ" 10 отменить-процесс h
step 0 "конец" 11 отменить-процесс b
step 0 "не запускали" 12 эффекта-не-было a "$uuid"
uuid=$(uuidgen)
step 0 "" 13 начать-команду a "$uuid"
step 0 "сверено" 14 завершить-команду a "$uuid"
step 0 "принято" 15 завершить-процесс a README.md "Пример приёмки"
step 0 "" показать
echo "Совпали ответы и сохранённые снимки двух диспетчеров"
