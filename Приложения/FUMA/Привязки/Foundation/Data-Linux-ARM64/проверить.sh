#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите абсолютный путь к swiftc}
runtime=${2:?Укажите каталог исходников или исполняемый рантайм}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && "$swiftc" == /* && -x "$swiftc" ]]
[[ -d "$runtime" || ( -f "$runtime" && -x "$runtime" ) ]]
if [[ -d "$runtime" ]]; then
  [[ $("$swiftc" -print-target-info | jq -er '.target.triple') == aarch64-unknown-linux-gnu ]]
fi
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
jq -cn -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -c 'del(.["результат"], .["ошибка"], .["сбой"])' "$out/примеры.jsonl" > "$out/вход.jsonl"
base64="$dir/../Base64"
encoding="$dir/../Encoding"
utf8_cases='["utf8","save","base64","restore","read","array","bytesData","empty","combining","zero","truncated","invalid","badByte","badType","unknown","after"]'
select_utf8() {
  jq -ecs --argjson ids "$utf8_cases" '
    map(select(.id as $id | $ids | index($id))) |
    if map(.id) == $ids then .[] | .id = ("utf8-" + .id)
    else error("Неполная или переупорядоченная выборка UTF-8") end' "$1"
}
jq -c '.id = ("base64-" + .id)' "$base64/проверка.jsonl" >> "$out/вход.jsonl"
select_utf8 "$encoding/проверка.jsonl" >> "$out/вход.jsonl"
{
    jq -c 'del(.["операция"], .["аргументы"])' "$out/примеры.jsonl"
    jq -c '.id = ("base64-" + .id)' "$base64/ожидание.jsonl"
    select_utf8 "$encoding/ожидание.jsonl"
} | jq -csS . > "$out/ожидание.json"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
fum=$runtime
if [[ -d "$runtime" ]]; then
  expected=$(awk '$2 == "ОбщиеData.swift" { print $1 }' "$dir/SHA256SUMS")
  actual=$(sha256sum "$runtime/ОбщиеData.swift")
  [[ "${actual%% *}" == "$expected" ]]
  fum="$out/fum"
  "$swiftc" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE \
    -D FUMA_CHECKED_DATA "$runtime/"*.swift "$dir/"*.swift -o "$fum"
fi
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" "${flags[@]}" "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
    jq -csS 'map(del(.["процесс"]))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done
printf '%s\n' '{"id":"effects","операция":"каталог-функций","аргументы":{"префикс":"Foundation.Data.","эффекты":"да"}}' |
  "$fum" --поток-нативных-вызовов |
  jq -e '."результат" | fromjson | ."функции" |
    map(select(.["операция"] | test("^Foundation[.]Data[.](base64Encoded(Data|String)[(]|init[(]base64Encoded:)"))) |
    length == 8 and all(.[]; .["эффекты"]["чистота"] == "чистая" and
      .["эффекты"]["основание"] == "структура-байтов-Data" and .["эффекты"]["вводВывод"] == "нет")' >/dev/null
printf '%s\n' '{"id":"data-effects","операция":"каталог-функций","аргументы":{"префикс":"FoundationEssentials.Data.","эффекты":"да","отказы":"да"}}' |
  "$fum" --поток-нативных-вызовов |
  jq -e '."результат" | fromjson | ."функции" |
    def group($pattern): map(select(."операция" | test("^FoundationEssentials[.]Data[.]" + $pattern + "[(]")));
    def local: ."эффекты"."вводВывод" == "нет";
    def mutates: local and ."эффекты"."состояние" == "изменение-первого-аргумента";
    (group("(!=|==|underestimatedCount|makeIterator)") |
     length == 4 and all(.[]; local and ."эффекты"."чистота" == "чистая" and
       ."эффекты"."основание" == "структура-байтов-Data")) and
    (group("remove(First|Last)") |
     length == 2 and all(.[]; mutates and ."отказы".ERANGE == "число-байтов-вне-границ")) and
    (group("advanced") |
     length == 1 and all(.[]; local and ."эффекты"."чистота" == "чистая" and
       ."отказы".ERANGE == "смещение-вне-границ")) and
    (map(select(."операция" == "FoundationEssentials.Data.init(Data)")) |
     length == 1 and all(.[]; local and ."эффекты"."чистота" == "чистая")) and
    (map(select(."операция" == "FoundationEssentials.Data.append(Data,UInt8) mutating")) |
     length == 1 and all(.[]; mutates and ."возвращает" == "Void")) and
    (group("(insert|remove|removeSubrange|replaceSubrange)") |
     length == 4 and all(.[]; mutates and ."отказы".ERANGE == "индекс-вне-границ")) and
    (group("subdata") |
     length == 1 and all(.[]; local and ."эффекты"."чистота" == "чистая" and ."отказы".ERANGE == "индекс-вне-границ")) and
    (group("Iterator[.]next") |
     length == 1 and all(.[]; mutates and ."эффекты"."основание" == "шаг-итератора-Data"))' >/dev/null
wc -l < "$out/вход.jsonl"
