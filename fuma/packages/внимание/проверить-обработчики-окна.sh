#!/bin/bash
set -euo pipefail
[[ $(uname -sm) == 'Darwin arm64' ]] || exit 2
root=$(cd "$(dirname "$0")/../../.." && pwd -P)
mac="$root/Приложения/FUMA/macOS"
swift build --package-path "$mac" --product fum-text-window
bin=$(swift build --package-path "$mac" --show-bin-path)
out=$(dirname "$(dirname "$bin")")
map="$out/Intermediates.noindex/GeneratedModuleMaps/CFUMArchivePOSIX.modulemap"
headers="$root/Приложения/FUMA/Packages/КонтейнерНаблюдений/Sources/CFUMArchivePOSIX/include"
sources=()
while IFS= read -r -d '' file; do sources+=("$file"); done < <(find "$mac/Sources/FUMTextWindow" -name '*.swift' -type f -print0)
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -O -whole-module-optimization \
    -module-name FUMTextWindow -target arm64-apple-macosx14.0 -I "$bin" \
    -Xcc "-fmodule-map-file=$map" -Xcc "-I$headers" -emit-sil "${sources[@]}" |
awk '
/^}/ { p = 0 }
/^\/\/ СеансОкнаТекста\.указатьСЗаписью\(/ { p = 1 }
/^\/\/ СеансОкнаТекста\.указатьБезЗаписи\(/ { p = 2 }
/^\/\/ closure #1 in СеансОкнаТекста\.указать\(/ { p = 3 }
/^\/\/ closure #2 in СеансОкнаТекста\.указать\(/ { p = 4 }
p && /наблюдениеУказателя|НаблюдениеУказателя/ { failed = 1 }
p == 1 && /name "записывать".*op_const[su]:1:/ { on++ }
p == 2 && /name "записывать".*op_const[su]:0:/ { off++ }
p && /function_ref/ {
    if (/closure #1 in СеансОкнаТекста\.указать\(/) first[p]++
    if (/closure #2 in СеансОкнаТекста\.указать\(/) second[p]++
    if (/открытьВнимание|принятьЗадержанноеУказание/) past[p]++
    if (/выбратьУказателем/) record[p]++
    if (/выбратьБезНаблюдения/) plain[p]++
}
END {
    if (failed || !on || !off || !first[1] || !second[2] || first[2] || second[1] ||
        !past[1] || past[2] || past[4] || !record[3] || record[2] || record[4] ||
        !plain[4] || plain[3]) exit 1
    print "SIL: режимы 1 и 0 постоянны, выбор разделён, прошлый кадр записывает только первый обработчик"
}'
