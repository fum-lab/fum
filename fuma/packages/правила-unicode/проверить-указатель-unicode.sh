#!/bin/bash
set -euo pipefail

[[ $# == 5 && $1 == /* && $2 == /* && $3 == /* && $4 == /* && $5 == /* ]]
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(cd -- "$here/../../.." && pwd -P)
editor=$1
myanmar=$2
cyrillic=$3
legacy=$4
out=$5
mkdir "$out"
pkg="$root/Приложения/FUMA/macOS"
xcrun swift build --package-path "$pkg" --jobs 1 --product fum-text-window -Xswiftc -warnings-as-errors > "$out/сборка-стенда.log" 2>&1
bin=$(xcrun swift build --package-path "$pkg" --show-bin-path)
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" -I "$bin/Modules" \
  "$here/проверить-указатель-unicode.swift" "$bin/ИсторияВерсий.o" \
  "$bin/FUMStructuringOperatorMemory.o" "$bin/КонтейнерНаблюдений.o" "$bin/МодельГлифа.o" \
  -o "$out/стенд"
/usr/bin/ditto "$bin/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" \
  "$out/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle"
"$out/стенд" "$root" "$myanmar" "$cyrillic" "$out/кадры" > "$out/квитанция.json"
for case_name in gb9c-обычно gb9c-зеркально yo-обычно yo-зеркально; do
  "$editor" --проверить-повторы-версий "$out/кадры/$case_name" > "$out/$case_name.json"
  jq -e '."совпало" == 3 and ."версий" == 3 and ."ошибок" == 0 and ."расхождений" == 0' "$out/$case_name.json" >/dev/null
  IFS=$'\t' read -r session x y < <(jq -er --arg name "$case_name" '
    .[] | select(."сценарий" == $name) | [."сеанс", ."пиксель"[]] | @tsv
  ' "$out/квитанция.json")
  "$editor" --повтор-архивного-указания "$out/кадры/$case_name" "$session" 0 "$x" "$y" > "$out/$case_name-указатель.json"
  jq -cS . "$out/$case_name-указатель.json" | cmp - <(jq -cS --arg name "$case_name" '
    .[] | select(."сценарий" == $name) | ."адрес"
  ' "$out/квитанция.json")
done
bash "$here/проверить-потоковый-лист.sh" "$editor" "$legacy" "$out/совместимость"
printf 'Проверены четыре сочетания направления и текста, 12 повторов и старый архив.\n'
