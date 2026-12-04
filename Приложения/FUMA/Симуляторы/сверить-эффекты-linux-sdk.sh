#!/bin/bash
set -euo pipefail
swiftc=${1:?Укажите абсолютный путь к swiftc}
runtime=${2:?Укажите каталог исходников рантайма}
parts=${3:?Укажите каталог частей}
out=${4:?Укажите новый каталог результата}
[[ $# == 4 && "$swiftc" == /* && -x "$swiftc" ]]
mkdir "$out"
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization \
    -D FUMA_LINUX -D FUMA_EDITS -D FUMA_SEQUENCE -D FUMA_SELECTION -D FUMA_PORTABLE -D FUMA_LINUX_EFFECT_AUDIT \
    "$runtime/"*.swift "$parts/"*.swift -o "$out/обзор" > "$out/сборка.log" 2>&1
"$out/обзор" > "$out/каталог.json"
jq -eS '
  if type != "array" or length == 0 or
     (map(.["операция"]) | unique | length) != length or
     any(.[]; (.["эффекты"]["основание"] | type) != "string")
  then error("Некорректный каталог кандидатов") else . end |
  {
    "схема":"fum.эффекты-кандидатов-linux.1",
    "регистраций":length,
    "основания":(group_by(.["эффекты"]["основание"]) |
       map({key:.[0]["эффекты"]["основание"],value:length}) | from_entries)
  }' "$out/каталог.json"
