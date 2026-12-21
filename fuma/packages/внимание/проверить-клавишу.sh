#!/bin/bash
set -euo pipefail
[[ $(uname -sm) == 'Darwin arm64' ]] || exit 2
root=$(cd "$(dirname "$0")/../../.." && pwd -P)
pkg="$root/Приложения/FUMA/Packages/ИсторияВерсий"
swift build --package-path "$pkg" -c release --target ИсторияВерсий
bin=$(swift build --package-path "$pkg" -c release --show-bin-path)
out=$(dirname "$(dirname "$bin")")
map="$out/Intermediates.noindex/GeneratedModuleMaps/CFUMArchivePOSIX.modulemap"
headers="$root/Приложения/FUMA/Packages/КонтейнерНаблюдений/Sources/CFUMArchivePOSIX/include"
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -O -whole-module-optimization \
    -module-name ИсторияВерсий -package-name ИсторияВерсий -target arm64-apple-macosx14.0 \
    -I "$bin" -Xcc "-fmodule-map-file=$map" -Xcc "-I$headers" -emit-sil "$pkg"/Sources/ИсторияВерсий/*.swift |
awk '
/^}/ { p = 0; target = ""; pending = 0 }
/^\/\/ РедакторСИсториейFUMA\.принять\(_:/ { p = 1 }
/^\/\/ specialized РедакторСИсториейFUMA\.обработатьКлавишу\(/ { p = 3 }
/^\/\/ РедакторСИсториейFUMA\.обработатьКлавишу\(/ { p = 4 }
p && /^sil / {
    if (p == 1 && !/СобытиеКлавишиFUMA/) { p = 0; next }
    if (p == 1 && /КаналВвода/) p = 2
    count[p]++
    if (/@callee_guaranteed \(\) -> @error/) callback[p]++
    if (/@callee_guaranteed \(@guaranteed ПамятьТекстаFUMA\)/) validate[p]++
}
p && /function_ref specialized РедакторСИсториейFUMA\.обработатьКлавишу\(/ { pending = 1 }
p && /function_ref РедакторСИсториейFUMA\.обработатьКлавишу\(/ { pending = 2 }
pending && $3 == "function_ref" { target = $1; kind = pending; pending = 0 }
target && $1 == "try_apply" && index($2, target "(") == 1 {
    if (kind == 1) specialized[p]++
    else common[p]++
    target = ""
}
p && /КаналВвода|сохранитьНамерение|name "передЗаписью"/ { observed[p]++ }
END {
    for (i=1; i<=4; i++) {
        printf "%d: функций %d, проверка текста %d, перед записью %d, специализированных вызовов %d, общих %d, признаков канала %d\n",
            i, count[i], validate[i], callback[i], specialized[i], common[i], observed[i]
        if (count[i] != 1 || validate[i] != 1) failed = 1
    }
    if (failed || !specialized[1] || common[1] || observed[1] || observed[3] || callback[3] ||
        !common[2] || specialized[2] || !callback[4] || !observed[4]) exit 1
}'
