#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/Библиотеки"
case "${1:-}" in
  macosx) target=arm64-apple-macos27.3 ;;
  iphoneos) target=arm64-apple-ios27.3 ;;
  iphonesimulator) target=arm64-apple-ios27.3-simulator ;;
  appletvos) target=arm64-apple-tvos27.3 ;;
  appletvsimulator) target=arm64-apple-tvos27.3-simulator ;;
  xros) target=arm64-apple-xros27.3 ;;
  xrsimulator) target=arm64-apple-xros27.3-simulator ;;
  *) exit 2 ;;
esac
shasum -a256 -c SHA256SUMS >/dev/null
sdk=$(xcrun --sdk "$1" --show-sdk-path)
src=../../macOS/Sources/ИсполнениеОператора
cache=../../../../.fum-sdk/"$target"/library-cache
xcrun --sdk "$1" swiftc -typecheck -whole-module-optimization \
  -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -module-name ПроверкаFUMA -sdk "$sdk" -target "$target" -module-cache-path "$cache" \
  "$src"/{КаталогAPI,ПотокНативныхВызовов}.swift ../../Симуляторы/main.swift \
  "@цели/$target.txt"
echo "$target OK"
