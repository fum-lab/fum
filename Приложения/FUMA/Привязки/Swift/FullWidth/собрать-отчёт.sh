#!/bin/bash
# Из корня FUM. Выводим только завершённую сводку без локальных путей к сборкам.
set -euo pipefail
onlyGrowth=0
if [[ ${1:-} == --прирост ]]; then
  [[ $# == 2 ]] || exit 2
  onlyGrowth=1
  baseline=$2
else
  [[ ( $# == 3 || $# == 4 || $# == 5 ) && -x $1 && -x $2 && -f $3 ]] || exit 2
  fum=$1
  gen=$2
  graph=$3
  baseline=${4:-}
  if [[ $# == 5 ]]; then [[ -d $5 ]] || exit 2; fi
fi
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
  "$dir"/{собрать-отчёт.sh,проверить-ядро.sh,сверить-отказы.sh,отказы.jq,сопоставить-разбор.jq,прежние-записи.jq}
)
suites=("$swift" "$swift/Integers" "$dir" "$swift/Effects" "$swift/Exact" "$swift/Conversions" "$swift/Radix" "$swift/RadixFunctions" "$swift/Optional")
for suite in "${suites[@]}"; do
  files+=("$suite"/{проверка.jsonl,ожидание.jsonl,перевод.swift})
done
digest() { shasum -a 256 < "$1" | cut -d' ' -f1; }
# Читаем только обычные входные потоки из точного коммита. Содержимое
# прежнего выпуска остаётся данными. Git не меняет дерево, индекс и настройки.
historyGit() {
  /usr/bin/env -i PATH=/opt/homebrew/bin:/usr/bin:/bin LC_ALL=C \
    GIT_OPTIONAL_LOCKS=0 GIT_NO_LAZY_FETCH=1 GIT_NO_REPLACE_OBJECTS=1 \
    GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_ATTR_NOSYSTEM=1 \
    git -C "$PWD" "$@"
}
blob() { historyGit cat-file blob "$oid:$1"; }
keys() {
  jq -ce '."операция" | if type == "string" and length > 0 then . else error("нет операции") end'
}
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
if (( !onlyGrowth )); then before=$(inputs); fi
growth=null
if [[ -n $baseline ]]; then
  # Для вызова только с SHA предыдущего каталога нужен также источник его примеров.
  expectedSHA=''
  if [[ $baseline =~ ^[0-9a-f]{64}$ ]]; then
    expectedSHA=$baseline
    baseline='dd49f9bfe8c1f759e778dd5c26bb6b4fc8b42a07:Приложения/FUMA/Привязки/Отчёты/2026-12-03-фабрики-128.json'
  fi
  oid=${baseline%%:*}
  report=${baseline#*:}
  [[ $oid =~ ^[0-9a-f]{40}$ && $report == "$base/Отчёты/"*.json && ${report#"$base/Отчёты/"} != */* ]] || exit 2
  [[ $(historyGit cat-file -t "$oid") == commit ]] || exit 2
  old=$(blob "$report")
  reference=$(jq -er '."записиКаталогаSHA256" | select(test("^[0-9a-f]{64}$"))' <<< "$old")
  [[ -z $expectedSHA || $expectedSHA == "$reference" ]] || { echo 'Укажите коммит и путь к соответствующему отчёту' >&2; exit 1; }
  previousKeys() {
    local path hash actual
    for path in "${suites[@]}"; do
      path="$path/проверка.jsonl"
      hash=$(jq -er --arg path "$path" '.sha256."файлы"[$path]' <<< "$old") || return 1
      actual=$(blob "$path" | shasum -a 256 | cut -d' ' -f1) || return 1
      [[ $hash == "$actual" ]] || { echo "Не совпал вход $path" >&2; return 1; }
      blob "$path" | keys || return 1
    done
  }
  currentKeys() {
    local path
    for path in "${suites[@]}"; do keys < "$path/проверка.jsonl" || return 1; done
  }
  count=$(jq -er '."сверкаСтраниц"."всего" | select(type=="number" and .>0 and floor==.)' <<< "$old")
  # Не передаём неполную пару дальше. Сохраняем исходный отказ чтения или проверки хэша.
  prior=$(previousKeys | jq -cs unique)
  current=$(currentKeys | jq -cs unique)
  growth=$(
    printf '%s\n' "$prior" "$current" | jq -ces --arg base "$baseline" --arg sha "$reference" --argjson count "$count" '
      if length != 2 or (.[0]|length) == 0 or (.[0]-.[1]|length) != 0
      then error("утрачены операции прежних примеров")
      else {"источник":$base,"записи":$count,"sha256":$sha,"добавлены":(.[1]-.[0])} end'
  )
elif (( onlyGrowth )); then exit 2
fi
if (( onlyGrowth )); then jq . <<< "$growth"; exit 0; fi
# Пятый аргумент включает сверку всех девяти графов SDK выпуска 27.3.
# Одного совпадения имени каталога недостаточно для определения платформы.
graphs=null
if [[ $# == 5 ]]; then
  graphs='{}'
  for suffix in macos27.3 {ios,tvos,xros,watchos}27.3{,-simulator}; do
    target="arm64-apple-$suffix"
    file="$5/$target/graphs/Swift/Swift.symbols.json"
    os=${suffix%%27.3*}
    if [[ $os == macos ]]; then os=macosx; fi
    envName=''
    if [[ $suffix == *-simulator ]]; then envName=simulator; fi
    sha=$(digest "$file")
    jq -e --arg os "$os" --arg variant "$envName" '
      .module.name == "Swift" and (.module.platform |
        .vendor == "apple" and (.architecture == "arm64" or .architecture == "aarch64") and
        (.environment // "") == $variant and .operatingSystem.name == $os and
        (.operatingSystem.minimumVersion | .major == 27 and .minor == 3 and (.patch // 0) == 0))
    ' "$file" >/dev/null || { echo "Чужая платформа $target" >&2; exit 1; }
    "$gen" --последовательности "$file" | cmp "$src/Последовательности.swift" -
    [[ $(digest "$file") == "$sha" ]] || exit 1
    graphs=$(jq -cn --argjson old "$graphs" --arg key "$target" --arg sha "$sha" '$old + {($key):$sha}')
  done
  jq -e --arg sha "$(digest "$graph")" 'length == 9 and .["arm64-apple-macos27.3"] == $sha' <<< "$graphs" >/dev/null
fi
system=$(sw_vers -productVersion)
compiler=$(xcrun swiftc --version 2>&1)
xcode=$(xcodebuild -version)
"$gen" --цель arm64-apple-macos15.0 --кортежи-sdk "$graph" \
  ReportingOverflow,FullWidth,quotientAndRemainder 10001 "$swift/Integers/README.md" --разбор-целых |
  cmp "$src/КортежиSwift.swift" -
"$gen" --последовательности "$graph" | cmp "$src/Последовательности.swift" -
legacy=$("$gen" --последовательности-без-128 "$graph" | shasum -a 256 | cut -d' ' -f1)
[[ "$legacy" == 508b7f36541adfa31e53084869b69fbafba0dc99f5a8c1d9e3431da2282a7f0b ]] || exit 1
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
preview=$(bash "$dir/проверить-ядро.sh" --до-выпуска RadixFunctions)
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
pairs=$(jq -cn --slurpfile direct "$swift/Radix/проверка.jsonl" --slurpfile expected "$swift/Radix/ожидание.jsonl" \
  --slurpfile calls "$functions/проверка.jsonl" --slurpfile factory "$functions/ожидание.jsonl" \
  '{direct:$direct,expected:$expected,calls:$calls,factory:$factory}' | jq -e -f "$dir/сопоставить-разбор.jq")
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
if [[ $growth != null ]]; then
  previous=$(catalog | jq -c '."результат" | fromjson | ."функции"[]' |
    jq -cnS --argjson growth "$growth" -f "$dir/прежние-записи.jq" |
    shasum -a 256 | cut -d' ' -f1)
  [[ "$previous" == "$reference" ]] || { echo "Изменились прежние записи каталога, получен SHA-256 $previous" >&2; exit 1; }
  growth=$(jq -ce --argjson n "$n" '
    if ."записи" + (."добавлены"|length) != $n then error("размер каталога")
    else . + {"совпалоСЗаданнымSHA256":true} end' <<< "$growth")
fi
small=$(bash "$dir/проверить-ядро.sh" --устройства --симуляторы)
after=$(inputs)
[[ "$before" == "$after" ]] || { echo 'За время сверки изменились входы' >&2; exit 1; }
jq -en --arg os "$system" --arg swift "$compiler" --arg xcode "$xcode" \
  --argjson inputs "$before" --argjson full "$full" --argjson counts "$counts" --arg pages "$pages" --argjson growth "$growth" --arg entries "$entries" \
  --argjson graphs "$graphs" --arg legacy "$legacy" --argjson pairs "$pairs" --argjson small "$small" --argjson preview "$preview" --argjson division "$division" '
  if $full."деление" != $division or ($small."исполнение" | length) != 5
     or ($small."проверкаSIL" | length) != 4 or any($small."исполнение"[]; ."деление" != $division)
     or $small."фабрикиДоПоявленияInt128SIL" != ["arm64-apple-ios17.0","arm64-apple-tvos17.0","arm64-apple-xros1.0","arm64-apple-watchos10.0"]
  then error("различаются сведения о делении или неполон набор целей SIL и исполнения")
  elif $preview."схема" != "fuma.до-выпуска.1" or $preview."сверенСохранённыйПеревод" != false or
       $preview."цель" != $small."исполнение"[0]."цель" or
       $preview."наборы".RadixFunctions != $small."исполнение"[0]."наборы".RadixFunctions
  then error("предварительная и полная проверки расходятся")
  elif $full."разбор"."сигнатуры" != 12 or
       ([$full."разбор" | ."числа", ."пустые", .EINVAL] | add) != $counts["Swift/Radix"] or
       $full."преобразования"."сигнатуры" != 432 or
       $full."преобразования"."тройки" * 3 != $counts["Swift/Conversions"] or
       $full."точные"."сигнатуры" != 144 or
       ($full."точные"."числа" + $full."точные"."пустые") != $counts["Swift/Exact"] or
       any($small."исполнение"[]; . as $run |
         any(["FullWidth","Exact","Conversions","Radix","RadixFunctions"][]; . as $name | $run."наборы"[$name] |
           ."рантайм" != $counts["Swift/" + $name] or ."перевод" != ."рантайм" or
           ."переводSHA256" != $small."исполнение"[0]."наборы"[$name]."переводSHA256"))
  then error("неполное покрытие целых или разные переводы") else
    {"схема":"fuma.сверка-целых.6","графыПоследовательностей":$graphs,"последовательностиБез128SHA256":$legacy,"macOS":$os,"swift":$swift,"Xcode":$xcode,
     "sha256":$inputs,"обычныйКаталогSHA256":$pages,"сверкаСтраниц":$full,
     "записиКаталогаSHA256":$entries,
     "прежнийКаталог":$growth,
     "сопоставлениеРазбора":$pairs,"совпалоУКаждогоИсполнителяMacOS":$counts,"предварительнаяПроверка":$preview,"малыйПрофиль":$small}
  end'
