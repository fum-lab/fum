#!/bin/bash
set -euo pipefail

if [[ $# != 2 && ! ( $# == 3 && $3 == --внешнее-нажатие ) ]]; then
    echo "Использование: $0 ios|visionos UUID-симулятора [--внешнее-нажатие]" >&2
    exit 64
fi
case $1 in
    ios) sdk=iphonesimulator; target=arm64-apple-ios27.3-simulator; family=1 ;;
    visionos) sdk=xrsimulator; target=arm64-apple-xros27.3-simulator; family=7 ;;
    *) exit 64 ;;
esac
device=$2
dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$dir/../../../../.." && pwd -P)
shared="$root/Приложения/FUMA/macOS/Sources/FUMTextWindow"
runtime="$root/Прототипы/память-структурирующих-операторов"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fum-scene-simulator.XXXXXXXX")
app="$scratch/Fixture.app"
id="local.fum.scene-fixture.${scratch##*.}"
mkdir "$app"
echo "Сборка и отчёт: $scratch" >&2

sdk_path=$(xcrun --sdk "$sdk" --show-sdk-path)
build=(swift build --jobs 3 --package-path "$runtime" --scratch-path "$scratch/build"
       --triple "$target" --sdk "$sdk_path")
"${build[@]}" --target FUMStructuringOperatorMemory
bin=$("${build[@]}" --show-bin-path)
cp "$dir/Проверка/Info.plist" "$app/Info.plist"
plutil -replace CFBundleIdentifier -string "$id" "$app/Info.plist"
plutil -insert UIDeviceFamily -json "[$family]" "$app/Info.plist"
cp "$root/fuma/packages/переход-сцены/определение.json" "$app/переход-сцены.json"
cp -R "$bin/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" "$app/"
xcrun --sdk "$sdk" swiftc -target "$target" -sdk "$sdk_path" \
    -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" \
    "$shared/ГеометрияКнопкиСцены.swift" "$shared/ПереходКнопкиСцены.swift" "$shared/ЦветКнопкиСцены.swift" \
    "$dir/ПолотноСцены.swift" "$dir/СеансСцены.swift" "$dir/ПространственноеПолотно.swift" \
    "$dir/Проверка/Проверка.swift" \
    "$bin/FUMStructuringOperatorMemory.o" "$bin/МодельГлифа.o" -o "$app/Fixture"
xcrun simctl install "$device" "$app"
attempts=30
if [[ ${3:-} == --внешнее-нажатие ]]; then
    attempts=90
    SIMCTL_CHILD_FUMA_SCENE_EXTERNAL_CLICK=1 xcrun simctl launch "$device" "$id"
else
    xcrun simctl launch "$device" "$id"
fi
trap 'xcrun simctl terminate "$device" "$id" >/dev/null 2>&1 || true' EXIT
data=$(xcrun simctl get_app_container "$device" "$id" data)
save_gesture() {
    if [[ -f "$data/Documents/gesture.json" ]]; then
        cp "$data/Documents/gesture.json" "$scratch/gesture.json"
    fi
}
ready_reported=0
for ((attempt = 0; attempt < attempts; attempt++)); do
    if [[ $ready_reported == 0 && -f "$data/Documents/ready" ]]; then
        echo "Полотно готово к внешнему нажатию" >&2
        ready_reported=1
    fi
    if [[ -f "$data/Documents/result.json" ]]; then
        save_gesture
        cp "$data/Documents/"{result.json,до.rgba,после.rgba} "$scratch/"
        jq -e 'select(.["редакция"] == [2])' "$scratch/result.json"
        exit 0
    fi
    sleep 1
done
save_gesture
echo "Симулятор не записал результат проверки" >&2
exit 1
