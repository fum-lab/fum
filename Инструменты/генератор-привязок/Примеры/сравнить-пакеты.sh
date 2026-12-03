#!/bin/bash
# Из корня FUM. Измеряем приложение с одним и тем же списком регистраций.
set -euo pipefail
root=$(pwd -P)
scratch=${1:?Нужен постоянный абсолютный каталог сборки SwiftPM}
shift
[[ $scratch == /* && $# -gt 0 ]] || exit 2
example="$root/Инструменты/генератор-привязок/Примеры/ПакетыSDK"
measure="$root/Приложения/FUMA/Привязки/AppKit/Сцена/MCP/измерить-сборку.sh"
swift build --package-path "$root" --scratch-path "$root/.fum-sdk/dispatch-build" --jobs 3 --product фум-привязки
gen="$root/.fum-sdk/dispatch-build/debug/фум-привязки"
echo 'Генерация'
/usr/bin/time -p "$gen" --сравнить-пакеты-sdk "$root/Приложения/FUMA" "$example" "$@"

# Ожидание строим по порядку исходного выпуска и номерам частей независимо
# от точек подключения и порядка, который выдаст исполняемый файл.
expected() {
  local module stem n file
  while IFS=/ read -r module stem; do
    [[ -d $example/Modules/Parts/Bind$module ]] || continue
    n=0
    while :; do
      file="$example/Modules/Parts/Bind$module/Sources/${stem%.swift}_$n.swift"
      [[ -f $file ]] || break
      awk -F'"' '/^        добавить/ {print $2}' "$file" || return 1
      n=$((n+1))
    done
    (( n > 0 )) || return 1
  done < "$root/Приложения/FUMA/Привязки/Библиотеки/цели/arm64-apple-macos27.3.txt"
}
keys=$(expected)
[[ -n $keys ]]
printf '%s\n' "$keys" | wc -l
printf '%s\n' "$keys" | shasum -a 256

build() {
  local tag=$1 package=$2 dir="$scratch/$1" map
  local -a command maps prefix
  command=(/usr/bin/time -p swift build --package-path "$package" --scratch-path "$dir" --jobs 3 -c debug --product Probe)
  echo "Схема $tag"
  if [[ -x "$dir/debug/Probe" ]]; then
    maps=("$dir"/out/Intermediates.noindex/*.build/Debug/*.build/Objects-normal/arm64/*-OutputFileMap.json)
    [[ -s ${maps[0]} ]] || { echo 'Нет карт SwiftPM для сравнения' >&2; return 2; }
    prefix=("${maps[0]%/*}")
    for map in "${maps[@]:1}"; do prefix+=(--также "${map%/*}"); done
    bash "$measure" "${prefix[@]}" "${command[@]}"
  else
    "${command[@]}"
  fi
  "$dir/debug/Probe" | cmp - <(printf '%s\n' "$keys")
  echo "Схема $tag воспроизвела все ключи по порядку"
}
build A "$example"
build B "$example/Modules"
build C "$example/Modules/Parts/Probe"
