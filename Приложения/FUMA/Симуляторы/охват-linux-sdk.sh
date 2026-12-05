#!/bin/bash
# Запуск в Linux ARM64 из корня FUM с явно выбранным Swift 6.2.4.
set -euo pipefail
export LC_ALL=C
swiftc=${1:?Укажите абсолютный путь к swiftc}
generator=${2:?Укажите абсолютный путь к фум-привязки}
work=${3:?Укажите новый рабочий каталог}
[[ $# == 3 && "$swiftc" == /* && "$generator" == /* && -x "$swiftc" && -x "$generator" ]]
swift_info() {
    local output status
    output=$("$swiftc" "$1") || {
        status=$?
        printf '%s\n' "$output" >&2
        return "$status"
    }
    printf '%s\n' "$output"
}
version=$(swift_info --version)
[[ ${version%%$'\n'*} == 'Swift version 6.2.4 (swift-6.2.4-RELEASE)' ]]
target_info=$(swift_info -print-target-info)
target=$(jq -er '.target.triple' <<< "$target_info")
[[ $target == aarch64-unknown-linux-gnu ]]
libc=$(getconf GNU_LIBC_VERSION)
[[ $libc == 'glibc 2.39' ]]
mkdir "$work"
mkdir "$work/cache" "$work/Swift" "$work/Foundation" "$work/Glibc-Swift"
extractor="$(dirname "$swiftc")/swift-symbolgraph-extract"
extract() {
    local group=$1
    shift
    for module; do
        "$extractor" -target "$target" -minimum-access-level public -module-cache-path "$work/cache" \
            -module-name "$module" -output-dir "$work/$group"
    done
}
extract Swift Swift _Concurrency _StringProcessing
extract Foundation Foundation FoundationEssentials FoundationInternationalization FoundationNetworking FoundationXML
extract Glibc-Swift Glibc
bash Приложения/FUMA/Симуляторы/граф-glibc.sh "$swiftc" / "$work/Glibc-Clang"

for group in Swift Foundation Glibc-Swift Glibc-Clang; do
    for graph in "$work/$group/"*.symbols.json; do
        jq -e '
          .module.platform.architecture == "aarch64" and
          .module.platform.operatingSystem.name == "linux" and
          ([.symbols[].identifier.precise] | all(type == "string" and length > 0))' "$graph" >/dev/null
        "$generator" --охват "$graph" > "${graph%.json}.кандидаты.jsonl"
    done
    jq -s '[.[].symbols[].identifier.precise] | {"объявлений":length, "идентификаторов":(unique|length)}' \
        "$work/$group/"*.symbols.json > "$work/$group/графы.json"
    jq -s --arg group "$group" --slurpfile graphs "$work/$group/графы.json" '
      if length < $graphs[0]["объявлений"] or any(.[]; has("кандидат") == has("пропуск"))
      then error("Потеря объявлений или неоднозначный исход отбора")
      else . end |
      map(select(has("кандидат")) | .["кандидат"]) as $keys |
      $graphs[0] + {
        "область":$group, "строкОтбора":length, "кандидатов":($keys|length), "различныхКлючей":($keys|unique|length),
        "повторённыхКлючей":($keys|group_by(.)|map(select(length>1))|length),
        "причиныПропусков":(map(select(has("пропуск"))) | group_by(.["пропуск"]) |
          map({key:.[0]["пропуск"],value:length}) | from_entries)
      }' "$work/$group/"*.кандидаты.jsonl > "$work/$group/итог.json"
    (cd "$work/$group"; sha256sum -- *.symbols.json > SHA256SUMS)
done
jq -sS --arg target "$target" --arg swift "$version" --arg libc "$libc" '
  {"схема":"fum.охват-кандидатов-linux-sdk.1", "цель":$target, "swift":$swift, "libc":$libc, "области":.}
' "$work/Swift/итог.json" "$work/Foundation/итог.json" "$work/Glibc-Swift/итог.json" "$work/Glibc-Clang/итог.json"
