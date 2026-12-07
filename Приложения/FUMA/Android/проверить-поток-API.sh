#!/bin/bash
set -euo pipefail

[[ $# == 5 ]] || {
    echo 'Нужны генератор, граф Swift, граф Android, serial эмулятора и новый каталог' >&2
    exit 2
}
generator=$1
swift_graph=$2
ndk_graph=$3
serial=$4
out=$5
configuration=${FUMA_API_CONFIGURATION:-debug}
[[ "$configuration" == debug || "$configuration" == release ]]
: "${ANDROID_SWIFT:?Нужен абсолютный путь к Swift 6.4.0}"
: "${ANDROID_NDK_HOME:?Нужен абсолютный путь к NDK r30}"
: "${ANDROID_SWIFT_BUNDLE:?Нужен абсолютный путь к каталогу swift-android}"
: "${ANDROID_ADB:?Нужен абсолютный путь к adb}"

for path in "$generator" "$swift_graph" "$ndk_graph" "$out" "$ANDROID_SWIFT" \
    "$ANDROID_NDK_HOME" "$ANDROID_SWIFT_BUNDLE" "$ANDROID_ADB"; do
    [[ "$path" == /* ]]
done
[[ "$serial" =~ ^emulator-[0-9]+$ ]]
adb() { "$ANDROID_ADB" -s "$serial" "$@"; }
[[ "$(adb shell getprop sys.boot_completed | tr -d '\r')" == 1 ]]
[[ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" == 36 ]]
[[ "$(adb shell getprop ro.product.cpu.abi | tr -d '\r')" == arm64-v8a ]]

here=$(cd -- "$(dirname -- "$0")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
mkdir -- "$out"
sim=Приложения/FUMA/Симуляторы
api=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
runtime="$out/runtime"
mkdir -p "$runtime/Sources/Probe" "$out/$sim" "$out/$api"
cp "$root/$sim/ПривязкиAPI.swift" "$out/$sim/"
cp "$root/$api/КаталогAPI.swift" "$root/$api/ПотокНативныхВызовов.swift" "$out/$api/"
(cd "$out" && git apply --check "$here/порт-потока-API.patch" && git apply "$here/порт-потока-API.patch")
sources="$runtime/Sources/Probe"
cp "$root/$sim/main.swift" "$out/$sim/ПривязкиAPI.swift" "$out/$api/КаталогAPI.swift" \
    "$out/$api/ПотокНативныхВызовов.swift" "$sources/"
cat > "$runtime/Package.swift" <<'SWIFT'
// swift-tools-version: 6.0
import PackageDescription

let package = Package(name: "Probe", targets: [.executableTarget(name: "Probe")])
SWIFT
{
    printf '\x60\x60\x60json\n'
    cat <<'JSON'
{
  "модуль": "Swift",
  "специализация": {
    "функция": "min(_:_:)",
    "аргументы": ["Int"]
  },
  "сигнатуры": ["Swift.min<Int>(Int,Int)"]
}
JSON
    printf '\x60\x60\x60\n'
} > "$out/Swift.md"
{
    printf '\x60\x60\x60json\n'
    cat <<'JSON'
{
  "модуль": "Android",
  "сигнатуры": ["Android.getpagesize()"]
}
JSON
    printf '\x60\x60\x60\n'
} > "$out/Android.md"
"$generator" --точка-подключения модуль1 "$out/Swift.md" "$swift_graph" > "$sources/Минимум.swift"
"$generator" --точка-подключения подключитьAndroid "$out/Android.md" "$ndk_graph" > "$out/Android.swift"
{
    printf '#if os(Android)\n'
    cat "$out/Android.swift"
    cat <<'SWIFT'
#else
import Darwin

extension КаталогAPI {
    mutating func подключитьAndroid() {
        добавить("Android.getpagesize()", "Int32", "Darwin.getpagesize as @Sendable () -> Int32",
                 Darwin.getpagesize, импорт: "Darwin")
    }
}
#endif
SWIFT
} > "$sources/Страница.swift"

sdk=aarch64-unknown-linux-android23
android_build() {
    "$ANDROID_SWIFT" build --configuration "$configuration" --package-path "$1" --swift-sdk "$sdk" \
        --jobs 2 -Xswiftc -warnings-as-errors
}
android_bin() {
    printf '%s/Probe\n' "$("$ANDROID_SWIFT" build --configuration "$configuration" \
        --package-path "$1" --swift-sdk "$sdk" --show-bin-path)"
}
android_build "$runtime" > "$out/сборка-android.log" 2>&1
/usr/bin/swift build --configuration "$configuration" --package-path "$runtime" --scratch-path "$out/macos" --jobs 2 \
    -Xswiftc -warnings-as-errors > "$out/сборка-macos.log" 2>&1
macos="$(/usr/bin/swift build --configuration "$configuration" --package-path "$runtime" \
    --scratch-path "$out/macos" --show-bin-path)/Probe"
llvm="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/darwin-x86_64"
cat > "$out/page.c" <<'C'
#include <stdio.h>
#include <unistd.h>

int main(void) {
    long size = sysconf(_SC_PAGESIZE);
    if (size <= 0) return 1;
    printf("%ld\n", size);
    return 0;
}
C
"$llvm/bin/aarch64-linux-android23-clang" "$out/page.c" -o "$out/page"
guest="/data/local/tmp/fuma-sdk-probe-$(uuidgen)"
adb shell "mkdir -m 700 $guest"
adb push "$(android_bin "$runtime")" "$guest/probe" > "$out/передача.log" 2>&1
adb push "$out/page" "$guest/page" >> "$out/передача.log" 2>&1
adb push "$ANDROID_SWIFT_BUNDLE"/swift-resources/usr/lib/swift-aarch64/android/*.so "$guest/" >> "$out/передача.log" 2>&1
adb push "$llvm/sysroot/usr/lib/aarch64-linux-android/libc++_shared.so" "$guest/" >> "$out/передача.log" 2>&1
adb shell "chmod 700 $guest/probe $guest/page"
android() { adb shell -T "LD_LIBRARY_PATH=$guest $guest/$*"; }

cp "$here/вход-API.jsonl" "$out/вход.jsonl"
input="$out/вход.jsonl"
printf '%s\n' '{"id":"unknown","операция":"FUMA.probe.missing()","аргументы":{}}' > "$out/неизвестный.jsonl"
getconf PAGESIZE > "$out/страница-macos"
android page > "$out/страница-android"

check_unknown() {
    local platform=$1
    shift
    local code=0
    "$@" --поток-нативных-вызовов < "$out/неизвестный.jsonl" > "$out/неизвестный-$platform.jsonl"
    jq -es 'length == 1 and (.[0] | .id == "unknown" and .["ошибка"] == "неизвестная-операция")' \
        "$out/неизвестный-$platform.jsonl" >/dev/null
    "$@" --перевести-вызовы-в-swift < "$out/неизвестный.jsonl" > "$out/отказ-$platform.swift" \
        2> "$out/отказ-$platform.log" || code=$?
    [[ "$code" == 2 && ! -s "$out/отказ-$platform.swift" ]]
    grep -Fxq 'FUMA: отказ потока нативных вызовов: имя' "$out/отказ-$platform.log"
}

"$macos" --поток-нативных-вызовов < "$input" > "$out/рантайм-macos.jsonl"
"$macos" --перевести-вызовы-в-swift < "$input" > "$out/перевод-macos.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors)
if [[ "$configuration" == release ]]; then flags+=(-O); fi
/usr/bin/swiftc "${flags[@]}" \
    "$out/перевод-macos.swift" -o "$out/translated"
"$out/translated" < "$input" > "$out/программа-macos.jsonl"
check_unknown macos "$macos"

android probe --поток-нативных-вызовов < "$input" > "$out/рантайм-android.jsonl"
android probe --перевести-вызовы-в-swift < "$input" > "$out/перевод-android.swift"
translated="$out/translated-package"
mkdir -p "$translated/Sources/Probe"
cp "$runtime/Package.swift" "$translated/"
cp "$out/перевод-android.swift" "$translated/Sources/Probe/main.swift"
android_build "$translated" > "$out/перевод-android.log" 2>&1
adb push "$(android_bin "$translated")" "$guest/translated" >> "$out/передача.log" 2>&1
adb shell "chmod 700 $guest/translated"
android translated < "$input" > "$out/программа-android.jsonl"
check_unknown android android probe

check_stream() {
    local rows=$1
    local page=$2
    [[ "$page" =~ ^[1-9][0-9]*$ ]] || return 1
    jq -cSe -s --arg page "$page" --slurpfile input "$input" --slurpfile expected "$here/ожидание-API.jsonl" '
      .[0]["процесс"] as $pid |
      if ($pid | type != "number" or . <= 0)
         or any(.[]; .["процесс"] != $pid)
         or map(.id) != ($input | map(.id))
         or map(del(.["процесс"])) != ($expected | map(if .id == "page" then .["результат"] = $page else . end))
      then error("Ответы не соответствуют входам, эталону или процессу")
      else map(del(.["процесс"]) | if .id == "page" then .["результат"] = "PAGE" else . end) end
    ' "$rows"
}
for platform in macos android; do
    page=$(cat "$out/страница-$platform")
    for mode in рантайм программа; do
        check_stream "$out/$mode-$platform.jsonl" "$page" > "$out/$mode-$platform.сравнение.json"
        cmp "$out/рантайм-macos.сравнение.json" "$out/$mode-$platform.сравнение.json"
    done
done
jq -c 'if .id == "min" then .["результат"] = "-6" else . end' "$out/рантайм-android.jsonl" > "$out/подмена.jsonl"
if check_stream "$out/подмена.jsonl" "$(cat "$out/страница-android")" >/dev/null 2>"$out/подмена.log"; then
    echo 'Сверка приняла подменённый минимум' >&2
    exit 1
fi
printf 'Пройдены %s запросов на macOS и Android в рантайме и переводе.\n' "$(wc -l < "$input" | tr -d ' ')"
shasum -a 256 "$input" "$out/рантайм-android.сравнение.json"
