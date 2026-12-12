#!/bin/bash
# Из корня FUM. Для каждой проверки создаём новые каталоги рядом с продуктами компилятора.
set -euo pipefail
fum=${1:?Укажите путь к собранному fum}
[[ $# == 1 || ( $# == 2 && $2 == --семейства ) ]]
base=Приложения/FUMA/Привязки
d="$base/Foundation/Portable"
root=.fum-sdk/arm64-apple-macos27.3
work="$root/проверка-комплекта-$$-$RANDOM"
mkdir -p "$root"
mkdir "$work"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors
       -target arm64-apple-macos14.0 -module-cache-path "$root/проверка-Foundation-Portable/cache")
сверить_семейства() {
  local pair folder count input expected source family hash
  local -a filter
  bash "$d/проверить-эффекты-множеств.sh" "$fum" --все --по-сигнатурам
  for pair in Индексы:138 Пути-индексов:47 Наборы-символов:73 Десятичные:60 Компоненты-даты:271 Ошибки-URL:202; do
    family=${pair%:*}
    folder="$d/$family"
    count=${pair#*:}
    input="$folder/проверка.jsonl"
    expected="$folder/ожидание.jsonl"
    source="$work/$family.swift"
    test "$(wc -l < "$input")" -eq "$count"
    test "$(wc -l < "$expected")" -eq "$count"
    case "$family" in
      Индексы|Пути-индексов|Ошибки-URL) filter=(-cSe -s -f "$d/сверить-хеши.jq") ;;
      *) filter=(-cSe 'del(.["процесс"])') ;;
    esac
    "$fum" --поток-нативных-вызовов < "$input" | jq "${filter[@]}" | cmp "$expected" -
    "$fum" --перевести-вызовы-в-swift < "$input" > "$source"
    hash=$(jq -er .macOSFull "$folder/переводы.json")
    if [[ $(shasum -a 256 < "$source" | cut -d' ' -f1) != "$hash" ]]; then
      echo "Не совпал SHA-256 перевода $family" >&2
      return 1
    fi
    xcrun swiftc "${flags[@]}" "$source" -o "$work/$family"
    "$work/$family" < "$input" | jq "${filter[@]}" | cmp "$expected" -
    if [[ $family == Индексы ]]; then bash "$d/проверить-эффекты-множеств.sh" "$fum" --чужие-курсоры "$work/$family"; fi
    echo "Foundation/$family macOS $count/$count"
  done
}
if [[ ${2:-} == --семейства ]]; then
  сверить_семейства
  exit
fi
# Сначала сверяем перевод. Старые версии могли аварийно завершаться при поиске отсутствующего файла.
for pair in чтение:. запись:Запись ресурс:Ресурс время:Время; do
  folder="$d/${pair#*:}"
  bash "$d/восстановить-перевод.sh" "${pair%:*}" macOS | cmp "$folder/перевод.swift" -
  "$fum" --перевести-вызовы-в-swift < "$folder/проверка.jsonl" | cmp "$folder/перевод.swift" -
done
bash "$base/проверить-перевод.sh" "$fum" Foundation Portable
bash "$d/проверить-файл.sh" "$fum" "$root/проверка-Foundation-Portable/перевод"
bash "$d/проверить-эффекты-множеств.sh" "$fum" --границы-url "$root/проверка-Foundation-Portable/перевод"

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
  if [[ $count == 707 ]]; then bash "$d/проверить-эффекты-множеств.sh" "$fum" --интервалы "$exe"; fi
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
for folder in "$work/ресурс" "$work/части"; do
  test ! -e "$folder/fum"
  test ! -e "$folder/translated"
  cmp "$resource/FUMA-resource-419c.txt" "$folder/FUMA-resource-419c.txt"
done
сверить_семейства
echo "Foundation/Portable macOS OK"
