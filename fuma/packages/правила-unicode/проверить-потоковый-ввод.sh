#!/bin/bash
set -euo pipefail

[[ $# == 2 && $1 == /* && $2 == /* ]]
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
legacy=$1
out=$2
mkdir "$out"
pkg="$root/Приложения/FUMA/macOS"
xcrun swift build --package-path "$pkg" --jobs 1 --product fum-text-window -Xswiftc -warnings-as-errors > "$out/сборка.log" 2>&1
bin=$(xcrun swift build --package-path "$pkg" --show-bin-path)
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" -I "$bin/Modules" \
  "$here/проверить-потоковый-ввод.swift" "$bin/ИсторияВерсий.o" \
  "$bin/FUMStructuringOperatorMemory.o" "$bin/КонтейнерНаблюдений.o" "$bin/МодельГлифа.o" \
  -o "$out/проверка"
"$out/проверка" "$root" "$out/история" > "$out/ввод.json" 2> "$out/наносекунды.json"
"$bin/fum-text-window" --состояние-истории "$out/история" > "$out/состояние.json"
"$bin/fum-text-window" --проверить-повторы-версий "$out/история" > "$out/повтор.json"
jq -e '."совпало" == 8 and ."версий" == 8 and ."ошибок" == 0 and ."расхождений" == 0' "$out/повтор.json" >/dev/null
bash "$here/проверить-потоковый-лист.sh" "$bin/fum-text-window" "$legacy" "$out/совместимость"
printf 'Проверены восемь потоковых переходов ввода и три прежних повтора.\n'
