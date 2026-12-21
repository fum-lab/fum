#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
out=${1:?Укажите новый каталог приложения .app}
mkdir "$out"
rows="$out/../Дворак-$(basename "$out").swift"
(set -C; jq -er -f Приложения/FUMA/iOS/ряды.jq fuma/packages/раскладка-клавиатуры/дворак.json > "$rows")
src=Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory
keys=Приложения/FUMA/macOS/Sources/FUMTextWindow
xcrun --sdk iphonesimulator swiftc -swift-version 6 -parse-as-library -target arm64-apple-ios17.0-simulator \
    "$src/РазделениеПоверхностиFUMA.swift" Приложения/FUMA/iOS/Жест.swift Приложения/FUMA/iOS/Лист.swift "$rows" "$keys/РисункиКлавиш.swift" "$keys/ЗнакиКлавиш.swift" -o "$out/FUMA"
plist="$out/Info.plist"
plutil -create xml1 "$plist"
plutil -insert CFBundleExecutable -string FUMA "$plist"
plutil -insert CFBundleIdentifier -string fum.app.sheet.simulator "$plist"
plutil -insert CFBundleName -string FUMA "$plist"
plutil -insert CFBundlePackageType -string APPL "$plist"
plutil -insert CFBundleVersion -string 1 "$plist"
plutil -insert UILaunchScreen -dictionary "$plist"
codesign --sign - "$out"
