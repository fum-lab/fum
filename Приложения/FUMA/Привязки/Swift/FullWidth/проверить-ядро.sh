#!/bin/bash
# Малый профиль для проверки изменений каталога до сборки полного SDK.
set -euo pipefail
devices=0
simulators=0
preview=0
names=(Swift FullWidth Exact Conversions Radix RadixFunctions)
if [[ ${1:-} == --до-выпуска ]]; then
  [[ $# == 2 && ${2:-} =~ ^[A-Za-z][A-Za-z0-9]*$ ]] || exit 2
  preview=1
  names=("$2")
  shift 2
fi
for mode in "$@"; do
  case "$mode" in
    --устройства) devices=1 ;;
    --симуляторы) simulators=1 ;;
    *) exit 2 ;;
  esac
done
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sim=Приложения/FUMA/Симуляторы
dir=Приложения/FUMA/Привязки/Swift/FullWidth
build="$PWD/.fum-sdk/проверка-деления"
mkdir -p "$build"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
files=("$src"/{КаталогAPI,ПотокНативныхВызовов}.swift "$sim"/{ПривязкиAPI,Минимум,main}.swift)
mac=(-target arm64-apple-macos14.0 -module-cache-path "$build/cache")
# Сборка без кортежей должна остаться независимой от их таблицы правил.
xcrun swiftc "${flags[@]}" "${mac[@]}" -emit-sil "${files[@]}" -o /dev/null
files+=("$src/КортежиSwift.swift" "$src/Последовательности.swift")
sources=()
run() {
  if [[ -n $id ]]; then xcrun simctl spawn -s "$id" "$@"; else "$@"; fi
}
compare() {
  jq -cnS --arg backend "$1" --slurpfile requests "$2" --slurpfile expected "$3" \
    -f "$dir/../../сверить-ответы.jq" | cmp "$3" -
}
check() {
  local out=$1 label=$2 sdk=$3 actual division suites='{}'
  local suite path input expected count reference source
  shift 3
  mkdir -p "$out"
  xcrun --sdk "$sdk" swiftc "${flags[@]}" "$@" -D FUMA_TUPLES -D FUMA_SEQUENCE "${files[@]}" -o "$out/fum"
  for suite in "${names[@]}"; do
    path="$dir/../$suite"
    if [[ $suite == Swift ]]; then path="$dir/.."; fi
    input="$path/проверка.jsonl"
    expected="$path/ожидание.jsonl"
    count=$(jq -s 'length' "$input")
    test "$count" -gt 0
    test "$(jq -s 'length' "$expected")" -eq "$count"
    [[ $suite != FullWidth || $count == 324 ]] || exit 1
    run "$out/fum" --поток-нативных-вызовов < "$input" | compare "$label/$suite/рантайм" "$input" "$expected"
    # Сохраняем конечные переводы строк. Компилируем именно фактический перевод.
    source=$(run "$out/fum" --перевести-вызовы-в-swift < "$input" && printf '.')
    source=${source%.}
    actual=$(printf '%s' "$source" | shasum -a 256)
    if (( !preview )); then
      reference=$(patch -s -F0 -o - "$path/перевод.swift" < "$dir/../Simulator.diff" | shasum -a 256)
      [[ "$actual" == "$reference" ]] || { echo "Перевод изменился $suite $actual" >&2; exit 1; }
    fi
    if [[ -z $id ]]; then
      sources+=("$source")
    fi
    printf '%s' "$source" | xcrun --sdk "$sdk" swiftc "${flags[@]}" "$@" - -o "$out/перевод-$suite"
    run "$out/перевод-$suite" < "$input" | compare "$label/$suite/перевод" "$input" "$expected"
    suites=$(jq -cn --argjson old "$suites" --arg name "$suite" --arg sha "${actual%% *}" \
      --argjson n "$count" '$old + {($name):{"рантайм":$n,"перевод":$n,"переводSHA256":$sha}}')
    echo "$label $suite $count/$count у обоих исполнителей" >&2
  done
  if (( preview )); then
    jq -n --arg target "$label" --argjson suites "$suites" \
      '{"схема":"fuma.до-выпуска.1","цель":$target,"наборы":$suites,"сверенСохранённыйПеревод":false}'
    return
  fi
  if [[ -n $id ]]; then
    division=$(bash "$dir/сверить-отказы.sh" --симулятор "$id" "$out/fum")
  else
    division=$(bash "$dir/сверить-отказы.sh" "$out/fum")
  fi
  results=$(jq -cn --argjson old "$results" --arg target "$label" --argjson suites "$suites" \
    --argjson division "$division" '$old + [{"цель":$target,"наборы":$suites,"деление":$division}]')
}

