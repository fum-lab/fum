#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
out=${1:?Укажите новый каталог приложения .app}
source Приложения/FUMA/iOS/профиль.sh.inc "${2:-default}"
mkdir "$out"
src=Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory
keys=Приложения/FUMA/macOS/Sources/FUMTextWindow
rows="$keys/МатрицаДворака.swift"
jq -er -f Приложения/FUMA/iOS/ряды.jq fuma/packages/раскладка-клавиатуры/дворак.json | cmp - "$rows"
arm=Приложения/FUMA/Симуляторы/ARM64
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fum-sheet.XXXXXXXX")
trap 'find "$tmp" -depth -delete' EXIT
bash "$arm/выпустить-жест-листа.sh" > "$tmp/sheet.c"
xcrun --sdk iphonesimulator clang -target arm64-apple-ios17.0-simulator -I "$arm" -O2 -Werror -c "$tmp/sheet.c" -o "$tmp/sheet.o"
xcrun --sdk iphonesimulator swiftc -import-objc-header "$arm/жест-листа.h" "$tmp/sheet.o" "$opt" -swift-version 6 -parse-as-library -target arm64-apple-ios17.0-simulator \
    "$src/РазделениеПоверхностиFUMA.swift" Приложения/FUMA/iOS/Жест.swift Приложения/FUMA/iOS/Лист.swift "$rows" "$keys/РисункиКлавиш.swift" "$keys/ЗнакиКлавиш.swift" -o "$out/FUMA"
pictures="${FUMA_CANVAS_DIR:-$HOME/Library/Application Support/FUMA}"
catalog=fuma/packages/текстовый-буфер/картины.json
jq -er 'if type == "array" and length > 0 and
    (map(."картина") | unique | length) == length and
    all(.[]; (."картина" | test("^[А-Яа-яЁё]+$")) and
        (."текст" | type == "string" and length > 0))
    then .[]."картина" else error("Неверная таблица картин") end' "$catalog" > "$tmp/names"
: > "$tmp/included"
while IFS= read -r image; do
    if [[ -f "$pictures/$image.png" ]]; then
        cp "$pictures/$image.png" "$out/$image.png"
        printf '%s\n' "$image" >> "$tmp/included"
    fi
done < "$tmp/names"
jq --rawfile names "$tmp/included" '($names | split("\n")) as $available |
    map(select(."картина" as $name | $available | index($name) != null))' "$catalog" > "$out/картины.json"
plist="$out/Info.plist"
plutil -create xml1 "$plist"
plutil -insert CFBundleExecutable -string FUMA "$plist"
plutil -insert CFBundleIdentifier -string "$bundle" "$plist"
plutil -insert CFBundleName -string "$name" "$plist"
plutil -insert CFBundlePackageType -string APPL "$plist"
plutil -insert CFBundleVersion -string 1 "$plist"
plutil -insert UILaunchScreen -dictionary "$plist"
codesign --sign - "$out"
