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
  даты|date-essentials|data|url-components)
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
directory=$(jq -r '.["каталог"]' <<< "$release")
checker=$(jq -r '.["проверка"]' <<< "$release")
definition=$(jq -r '.["определение"] // empty' <<< "$release")
[[ -z "$definition" ]] || flags+=(-D "$definition")
mkdir "$out"
file=
if jq -e 'has("выборка")' <<< "$release" >/dev/null; then
  IFS=$'\t' read -r module entry keys file namespace < <(
    jq -r '.["выборка"] | [.["модуль"], .["подключение"], .["ключи"], .["файл"],
      (.["пространствоКлючей"] // .["модуль"])] | @tsv' <<< "$release")
  [[ -n "$namespace" ]]
  "$generator" --выборка-библиотеки-sdk "$base/Библиотеки" "$module" "$entry" \
    "$base/$directory/$keys" "$namespace" > "$out/$file"
fi
while IFS= read -r artifact; do
  cp "$base/$directory/$artifact" "$out/"
done < <(jq -r '.["файлы"][]' <<< "$release")
while IFS= read -r companion; do
  [[ "$companion" == "$file" ]] || cp "$base/$directory/$companion" "$out/"
  files+=("$out/$companion")
done < <(jq -r '.["исходники"][]' <<< "$release")
if [[ -f "$out/SHA256SUMS" ]]; then
  (cd "$out"; shasum -a 256 -c SHA256SUMS)
fi
export SDKROOT=$(xcrun --sdk macosx --show-sdk-path)
swiftc=$(xcrun --sdk macosx --find swiftc)
"$swiftc" "${flags[@]}" "${files[@]}" -o "$out/fum"
bash "$base/$directory/$checker" "$swiftc" "$out/fum" "$out/ответы"
