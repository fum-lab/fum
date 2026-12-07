#!/bin/bash
set -euo pipefail
export GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1

[[ $# == 5 ]] || {
    echo 'Нужны полный OID исходников, граф Swift, граф Android, serial эмулятора и новый каталог' >&2
    exit 2
}
source_oid=$1
swift_graph=$2
ndk_graph=$3
serial=$4
out=$5
[[ "$source_oid" =~ ^[0-9a-f]{40}$ ]]
for path in "$swift_graph" "$ndk_graph" "$out"; do [[ "$path" == /* ]]; done

here=$(cd -- "$(dirname -- "$0")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
generator_src=Инструменты/генератор-привязок/Sources
sim=Приложения/FUMA/Симуляторы
api=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
android=Приложения/FUMA/Android
[[ "$(git -C "$root" rev-parse --verify "$source_oid^{commit}")" == "$source_oid" ]]
mkdir -- "$out"
snapshot="$out/исходники"
release="$out/выпуск"
mkdir -- "$snapshot" "$release"
git -C "$root" archive "$source_oid" "$generator_src" \
    "$sim/main.swift" "$sim/ПривязкиAPI.swift" "$api/КаталогAPI.swift" "$api/ПотокНативныхВызовов.swift" \
    "$android/порт-потока-API.patch" "$android/вход-API.jsonl" "$android/ожидание-API.jsonl" |
    tar -xf - -C "$snapshot"
cp "$here/проверить-поток-API.sh" "$snapshot/$android/"
cp "$snapshot/$android/проверить-поток-API.sh" "$release/"
printf '%s\n' "$source_oid" > "$release/исходный-OID.txt"
canonical_graph() {
    jq -cS '
      if .module.name == "Android" then
        .symbols |= map(if (.location.uri? | type) == "string" then
          .location.uri |= sub("^file:///[^\r\n]*/sysroot/usr/include/"; "ndk://sysroot/usr/include/")
        else . end)
      else . end |
      .symbols |= sort |
      if has("relationships") then .relationships |= sort else . end
    ' "$1"
}
canonical_graph "$swift_graph" > "$release/Swift.symbols.json"
canonical_graph "$ndk_graph" > "$release/Android.symbols.json"
swift_graph="$release/Swift.symbols.json"
ndk_graph="$release/Android.symbols.json"
grep -E '  ((Swift|Android)\.symbols\.json|исходный-OID\.txt|проверить-поток-API\.sh)$' \
    "$here/выпуск-API.sha256" > "$out/входы.sha256"
[[ "$(wc -l < "$out/входы.sha256" | tr -d ' ')" == 4 ]]
(cd "$release" && shasum -a 256 --check "$out/входы.sha256")

generator="$out/фум-привязки"
/usr/bin/swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -parse-as-library \
    "$snapshot/$generator_src/"*.swift -o "$generator" > "$out/сборка-генератора.log" 2>&1
"$generator" --специализация-функции "$swift_graph" 'min(_:_:)' Int > "$release/специализация-Swift.jsonl"
"$generator" --охват "$swift_graph" > "$release/охват-Swift.jsonl"
"$generator" --охват "$ndk_graph" > "$release/охват-Android.jsonl"
jq -es 'length == 1 and (.[0] | .["кандидат"] == "Swift.min<Int>(Int,Int)" and .["возвращает"] == "Int")' \
    "$release/специализация-Swift.jsonl" >/dev/null
jq -es 'any(.[]; .["кандидат"] == "Android.getpagesize()" and .["возвращает"] == "Int32") and
        any(.[]; .["имя"] == "getuid" and .["пропуск"] == "тип-результата")' "$release/охват-Android.jsonl" >/dev/null
jq -cSn --slurpfile swift "$release/охват-Swift.jsonl" --slurpfile android "$release/охват-Android.jsonl" \
    --argjson swift_count "$(jq '.symbols | length' "$swift_graph")" \
    --argjson android_count "$(jq '.symbols | length' "$ndk_graph")" '
  def summary($rows; $symbols):
    {"символов": $symbols, "строк": ($rows | length), "кандидатов": ($rows | map(select(has("кандидат"))) | length)};
  {Swift: summary($swift; $swift_count), Android: summary($android; $android_count)}
' > "$release/охват-сводка.json"

jq -c '.module.platform.environment = "gnu" |
       .symbols |= map(select(.pathComponents == ["min(_:_:)"])) | del(.relationships)' \
    "$swift_graph" > "$out/подмена-платформы.json"
code=0
"$generator" --специализация-функции "$out/подмена-платформы.json" 'min(_:_:)' Int \
    > "$out/подмена-платформы.jsonl" 2> "$release/отказ-GNU.log" || code=$?
[[ "$code" == 1 && ! -s "$out/подмена-платформы.jsonl" ]]
grep -Fxq 'Специализация Apple недоступна для графа Linux' "$release/отказ-GNU.log"

run="$out/проверка"
FUMA_API_CONFIGURATION=release bash "$snapshot/$android/проверить-поток-API.sh" \
    "$generator" "$swift_graph" "$ndk_graph" "$serial" "$run"
cp "$run/runtime/Sources/Probe/Минимум.swift" "$run/Android.swift" "$run/перевод-android.swift" \
    "$run/перевод-macos.swift" "$run/вход.jsonl" "$run/отказ-android.log" "$run/отказ-macos.log" "$release/"
cp "$run/рантайм-android.сравнение.json" "$release/ответы.json"
grep -oF 'Ответы не соответствуют входам, эталону или процессу' "$run/подмена.log" > "$release/отказ-подмены.log"

(
    cd "$release"
    shasum -a 256 --check "$here/выпуск-API.sha256"
    cp Минимум.swift "$out/Минимум.swift"
    printf '\n// подмена\n' >> "$out/Минимум.swift"
    grep -F '  Минимум.swift' "$here/выпуск-API.sha256" > "$out/контроль.sha256"
    if (cd "$out" && shasum -a 256 --check "$out/контроль.sha256") > "$out/отказ-контроля.log" 2>&1; then
        echo 'Манифест принял подменённый исходник' >&2
        exit 1
    fi
    grep -Fxq 'Минимум.swift: FAILED' "$out/отказ-контроля.log"
)
