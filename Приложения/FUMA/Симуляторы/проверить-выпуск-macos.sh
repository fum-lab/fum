#!/bin/bash
# Запуск из корня FUM на Apple Silicon с установленным SDK macOS.
set -euo pipefail
name=${1:?Укажите выпуск привязок}
generator=${2:?Укажите путь к фум-привязки}
out=${3:?Укажите новый каталог результата}
[[ $# == 3 && -x "$generator" && $(uname -m) == arm64 ]]

base=Приложения/FUMA/Привязки
source=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
files=("$source/"{КаталогAPI,ПотокНативныхВызовов}.swift "$sim/"{ПривязкиAPI,Минимум,main}.swift)
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors
       -whole-module-optimization)
case "$name" in
  double|uuid) flags+=(-target arm64-apple-macos14.0) ;;
  целые)
    files+=("$source/"{КортежиSwift,Последовательности}.swift)
    flags+=(-target arm64-apple-macos15.0 -D FUMA_TUPLES -D FUMA_SEQUENCE)
    ;;
  date-essentials|data|url-components)
    portable=$(bash "$sim/проверить.sh" --подготовить-foundation)
    files+=("$source/"{СловариFoundation,МножестваFoundation}.swift "$portable/ПереносимыеТипы.swift")
    flags+=(-target arm64-apple-macos27.3 -D FUMA_PORTABLE)
    if [[ "$name" == data ]]; then
      files+=("$source/"{ДанныеBase64,КодировкиСтрок}.swift)
      flags+=(-D FUMA_DATA)
    fi
    ;;
  *) exit 2 ;;
esac
release=$(jq -ce -f "$sim/проверить-выпуски-linux.jq" "$sim/выпуски-linux.json" |
  jq -ce --arg name "$name" '.[] | select(.["имя"] == $name)')
IFS=$'\t' read -r directory checker definition module entry keys file namespace < <(
  jq -r '[.["каталог"], .["проверка"], .["определение"],
    (.["выборка"] | .["модуль"], .["подключение"], .["ключи"], .["файл"], (.["пространствоКлючей"] // .["модуль"]))] | @tsv' <<< "$release")
[[ -n "$namespace" ]]
mkdir "$out"
"$generator" --выборка-библиотеки-sdk "$base/Библиотеки" "$module" "$entry" \
  "$base/$directory/$keys" "$namespace" > "$out/$file"
while IFS= read -r artifact; do
  cp "$base/$directory/$artifact" "$out/"
done < <(jq -r '.["файлы"][]' <<< "$release")
while IFS= read -r companion; do
  [[ "$companion" == "$file" ]] || cp "$base/$directory/$companion" "$out/"
  files+=("$out/$companion")
done < <(jq -r '.["исходники"][]' <<< "$release")
(cd "$out"; shasum -a 256 -c SHA256SUMS)
export SDKROOT=$(xcrun --sdk macosx --show-sdk-path)
swiftc=$(xcrun --sdk macosx --find swiftc)
"$swiftc" "${flags[@]}" -D "$definition" "${files[@]}" -o "$out/fum"
bash "$base/$directory/$checker" "$swiftc" "$out/fum" "$out/ответы"
