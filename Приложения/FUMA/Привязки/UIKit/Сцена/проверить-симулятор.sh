#!/bin/bash
set -euo pipefail

mode=${3:-}
if [[ $# -lt 2 || $# -gt 3 || ( -n $mode && $mode != --внешнее-нажатие && $mode != --xcuitest && $mode != --рантайм-metal && $mode != --архив-рантайма ) ]]; then
    echo "Использование: $0 ios|visionos UUID-симулятора [--внешнее-нажатие|--xcuitest|--рантайм-metal|--архив-рантайма]" >&2
    exit 64
fi
if [[ ( $mode == --рантайм-metal || $mode == --архив-рантайма ) && $1 != ios ]]; then
    echo "$mode доступен для ios" >&2
    exit 64
fi
case $1 in
    ios) sdk=iphonesimulator; target=arm64-apple-ios27.3-simulator; family=1 ;;
    visionos) sdk=xrsimulator; target=arm64-apple-xros27.3-simulator; family=7 ;;
    *) exit 64 ;;
esac
device=$2
if [[ $mode == --xcuitest && $1 != visionos ]]; then
    echo "--xcuitest доступен для visionos" >&2
    exit 64
fi
dir=$(cd "$(dirname "$0")" && pwd -P)
root=$(cd "$dir/../../../../.." && pwd -P)
shared="$root/Приложения/FUMA/macOS/Sources/FUMTextWindow"
runtime="$root/Прототипы/память-структурирующих-операторов"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fum-scene-simulator.XXXXXXXX")
app="$scratch/Fixture.app"
id="local.fum.scene-fixture.${scratch##*.}"
if [[ $mode == --xcuitest ]]; then
    id=local.fum.spatial-xcui-fixture
fi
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
compile=(xcrun --sdk "$sdk" swiftc -target "$target" -sdk "$sdk_path"
    -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin"
    "$shared/ГеометрияКнопкиСцены.swift" "$shared/ПереходКнопкиСцены.swift" "$shared/ЦветКнопкиСцены.swift" \
    "$dir/ПолотноСцены.swift" "$dir/СеансСцены.swift" "$dir/ПространственноеПолотно.swift" \
    "$dir/Проверка/Проверка.swift" \
    "$dir/Проверка/ПрофильВычисленияFUMA.swift" \
    "$bin/FUMStructuringOperatorMemory.o" "$bin/МодельГлифа.o")
