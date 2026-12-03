#!/bin/bash
# Из корня FUM. Выводим только завершённую сводку без локальных путей к сборкам.
set -euo pipefail
[[ $# == 3 && -x $1 && -x $2 && -f $3 ]] || exit 2
fum=$1
gen=$2
graph=$3
base=Приложения/FUMA/Привязки
swift=$base/Swift
dir=$swift/FullWidth
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
generator=Инструменты/генератор-привязок
files=(
  "$src"/{КаталогAPI,КортежиSwift,ПотокНативныхВызовов}.swift
  "$sim"/{ПривязкиAPI,Минимум,main}.swift
  "$generator"/Sources/{Генерация,ПроверкаЦелых}.swift
  "$generator/Tests/ПроверкиПривязок.swift"
  Приложения/FUMA/macOS/Tests/ИсполнениеОператораTests/НативныеВызовыTests.swift
  "$base"/{проверить-перевод.sh,проверить-сверку-эффектов.sh,сверить-эффекты.sh,сверить-страницы-эффектов.jq}
  "$swift"/{Simulator.diff,Integers/README.md,Integers/сверить.sh,Integers/покрытие.jq}
  "$dir"/{собрать-отчёт.sh,проверить-ядро.sh,сверить-отказы.sh,отказы.jq}
)
for suite in "$swift" "$swift/Integers" "$dir" "$swift/Effects"; do
  files+=("$suite"/{проверка.jsonl,ожидание.jsonl,перевод.swift})
done
digest() { shasum -a 256 < "$1" | cut -d' ' -f1; }
inputs() {
  local app tool sdk paths
  app=$(digest "$fum") || return
  tool=$(digest "$gen") || return
  sdk=$(digest "$graph") || return
  paths=$(shasum -a 256 "${files[@]}") || return
  printf '%s\n' "$paths" | jq -Rn --arg app "$app" --arg tool "$tool" --arg sdk "$sdk" '
    {"fum":$app,"генератор":$tool,"графSwift":$sdk,
     "файлы":([inputs | {key:.[66:], value:.[0:64]}] | from_entries)}'
}
before=$(inputs)
system=$(sw_vers -productVersion)
compiler=$(xcrun swiftc --version 2>&1)
xcode=$(xcodebuild -version)
"$gen" --цель arm64-apple-macos15.0 --кортежи-sdk "$graph" \
  ReportingOverflow,FullWidth,quotientAndRemainder 10001 "$swift/Integers/README.md" |
  cmp "$src/КортежиSwift.swift" -
bash "$base/проверить-сверку-эффектов.sh" >&2
# Ранний отказ при старом формате каталога до сборки всех переводов.
division=$(bash "$dir/сверить-отказы.sh" "$fum")
full=$(bash "$swift/Integers/сверить.sh" "$fum" "$gen")
bash "$base/проверить-перевод.sh" "$fum" Swift Effects >&2
counts=$(for name in . Integers FullWidth Effects; do
  jq -s --arg name "$name" '{key: (if $name == "." then "Swift" else "Swift/" + $name end), value: length}' "$swift/$name/проверка.jsonl" || exit 1
done | jq -s 'from_entries')
n=$(jq -er '."всего"' <<< "$full")
pages=$(jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$fum" --поток-нативных-вызовов |
  jq -er '."результат" // error("нет страницы")' | shasum -a 256 | cut -d' ' -f1)
small=$(bash "$dir/проверить-ядро.sh" --устройства --симуляторы)
after=$(inputs)
[[ "$before" == "$after" ]] || { echo 'За время сверки изменились входы' >&2; exit 1; }
jq -en --arg os "$system" --arg swift "$compiler" --arg xcode "$xcode" \
  --argjson inputs "$before" --argjson full "$full" --argjson counts "$counts" --arg pages "$pages" \
  --argjson small "$small" --argjson division "$division" '
  if $full."деление" != $division or ($small."исполнение" | length) != 5
     or ($small."проверкаSIL" | length) != 4 or any($small."исполнение"[]; ."деление" != $division)
  then error("различаются сведения о делении или неполон набор целей") else
    {"схема":"fuma.сверка-деления.1","macOS":$os,"swift":$swift,"Xcode":$xcode,
     "sha256":$inputs,"обычныйКаталогSHA256":$pages,"сверкаСтраниц":$full,
     "совпалоУКаждогоИсполнителяMacOS":$counts,"малыйПрофиль":$small}
  end'
