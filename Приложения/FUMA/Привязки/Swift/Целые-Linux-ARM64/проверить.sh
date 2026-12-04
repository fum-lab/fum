#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите абсолютный путь к swiftc}
runtime=${2:?Укажите каталог исходников или исполняемый рантайм}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && "$swiftc" == /* && -x "$swiftc" ]]
[[ -d "$runtime" || ( -f "$runtime" && -x "$runtime" ) ]]
[[ $("$swiftc" -print-target-info | jq -er '.target.triple') == aarch64-unknown-linux-gnu ]]
dir=$(cd "$(dirname "$0")" && pwd)
mkdir "$out"
jq -cn -f "$dir/примеры.jq" > "$out/примеры.jsonl"
jq -sS 'map(select(.["штатныйКортеж"] != true) | .["операция"]) | unique' "$out/примеры.jsonl" | cmp "$dir/ключи.json" -
jq -c 'del(.["результат"], .["ошибка"], .["сбой"], .["штатныйКортеж"])' "$out/примеры.jsonl" > "$out/вход.jsonl"
jq -csS 'map(del(.["операция"], .["аргументы"], .["штатныйКортеж"]))' "$out/примеры.jsonl" > "$out/ожидание.json"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
fum=$runtime
if [[ -d "$runtime" ]]; then
  fum="$out/fum"
  "$swiftc" "${flags[@]}" -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE \
    -D FUMA_LINUX_CHECKED_INTEGERS "$runtime/"*.swift "$dir/"*.swift -o "$fum"
fi
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/трансляция.swift"
"$swiftc" "${flags[@]}" "$out/трансляция.swift" -o "$out/программа"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl" > "$out/рантайм.jsonl"
"$out/программа" < "$out/вход.jsonl" > "$out/программа.jsonl"
for mode in рантайм программа; do
    jq -csS 'map(del(.["процесс"]))' "$out/$mode.jsonl" | cmp "$out/ожидание.json" -
done
wc -l < "$out/вход.jsonl"