id=
results=[]
sil=[]
boundaries=[]
identity=[]
properties=[]
translatedProperties='{}'
translatedOverloads='{}'
propertyDir="$dir/../Availability"
check "$build" arm64-apple-macos14.0 macosx "${mac[@]}"
if (( preview )); then exit 0; fi
if (( devices )); then
  # Сборка при текущей версии SDK сама по себе пропустит потерю #available.
  # Проверяем обе стороны границы и фактический перевод каждого потока.
  compile() {
    local sdk=$1 target=$2 extra=${3:-}
    local device=(-target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)"
                  -module-cache-path "$build/$sdk-cache" -emit-sil -o /dev/null)
    local code path
    local compiler=(xcrun --sdk "$sdk" swiftc "${flags[@]}" "${device[@]}")
    if [[ $extra == свойства ]]; then
      "${compiler[@]}" "$propertyDir/перевод.swift"
      echo "$target свойства SIL OK" >&2
      return
    fi
    if [[ $extra != сравнение ]]; then
      "${compiler[@]}" -D FUMA_TUPLES -D FUMA_SEQUENCE "${files[@]}"
      for code in "${sources[@]}"; do
        printf '%s' "$code" | "${compiler[@]}" -
      done
    fi
    if [[ $extra == полная ]]; then
      # Эти потоки используют также основную таблицу приложения.
      for path in "$dir"/../{Integers,Values}/перевод.swift "$dir/все-128.swift"; do
        "${compiler[@]}" "$path"
      done
    fi
    if [[ $extra == полная || $extra == сравнение ]]; then
      "${compiler[@]}" "$dir/../Identity/перевод.swift"
    fi
    echo "$target SIL OK" >&2
  }
  for pair in macos:macosx:14:15 ios:iphoneos:27:27 tvos:appletvos:17:18 xros:xros:1:2 watchos:watchos:10:11; do
    IFS=: read -r os sdk lower upper <<< "$pair"
    if [[ $os != macos ]]; then
      target="arm64-apple-${os}$(xcrun --sdk "$sdk" --show-sdk-version)"
      if [[ $os == ios && $target != arm64-apple-ios27.* ]]; then exit 2; fi
      compile "$sdk" "$target"
      sil=$(jq -cn --argjson old "$sil" --arg target "$target" '$old + [$target]')
    fi
    wideVersions=("$lower" "$upper")
    propertyVersions=("$upper.0" 26.0 26.3 26.4)
    if [[ $os == ios ]]; then
      wideVersions=("$lower")
      propertyVersions=("$lower.0")
    fi
    for version in "${wideVersions[@]}"; do
      target="arm64-apple-$os$version.0"
      compile "$sdk" "$target" полная
      boundaries=$(jq -cn --argjson old "$boundaries" --arg target "$target" '$old + [$target]')
    done
    for version in "${propertyVersions[@]}"; do
      target="arm64-apple-$os$version"
      compile "$sdk" "$target" свойства
      properties=$(jq -cn --argjson old "$properties" --arg target "$target" '$old + [$target]')
    done
    if [[ $os == ios ]]; then
      # Полная сборка на минимуме уже включает Identity.
      identity=$(jq -cn --argjson old "$identity" --arg target "arm64-apple-ios$lower.0" '$old + [$target]')
      continue
    fi
    for version in 26 27; do
      target="arm64-apple-$os$version.0"
      compile "$sdk" "$target" сравнение
      identity=$(jq -cn --argjson old "$identity" --arg target "$target" '$old + [$target]')
    done
  done
fi
if (( simulators )); then
  for triple in ios:iphonesimulator:iOS tvos:appletvsimulator:tvOS xros:xrsimulator:xrOS watchos:watchsimulator:watchOS; do
    os=${triple%%:*}
    sdk=${triple#*:}
    sdk=${sdk%:*}
    runtime=${triple##*:}
    version=$(xcrun --sdk "$sdk" --show-sdk-version)
    if [[ $os == ios && $version != 27.* ]]; then exit 2; fi
    id=$(xcrun simctl list devices available -j |
      jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-${version//./-}" \
        '.devices[$r][0].udid // error("нет симулятора " + $r)')
    target="arm64-apple-$os$version-simulator"
    args=(-target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -module-cache-path "$build/$os/cache")
    check "$build/$os" "$target" "$sdk" "${args[@]}"
    # Малая сборка не содержит общих модулей. На симуляторе исполняем готовый перевод.
    for suite in Availability Overloads; do
      sample="$dir/../$suite"
      exe="$build/$os/перевод-$suite"
      xcrun --sdk "$sdk" swiftc "${flags[@]}" "${args[@]}" "$sample/перевод.swift" -o "$exe"
      input="$sample/проверка.jsonl"
      run "$exe" < "$input" | compare "$target/$suite/перевод" "$input" "$sample/ожидание.jsonl"
      count=$(jq -es 'length | select(.>0)' "$input")
      entry=$(jq -cn --arg target "$target" --argjson n "$count" '{($target):$n}')
      if [[ $suite == Availability ]]; then
        translatedProperties=$(jq -cs add <<< "$translatedProperties $entry")
      else
        translatedOverloads=$(jq -cs add <<< "$translatedOverloads $entry")
      fi
    done
  done
fi
jq -n --argjson runs "$results" --argjson sil "$sil" --argjson boundaries "$boundaries" --argjson identity "$identity" \
  --argjson properties "$properties" --argjson translated "$translatedProperties" --argjson overloads "$translatedOverloads" \
  '{"исполнение":$runs,"проверкаSIL":$sil,"границыInt128SIL":$boundaries,"границыСравненияSIL":$identity,
    "границыСвойствSIL":$properties,"переводСвойствНаСимуляторах":$translated,"переводПерегрузокНаСимуляторах":$overloads}'
