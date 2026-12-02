#!/bin/bash
set -euo pipefail
export LC_ALL=C

case "${1:-}" in
 ios) targets=(iphonesimulator iphoneos);;
 tvos) targets=(appletvsimulator appletvos);;
 xros) targets=(xrsimulator xros);;
 *) exit 2;;
esac
for name in "${targets[@]}"; do
 case $name in
 iphone*) os=ios;;
 xr*) os=xros;;
 appletv*) os=tvos;;
 esac
 sdk=$(xcrun --sdk "$name" --show-sdk-path)
 target="arm64-apple-$os$(xcrun --sdk "$name" --show-sdk-version)"
 case "$name" in *simulator) target="$target-simulator";; esac
 dir=.fum-sdk/$target
 mkdir -p "$dir"
input="$dir/вход"
cat >"$input" <<'REQUESTS'
{"id":"0","операция":"UIKit.UIEdgeInsets.init(top:CGFloat,left:CGFloat,bottom:CGFloat,right:CGFloat)","аргументы":{"1":"1","2":"2.5","3":"3","4":"4","сохранить":"edge"}}
{"id":"1","операция":"UIKit.UIEdgeInsets.top(UIEdgeInsets)","аргументы":{"1":"@edge"}}
{"id":"2","операция":"UIKit.UIEdgeInsets.left(UIEdgeInsets)","аргументы":{"1":"@edge"}}
{"id":"3","операция":"UIKit.UIEdgeInsets.bottom(UIEdgeInsets)","аргументы":{"1":"@edge"}}
{"id":"4","операция":"UIKit.UIEdgeInsets.right(UIEdgeInsets)","аргументы":{"1":"@edge"}}
{"id":"5","операция":"Swift.min<Int>(Int,Int)","аргументы":{"1":"4","2":"-7"}}
{"id":"6","операция":"Swift.min<Int>(Int,Int)","аргументы":{"1":"4","2":"@edge"}}
{"id":"7","операция":"UIKit.UIEdgeInsets.top(UIEdgeInsets)","аргументы":{"1":"@missing"}}
REQUESTS
cat >"$dir/ожидание" <<'EXPECTED'
{"id":"0","результат":"\"@edge\""}
{"id":"1","результат":"1"}
{"id":"2","результат":"2.5"}
{"id":"3","результат":"3"}
{"id":"4","результат":"4"}
{"id":"5","результат":"-7"}
{"id":"6","ошибка":"тип-ссылки"}
{"id":"7","ошибка":"неизвестная-ссылка"}
EXPECTED
release=Приложения/FUMA/Привязки/$target-UIKit
(cd "$release"; shasum -a256 *.swift охват.tsv | cmp SHA256SUMS -)
jq -r '."операция"' "$input"|sort -u > "$dir/expected-keys"
awk -F'"' '/^        добавить\(/{print $2}' "$release"/модуль-*.swift|sort|cmp "$dir/expected-keys" -
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$dir/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$dir/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target" -module-cache-path "$dir/ui/.cache")
sources=("$release"/*.swift)
if [[ $# -ge 2 ]]; then
    selection="$release"
    if [[ ${3:-} == --полный ]]; then
        selection="Приложения/FUMA/Привязки/$target"
    elif [[ $# -gt 2 ]]; then
        exit 2
    fi
    "$2" --из-выпуска-sdk "$selection" Приложения/FUMA/Привязки/UIKit/выборка.json | cmp - Приложения/FUMA/Привязки/UIKit/выборка.swift
    sources=(Приложения/FUMA/Привязки/UIKit/выборка.swift)
fi
line=Приложения/FUMA/Привязки/ctline
sources+=("$src/Библиотеки.swift" "$src/ПривязкиCTLine.swift")
xcrun --sdk "$name" swiftc -D FUMA_CTLINE "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" "${sources[@]}" "$dir/main.swift" -o "$dir/fum"
xcrun --sdk "$name" swiftc "${flags[@]}" "$line/перевод.swift" -o "$dir/строка"
if [[ $os == ios && ${3:-} == --полный ]]; then
  base=Приложения/FUMA/Привязки
  common="$base/arm64-apple-ios27.3-common"
  (cd "$common"; shasum -a256 *.swift охват.tsv | cmp SHA256SUMS -)
  xcrun --sdk "$name" swiftc "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" "$common"/*.swift "$dir/main.swift" -o "$dir/общий"
  xcrun --sdk "$name" swiftc "${flags[@]}" "$base/iOS/перевод.swift" -o "$dir/вложение"
fi
case $name in
 *simulator)
  case $os in ios) runtime=iOS;; xros) runtime=xrOS;; tvos) runtime=tvOS;; esac
  id=$(xcrun simctl list devices available -j | jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-27-3" '.devices[$r][0].udid')
  state=$(xcrun simctl list devices available -j | jq -er --arg u "$id" '.devices[][]|select(.udid==$u)|.state')
  if [[ "$state" = Shutdown ]]; then
    xcrun simctl boot "$id"
    trap 'xcrun simctl shutdown "$id"' EXIT
  fi
  xcrun simctl bootstatus "$id" >/dev/null
  spawn() { xcrun simctl spawn -s "$id" "$PWD/$dir/$1" "${@:2}" < "$input"; }
  spawn fum --поток-нативных-вызовов | jq -cS 'del(."процесс")' > "$dir/ответ"
  cmp "$dir/ожидание" "$dir/ответ"
  spawn fum --перевести-вызовы-в-swift | cmp - Приложения/FUMA/Привязки/UIKit/перевод.swift
  xcrun --sdk "$name" swiftc "${flags[@]}" Приложения/FUMA/Привязки/UIKit/перевод.swift -o "$dir/перевод"
  spawn перевод | jq -cS 'del(."процесс")'|cmp "$dir/ответ" -
  input="$line/проверка.jsonl"
  spawn fum --перевести-вызовы-в-swift | cmp - "$line/перевод.swift"
  spawn fum --поток-нативных-вызовов | jq -cS 'del(."процесс")' > "$dir/позиции"
  jq -se -f "$line/проверка.jq" "$dir/позиции" >/dev/null
  spawn строка | jq -cS 'del(."процесс")' | cmp "$dir/позиции" -
  if [[ $os == ios && ${3:-} == --полный ]]; then
    input="$base/iOS/проверка.jsonl"
    spawn общий --перевести-вызовы-в-swift | cmp - "$base/iOS/перевод.swift"
    spawn общий --поток-нативных-вызовов | jq -cS 'del(."процесс")' > "$dir/вложения"
    jq -se '
      length == 16 and map(.id) == [range(0;16)|tostring] and
      (.[0:15]|map(.["результат"]|fromjson)) ==
        ([range(0;12)|"@enum"+tostring]+["@item","@string",1]) and
      .[15]["ошибка"] == "тип-ссылки"' "$dir/вложения" >/dev/null
    spawn вложение | jq -cS 'del(."процесс")' | cmp "$dir/вложения" -
  fi
  if [[ "$state" = Shutdown ]]; then xcrun simctl shutdown "$id"; trap - EXIT; fi
  ;;
 *) sim="$target-simulator"
  cmp "$release/SHA256SUMS" "Приложения/FUMA/Привязки/$sim-UIKit/SHA256SUMS"
  xcrun --sdk "$name" swiftc "${flags[@]}" Приложения/FUMA/Привязки/UIKit/перевод.swift -o "$dir/перевод"
  ;;
esac
case "$os" in ios) platform=IOS;; xros) platform=VISIONOS;; tvos) platform=TVOS;; esac
case "$name" in *simulator) platform="${platform}SIMULATOR";; esac
products=(fum перевод строка)
if [[ $os == ios && ${3:-} == --полный ]]; then products+=(общий вложение); fi
for exe in "${products[@]}";do
  test "$(xcrun vtool -show-build "$dir/$exe" | awk '$1=="platform"{print $2}')" = "$platform"
done
echo "$target OK"
done
