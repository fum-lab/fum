# Вызовы UIKit из FUMA на iOS, visionOS и tvOS

Для каждой платформы выпущены шесть выражений под arm64 устройства и симулятора. Пять создают и читают `UIEdgeInsets`. Шестое вычисляет `min<Int>`. Это первый проверенный набор. Полные выпуски входят в карточки [iOS](sdk-ios-01.json), [visionOS](sdk-xros-01.json) и [tvOS](sdk-tvos-01.json).

В каждой паре SDK 27.3 исходники совпали. Скомпонованы 12 программ. Целевая платформа каждого бинарника проверена по заголовку Mach-O. На каждом симуляторе рантайм и перевод дали шесть ожидаемых результатов и два ожидаемых отказа. Исполнение на физических устройствах не проверено. Команда `simctl spawn -s` запускает процесс без загрузки устройства и без доступа к системным службам. В использованном Xcode этот режим помечен устаревшим. Работа интерфейса приложения и вызовы служб требуют отдельных проверок.

## Воспроизведение

В Bash из корня проекта укажите путь к собранному генератору в `tool`. Нужны шесть SDK и три среды симуляторов версии 27.3. Для новой проверки используйте незанятые каталоги отчётов. Существующие выпуски сверяются без перезаписи.

```bash
set -euo pipefail
export LC_ALL=C

for name in iphonesimulator iphoneos xrsimulator xros appletvsimulator appletvos; do
 case $name in
 iphone*) os=ios;;
 xr*) os=xros;;
 appletv*) os=tvos;;
 esac
 sdk=$(xcrun --sdk "$name" --show-sdk-path)
 target="arm64-apple-$os$(xcrun --sdk "$name" --show-sdk-version)"
 case "$name" in *simulator) target="$target-simulator";; esac
 dir=.fum-sdk/$target
 out="$dir/graphs"
 mkdir -p "$dir"
 "$tool" --модули-sdk "$sdk" "$target" "$out" Swift UIKit CoreGraphics >"$dir/extract.log"
 jq -r --arg t "$target" '[ $t, ([."модули"[]|select(."статус"=="получен")|."имя"]|join(","))]|@tsv' "$out/реестр.json"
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
jq -s '[.[]."операция"|select(startswith("UIKit."))]|unique' "$input" > "$dir/keys.json"
echo '{"Swift/Swift.symbols.json":[{"функция":"min(_:_:)","аргументы":["Int"]}]}' > "$dir/plan.json"
"$tool" --проверить-ключи "$sdk" "$out" "$dir/ui" "$dir/keys.json" UIKit
"$tool" --проверить-специализации "$sdk" "$out" "$dir/min" "$dir/plan.json"
"$tool" --выпустить-sdk "$out" "$dir/ui" "$release" "$dir/min"
(cd "$release"; shasum -a256 *.swift охват.tsv | cmp SHA256SUMS -)
jq -r '."операция"' "$input"|sort -u > "$dir/expected-keys"
awk -F'"' '/^        добавить\(/{print $2}' "$release"/модуль-*.swift|sort|cmp "$dir/expected-keys" -
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$dir/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$dir/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target" -module-cache-path "$dir/ui/.cache")
xcrun --sdk "$name" swiftc "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" "$release"/*.swift "$dir/main.swift" -o "$dir/fum"
case $name in
 *simulator)
  case $os in ios) runtime=iOS;; xros) runtime=xrOS;; tvos) runtime=tvOS;; esac
  id=$(xcrun simctl list devices available -j | jq -er --arg r "com.apple.CoreSimulator.SimRuntime.$runtime-27-3" '.devices[$r][0].udid')
  spawn() { xcrun simctl spawn -s "$id" "$PWD/$dir/$1" "${@:2}" < "$input"; }
  spawn fum --поток-нативных-вызовов | jq -cS 'del(."процесс")' > "$dir/ответ"
  cmp "$dir/ожидание" "$dir/ответ"
  spawn fum --перевести-вызовы-в-swift > "$dir/перевод.swift"
  xcrun --sdk "$name" swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
  spawn перевод | jq -cS 'del(."процесс")'|cmp "$dir/ответ" -
  ;;
 *) sim="$target-simulator"
  cmp "$release/SHA256SUMS" "Приложения/FUMA/Привязки/$sim-UIKit/SHA256SUMS"
  xcrun --sdk "$name" swiftc "${flags[@]}" ".fum-sdk/$sim/перевод.swift" -o "$dir/перевод"
  ;;
esac
case "$os" in ios) platform=IOS;; xros) platform=VISIONOS;; tvos) platform=TVOS;; esac
case "$name" in *simulator) platform="${platform}SIMULATOR";; esac
for exe in fum перевод;do
  test "$(xcrun vtool -show-build "$dir/$exe" | awk '$1=="platform"{print $2}')" = "$platform"
done
echo "$target OK"
done
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 15:09:15 MSK -->
<!-- content-sha256: sha256:18b2d728a31701470d3ae7dd1759418769b380a9faf7881c4032933ec05bb117 -->
<!-- FUM-MD-RECENCY:END -->
