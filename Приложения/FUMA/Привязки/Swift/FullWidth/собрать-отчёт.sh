#!/bin/bash
# Из корня FUM. Выводим только завершённую сводку без локальных путей к сборкам.
set -euo pipefail
[[ ( $# == 3 || $# == 4 ) && -x $1 && -x $2 && -f $3 ]] || exit 2
fum=$1
gen=$2
graph=$3
if [[ $# == 4 ]]; then [[ $4 =~ ^[0-9a-f]{64}$ ]] || exit 2; fi
base=Приложения/FUMA/Привязки
swift=$base/Swift
dir=$swift/FullWidth
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
generator=Инструменты/генератор-привязок
files=(
  "$src"/{КаталогAPI,КортежиSwift,Последовательности,ПотокНативныхВызовов}.swift
  "$sim"/{ПривязкиAPI,Минимум,main}.swift
  "$generator"/Sources/{Генерация,ПроверкаЦелых}.swift
  "$generator/Tests/ПроверкиПривязок.swift"
  Приложения/FUMA/macOS/Tests/ИсполнениеОператораTests/НативныеВызовыTests.swift
  "$base"/{охват-рантайма.sh,охват-рантайма-macOS.tsv,недоступные-символы-macOS.json}
  "$base"/{проверить-перевод.sh,сверить-ответы.jq,проверить-сверку-эффектов.sh,сверить-эффекты.sh,сверить-страницы-эффектов.jq}
  "$swift"/{Simulator.diff,Integers/README.md,Integers/сверить.sh,Integers/покрытие.jq}
  "$dir"/{собрать-отчёт.sh,проверить-ядро.sh,сверить-отказы.sh,отказы.jq}
)
for suite in "$swift" "$swift/Integers" "$dir" "$swift/Effects" "$swift/Exact" "$swift/Conversions" "$swift/Radix" "$swift/RadixFunctions" "$swift/Optional"; do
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
  ReportingOverflow,FullWidth,quotientAndRemainder 10001 "$swift/Integers/README.md" --разбор-целых |
  cmp "$src/КортежиSwift.swift" -
"$gen" --последовательности "$graph" | cmp "$src/Последовательности.swift" -
bash "$base/проверить-сверку-эффектов.sh" >&2
rejectPreview() {
  local status=0
  bash "$dir/проверить-ядро.sh" "$@" >/dev/null || status=$?
  [[ $status == 2 ]] || { echo "Ожидался отказ для $*" >&2; exit 1; }
}
rejectPreview --до-выпуска
rejectPreview --до-выпуска ../Exact
rejectPreview --до-выпуска Conversions --симуляторы
rejectPreview --устройства --до-выпуска Exact
preview=$(bash "$dir/проверить-ядро.sh" --до-выпуска Radix)
# Ранний отказ при старом формате каталога до сборки всех переводов.
division=$(bash "$dir/сверить-отказы.sh" "$fum")
bash "$base/охват-рантайма.sh" "$fum" --проверить-остаток | cmp "$base/охват-рантайма-macOS.tsv" -
full=$(bash "$swift/Integers/сверить.sh" "$fum" "$gen")
bash "$base/проверить-перевод.sh" "$fum" Swift Effects >&2
bash "$base/проверить-перевод.sh" "$fum" Swift Optional >&2
functions="$swift/RadixFunctions"
"$gen" --проверка-фабрик-разбора входы | cmp "$functions/проверка.jsonl" -
"$gen" --проверка-фабрик-разбора ожидания | cmp "$functions/ожидание.jsonl" -
bash "$base/проверить-перевод.sh" "$fum" Swift RadixFunctions >&2
# После проверки обоих исполнителей у каждого общего примера должны совпасть id и весь ответ.
pairs=$(jq -en --slurpfile direct "$swift/Radix/проверка.jsonl" --slurpfile expected "$swift/Radix/ожидание.jsonl" \
  --slurpfile factory "$functions/ожидание.jsonl" '
  [range(0; $direct|length) as $i | select($direct[$i]."операция"|contains("128")|not) | $expected[$i]] as $common |
  if ($common|length) == 0 or $common != [$factory[] | select(.id|test("^[0-9]+$"))]
  then error("расходятся ответы двух форм разбора")
  else {"совпало":($common|length),"толькоПрямой":(($direct|length)-($common|length))} end')
counts=$(for name in . Integers FullWidth Effects Exact Conversions Radix RadixFunctions Optional; do
  jq -s --arg name "$name" '{key: (if $name == "." then "Swift" else "Swift/" + $name end), value: length}' "$swift/$name/проверка.jsonl" || exit 1
done | jq -s 'from_entries')
n=$(jq -er '."всего"' <<< "$full")
catalog() {
  jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$fum" --поток-нативных-вызовов
}
pages=$(catalog | jq -er '."результат" // error("нет страницы")' | shasum -a 256 | cut -d' ' -f1)
# Границы страниц сдвигаются при добавлении ключей. Сравниваем сами записи в порядке выдачи.
entries=$(catalog | jq -cS '."результат" | fromjson | ."функции"[]' | shasum -a 256 | cut -d' ' -f1)
previous=$(catalog |
  jq -cSn --slurpfile examples "$swift/Radix/проверка.jsonl" '
    (reduce $examples[] as $q ({}; .[$q."операция"] = true)) as $new |
    inputs | ."результат" | fromjson | ."функции"[] | select($new[."операция"] != true)' |
  shasum -a 256 | cut -d' ' -f1)
if [[ $# == 4 && "$previous" != "$4" ]]; then
  echo "Изменились прежние записи каталога, получен SHA-256 $previous" >&2
  exit 1
fi
small=$(bash "$dir/проверить-ядро.sh" --устройства --симуляторы)
after=$(inputs)
[[ "$before" == "$after" ]] || { echo 'За время сверки изменились входы' >&2; exit 1; }
jq -en --arg os "$system" --arg swift "$compiler" --arg xcode "$xcode" \
  --argjson inputs "$before" --argjson full "$full" --argjson counts "$counts" --arg pages "$pages" --arg previous "$previous" --arg entries "$entries" --arg baseline "${4:-}" \
  --argjson pairs "$pairs" --argjson small "$small" --argjson preview "$preview" --argjson division "$division" '
  if $full."деление" != $division or ($small."исполнение" | length) != 5
     or ($small."проверкаSIL" | length) != 4 or any($small."исполнение"[]; ."деление" != $division)
  then error("различаются сведения о делении или неполон набор целей")
  elif $preview."схема" != "fuma.до-выпуска.1" or $preview."сверенСохранённыйПеревод" != false or
       $preview."цель" != $small."исполнение"[0]."цель" or
       $preview."наборы".Radix != $small."исполнение"[0]."наборы".Radix
  then error("предварительная и полная проверки расходятся")
  elif $full."разбор"."сигнатуры" != 12 or
       ([$full."разбор" | ."числа", ."пустые", .EINVAL] | add) != $counts["Swift/Radix"] or
       $full."преобразования"."сигнатуры" != 432 or
       $full."преобразования"."тройки" * 3 != $counts["Swift/Conversions"] or
       $full."точные"."сигнатуры" != 144 or
       ($full."точные"."числа" + $full."точные"."пустые") != $counts["Swift/Exact"] or
       any($small."исполнение"[]; . as $run |
         any(["FullWidth","Exact","Conversions","Radix"][]; . as $name | $run."наборы"[$name] |
           ."рантайм" != $counts["Swift/" + $name] or ."перевод" != ."рантайм" or
           ."переводSHA256" != $small."исполнение"[0]."наборы"[$name]."переводSHA256"))
  then error("неполное покрытие целых или разные переводы") else
    {"схема":"fuma.сверка-целых.4","macOS":$os,"swift":$swift,"Xcode":$xcode,
     "sha256":$inputs,"обычныйКаталогSHA256":$pages,"сверкаСтраниц":$full,
     "записиКаталогаSHA256":$entries,
     "безРазбора":({"записи":($full."всего" - $full."разбор"."сигнатуры"),"sha256":$previous} +
       (if $baseline == "" then {} else {"совпалоСЗаданнымSHA256":true} end)),
     "сопоставлениеРазбора":$pairs,"совпалоУКаждогоИсполнителяMacOS":$counts,"предварительнаяПроверка":$preview,"малыйПрофиль":$small}
  end'