if [[ $mode == --архив-рантайма ]]; then
    archive_build=(swift build --jobs 3 --package-path "$root/Приложения/FUMA/Packages/КонтейнерНаблюдений"
        --scratch-path "$scratch/archive-build" --triple "$target" --sdk "$sdk_path")
    "${archive_build[@]}" --target КонтейнерНаблюдений
    archive_bin=$("${archive_build[@]}" --show-bin-path)
    map=$(find "$scratch/archive-build" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
    [[ -f "$map" ]]
    compile+=(-D FUMA_SCENE_ARCHIVE -I "$archive_bin" -Xcc "-fmodule-map-file=$map"
        "$dir/Проверка/АрхивВычисленияFUMA.swift"
        "$archive_bin/КонтейнерНаблюдений.o" "$archive_bin/CFUMArchivePOSIX.o")
fi
"${compile[@]}" -o "$app/Fixture"
xcrun simctl install "$device" "$app"
trap 'xcrun simctl terminate "$device" "$id" >/dev/null 2>&1 || true' EXIT
if [[ $mode == --архив-рантайма ]]; then
    data=$(xcrun simctl get_app_container "$device" "$id" data)
    archive_file="$data/Documents/Архив-вычисления/сегмент.fumobs"
    запустить_шаг() {
        local phase=$1 report="$data/Documents/runtime-archive-$1.json"
        SIMCTL_CHILD_FUMA_SCENE_RUNTIME_ARCHIVE="$phase" xcrun simctl launch "$device" "$id"
        for ((attempt = 0; attempt < 30; attempt++)); do
            if [[ -f "$data/Documents/runtime-archive-error.txt" ]]; then
                cat "$data/Documents/runtime-archive-error.txt" >&2
                return 1
            fi
            if [[ -f "$report" ]]; then
                cp "$report" "$scratch/"
                xcrun simctl terminate "$device" "$id"
                return 0
            fi
            sleep 1
        done
        echo "Не записан результат шага $phase" >&2
        return 1
    }
    запустить_шаг запись
    installed=$(xcrun simctl get_app_container "$device" "$id" app)
    original="$installed/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle/Определения/UTF-8-в-UTF-32LE.json"
    [[ -f "$original" ]]
    mv -- "$original" "$scratch/исходное-определение.json"
    sha=$(shasum -a 256 < "$archive_file")
    for phase in повтор отказ; do
        запустить_шаг "$phase"
        [[ $(shasum -a 256 < "$archive_file") == "$sha" ]]
    done
    runtime_env=()
    for key in SIMULATOR_ROOT IPHONE_SIMULATOR_ROOT DYLD_ROOT_PATH DYLD_SHARED_CACHE_DIR \
        CFFIXED_USER_HOME SIMULATOR_SHARED_RESOURCES_DIRECTORY; do
        value=$(xcrun simctl getenv "$device" "$key")
        [[ -n "$value" ]]
        runtime_env+=("$key=$value")
    done
    if /usr/bin/env "${runtime_env[@]}" "$installed/Fixture" \
        --автономный-повтор "$data/Documents" 2>"$scratch/проверка-сети.log"; then
        echo 'Контрольный процесс неожиданно лишён сети' >&2
        exit 1
    fi
    grep -Fxq 'Автономный повтор: сетьДоступна' "$scratch/проверка-сети.log"
    /usr/bin/sandbox-exec -p '(version 1) (allow default) (deny network*)' \
        /usr/bin/env "${runtime_env[@]}" "$installed/Fixture" --автономный-повтор "$data/Documents"
    [[ $(shasum -a 256 < "$archive_file") == "$sha" ]]
    cp "$data/Documents/runtime-archive-автономно.json" "$scratch/"
    jq -es 'map(.["режим"]) == ["запись","повтор","отказ","автономно"] and (map(.pid) | unique | length) == 4 and
        all(.[]; .["записей"] == 1 and .["результат"] == [65,0,0,0,81,4,0,0,66,246,1,0]) and
        (map(.["хэшЦепочки"]) | unique | length) == 1 and
        map(.["сетьЗапрещена"]) == [false,false,false,true]' \
        "$scratch/"runtime-archive-{запись,повтор,отказ,автономно}.json >/dev/null
    printf 'SHA-256 неизменного сегмента %s\n' "${sha%% *}"
    jq -cs . "$scratch/"runtime-archive-{запись,повтор,отказ,автономно}.json
    exit 0
fi
touch "$scratch/start"
attempts=30
if [[ $mode == --xcuitest ]]; then
    xcodebuild -project "$dir/Проверка/XCUI/Probe.xcodeproj" -scheme Probe \
        -destination "id=$device" -derivedDataPath "$scratch/xcui" \
        -parallel-testing-enabled NO test -quiet
elif [[ $mode == --внешнее-нажатие ]]; then
    attempts=90
    SIMCTL_CHILD_FUMA_SCENE_EXTERNAL_CLICK=1 xcrun simctl launch "$device" "$id"
elif [[ $mode == --рантайм-metal ]]; then
    SIMCTL_CHILD_FUMA_SCENE_RUNTIME_METAL=1 xcrun simctl launch "$device" "$id"
else
    xcrun simctl launch "$device" "$id"
fi
data=$(xcrun simctl get_app_container "$device" "$id" data)
save_gesture() {
    if [[ "$data/Documents/gesture.json" -nt "$scratch/start" ]]; then
        cp "$data/Documents/gesture.json" "$scratch/gesture.json"
    fi
}
ready_reported=0
for ((attempt = 0; attempt < attempts; attempt++)); do
    if [[ $mode == --рантайм-metal && "$data/Documents/runtime-metal-error.txt" -nt "$scratch/start" ]]; then
        cat "$data/Documents/runtime-metal-error.txt" >&2
        exit 1
    fi
    if [[ $ready_reported == 0 && "$data/Documents/ready" -nt "$scratch/start" ]]; then
        echo "Полотно готово к внешнему нажатию" >&2
        ready_reported=1
    fi
    if [[ "$data/Documents/result.json" -nt "$scratch/start" ]]; then
        save_gesture
        if [[ $mode == --xcuitest ]]; then
            jq -e 'length == 3 and .[2] == 1' "$scratch/gesture.json" >/dev/null
        fi
        cp "$data/Documents/"{result.json,до.rgba,после.rgba} "$scratch/"
        if [[ $mode == --рантайм-metal ]]; then
            cp "$data/Documents/runtime-metal.json" "$scratch/"
            jq -e '.["выходUTF32LE"] == [65,0,0,0,81,4,0,0,66,246,1,0] and
                   .["metalДоBGRA"] == [96,48,16,255] and .["metalПослеBGRA"] == [64,144,16,255]' \
                "$scratch/runtime-metal.json" >/dev/null
            cat "$scratch/runtime-metal.json"
            printf '\n'
        fi
        jq -e 'select(.["редакция"] == [2])' "$scratch/result.json"
        exit 0
    fi
    sleep 1
done
save_gesture
echo "Симулятор не записал результат проверки" >&2
exit 1
