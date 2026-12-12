#!/bin/bash
set -euo pipefail

сверить_хэш_сегмента() {
    local path=$1 expected=$2 actual
    if ! actual=$(shasum -a 256 < "$path") || [[ ${actual%% *} != "$expected" ]]; then
        printf 'Не совпал SHA-256 сегмента: %s\n' "$path" >&2
        exit 65
    fi
}

readonly first_sha='a88c4dfb1dbd465775b2b6b2a6ec9b1389761467bafcaac6df0851892d95eca7'
readonly second_sha='cd39d00eb607ddee5a6f4fed2a31a7c1b67aecb901098eb5077fb0b920a3d8fe'
if [[ ${1:-} == --сверить-архив ]]; then
    [[ $# == 2 || $# == 3 ]] || exit 64
    сверить_хэш_сегмента "$2" "$first_sha"
    if [[ $# == 3 ]]; then
        сверить_хэш_сегмента "$3" "$second_sha"
    fi
    exit 0
fi

mode=${3:-}
if [[ $# -lt 2 || $# -gt 3 || ( -n $mode && $mode != --внешнее-нажатие && $mode != --xcuitest && $mode != --рантайм-metal && $mode != --архив-рантайма && $mode != --обмен-архивом ) ]]; then
    echo "Использование: $0 ios|visionos UUID-симулятора [--внешнее-нажатие|--xcuitest|--рантайм-metal|--архив-рантайма|--обмен-архивом]" >&2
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
scratch=$(cd -- "$scratch" && pwd -P)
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
if [[ $mode == --архив-рантайма || $mode == --обмен-архивом ]]; then
    archive_build=(swift build --jobs 3 --package-path "$root/Приложения/FUMA/Packages/КонтейнерНаблюдений"
        --scratch-path "$scratch/archive-build" --triple "$target" --sdk "$sdk_path")
    "${archive_build[@]}" --target КонтейнерНаблюдений
    archive_bin=$("${archive_build[@]}" --show-bin-path)
    map=$(find "$scratch/archive-build" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
    test -f "$map"
    compile+=(-D FUMA_SCENE_ARCHIVE -I "$archive_bin" -Xcc "-fmodule-map-file=$map"
        "$dir/Проверка/АрхивВычисленияFUMA.swift" "$dir/Проверка/ЗапретСети.swift"
        "$archive_bin/КонтейнерНаблюдений.o" "$archive_bin/CFUMArchivePOSIX.o")
fi
"${compile[@]}" -o "$app/Fixture"
if [[ $mode == --обмен-архивом ]]; then
    mac_runtime=(swift build --jobs 3 --package-path "$runtime" --scratch-path "$scratch/mac-runtime")
    mac_archive=(swift build --jobs 3 --package-path "$root/Приложения/FUMA/Packages/КонтейнерНаблюдений"
        --scratch-path "$scratch/mac-archive")
    "${mac_runtime[@]}" --target FUMStructuringOperatorMemory
    "${mac_archive[@]}" --target КонтейнерНаблюдений
    mac_bin=$("${mac_runtime[@]}" --show-bin-path)
    mac_archive_bin=$("${mac_archive[@]}" --show-bin-path)
    mac_map=$(find "$scratch/mac-archive" -path '*/GeneratedModuleMaps*/CFUMArchivePOSIX.modulemap' -print)
    test -f "$mac_map"
    xcrun --sdk macosx swiftc -target arm64-apple-macosx14.0 -swift-version 6 \
        -strict-concurrency=complete -warnings-as-errors -I "$mac_bin" -I "$mac_archive_bin" \
        -Xcc "-fmodule-map-file=$mac_map" "$dir/Проверка/ПродолжитьАрхивНаУзле.swift" \
        "$dir/Проверка/АрхивВычисленияFUMA.swift" "$dir/Проверка/ЗапретСети.swift" "$dir/Проверка/ПрофильВычисленияFUMA.swift" \
        "$shared/ЦветКнопкиСцены.swift" "$mac_bin/FUMStructuringOperatorMemory.o" "$mac_bin/МодельГлифа.o" \
        "$mac_archive_bin/КонтейнерНаблюдений.o" "$mac_archive_bin/CFUMArchivePOSIX.o" -o "$scratch/узел-macos"
fi
xcrun simctl install "$device" "$app"
trap 'xcrun simctl terminate "$device" "$id" >/dev/null 2>&1 || true' EXIT
if [[ $mode == --архив-рантайма || $mode == --обмен-архивом ]]; then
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
    сверить_хэш_сегмента "$archive_file" "$first_sha"
    if [[ $mode == --обмен-архивом ]]; then
        mac_root="$scratch/Архив-macOS"
        bad_root="$scratch/Архив-подмена"
        incoming="$data/Documents/Архив-возврата"
        mkdir -m 700 "$mac_root" "$bad_root" "$incoming"
        original_size=$(stat -f %z "$archive_file")
        cp "$archive_file" "$mac_root/сегмент.fumobs"
        cp "$archive_file" "$bad_root/сегмент.fumobs"
        printf 'X' | dd of="$bad_root/сегмент.fumobs" bs=1 count=1 conv=notrunc 2>/dev/null
        bad_sha=$(shasum -a 256 < "$bad_root/сегмент.fumobs")
        if "$scratch/узел-macos" "$bad_root" > "$scratch/подмена.json" 2> "$scratch/подмена.log"; then
            echo 'Настольный узел принял повреждённый архив' >&2
            exit 1
        fi
        grep -Fxq "Обмен архивом: повреждение" "$scratch/подмена.log"
        сверить_хэш_сегмента "$bad_root/сегмент.fumobs" "${bad_sha%% *}"
        "$scratch/узел-macos" "$mac_root" > "$scratch/обмен-macos.json"
        сверить_хэш_сегмента "$mac_root/сегмент.fumobs" "$second_sha"
        head -c "$original_size" "$mac_root/сегмент.fumobs" | cmp - "$archive_file"
        cp "$mac_root/сегмент.fumobs" "$incoming/сегмент.fumobs"
        запустить_шаг возврат
        cmp "$mac_root/сегмент.fumobs" "$incoming/сегмент.fumobs"
        сверить_хэш_сегмента "$archive_file" "$first_sha"
        jq -cS 'del(.pid)' "$scratch/обмен-macos.json" > "$scratch/сравнение-macos.json"
        jq -cS 'del(.pid)' "$scratch/runtime-archive-возврат.json" > "$scratch/сравнение-ios.json"
        cmp "$scratch/сравнение-macos.json" "$scratch/сравнение-ios.json"
        shasum -a 256 "$archive_file" "$mac_root/сегмент.fumobs" "$scratch/сравнение-ios.json"
        cat "$scratch/сравнение-ios.json"
        exit 0
    fi
    installed=$(xcrun simctl get_app_container "$device" "$id" app)
    original="$installed/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle/Определения/UTF-8-в-UTF-32LE.json"
    test -f "$original"
    mv -- "$original" "$scratch/исходное-определение.json"
    for phase in повтор отказ; do
        запустить_шаг "$phase"
        сверить_хэш_сегмента "$archive_file" "$first_sha"
    done
    source "$dir/автономный-процесс.sh"
    проверить_автономный_процесс "$device" "$installed/Fixture" "$data/Documents" "$scratch/проверка-сети.log"
    сверить_хэш_сегмента "$archive_file" "$first_sha"
    cp "$data/Documents/runtime-archive-автономно.json" "$scratch/"
    jq -es 'map(.["режим"]) == ["запись","повтор","отказ","автономно"] and (map(.pid) | unique | length) == 4 and
        all(.[]; .["записей"] == 1 and .["результат"] == [65,0,0,0,81,4,0,0,66,246,1,0]) and
        (map(.["хэшЦепочки"]) | unique | length) == 1 and
        map(.["сетьЗапрещена"]) == [false,false,false,true]' \
        "$scratch/"runtime-archive-{запись,повтор,отказ,автономно}.json >/dev/null
    printf 'SHA-256 неизменного сегмента %s\n' "$first_sha"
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
