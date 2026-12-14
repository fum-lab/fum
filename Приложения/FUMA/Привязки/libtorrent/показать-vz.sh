#!/bin/bash
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd -P)
arm="$dir/../../Симуляторы/ARM64"
repo=$(cd "$dir/../../../.." && pwd -P)
out=${1:?Каталог проверки libtorrent}
llvm=${FUMA_LLVM_BIN:-/opt/homebrew/opt/llvm/bin}
video="$out/download/squirrel_202601/Squirrel.mp4"
echo "4ae193dddad20d32c5181bed7f71a64d68b46eb2  $video" | shasum -c -
stage=$(mktemp -d "$out/show.XXXXXXXX")
app="$stage/FUMA.app"
mkdir -p "$app/Contents/"{MacOS,Resources}
probe=${FUMA_A64_GRAPH_PROBE:-"$repo/Прототипы/память-структурирующих-операторов/.build/debug/FUMStructuringOperatorMemoryProbe"}
graph="$repo/fuma/packages/видеопереход/определение.json"
test -x "$probe"
for ((i=0;i<12;i++)); do
    next=$(printf '{"число":12,"номер":%d}' "$i" |
        "$probe" исполнить --определение "$graph" --вход текст |
        jq -er '."результат"."значение"|fromjson|."следующий"')
    test "$next" = "$(((i+1)%12))"
    printf '.byte %d\n' "$next"
done > "$stage/frames.inc"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$dir/ИмпортКадров.swift" -o "$stage/import"
"$llvm/clang" --target=aarch64-none-elf -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$arm" \
    "-DFUMA_MEDIA_TABLE=\"$stage/frames.inc\"" -DFUMA_MEDIA_WINDOW -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x107f -DFUMA_VZ_BLOCK \
    "-DFUMA_MEDIA_MP4=\"$video\"" -DFUMA_METAL_PROBE_INPUT=3 -DFUMA_EXPECTED=7 -c "$arm/загрузка.S" -o "$stage/media.o"
test -z "$("$llvm/llvm-nm" --undefined-only "$stage/media.o")"
"$llvm/llvm-objcopy" -O binary --only-section=.text "$stage/media.o" "$app/Contents/Resources/FUMOS.Image"
if [[ ${FUMA_COMPARE_VIDEO:-0} == 1 ]]; then
    "$stage/import" "$video" "$stage/reference.raw"
    "$stage/import" "$video" "$stage/hardware.raw" --hardware
    cmp "$stage/reference.raw" "$stage/hardware.raw"
fi
cp "$stage/import" "$app/Contents/MacOS/import"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    -D FUMA_MEDIA_WINDOW "$arm/../VZ/Машина.swift" "$dir/ВидеоFUMOS.swift" -o "$app/Contents/MacOS/FUMA"
plutil -create xml1 "$app/Contents/Info.plist"
plutil -insert CFBundleExecutable -string FUMA "$app/Contents/Info.plist"
plutil -insert CFBundleName -string FUMA "$app/Contents/Info.plist"
plutil -insert CFBundlePackageType -string APPL "$app/Contents/Info.plist"
plutil -insert CFBundleIdentifier -string org.fum-lab.fuma.vz.video "$app/Contents/Info.plist"
codesign --force --sign - --entitlements "$arm/../vz.plist" "$app"
codesign --verify --strict "$app"
echo "$app"
open -n "$app"
