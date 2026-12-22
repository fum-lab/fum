#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out=${1:?Укажите новый каталог приложения .app}
source ./профиль.sh.inc "${2:-default}"
case ${3:-iphonesimulator} in
    iphonesimulator) sdk=iphonesimulator; target=arm64-apple-ios17.0-simulator ;;
    xrsimulator) sdk=xrsimulator; target=arm64-apple-xros1.0-simulator; bundle+=.vision ;;
    *) exit 64 ;;
esac
[[ $out == /* && ! -e $out ]] || exit 64
here=$(cd ../Симуляторы/ARM64 && pwd -P)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/fum-sheet.XXXXXXXX")
trap 'find "$tmp" -depth -delete' EXIT
(
    cd "$tmp"
    source "$here/комплект-листов.sh.inc"
    assembly=photos.S
    printf '.section __TEXT,__const\n.globl _photos\n_photos:\n' > "$assembly"
    source "$here/картины.sh.inc"
    cc=(xcrun --sdk "$sdk" clang -target "$target" -I "$here" -I . -O2 -Werror -c)
    "${cc[@]}" -Dfuma_check_graph=check_drag drag.c -o drag.o
    "${cc[@]}" graph.c -o graph.o
    "${cc[@]}" "$here/кадр-процесса.c" -o frame.o
    "${cc[@]}" photos.S -o photos.o
)
if [[ ${4:-} == --проверить-сдвиг ]]; then
    runtime=iOS
    if [[ $sdk == xrsimulator ]]; then runtime=xrOS; fi
    version=$(xcrun --sdk "$sdk" --show-sdk-version)
    device=$(xcrun simctl list devices available -j | jq -er \
        --arg key "com.apple.CoreSimulator.SimRuntime.$runtime-${version//./-}" \
        '.devices[$key] | sort_by(.state != "Booted") | first | [.udid,.state] | @tsv')
    IFS=$'\t' read -r udid state <<< "$device"
    [[ -n $udid && -n $state ]]
    xcrun --sdk "$sdk" clang -target "$target" -I "$here" -O2 -Werror \
        Проверки/сдвиг.c "$tmp"/{drag,graph,frame,photos}.o -o "$tmp/probe"
    command=(xcrun simctl spawn)
    if [[ $state != Booted ]]; then command+=(-s); fi
    timeout 30 "${command[@]}" "$udid" "$tmp/probe" | tee "$tmp/result"
    grep -Fxq 'PASS FUMOS frame' "$tmp/result"
fi
mkdir "$out"
xcrun --sdk "$sdk" swiftc -import-objc-header "$here/кадр-процесса.h" "$tmp"/{drag,graph,frame,photos}.o \
    "$opt" -Xlinker -reproducible -swift-version 6 -parse-as-library -target "$target" Лист.swift -o "$out/FUMA"
cp "$tmp/комплект.sha256" "$out/"
plist="$out/Info.plist"
plutil -create xml1 "$plist"
plutil -insert CFBundleExecutable -string FUMA "$plist"
plutil -insert CFBundleIdentifier -string "$bundle" "$plist"
plutil -insert CFBundleName -string "$name" "$plist"
plutil -insert CFBundlePackageType -string APPL "$plist"
plutil -insert CFBundleVersion -string 1 "$plist"
if [[ $sdk == xrsimulator ]]; then
    plutil -insert UIDeviceFamily -json '[7]' "$plist"
fi
plutil -insert UILaunchScreen -dictionary "$plist"
plutil -insert UIApplicationSceneManifest -json '{"UIApplicationSupportsMultipleScenes":false,"UISceneConfigurations":{}}' "$plist"
codesign --sign - "$out"
