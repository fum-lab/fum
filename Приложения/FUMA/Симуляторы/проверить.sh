#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
b=Приложения/FUMA/Симуляторы
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
case "${1:-}" in
  --исходники-linux)
    test "$#" = 1
    COPYFILE_DISABLE=1 tar -cf - -C "$PWD/$b" init.S гость.sh main.swift ПривязкиAPI.swift Минимум.swift ЯдроAPI.swift linux-перевод.swift \
      -C "$PWD/$src" КаталогAPI.swift КортежиSwift.swift Последовательности.swift Правки.swift ДиапазоныТекста.swift ВыделениеТекста.swift ПотокНативныхВызовов.swift ФайлыAPI.swift \
      -C "$PWD/$b/Ubuntu-x86_64" установить.sh проверить.sh данные/вход.jsonl ожидание.jsonl \
      -C "$PWD/Приложения/FUMA/Привязки" Swift/Linux.diff Swift/{проверка.jsonl,ожидание.jsonl,перевод.swift} \
      Swift/{FullWidth,Text,UTF16,Sequence,Collection,Edits,Dictionary,Optional,Mutation,Set}/{проверка.jsonl,ожидание.jsonl,перевод.swift}
    exit ;;
  linux|qemu) exec bash "$b/linux.sh" "$@";;
  ios) sdk=iphonesimulator; runtime=iOS; os=ios;;
  tvos) sdk=appletvsimulator; runtime=tvOS; os=tvos;;
  visionos) sdk=xrsimulator; runtime=xrOS; os=xros;;
  watchos) sdk=watchsimulator; runtime=watchOS; os=watchos;;
  *) echo "linux | qemu | ios | tvos | visionos | watchos" >&2; exit 2;;
esac
v=$(xcrun --sdk "$sdk" --show-sdk-version)
id=$(xcrun simctl list devices available -j | jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-${v//./-}" '.devices[$r][0].udid')
dir="$PWD/.fum-sdk/sim-$os"
mkdir -p "$dir"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -target "arm64-apple-${os}${v}-simulator" -sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -module-cache-path "$dir/cache")
ui=Приложения/FUMA/Привязки/UIKit/Selection
extra=(-D FUMA_EDITS "$src/Правки.swift" -D FUMA_SELECTION -D FUMA_SEQUENCE "$src/Последовательности.swift")
if [[ "$os" != watchos ]]; then extra+=(-D FUMA_UIKIT_SELECTION "$ui/привязки.swift"); fi
xcrun --sdk "$sdk" swiftc "${flags[@]}" -D FUMA_TUPLES "${extra[@]}" "$src"/{КаталогAPI,КортежиSwift,ДиапазоныТекста,ВыделениеТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift -o "$dir/fum"
spawn(){ xcrun simctl spawn -s "$id" "$dir/$1" "${@:2}" < "$input"; }
check(){
  local input=$1 expected=$2 code=$3 binary=$4 count=$5
  test "$(wc -l <"$input")" -eq "$count"
  test "$(wc -l <"$expected")" -eq "$count"
  spawn fum --поток-нативных-вызовов | jq -cS 'del(."процесс")' | cmp "$expected" -
  if [[ $# == 6 ]]; then
    local diff=$6 actual reference
    reference=$(patch -s -F0 -o - "$code" <"$diff" | shasum -a 256)
    actual=$(spawn fum --перевести-вызовы-в-swift | shasum -a 256)
    test "$reference" = "$actual"
    patch -s -F0 -o - "$code" <"$diff" | xcrun --sdk "$sdk" swiftc "${flags[@]}" - -o "$dir/$binary"
    echo "$runtime $v $actual"
  else
    spawn fum --перевести-вызовы-в-swift | cmp "$code" -
    xcrun --sdk "$sdk" swiftc "${flags[@]}" "$code" -o "$dir/$binary"
  fi
  spawn "$binary" | jq -cS 'del(."процесс")' | cmp "$expected" -
  echo "$runtime $v $count OK"
}
editor=Приложения/FUMA/Привязки/UIKit/Editor
if [[ "${2:-}" == --перевод-редактора ]]; then
  test "$os" != watchos
  input="$editor/проверка.jsonl"
  spawn fum --перевести-вызовы-в-swift
  exit
fi
if [[ "${2:-}" == --перевод-выделения ]]; then
  test "$os" != watchos
  input="$ui/проверка.jsonl"
  spawn fum --перевести-вызовы-в-swift
  exit
fi
if [[ "$os" != watchos ]]; then
  check "$ui/проверка.jsonl" "$ui/ожидание.jsonl" "$ui/перевод.swift" перевод-выделения 30
  check "$editor/проверка.jsonl" "$editor/ожидание.jsonl" "$editor/перевод.swift" перевод-редактора 51
fi
check "$b/вход" "$b/эталон" "$b/apple-перевод.swift" перевод 2
api=Приложения/FUMA/Привязки/Swift
check "$api/проверка.jsonl" "$api/ожидание.jsonl" "$api/перевод.swift" перевод-кортежей 362 "$api/Simulator.diff"
wide="$api/FullWidth"
check "$wide/проверка.jsonl" "$wide/ожидание.jsonl" "$wide/перевод.swift" перевод-полной-разрядности 324 "$api/Simulator.diff"
text="$api/Text"
check "$text/проверка.jsonl" "$text/ожидание.jsonl" "$text/перевод.swift" перевод-текста 58 "$api/Simulator.diff"
utf="$api/UTF16"
check "$utf/проверка.jsonl" "$utf/ожидание.jsonl" "$utf/перевод.swift" перевод-utf16 42 "$api/Simulator.diff"
seq="$api/Sequence"
check "$seq/проверка.jsonl" "$seq/ожидание.jsonl" "$seq/перевод.swift" перевод-sequence 864 "$api/Simulator.diff"
collection="$api/Collection"
check "$collection/проверка.jsonl" "$collection/ожидание.jsonl" "$collection/перевод.swift" перевод-collection 354 "$api/Simulator.diff"
edits="$api/Edits"
check "$edits/проверка.jsonl" "$edits/ожидание.jsonl" "$edits/перевод.swift" перевод-edits 192 "$api/Simulator.diff"
dictionary="$api/Dictionary"
check "$dictionary/проверка.jsonl" "$dictionary/ожидание.jsonl" "$dictionary/перевод.swift" перевод-dictionary 260 "$api/Simulator.diff"
optional="$api/Optional"
check "$optional/проверка.jsonl" "$optional/ожидание.jsonl" "$optional/перевод.swift" перевод-optional 447 "$api/Simulator.diff"
mutation="$api/Mutation"
check "$mutation/проверка.jsonl" "$mutation/ожидание.jsonl" "$mutation/перевод.swift" перевод-mutation 705 "$api/Simulator.diff"
set="$api/Set"
check "$set/проверка.jsonl" "$set/ожидание.jsonl" "$set/перевод.swift" перевод-set 644 "$api/Simulator.diff"
