#!/bin/bash
set -euo pipefail

[[ $# == 4 ]] || {
    echo 'Нужны результаты проверки потока Android, serial эмулятора, ключ и новый каталог' >&2
    exit 2
}
stream=$1
serial=$2
key=$3
output=$4
: "${ANDROID_SWIFT:?Нужен Swift 6.4.0}"
: "${ANDROID_SWIFT_BUNDLE:?Нужен каталог swift-android}"
: "${ANDROID_NDK_HOME:?Нужен NDK r30}"
: "${ANDROID_SDK_ROOT:?Нужен SDK Android}"
: "${JAVA_HOME:?Нужен JDK}"
: "${FUMA_APK_PASSWORD:?Нужен пароль тестового ключа}"
export PATH="$JAVA_HOME/bin:$PATH"

for path in "$stream" "$key" "$output" "$ANDROID_SWIFT" "$ANDROID_SWIFT_BUNDLE" \
    "$ANDROID_NDK_HOME" "$ANDROID_SDK_ROOT" "$JAVA_HOME"; do
    [[ "$path" == /* ]]
done
[[ "$serial" =~ ^emulator-[0-9]+$ ]]
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
tools="$ANDROID_SDK_ROOT/build-tools/36.0.0"
platform="$ANDROID_SDK_ROOT/platforms/android-37.0/android.jar"
llvm="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/darwin-x86_64"
adb() { "$ANDROID_SDK_ROOT/platform-tools/adb" -s "$serial" "$@"; }
[[ "$(adb shell getprop sys.boot_completed | tr -d '\r')" == 1 ]]
[[ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" == 36 ]]
[[ "$(adb shell getprop ro.product.cpu.abi | tr -d '\r')" == arm64-v8a ]]
[[ -z "$(adb shell pm path org.fum.fuma)" ]] || {
    echo 'На эмуляторе уже установлен пакет org.fum.fuma' >&2
    exit 1
}
mkdir -- "$output"
mkdir -p "$output/classes" "$output/zip/lib/arm64-v8a" "$output/assets"
libs="$output/zip/lib/arm64-v8a"

# Link the verified worker sources for direct loading from the app's library directory.
swift_sdk=aarch64-unknown-linux-android23
worker() {
    local package=$1 name=$2
    local build=(build --configuration release --package-path "$stream/$package"
        --scratch-path "$output/$package" --swift-sdk "$swift_sdk")
    "$ANDROID_SWIFT" "${build[@]}" --jobs 2 -Xswiftc -warnings-as-errors \
        -Xlinker -rpath -Xlinker '$ORIGIN' > "$output/$package.log" 2>&1
    cp "$("$ANDROID_SWIFT" "${build[@]}" --show-bin-path)/Probe" "$libs/$name"
    "$llvm/bin/llvm-readelf" -d "$libs/$name" > "$output/$name.dynamic"
    grep -Fq '$ORIGIN' "$output/$name.dynamic"
}
worker runtime libfuma_runtime.so
worker translated-package libfuma_translated.so
cp "$ANDROID_SWIFT_BUNDLE"/swift-resources/usr/lib/swift-aarch64/android/*.so "$libs/"
cp "$llvm/sysroot/usr/lib/aarch64-linux-android/libc++_shared.so" "$libs/"
"$llvm/bin/aarch64-linux-android36-clang" -std=gnu11 -Wall -Wextra -Werror -fPIC -shared \
    -Wl,-z,max-page-size=16384 "$here/мост.c" -ldl -o "$libs/libfuma_jni.so"
cp "$stream/вход.jsonl" "$output/assets/input.jsonl"

javac --release 11 -classpath "$platform" -h "$output" -d "$output/classes" \
    "$here/NativeBridge.java" "$here/Probe.java"
"$tools/d8" --min-api 36 --lib "$platform" --output "$output/zip" "$output/classes/org/fum/fuma/"*.class
"$tools/aapt2" link -I "$platform" --manifest "$here/AndroidManifest.xml" --min-sdk-version 36 \
    --target-sdk-version 36 -A "$output/assets" -o "$output/unaligned.apk"
(cd "$output/zip" && zip -q -0 -r "$output/unaligned.apk" classes.dex lib)
"$tools/zipalign" -P 16 -f 4 "$output/unaligned.apk" "$output/aligned.apk"
"$tools/apksigner" sign --ks "$key" --ks-pass env:FUMA_APK_PASSWORD \
    --out "$output/probe.apk" "$output/aligned.apk"
"$tools/apksigner" verify --verbose "$output/probe.apk" > "$output/подпись.txt"
"$tools/zipalign" -c -P 16 4 "$output/probe.apk"

adb install --no-streaming "$output/probe.apk" > "$output/установка.txt"
cleanup() { adb uninstall org.fum.fuma > "$output/удаление.txt" || true; }
trap cleanup EXIT
instrument() {
    local state=$1 log="$output/${2:-$1}.txt"
    adb shell am instrument -w -e permission "$state" org.fum.fuma/.Probe | tr -d '\r' > "$log"
    grep -Fxq 'INSTRUMENTATION_CODE: -1' "$log"
    grep -Fxq "INSTRUMENTATION_RESULT: permission=$state" "$log"
}
instrument denied
for path in runtime translated; do
    adb shell run-as org.fum.fuma test ! -e "files/$path.jsonl"
done
adb shell pm grant org.fum.fuma android.permission.CAMERA
instrument granted
grep -Fxq 'INSTRUMENTATION_RESULT: null-input=rejected' "$output/granted.txt"
grep -Fxq 'INSTRUMENTATION_RESULT: oversized-input=rejected' "$output/granted.txt"
for path in runtime translated; do
    adb exec-out run-as org.fum.fuma cat "files/$path.jsonl" > "$output/$path.jsonl"
    jq -cSe -s --arg page "$(cat "$stream/страница-android")" '
      .[0]["процесс"] as $pid |
      if ($pid | type != "number" or . <= 0) or any(.[]; .["процесс"] != $pid)
         or any(.[]; .id == "page" and .["результат"] != $page)
      then error("Неверный процесс или размер страницы APK")
      else map(del(.["процесс"]) | if .id == "page" then .["результат"] = "PAGE" else . end) end
    ' "$output/$path.jsonl" > "$output/$path.сравнение.json"
done
cmp "$output/runtime.сравнение.json" "$output/translated.сравнение.json"
cmp "$output/runtime.сравнение.json" "$stream/рантайм-android.сравнение.json"
adb shell pm revoke org.fum.fuma android.permission.CAMERA
instrument denied denied-after-revoke
for path in runtime translated; do
    adb exec-out run-as org.fum.fuma cat "files/$path.jsonl" | cmp - "$output/$path.jsonl"
done
printf '%s\n' 'Парный поток JNI совпал с эталоном. Выдача и отзыв разрешения проверены.'
