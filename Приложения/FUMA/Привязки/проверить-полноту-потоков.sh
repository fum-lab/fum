#!/bin/bash
set -euo pipefail
base=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$base/../../.." && pwd -P)
mkdir -p "$root/.build"
work=$(mktemp -d "$root/.build/api-suite.XXXXXXXX")
suite="$work/Swift"
mkdir "$suite"
for dir in "$base"/Swift/*/проверка.jsonl; do
    group=${dir%/*}
    mkdir "$suite/${group##*/}"
    cp "$group"/{проверка.jsonl,ожидание.jsonl,перевод.swift} "$suite/${group##*/}/"
done
cp "$base"/Swift/{проверка.jsonl,ожидание.jsonl,перевод.swift} "$suite/"
check() { bash "$base/проверить-потоки-swift.sh" --состав "$suite"; }
deny() {
    local rc=0
    check > "$work/log" 2>&1 || rc=$?
    [[ $rc == 2 ]] && grep -F "$1" "$work/log" >/dev/null || { cat "$work/log"; exit 1; }
}
check
for file in проверка ожидание; do
    jq -c 'if .id=="1" then .id="0" else . end' "$base/Swift/$file.jsonl" > "$suite/$file.jsonl"
done
deny 'идентификаторы'
cp "$base/Swift/проверка.jsonl" "$suite/"
jq -c 'if .id=="1" then .id="0" elif .id=="0" then .id="1" else . end' "$base/Swift/ожидание.jsonl" > "$suite/ожидание.jsonl"
deny 'идентификаторы'
cp "$base/Swift/ожидание.jsonl" "$suite/"
mv "$suite/UTF16" "$work/UTF16"
deny UTF16
mv "$work/UTF16" "$suite/UTF16"
mv "$suite/Text/перевод.swift" "$work/перевод.swift"
deny Text
mv "$work/перевод.swift" "$suite/Text/перевод.swift"
mkdir "$suite/Extra"
cp "$suite/проверка.jsonl" "$suite/Extra/"
deny Extra
mv "$suite/Extra" "$work/Extra"
sed -i.bak '1d' "$suite/Effects/проверка.jsonl"
deny Effects
mv "$suite/Effects/проверка.jsonl.bak" "$suite/Effects/проверка.jsonl"
jq -c 'if .id=="51" then {id, "результат":"null"} else . end' "$suite/UTF16/ожидание.jsonl" > "$work/изменено"
cp "$work/изменено" "$suite/UTF16/ожидание.jsonl"
deny UTF16
cp "$base/Swift/UTF16/ожидание.jsonl" "$suite/UTF16/"
edits="$suite/Edits/проверка.jsonl"
jq -c 'if ."операция"=="FUMA.Edit.between([Bool],[Bool])" then ."операция"="FUMA.Edit.missing([Bool],[Bool])" else . end' "$edits" > "$work/замена"
cmp -s "$edits" "$work/замена" && exit 1
cp "$work/замена" "$edits"
deny 'состав ключей'
echo 'Swift: восемь неполных или изменённых наборов отклонены'
