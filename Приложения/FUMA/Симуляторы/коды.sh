#!/bin/bash
# Выполняйте из корня FUM с Xcode 27.3 и собранным генератором.
set -euo pipefail
test "$#" = 2 || exit 2
root=$PWD
s=$root/Приложения/FUMA/Симуляторы
b=$root/Приложения/FUMA/Привязки
gen=$root/.fum-sdk/dispatch-build/debug/фум-привязки
src=$root/Приложения/FUMA/macOS/Sources/ИсполнениеОператора
files=("$src"/{КаталогAPI,ПотокНативныхВызовов}.swift "$s"/{main,ПривязкиAPI}.swift)
mods=(Metal CoreGraphics CoreText ImageIO QuartzCore ModelIO SpriteKit)
mode=$1
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization)
target(){
  os=$1
  case "$os" in
    ios) sdk=iphonesimulator; device=iphoneos; runtime=iOS ;;
    tvos) sdk=appletvsimulator; device=appletvos; runtime=tvOS ;;
    xros) sdk=xrsimulator; device=xros; runtime=xrOS ;;
    watchos) sdk=watchsimulator; device=watchos; runtime=watchOS ;;
    *) exit 2 ;;
  esac
  dir="$root/.fum-sdk/sim-$os/raw"
  if [[ $mode == восстановить ]]; then
    dir="$dir/mac"
    build=("${flags[@]}" -module-cache-path "$dir/cache")
  else
    test "$(xcrun --sdk "$sdk" --show-sdk-version)" = 27.3
    build=("${flags[@]}" -module-cache-path "$dir/cache" -target "arm64-apple-${os}27.3-simulator"
           -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)")
  fi
}
probe(){
  local rc=0
  mkdir -p "$dir/$m"
  cd "$dir/$m"
  "$gen" --регистрации-потока-sdk "$b/Библиотеки" --с-кодами < "$d/проверка.jsonl" > Проба.swift
  xcrun --sdk "$sdk" swiftc "${build[@]}" -module-name fum -typecheck -diagnostic-style llvm -no-color-diagnostics \
    "${files[@]}" Проба.swift 2>diag || rc=$?
  case $rc in
    0) test ! -s diag; echo '{}' ;;
    1)
      if grep -Eq "^Проба.swift:[0-9]+:[0-9]+: error: no such module '$m'$" diag; then
        test "$(grep -Ec 'error:|warning:' diag)" = 1
        grep -Fxq "import $m" Проба.swift
        jq -n --arg m "$m" '{"нетМодуля":$m}'
      else
        "$gen" --отказы-регистраций-sdk Проба.swift "$m" < diag
      fi ;;
    *) exit "$rc" ;;
  esac
}
if [[ $mode == проба ]]; then
  m=$2
  [[ " ${mods[*]} " == *" $m "* && $m =~ ^[A-Za-z]+$ ]] || exit 2
  d="$b/$m/RawValue"
  for os in ios tvos xros watchos; do
    target "$os"
    probe | jq -c --arg os "$os" 'to_entries[] | .os=$os'
  done | jq -sS '
    group_by([.key,.value]) | map({key:.[0].key,value:.[0].value,os:map(.os)|sort}) |
    group_by(.os) | map({"системы":.[0].os,"отказы":(map({key,value})|from_entries)})'
  exit
fi
case "$mode" in измерить|проверить|восстановить) ;; *) exit 2 ;; esac
target "$2"
if [[ $mode != восстановить ]]; then
  test "$(xcrun --sdk "$device" --show-sdk-version)" = 27.3
  id=$(xcrun simctl list devices available -j |
    jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-27-3" '.devices[$r][0] | select(.state=="Booted") | .udid')
  dev=("${flags[@]}" -module-cache-path "$dir/device-cache" -target "arm64-apple-$os"27.3
       -sdk "$(xcrun --sdk "$device" --show-sdk-path)" -emit-sil -o /dev/null)
fi
run(){
  if [[ $mode == восстановить ]]; then "$@"; else xcrun simctl spawn -s "$id" "$@"; fi
}
compile(){
  local name=$1 bin=$2
  shift 2
  local compiler=macosx
  if [[ $mode != восстановить ]]; then compiler=$sdk; fi
  xcrun --sdk "$compiler" swiftc "${build[@]}" -module-name "$name" "$@" -o "$bin"
  if [[ $mode != восстановить ]]; then
    xcrun --sdk "$device" swiftc "${dev[@]}" -module-name "$name" "$@"
  fi
}
stream(){
  printf '%s\n' "$bad" | "$gen" --коды-sdk "$b/Библиотеки" "$1" "$m" "$d/числа.json" --без-отказов
}
sha(){ shasum -a 256 | cut -d' ' -f1; }
measure(){
  local bad input expected code out
  d="$b/$m/RawValue"
  bad=$(jq -ce --arg os "$os" '
    [.[] | select(."системы"|index($os)) | ."отказы" | to_entries[]] |
    if length == (map(.key)|unique|length) then from_entries else error("повтор ключа") end' "$d/отказы-Apple.json")
  if [[ $(jq -r '."нетМодуля" // ""' <<< "$bad") == "$m" ]]; then
    jq -e 'length == 1' <<< "$bad" >/dev/null
    jq -n --arg m "$m" '{($m):{"пропуск":"нет модуля"}}'
    return
  fi
  input=$(stream вход)
  expected=$(stream ожидание)
  if [[ -z $input ]]; then
    test -z "$expected"
    jq -n --arg m "$m" '{($m):{"пропуск":"нет полных пар"}}'
    return
  fi
  out="$dir/$m"
  mkdir -p "$out"
  code="$out/перевод.swift"
  "$gen" --регистрации-потока-sdk "$b/Библиотеки" --с-кодами <<< "$input" > "$out/Выборка.swift"
  compile fum "$out/fum" "${files[@]}" "$out/Выборка.swift"
  run "$out/fum" --поток-нативных-вызовов <<< "$input" | jq -cS 'del(."процесс")' | cmp <(printf '%s\n' "$expected") -
  run "$out/fum" --перевести-вызовы-в-swift <<< "$input" > "$code"
  compile translated "$out/program" "$code"
  run "$out/program" <<< "$input" | jq -cS 'del(."процесс")' | cmp <(printf '%s\n' "$expected") -
  local counts a e r t
  counts=$(jq -cs '{ "запросы":length, "ключи":(map(."операция")|unique|map(select(.!="освободить-значение"))|length) }' <<< "$input")
  a=$(sha <<< "$input")
  e=$(sha <<< "$expected")
  r=$(sha < "$out/Выборка.swift")
  t=$(sha < "$code")
  jq -n --arg m "$m" --argjson n "$counts" --arg a "$a" --arg e "$e" --arg r "$r" --arg t "$t" \
    '{($m):($n+{"вход":$a,"ожидание":$e,"регистрации":$r,"перевод":$t})}'
  echo "$os $m OK" >&2
}
for m in "${mods[@]}"; do measure; done | jq -esS 'if length==7 then add else error("состав") end' |
  if [[ $mode == измерить ]]; then cat; else cmp "$s/коды-$os.json" -; fi
