#!/bin/bash
# Из корня FUM. Первое и повторное время включают весь вызов SwiftPM.
set -euo pipefail
[[ $# == 1 && $1 == /* ]] || { echo 'Укажите абсолютный корень для сборок SwiftPM' >&2; exit 2; }
scratch=$1
out="$scratch/сравнение"
verify=Инструменты/генератор-привязок/Примеры/сверить-пакеты.sh
swift --version
xcrun --show-sdk-version
swift build --package-path . --scratch-path .fum-sdk/dispatch-build --jobs 3 --product фум-привязки
gen=.fum-sdk/dispatch-build/debug/фум-привязки
/usr/bin/time -p "$gen" --сравнить-пакеты-sdk Приложения/FUMA "$out" --все
for scheme in B C; do
  path="$out/Modules"
  if [[ $scheme == C ]]; then path="$path/Parts/Probe"; fi
  for pass in 1 2; do
    echo "Схема $scheme, запуск $pass"
    /usr/bin/time -p swift build --package-path "$path" --scratch-path "$scratch/$scheme" --jobs 3 -c debug --product Probe
    bash "$verify" "$scratch/$scheme/debug/Probe"
  done
done
