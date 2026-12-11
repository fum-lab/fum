#!/bin/bash
set -euo pipefail

pose_dir=$(cd "$(dirname "$0")" && pwd -P)
repo_dir=$(cd "$pose_dir/../../../../.." && pwd -P)
scratch=$(mktemp -d)
scratch=$(cd "$scratch" && pwd -P)
echo "Память и отчёт: $scratch"
if [[ $# -gt 1 ]]; then
    echo "Использование: $0 [UUID-симулятора-visionOS]" >&2
    exit 64
fi
compile=(swiftc)
if [[ $# == 1 ]]; then
    sdk=$(xcrun --sdk xrsimulator --show-sdk-path)
    target=arm64-apple-xros27.3-simulator
    compile=(xcrun --sdk xrsimulator swiftc -target "$target" -sdk "$sdk")
fi
runtime=(swift build --jobs 3 --package-path "$repo_dir/Прототипы/память-структурирующих-операторов" --scratch-path "$scratch/runtime")
archive=(swift build --jobs 3 --package-path "$repo_dir/Приложения/FUMA/Packages/КонтейнерНаблюдений" --scratch-path "$scratch/archive")
if [[ $# == 1 ]]; then
    runtime+=(--triple "$target" --sdk "$sdk")
    archive+=(--triple "$target" --sdk "$sdk")
fi
"${runtime[@]}" --target FUMStructuringOperatorMemory
"${archive[@]}" --target КонтейнерНаблюдений
r=$("${runtime[@]}" --show-bin-path)
a=$("${archive[@]}" --show-bin-path)
map=$(find "$scratch/archive" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
[[ -f $map ]]
compile+=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors
    -I "$r" -I "$a" -Xcc "-fmodule-map-file=$map"
    "$pose_dir/"{НаблюдениеПозы,ПамятьПозыСцены}.swift
    "$r/"{FUMStructuringOperatorMemory,МодельГлифа}.o
    "$a/"{КонтейнерНаблюдений,CFUMArchivePOSIX}.o)

if [[ $# == 0 ]]; then
    "${compile[@]}" "$pose_dir/СверитьПамять.swift" -o "$scratch/сверка"
    mkdir "$scratch/сегмент"
    "$scratch/сверка" запись "$scratch/сегмент" "$pose_dir/переход.json" "$pose_dir/позы.jsonl"
    hash=$(shasum -a 256 < "$scratch/сегмент/сегмент.fumobs")
    "$scratch/сверка" повтор "$scratch/сегмент"
    [[ $(shasum -a 256 < "$scratch/сегмент/сегмент.fumobs") == "$hash" ]]
    echo "SHA-256 сегмента: $hash"
    exit 0
fi

device=$1
shared="$repo_dir/Приложения/FUMA/Привязки/UIKit/Сцена"
app="$scratch/Fixture.app"
id="local.fum.pose-fixture.${scratch##*.}"
mkdir "$app"
cp "$repo_dir/Приложения/FUMA/Привязки/UIKit/Сцена/Проверка/Info.plist" "$app/Info.plist"
plutil -replace CFBundleIdentifier -string "$id" "$app/Info.plist"
plutil -insert UIDeviceFamily -json '[7]' "$app/Info.plist"
cp "$pose_dir/"{переход.json,позы.jsonl} "$app/"
cp -R "$r/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" "$app/"
"${compile[@]}" "$pose_dir/"{АдаптерARKit,МаркерПозы,ПроверкаСценыПозы}.swift "$shared/Проверка/ЗапретСети.swift" -o "$app/Fixture"
codesign --force --sign - "$app"
xcrun simctl install "$device" "$app"
trap 'xcrun simctl terminate "$device" "$id" >/dev/null 2>&1 || true' EXIT
installed=$(xcrun simctl get_app_container "$device" "$id" app)
data=$(xcrun simctl get_app_container "$device" "$id" data)
documents="$data/Documents"
segment="$documents/Архив-позы/сегмент.fumobs"
run_phase() {
    local phase=$1
    SIMCTL_CHILD_FUMA_POSE_PHASE="$phase" xcrun simctl launch "$device" "$id" > "$scratch/$phase-pid.txt"
    cat "$scratch/$phase-pid.txt"
    for ((attempt = 0; attempt < 30; attempt++)); do
        if [[ -f "$documents/ошибка.txt" ]]; then
            cat "$documents/ошибка.txt" >&2
            return 1
        fi
        if [[ -f "$documents/кадры.json" ]]; then
            xcrun simctl terminate "$device" "$id"
            mv "$documents/кадры.json" "$scratch/$phase.json"
            mv "$documents/позы-сцены.json" "$scratch/$phase-позы.json"
            return 0
        fi
        sleep 1
    done
    echo "Не записано наблюдение RealityKit: $phase" >&2
    return 1
}
run_phase запись
hash=$(shasum -a 256 < "$segment")
mv "$installed/переход.json" "$installed/позы.jsonl" "$scratch/"
run_phase повтор
cmp "$scratch/запись.json" "$scratch/повтор.json"
source "$shared/автономный-процесс.sh"
проверить_автономный_процесс "$device" "$installed/Fixture" "$documents" "$scratch/проверка-сети.log"
mv "$documents/позы-автономно.json" "$scratch/автономно-позы.json"
cmp "$scratch/запись-позы.json" "$scratch/повтор-позы.json"
cmp "$scratch/повтор-позы.json" "$scratch/автономно-позы.json"
[[ $(shasum -a 256 < "$segment") == "$hash" ]]
[[ $(awk '{print $NF}' "$scratch/запись-pid.txt") != "$(awk '{print $NF}' "$scratch/повтор-pid.txt")" ]]
cat "$scratch/повтор.json"
printf '\nSHA-256 сегмента: %s\n' "$hash"
