#!/bin/bash
# Из корня FUM. Аргумент — UUID уже загруженного выделенного симулятора iOS.
set -euo pipefail
if [[ $# != 1 || ! $1 =~ ^[0-9A-Fa-f]{8}(-[0-9A-Fa-f]{4}){3}-[0-9A-Fa-f]{12}$ ]]; then
  echo 'Нужен UUID симулятора iOS' >&2
  exit 64
fi
id=$1
bundle=org.fum.ThreeExecutorsProbe
p=fuma/packages/три-исполнителя
proj=Прототипы/память-структурирующих-операторов
scratch="$PWD/.fum-sdk/граф-три-исполнителя"
run="$scratch/debug/FUMStructuringOperatorMemoryProbe"
minimum=$(plutil -extract MinimumOSVersion raw "$p/Info.plist")
[[ $minimum == 27.0 && $(xcrun --sdk iphonesimulator --show-sdk-version) == 27.* ]] || exit 2
xcrun simctl list devices available -j | jq -e --arg id "$id" '
  [.devices | to_entries[] | select(.key | startswith("com.apple.CoreSimulator.SimRuntime.iOS-27-")) | .value[]
   | select(.udid == $id) | .state] == ["Booted"]' >/dev/null
vacant() {
  xcrun simctl listapps "$id" | plutil -convert json -o - - |
    jq -e --arg b "$bundle" 'type == "object" and (has($b) | not)' >/dev/null
}
vacant
swift test --package-path "$proj" --scratch-path "$scratch" --jobs 3 \
  --filter 'ТриИсполнителя|ПроверкиГрафаJSON|ПроверкиКомпозиции' >&2
swift build --package-path "$proj" --scratch-path "$scratch" --jobs 3 \
  --product FUMStructuringOperatorMemoryProbe >&2
release=$("$run" исполнить --определение "$p/переводчик.json" --вход текст < "$p/программа.json" | jq -e '."результат"."значение" | fromjson')
printf '%s\n' "$release" | jq -ej '.swift' | cmp - "$p/Вычисление.swift"
printf '%s\n' "$release" | jq -e '.wasm' | cmp - "$p/модуль.json"
printf '%s\n' "$release" | jq -ej '.arm64' | cmp - "$p/Вычисление.s"
sdk=$(xcrun --sdk iphonesimulator --show-sdk-path)
triple=arm64-apple-ios$minimum-simulator
swift build --package-path "$proj" --scratch-path "$scratch/ios" --jobs 3 -c release --target FUMStructuringOperatorMemory --triple "$triple" --sdk "$sdk" -Xswiftc -sdk -Xswiftc "$sdk" -Xcc -isysroot -Xcc "$sdk" >&2
prod="$scratch/ios/out/Products/Release-iphonesimulator"
app="$scratch/Probe.app"
mkdir -p "$app"
cp "$p"/{Info.plist,программа.json,переводчик.json,входы.json,модуль.json,мост.js} "$app/"
cp "$p/Вычисление.swift" "$app/исходник.txt"
cp "$p/Вычисление.s" "$app/ассемблер.txt"
cp -R "$prod/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" "$app/"
xcrun --sdk iphonesimulator clang -target "$triple" -isysroot "$sdk" \
  -c "$p/Вычисление.s" -o "$scratch/Вычисление.o"
xcrun --sdk iphonesimulator swiftc -O -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -target "$triple" -sdk "$sdk" \
  -parse-as-library -module-name Probe -I "$prod" "$p/Сверка.swift" "$p/Вычисление.swift" \
  -import-objc-header "$p/ARM64/Вызов.h" "$scratch/Вычисление.o" \
  "$prod/FUMStructuringOperatorMemory.o" "$prod/МодельГлифа.o" -o "$app/Probe"
xcrun vtool -show-build "$app/Probe" | awk -v v="$minimum" '$1=="platform" && $2=="IOSSIMULATOR" {p++} $1=="minos" && $2==v {m++} END{exit !(p==1 && m==1)}'
codesign --force --sign - "$app"
vacant
xcrun simctl install "$id" "$app" >&2
result=$(xcrun simctl launch --console "$id" "$bundle" |
  awk '/^FUMA_RESULT / {sub(/^FUMA_RESULT /, ""); print; n++} END{if(n!=1) exit 1}')
report=$(printf '%s\n' "$result" | jq -e --slurpfile cases "$p/входы.json" '
  select(."схема" == "fuma.сверка-трёх-исполнителей.1" and ."симулятор" == true
    and (."серии" | map(."вызовы")) == [120,120000]
    and (."проверки" | length) == 9
    and (."проверки" | map(."вход")) == ($cases[0] | map(."вход"))
    and (."проверки" | map(."ожидание")) == ($cases[0] | map(if ."ответ" == null then "отказ" else (."ответ"|tostring) end))
    and all(."проверки"[]; ."граф" == ."ожидание" and .swift == ."ожидание"
      and .wasm == ."ожидание" and .arm64 == ."ожидание"))')
installed=$(xcrun simctl get_app_container "$id" "$bundle" app)
cmp "$installed/Probe" "$app/Probe"
xcrun simctl uninstall "$id" "$bundle"
printf '%s\n' "$report"
