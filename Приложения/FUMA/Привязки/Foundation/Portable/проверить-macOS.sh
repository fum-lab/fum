#!/bin/bash
# Из корня FUM. Для каждой проверки создаём новые каталоги рядом с продуктами компилятора.
set -euo pipefail
fum=${1:?Укажите путь к собранному fum}
test "$#" = 1
base=Приложения/FUMA/Привязки
d="$base/Foundation/Portable"
root=.fum-sdk/arm64-apple-macos27.3
work="$root/проверка-комплекта-$$-$RANDOM"
mkdir -p "$root"
mkdir "$work"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors
       -target arm64-apple-macos14.0 -module-cache-path "$root/проверка-Foundation-Portable/cache")
# Сначала сверяем перевод. Старые версии могли аварийно завершаться при поиске отсутствующего файла.
for pair in чтение:. запись:Запись ресурс:Ресурс время:Время; do
  folder="$d/${pair#*:}"
  bash "$d/восстановить-перевод.sh" "${pair%:*}" macOS | cmp "$folder/перевод.swift" -
  "$fum" --перевести-вызовы-в-swift < "$folder/проверка.jsonl" | cmp "$folder/перевод.swift" -
done
bash "$base/проверить-перевод.sh" "$fum" Foundation Portable
bash "$d/проверить-файл.sh" "$fum" "$root/проверка-Foundation-Portable/перевод"

for pair in Время:707 Время/macOS:31; do
  clock="$d/${pair%:*}"
  count=${pair#*:}
  test "$(wc -l < "$clock/проверка.jsonl")" -eq "$count"
  test "$(wc -l < "$clock/ожидание.jsonl")" -eq "$count"
  if [[ $clock == */macOS ]]; then
    "$fum" --перевести-вызовы-в-swift < "$clock/проверка.jsonl" | cmp "$clock/перевод.swift" -
  fi
  exe="$work/clock-$count"
  xcrun swiftc "${flags[@]}" "$clock/перевод.swift" -o "$exe"
  "$fum" --поток-нативных-вызовов < "$clock/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$clock/ожидание.jsonl" -
  "$exe" < "$clock/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$clock/ожидание.jsonl" -
  echo "${pair%:*} $count OK"
done

write="$d/Запись"
xcrun swiftc "${flags[@]}" "$write/перевод.swift" -o "$work/write"
bash "$write/проверить.sh" "$fum" "$work/write" "$work/запись"
bash "$write/проверить-возврат.sh" "$fum" "$work/write" "$work/отказы"

resource="$d/Ресурс"
xcrun swiftc "${flags[@]}" "$resource/перевод.swift" -o "$work/resource"
bash "$resource/проверить.sh" "$fum" "$work/resource" "$work/ресурс"

parts=$("$fum" --перевести-вызовы-в-swift --файлы < "$resource/проверка.jsonl")
printf '%s' "$parts" | jq -e 'keys == ["main.swift","часть-0.swift"]' >/dev/null
for f in main.swift часть-0.swift; do
  printf '%s' "$parts" | jq -jer --arg f "$f" '.[$f]' | cmp "$resource/раздельно/$f" -
done
xcrun swiftc "${flags[@]}" "$resource/раздельно/"{main,часть-0}.swift -o "$work/split"
bash "$resource/проверить.sh" "$fum" "$work/split" "$work/части"
indices="$d/Индексы"
index_input="$indices/проверка.jsonl"
index_expected="$indices/ожидание.jsonl"
index_source="$work/IndexSet.swift"
test "$(wc -l < "$index_input")" -eq 138
test "$(wc -l < "$index_expected")" -eq 138
"$fum" --поток-нативных-вызовов < "$index_input" |
  jq -cSe -s -f "$indices/сверить-ответы.jq" | cmp "$index_expected" -
"$fum" --перевести-вызовы-в-swift < "$index_input" > "$index_source"
test "$(shasum -a 256 < "$index_source" | cut -d' ' -f1)" = "$(jq -er .macOSFull "$indices/переводы.json")"
xcrun swiftc "${flags[@]}" "$index_source" -o "$work/indexset"
"$work/indexset" < "$index_input" | jq -cSe -s -f "$indices/сверить-ответы.jq" | cmp "$index_expected" -
echo "Foundation/IndexSet macOS 138/138"
echo "Foundation/Portable macOS OK"
