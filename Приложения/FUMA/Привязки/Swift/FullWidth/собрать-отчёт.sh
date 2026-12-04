#!/bin/bash
# Из корня FUM. Выводим только завершённую сводку без локальных путей к сборкам.
set -euo pipefail
# Одна и та же выборка для обновления файла и независимой сверки выпуска.
cards=(
  привязки-API.md:simd/simd
  часы-Darwin.md:Darwin/Darwin
  процесс-Darwin.md:unistd
  числа-CoreGraphics.md:CoreGraphics/CoreGraphics
  геометрия-CoreGraphics.md:CoreGraphics/CoreGraphics@CoreFoundation
  значения-Swift.md:Swift/Swift
  операторы-Swift.md:Swift/Swift
  массив-Swift.md:Swift/Swift
  варианты-Optional.md:Swift/Swift
  словарь-Swift.md:Swift/Swift
  значения-Foundation.md:Foundation/Foundation
  коллекции-Foundation.md:Foundation/Foundation
  состояние-Progress.md:Foundation/Foundation
  ошибки-Swift.md:Foundation/Foundation
  ссылка-PDFKit.md:PDFKit/PDFKit
  память-вызовов.md:Swift/Swift
  угол-SwiftUI.md:SwiftUICore/SwiftUICore
  главный-актор-AppKit.md:AppKit/AppKit
  индекс-коллекции-AppKit.md:AppKit/AppKit@Foundation
  передача-строки.md:CoreTransferable/CoreTransferable@Swift
  типы-передачи.md:UniformTypeIdentifiers/UniformTypeIdentifiers
  флаги-SpriteKit.md:SpriteKit/_SpriteKit_SwiftUI@SpriteKit
  целые-128-Swift.md:Swift/Swift
  числа-Swift.md:Swift/Swift
)
header=.fum-sdk/проверка-деления/Darwin-include.symbols.json
prepareHeader() {
  local sdk
  sdk=$(xcrun --show-sdk-path)
  mkdir -p "${header%/*}"
  # У графа из общего каталога unistd другое имя модуля. Карточке нужен Darwin.
  xcrun clang -extract-api -x c-header -target arm64-apple-macos14.0 -isysroot "$sdk" \
    --product-name=Darwin "$sdk/usr/include/unistd.h" -o "$header"
}
selection() {
  local root=$1 pair card graph
  local args=() paths=()
  for pair in "${cards[@]}"; do
    card=Приложения/FUMA/macOS/docs/${pair%:*}
    graph=${pair#*:}
    if [[ $graph == unistd ]]; then graph=$header; else graph=$root/$graph.symbols.json; fi
    args+=("$card" "$graph")
    paths+=("$card" "$graph")
  done
  if [[ $2 == код ]]; then
    "$gen" "${args[@]}"
  else
    # Для отчёта сохраняем относительные имена, даже если корень графов задан абсолютно.
    shasum -a 256 "${paths[@]}" | jq -Rn --arg root "$root/" '
      [inputs | {key:(.[66:] | if startswith($root) then "graphs/" + ltrimstr($root) else . end),
                 value:.[0:64]}] | from_entries'
  fi
}
if [[ ${1:-} == --выборка ]]; then
  [[ $# == 3 && -x $2 && -d $3 ]] || exit 2
  gen=$2
  prepareHeader
  selection "$3" код
  exit 0
fi
catalog() {
  jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$fum" --поток-нативных-вызовов
}
selectedKeys() {
  catalog | jq -c --argjson n "$n" '
    foreach (., inputs, null) as $page
      ({offset:0};
       if $page == null then
         if .offset == $n then . + {rows:[]} else error("неполный каталог") end
       else
         ($page."результат" | fromjson) as $p |
         if $p."всего" != $n or $page.id != (.offset|tostring) or
            ($p."функции"|length) != ([32,$n-.offset]|min)
         then error("разрыв страниц")
         else .offset += ($p."функции"|length) | .rows = $p."функции" end
       end;
       .rows[] | . as $row | (."операция" + " " + ."возвращает") as $types |
       (if ($types|contains("Int128")) and ($types|test("(^|[^[:alnum:]_])U?Int128([^[:alnum:]_]|$)"))
        then ["широкие",$row."операция"] else empty end),
       (if ($row."операция"|startswith("Swift.") and contains(".isTriviallyIdentical("))
        then ["сравнение",$row."операция"] else empty end),
       (if ($row."операция" | startswith("Swift.Unicode.UTF8.ValidationError.") or
          .=="Swift.EncodingError.debugDescription(EncodingError)" or .=="Swift.DecodingError.debugDescription(DecodingError)" or
          .=="Swift.Duration.nanoseconds(Double)" or .=="Swift.Duration.microseconds(Double)" or .=="Swift.Duration.==(Duration,Duration)")
        then ["ошибки",$row."операция"] else empty end))' |
    jq -cs 'group_by(.[0]) | map({key:.[0][0],value:map(.[1])|sort}) | from_entries |
      if any(.[];length != (unique|length)) then error("повтор ключа") else . end'
}
wideKeys() {
  jq -c '."широкие" | if length == 0 then error("нет ключей") else
    to_entries[] | {id:(.key|tostring),"операция":.value,"аргументы":{}} end' <<< "$selected"
}
base=Приложения/FUMA/Привязки
swift=$base/Swift
dir=$swift/FullWidth
identity=$swift/Identity
properties=$swift/Availability
overloads=$swift/Overloads
targets=(arm64-apple-macos27.3 arm64-apple-{ios,tvos,xros,watchos}27.3{,-simulator})
digest() { shasum -a 256 < "$1" | cut -d' ' -f1; }

checkOverloadTarget() {
  local file=$1 target=$2 suffix os variant='' hashes after result
  local graphs=("$file" "${file%/*}/"*@Swift.symbols.json)
  suffix=${target#arm64-apple-}
  os=${suffix%%27.3*}
  if [[ $os == macos ]]; then os=macosx; fi
  if [[ $suffix == *-simulator ]]; then variant=simulator; fi
  hashes=$(shasum -a 256 "${graphs[@]}") || return
  jq -e --arg os "$os" --arg variant "$variant" '
      .module.name == "Swift" and (.module.platform |
        .vendor == "apple" and (.architecture == "arm64" or .architecture == "aarch64") and
        (.environment // "") == $variant and .operatingSystem.name == $os and
        (.operatingSystem.minimumVersion | .major == 27 and .minor == 3 and (.patch // 0) == 0))
    ' "$file" >/dev/null || { echo "Чужая платформа $target" >&2; return 1; }
  "$gen" --сверить-методы-swift "$file" "$base/Библиотеки" Приложения/FUMA/macOS/docs/специализации-Swift.json --перевод \
    < "$overloads/все.swift" | cmp - "$overloads/сопоставление.json" || return
  result=$(bash "$overloads/проверить-выбор.sh" "$overloads/сопоставление.json" "$overloads/все.swift" "$target") || return
  after=$(shasum -a 256 "${graphs[@]}") || return
  [[ $after == "$hashes" ]] || { echo "Изменились графы $target" >&2; return 1; }
  jq -ce --arg hashes "$hashes" --arg target "$target" --slurpfile ref "$overloads/выбор.json" '
    if ."цель" != $target or ."выбор" != $ref[0]."выбор" or ."проверено" != $ref[0]."проверено" or
       ."сопоставлениеSHA256" != $ref[0]."сопоставлениеSHA256" or ."переводSHA256" != $ref[0]."переводSHA256"
    then error("Выбор перегрузок отличается для " + $target)
    else del(."выбор") + {
      "графыSHA256":($hashes | split("\n") |
        map({key:(.[66:]|split("/")|last), value:.[0:64]}) | from_entries)
    } end' <<< "$result"
}
byTarget() {
  jq -es 'map({key:."цель",value:del(."цель")}) | from_entries'
}
if [[ ${1:-} == --сверить-перегрузки ]]; then
  [[ $# == 3 && -x $2 && -d $3 ]] || exit 2
  gen=$2
  for target in "${targets[@]}"; do
    checkOverloadTarget "$3/$target/graphs/Swift/Swift.symbols.json" "$target" || exit
    echo "$target выбор перегрузок совпал" >&2
  done | byTarget
  exit 0
fi

checkPropertyKeys() {
  local expected found
  expected=$(jq -ce '."ошибки" | select(length>0)' <<< "$selected")
  found=$(jq -cs 'map(."операция") | unique' "$properties/проверка.jsonl")
  [[ "$found" == "$expected" ]] || { echo "Поток ошибок расходится с каталогом" >&2; exit 1; }
}

# Сверяем по порядку каждую регистрацию перевода с запрошенным ключом.
# Простого числа условий недостаточно при пропуске или повторе.
guardedKeys() {
  awk -F '"' '
    ready { print $2; ready=0 }
    /^ +if #available\(macOS (15\.0|27\.3), iOS 18\.0, tvOS 18\.0, watchOS 11\.0, visionOS 2\.0, \*\) \{$/ { ready=1 }
    END { if (ready) exit 1 }'
}
identityOutputs() {
  local examples input expected code found wanted
  examples=$(jq -c '."сравнение"' <<< "$selected" | jq -c -f "$identity/примеры.jq")
  input=$(jq -c '."вход"' <<< "$examples")
  expected=$(jq -cS '."ответ"' <<< "$examples")
  if [[ $1 == проверка ]]; then
    # Побайтную сверку с фактическим переводом выполнит общий проверить-перевод.sh.
    code=$(cat "$identity/перевод.swift" && printf .)
  else
    code=$(printf '%s\n' "$input" | "$fum" --перевести-вызовы-в-swift && printf .)
  fi
  # Сравниваем условие перед каждым фактическим вызовом. Пропуск, повтор и
  # распространение условия строк на другую коллекцию меняют список.
  found=$(printf %s "${code%.}" | awk -F '"' '
    /try выполнить[^"]*\"Swift\..*\.isTriviallyIdentical\(/ { print $2 "\t" prev }
    { prev=$0; sub(/^ +/, "", prev) }')
  wanted=$(jq -r '."операция" | select(contains(".isTriviallyIdentical(")) | . + "\tif #available(macOS 27.3, " +
    (if test("^Swift\\.(String|Substring)\\.") then "iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, " else "" end) +
    "*) {"' <<< "$input")
  if [[ "$found" != "$wanted" ]]; then
    echo 'Не совпали ключи или условия isTriviallyIdentical' >&2
    diff -u <(printf '%s\n' "$wanted") <(printf '%s\n' "$found") >&2
    exit 1
  fi
  paths+=("$identity/проверка.jsonl" "$identity/ожидание.jsonl")
  bodies+=("$input"$'\n' "$expected"$'\n')
  if [[ $1 != проверка ]]; then
    paths+=("$identity/перевод.swift")
    bodies+=("${code%.}")
  fi
}
checkOutputs() {
  local i
  for i in "${!paths[@]}"; do printf %s "${bodies[i]}" | cmp "${paths[i]}" -; done
}
saveOutputs() {
  for path in "${paths[@]}"; do
    [[ ! -L $path && ( ! -e $path || -f $path ) ]] || exit 1
  done
  # При ошибке записи уже обновлённые файлы остаются видны в Git.
  for i in "${!paths[@]}"; do
    path=${paths[i]}
    if [[ ! -f $path ]] || ! printf %s "${bodies[i]}" | cmp -s "$path" -; then
      printf %s "${bodies[i]}" > "$path"
      echo "$path" >&2
    fi
  done
}
wideOutputs() {
  local keys128 all expectedKeys actualKeys
  # До записи получаем все исходники. Точка сохраняет завершающие переводы строк.
  keys128=$(wideKeys)
  all=$(printf '%s\n' "$keys128" | "$fum" --перевести-вызовы-в-swift && printf .)
  expectedKeys=$(jq -r '."операция"' <<< "$keys128")
  actualKeys=$(printf %s "${all%.}" | guardedKeys)
  [[ $actualKeys == "$expectedKeys" ]] || { echo "Пропущено условие доступности или изменён порядок ключей" >&2; exit 1; }
  paths+=("$dir/ключи-128.jsonl" "$dir/все-128.swift")
  bodies+=("$keys128"$'\n' "${all%.}")
}
translations() {
  local suite source
  for suite in . Integers Values FullWidth Exact Conversions Radix RadixFunctions "$@"; do
    source=$("$fum" --перевести-вызовы-в-swift < "$swift/$suite/проверка.jsonl" && printf .)
    [[ $source == '// @generated FUMA --перевести-вызовы-в-swift '* ]] || exit 1
    if [[ $suite == Availability ]]; then
      printf %s "$source" | bash "$properties/сверить.sh" --условия
    fi
    paths+=("$swift/$suite/перевод.swift")
    bodies+=("${source%.}")
  done
}
paths=()
bodies=()
if [[ ${1:-} == --ключи-128 || ${1:-} == --обновить-переводы-128 || ${1:-} == --обновить-сравнение || ${1:-} == --обновить-переводы ]]; then
  [[ $# == 2 && -x $2 ]] || exit 2
  fum=$2
  n=$(printf '%s\n' '{"id":"0","операция":"каталог-функций","аргументы":{"начало":"0"}}' |
    "$fum" --поток-нативных-вызовов | jq -er '."результат" | fromjson | ."всего" | select(.>0 and floor==.)')
  selected=$(selectedKeys)
  if [[ $1 == --ключи-128 ]]; then wideKeys; exit 0; fi
  case "$1" in
    --обновить-переводы-128) wideOutputs; translations ;;
    --обновить-сравнение) identityOutputs обновление ;;
    --обновить-переводы) checkPropertyKeys; wideOutputs; translations Availability; identityOutputs обновление ;;
    *) exit 2 ;;
  esac
  saveOutputs
  exit 0
fi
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
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
generator=Инструменты/генератор-привязок
files=(
  "$src"/{КаталогAPI,ПривязкиAPI,КортежиSwift,Последовательности,ПотокНативныхВызовов}.swift
  "$sim"/{ПривязкиAPI,Минимум,main}.swift
  "$generator"/Sources/{Генерация,ПроверкаЦелых,БиблиотекиSDK,РеестрSDK}.swift
  "$swift"/Values/{проверка.jsonl,ожидание.jsonl,перевод.swift}
  "$identity"/{примеры.jq,проверка.jsonl,ожидание.jsonl,перевод.swift}
  "$properties"/{сверить.sh,проверка.jsonl,ожидание.jsonl,перевод.swift}
  "$overloads"/{сверить.sh,проверить-выбор.sh,выбор.json,проверка.jsonl,ожидание.jsonl,перевод.swift,ключи.jsonl,все.swift,сопоставление.json}
  Приложения/FUMA/macOS/docs/специализации-Swift.json
  "$base/Библиотеки/SHA256SUMS" "$generator/Sources/ПроверкаSDK.swift"
  "$generator/Tests/ПроверкиПривязок.swift" "$generator/Plugin/Подключение.swift"
  "$base/доступность-Swift.json" Приложения/FUMA/macOS/проверки/метки.swift
  Приложения/FUMA/macOS/Tests/ИсполнениеОператораTests/НативныеВызовыTests.swift
  "$base"/{охват-рантайма.sh,охват-рантайма-macOS.tsv,недоступные-символы-macOS.json}
  "$base"/{проверить-перевод.sh,сверить-ответы.jq,проверить-сверку-эффектов.sh,сверить-эффекты.sh,сверить-страницы-эффектов.jq}
  "$swift"/{Simulator.diff,Integers/README.md,Integers/сверить.sh,Integers/покрытие.jq}
  "$dir"/{ключи-128.jsonl,все-128.swift,собрать-отчёт.sh,проверить-ядро.sh,сверить-отказы.sh,отказы.jq,сопоставить-разбор.jq,прежние-записи.jq}
)
suites=("$swift" "$swift/Integers" "$dir" "$swift/Effects" "$swift/Exact" "$swift/Conversions" "$swift/Radix" "$swift/RadixFunctions" "$swift/Optional")
for suite in "${suites[@]}"; do
  files+=("$suite"/{проверка.jsonl,ожидание.jsonl,перевод.swift})
done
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
if (( !onlyGrowth )); then
  files+=("${graph%/*}/"*@Swift.symbols.json)
  if [[ $# == 5 ]]; then
    for target in "${targets[@]}"; do
      files+=("$5/$target/graphs/Swift/Swift.symbols.json" "$5/$target/graphs/Swift/"*@Swift.symbols.json)
    done
  fi
  before=$(inputs)
fi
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
methods=$(bash "$overloads/сверить.sh" "$fum" "$gen" "$graph")
propertyAudit=$("$gen" --сверить-свойства-swift "$graph" "$base/Библиотеки")
# Пятый аргумент включает сверку всех девяти графов SDK выпуска 27.3.
# Одного совпадения имени каталога недостаточно для определения платформы.
graphs=null
selectionHashes=null
if [[ $# == 5 ]]; then
  root="$5/arm64-apple-macos27.3/graphs"
  prepareHeader
  selectionHashes=$(selection "$root" суммы)
  selection "$root" код | cmp "$src/ПривязкиAPI.swift" -
  graphs='{}'
  reports=()
  for target in "${targets[@]}"; do
    file="$5/$target/graphs/Swift/Swift.symbols.json"
    report=$(checkOverloadTarget "$file" "$target")
    reports+=("$report")
    sha=$(jq -er '."графыSHA256"["Swift.symbols.json"]' <<< "$report")
    "$gen" --доступность-swift "$file" | cmp "$base/доступность-Swift.json" -
    "$gen" --сверить-свойства-swift "$file" "$base/Библиотеки" | cmp - <(printf '%s\n' "$propertyAudit")
    "$gen" --последовательности "$file" | cmp "$src/Последовательности.swift" -
    "$gen" --цель arm64-apple-macos15.0 --кортежи-sdk "$file" \
      ReportingOverflow,FullWidth,quotientAndRemainder 10001 "$swift/Integers/README.md" --разбор-целых |
      cmp "$src/КортежиSwift.swift" -
    echo "$target профиль и обе таблицы совпали" >&2
    [[ $(digest "$file") == "$sha" ]] || exit 1
    graphs=$(jq -cn --argjson old "$graphs" --arg key "$target" --arg sha "$sha" '$old + {($key):$sha}')
  done
  jq -e --arg sha "$(digest "$graph")" 'length == 9 and .["arm64-apple-macos27.3"] == $sha' <<< "$graphs" >/dev/null
  methods=$(printf '%s\n' "${reports[@]}" | byTarget |
    jq -ce --argjson methods "$methods" '$methods + {"выборПоЦелям":.}')
fi
system=$(sw_vers -productVersion)
compiler=$(xcrun swiftc --version 2>&1)
xcode=$(xcodebuild -version)
"$gen" --цель arm64-apple-macos15.0 --кортежи-sdk "$graph" \
  ReportingOverflow,FullWidth,quotientAndRemainder 10001 "$swift/Integers/README.md" --разбор-целых |
  cmp "$src/КортежиSwift.swift" -
"$gen" --доступность-swift "$graph" | cmp "$base/доступность-Swift.json" -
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
bash "$base/проверить-перевод.sh" "$fum" Swift Values >&2
functions="$swift/RadixFunctions"
"$gen" --проверка-фабрик-разбора входы | cmp "$functions/проверка.jsonl" -
"$gen" --проверка-фабрик-разбора ожидания | cmp "$functions/ожидание.jsonl" -
bash "$base/проверить-перевод.sh" "$fum" Swift RadixFunctions >&2
# После проверки обоих исполнителей у каждого общего примера должны совпасть id и весь ответ.
pairs=$(jq -cn --slurpfile direct "$swift/Radix/проверка.jsonl" --slurpfile expected "$swift/Radix/ожидание.jsonl" \
  --slurpfile calls "$functions/проверка.jsonl" --slurpfile factory "$functions/ожидание.jsonl" \
  '{direct:$direct,expected:$expected,calls:$calls,factory:$factory}' | jq -e -f "$dir/сопоставить-разбор.jq")
counts=$(for name in . Integers FullWidth Effects Exact Conversions Radix RadixFunctions Optional Values Identity Availability Overloads; do
  jq -s --arg name "$name" '{key: (if $name == "." then "Swift" else "Swift/" + $name end), value: length}' "$swift/$name/проверка.jsonl" || exit 1
done | jq -s 'from_entries')
n=$(jq -er '."всего"' <<< "$full")
selected=$(selectedKeys)
checkPropertyKeys
wideOutputs
identityOutputs проверка
checkOutputs
bash "$base/проверить-перевод.sh" "$fum" Swift Identity >&2
bash "$properties/сверить.sh" "$fum" >&2
wideCount=$(jq -s length "$dir/ключи-128.jsonl")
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
if [[ $# == 5 ]]; then
  selectionAfter=$(selection "$root" суммы)
  [[ "$selectionAfter" == "$selectionHashes" ]] || { echo "Изменились входы выборки" >&2; exit 1; }
fi
after=$(inputs)
[[ "$before" == "$after" ]] || { echo 'За время сверки изменились входы' >&2; exit 1; }
jq -en --arg os "$system" --arg swift "$compiler" --arg xcode "$xcode" \
  --argjson methods "$methods" --argjson properties "$propertyAudit" --argjson inputs "$before" --argjson full "$full" --argjson counts "$counts" --arg pages "$pages" --argjson growth "$growth" --arg entries "$entries" \
  --argjson wide "$wideCount" --argjson graphs "$graphs" --argjson selection "$selectionHashes" --arg legacy "$legacy" --argjson pairs "$pairs" --argjson small "$small" --argjson preview "$preview" --argjson division "$division" '
  if $methods."целиSIL" != ["arm64-apple-macos14.0","arm64-apple-ios27.0","arm64-apple-tvos17.0","arm64-apple-watchos10.0","arm64-apple-xros1.0"] or $full."деление" != $division or ($small."исполнение" | length) != 5
     or ($small."проверкаSIL" | length) != 4 or any($small."исполнение"[]; ."деление" != $division)
     or $small."границыСвойствSIL" != [
       ("macos","ios","tvos","xros","watchos") as $os |
       (if $os == "ios" then "27.0" else ({"macos":"15.0","tvos":"18.0","xros":"2.0","watchos":"11.0"}[$os]),"26.0","26.3","26.4" end) as $v |
       "arm64-apple-"+$os+$v]
     or ($small."переводСвойствНаСимуляторах" | keys) != ([$small."исполнение"[1:][] | ."цель"] | sort)
     or any($small."переводСвойствНаСимуляторах"[]; . != $counts["Swift/Availability"])
     or ($small."переводПерегрузокНаСимуляторах" | keys) != ($small."переводСвойствНаСимуляторах" | keys)
     or any($small."переводПерегрузокНаСимуляторах"[]; . != $counts["Swift/Overloads"])
     or $small."границыСравненияSIL" != [
       ("macos","ios","tvos","xros","watchos") as $os | (if $os == "ios" then "27.0" else "26.0","27.0" end) as $v | "arm64-apple-"+$os+$v]
     or $small."границыInt128SIL" != [
       "arm64-apple-macos14.0","arm64-apple-macos15.0","arm64-apple-ios27.0",
       "arm64-apple-tvos17.0","arm64-apple-tvos18.0","arm64-apple-xros1.0","arm64-apple-xros2.0",
       "arm64-apple-watchos10.0","arm64-apple-watchos11.0"]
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
         any(["Swift","FullWidth","Exact","Conversions","Radix","RadixFunctions"][]; . as $name |
           (if $name == "Swift" then $name else "Swift/" + $name end) as $path |
           $run."наборы"[$name] | ."рантайм" != $counts[$path] or ."перевод" != ."рантайм" or
           ."переводSHA256" != $small."исполнение"[0]."наборы"[$name]."переводSHA256"))
  then error("неполное покрытие целых или разные переводы") else
    {"схема":"fuma.сверка-целых.10","сверкаМетодов":$methods,"сверкаСвойств":$properties,"переведеноСInt128":$wide,"входыВыборки":$selection,"графыПоследовательностей":$graphs,"последовательностиБез128SHA256":$legacy,"macOS":$os,"swift":$swift,"Xcode":$xcode,
     "sha256":$inputs,"обычныйКаталогSHA256":$pages,"сверкаСтраниц":$full,
     "записиКаталогаSHA256":$entries,
     "прежнийКаталог":$growth,
     "сопоставлениеРазбора":$pairs,"совпалоУКаждогоИсполнителяMacOS":$counts,"предварительнаяПроверка":$preview,"малыйПрофиль":$small}
  end'
