#!/bin/bash
# Малый профиль для проверки изменений каталога до сборки полного SDK.
set -euo pipefail
devices=0
simulators=0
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
files+=("$src/КортежиSwift.swift")
input="$dir/проверка.jsonl"
expected="$dir/ожидание.jsonl"
test "$(wc -l < "$input")" -eq 324
test "$(wc -l < "$expected")" -eq 324
reference=$(patch -s -F0 -o - "$dir/перевод.swift" < "$dir/../Simulator.diff" | shasum -a 256)
run() {
  if [[ -n $id ]]; then xcrun simctl spawn -s "$id" "$@"; else "$@"; fi
}
check() {
  local out=$1 label=$2 sdk=$3 actual division
  shift 3
  mkdir -p "$out"
  xcrun --sdk "$sdk" swiftc "${flags[@]}" "$@" -D FUMA_TUPLES "${files[@]}" -o "$out/fum"
  run "$out/fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' | cmp "$expected" -
  # Сохраняем конечные переводы строк. Компилируем именно фактический перевод.
  source=$(run "$out/fum" --перевести-вызовы-в-swift < "$input" && printf '.')
  source=${source%.}
  actual=$(printf '%s' "$source" | shasum -a 256)
  [[ "$actual" == "$reference" ]] || { echo "Перевод изменился $actual" >&2; exit 1; }
  printf '%s' "$source" | xcrun --sdk "$sdk" swiftc "${flags[@]}" "$@" - -o "$out/перевод"
  run "$out/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$expected" -
  if [[ -n $id ]]; then
    division=$(bash "$dir/сверить-отказы.sh" --симулятор "$id" "$out/fum")
  else
    division=$(bash "$dir/сверить-отказы.sh" "$out/fum")
  fi
  results=$(jq -cn --argjson old "$results" --arg target "$label" --arg sha "${actual%% *}" \
    --argjson division "$division" '$old + [{"цель":$target,"рантайм":324,"перевод":324,
      "переводSHA256":$sha,"деление":$division}]')
  echo "$label 324/324 у обоих исполнителей" >&2
}

id=
results=[]
sil=[]
check "$build" arm64-apple-macos14.0 macosx "${mac[@]}"
if (( devices )); then
  for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}
    sdk=${pair#*:}
    target="arm64-apple-${os}$(xcrun --sdk "$sdk" --show-sdk-version)"
    device=(-target "$target" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)"
            -module-cache-path "$build/$os-cache" -emit-sil -o /dev/null)
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "${device[@]}" -D FUMA_TUPLES "${files[@]}"
    printf '%s' "$source" | xcrun --sdk "$sdk" swiftc "${flags[@]}" "${device[@]}" -
    sil=$(jq -cn --argjson old "$sil" --arg target "$target" '$old + [$target]')
    echo "$target SIL OK" >&2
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
jq -n --argjson runs "$results" --argjson sil "$sil" '{"исполнение":$runs,"проверкаSIL":$sil}'
