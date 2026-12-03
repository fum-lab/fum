#!/bin/bash
# Малый профиль для проверки изменений каталога до сборки полного SDK.
set -euo pipefail
devices=0
simulators=0
preview=0
names=(FullWidth Exact Conversions Radix RadixFunctions)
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
      if [[ $suite == RadixFunctions ]]; then factories=$source; fi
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
earlier=[]
factories=
check "$build" arm64-apple-macos14.0 macosx "${mac[@]}"
if (( preview )); then exit 0; fi
if (( devices )); then
  for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}
    sdk=${pair#*:}
    target="arm64-apple-${os}$(xcrun --sdk "$sdk" --show-sdk-version)"
    device=(-target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)"
            -module-cache-path "$build/$os-cache" -emit-sil -o /dev/null)
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "${device[@]}" -D FUMA_TUPLES -D FUMA_SEQUENCE "${files[@]}"
    for code in "${sources[@]}"; do
      printf '%s' "$code" | xcrun --sdk "$sdk" swiftc "${flags[@]}" "${device[@]}" -
    done
    sil=$(jq -cn --argjson old "$sil" --arg target "$target" '$old + [$target]')
    echo "$target SIL OK" >&2
    # При текущем минимуме SDK даже пропущенная проверка Int128 может скомпилироваться.
    case "$os" in
      ios|tvos) floor=17.0 ;;
      xros) floor=1.0 ;;
      watchos) floor=10.0 ;;
    esac
    lower="arm64-apple-$os$floor"
    [[ -n $factories ]] || exit 1
    printf '%s' "$factories" | xcrun --sdk "$sdk" swiftc "${flags[@]}" -target "$lower" \
      -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -module-cache-path "$build/$os-cache" -emit-sil -o /dev/null -
    earlier=$(jq -cn --argjson old "$earlier" --arg target "$lower" '$old + [$target]')
    echo "$lower RadixFunctions SIL OK" >&2
  done
fi
if (( simulators )); then
  for triple in ios:iphonesimulator:iOS tvos:appletvsimulator:tvOS xros:xrsimulator:xrOS watchos:watchsimulator:watchOS; do
    os=${triple%%:*}
    sdk=${triple#*:}
    sdk=${sdk%:*}
    runtime=${triple##*:}
    version=$(xcrun --sdk "$sdk" --show-sdk-version)
    id=$(xcrun simctl list devices available -j |
      jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-${version//./-}" \
        '.devices[$r][0].udid // error("нет симулятора " + $r)')
    target="arm64-apple-$os$version-simulator"
    check "$build/$os" "$target" "$sdk" -target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" \
      -module-cache-path "$build/$os/cache"
  done
fi
jq -n --argjson runs "$results" --argjson sil "$sil" --argjson earlier "$earlier" \
  '{"исполнение":$runs,"проверкаSIL":$sil,"фабрикиДоПоявленияInt128SIL":$earlier}'
