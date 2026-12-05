#!/bin/bash
# Запуск из корня FUM на Apple Silicon с установленным SDK macOS.
set -euo pipefail
generator=${1:?Укажите путь к фум-привязки}
out=${2:?Укажите новый каталог результата}
[[ $# == 2 && -x "$generator" && $(uname -m) == arm64 ]]
base=Приложения/FUMA/Привязки
release="$base/Swift/Double-Linux-ARM64"
source=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
mkdir "$out"
"$generator" --выборка-библиотеки-sdk "$base/Библиотеки" Swift \
  подключитьDoubleLinux "$release/ключи.json" > "$out/Double.swift"
cp "$release/"{ключи.json,примеры.jq,SHA256SUMS} "$out/"
(cd "$out"; shasum -a 256 -c SHA256SUMS)
export SDKROOT=$(xcrun --sdk macosx --show-sdk-path)
swiftc=$(xcrun --sdk macosx --find swiftc)
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -whole-module-optimization -target arm64-apple-macos14.0 -D FUMA_CHECKED_FLOATS \
  "$source/"{КаталогAPI,ПотокНативныхВызовов}.swift "$sim/"{ПривязкиAPI,Минимум,main}.swift \
  "$out/Double.swift" -o "$out/fum"
bash "$release/проверить.sh" "$swiftc" "$out/fum" "$out/ответы"
