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
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$dir/ИмпортКадров.swift" -o "$stage/import"
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors -D FUMA_VZ_MEDIA "$arm/../VZ/Машина.swift" -o "$stage/media-vz"
codesign --force --sign - --entitlements "$arm/../vz.plist" "$stage/media-vz"
"$llvm/clang" --target=aarch64-none-elf -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$arm" \
    -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x107f -DFUMA_VZ_BLOCK \
    "-DFUMA_MEDIA_MP4=\"$video\"" -DFUMA_METAL_PROBE_INPUT=3 -DFUMA_EXPECTED=7 -c "$arm/загрузка.S" -o "$stage/media.o"
test -z "$("$llvm/llvm-nm" --undefined-only "$stage/media.o")"
"$llvm/llvm-objcopy" -O binary --only-section=.text "$stage/media.o" "$stage/media.Image"
"$stage/media-vz" --проверить-arm64 "$stage/media.Image" --media-engine "$stage/import" "$stage/guest.mp4" "$stage/video.raw" | cmp <(printf "FUMA:VZ:PSCI:OFF\n") -
cmp "$video" "$stage/guest.mp4"
if [[ ${FUMA_COMPARE_VIDEO:-0} == 1 ]]; then
    "$stage/import" "$video" "$stage/reference.raw"
    cmp "$stage/reference.raw" "$stage/video.raw"
fi
test "$(stat -f %z "$stage/video.raw")" = 14745600
"$llvm/clang" --target=aarch64-none-elf -I "$repo/fuma/packages/три-исполнителя/ARM64" -I "$arm" \
    -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1050 -DFUMA_EXPECTED=11 \
    -DFUMA_VZ_BLOCK -DFUMA_VZ_GPU -DFUMA_EXPECTED_PCI_CAPS=7 -DFUMA_GPU_CAPSETS=0 \
    -DFUMA_GPU_DISPLAY_WIDTH=640 -DFUMA_GPU_RESOURCE_FORMAT=2 -DFUMA_VIDEO_FRAMES=12 \
    -DFUMA_VIDEO_FPS=12 "-DFUMA_VIDEO_PATH=\"$stage/video.raw\"" -c "$arm/загрузка.S" -o "$stage/video.o"
test -z "$("$llvm/llvm-nm" --undefined-only "$stage/video.o")"
"$llvm/llvm-objcopy" -O binary --only-section=.text "$stage/video.o" "$app/Contents/Resources/FUMOS.Image"
test "$(stat -f %z "$app/Contents/Resources/FUMOS.Image")" -gt 14745600 || { echo 'В образе отсутствуют кадры' >&2; exit 1; }
xcrun swiftc -parse-as-library -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
    "$dir/ВидеоFUMOS.swift" -o "$app/Contents/MacOS/FUMA"
plutil -create xml1 "$app/Contents/Info.plist"
plutil -insert CFBundleExecutable -string FUMA "$app/Contents/Info.plist"
plutil -insert CFBundleName -string FUMA "$app/Contents/Info.plist"
plutil -insert CFBundlePackageType -string APPL "$app/Contents/Info.plist"
plutil -insert CFBundleIdentifier -string org.fum-lab.fuma.vz.video "$app/Contents/Info.plist"
codesign --force --sign - --entitlements "$arm/../vz.plist" "$app"
codesign --verify --strict "$app"
echo "$app"
open -n "$app"
