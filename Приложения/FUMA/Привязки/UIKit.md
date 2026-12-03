# Вызовы UIKit из FUMA на iOS, visionOS и tvOS

[Выделение текста в UITextView](UIKit/Selection/README.md) добавляет семь операций для трёх платформ в одном исходнике. Проверены поиск LEAP, обратное чтение, замена и сохранность выделения при отказе.

Для каждой платформы выпущены шесть выражений под arm64 устройства и симулятора. Пять создают и читают `UIEdgeInsets`. Шестое вычисляет `min<Int>`. Это первый проверенный набор. Полные выпуски входят в карточки [iOS](sozdatj-privyazki-dlya-ios.json), [visionOS](sozdatj-privyazki-dlya-visionos.json) и [tvOS](sozdatj-privyazki-dlya-tvos.json).

В каждой паре SDK 27.3 исходники совпали. Скомпонованы 12 программ. Целевая платформа каждого бинарника проверена по заголовку Mach-O. На каждом симуляторе рантайм и перевод дали шесть ожидаемых результатов и два ожидаемых отказа. Исполнение на физических устройствах не проверено. Команда `simctl spawn -s` запускает процесс без загрузки устройства и без доступа к системным службам. В использованном Xcode этот режим помечен устаревшим. Работа интерфейса приложения и вызовы служб требуют отдельных проверок.

## Проверка существующего выпуска

Из корня выполните `bash Приложения/FUMA/Привязки/проверить-UIKit.sh ios`. Сценарий выбирает первый доступный симулятор платформы 27.3. Если он был выключен, сценарий запускает его и по окончании выключает. Он сверяет перевод с [исходником в Git](UIKit/перевод.swift) и проверяет назначение обоих бинарников по Mach-O. На iOS после включения нового реестра библиотек проверка выполнена повторно. Физический телефон в ней не участвует.

## Выбор операций из готового выпуска

Из корня FUM задайте путь к собранному генератору в переменной `tool`. Нужны доверенный выпуск и JSON-массив неповторяющихся ключей. Повторно извлекать сигнатуры из SDK не требуется.

```sh
base=Приложения/FUMA/Привязки
"$tool" --из-выпуска-sdk "$base/arm64-apple-ios27.3-UIKit" "$base/UIKit/выборка.json" | cmp - "$base/UIKit/выборка.swift"
bash "$base/проверить-UIKit.sh" ios "$tool"
```

Генератор сверяет состав и хэши файлов с SHA256SUMS. Манифест сам по себе не подтверждает происхождение кода. Выбранные регистрации и импорты объединяются в одном помеченном файле Swift. Совместимость импортов проверяйте сборкой для целевой платформы.

Для шести ключей UIKit и Swift обе сборки iOS 27.3 дали одну и ту же выборку. На симуляторе рантайм FUMA и отдельная программа Swift прошли восемь запросов, включая две ожидаемые ошибки. Для устройства проверены сборка и платформа Mach-O.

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
done
for os in ios tvos xros; do bash Приложения/FUMA/Привязки/проверить-UIKit.sh "$os"; done
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 19:21:27 MSK -->
<!-- content-sha256: sha256:38cc60ad3b8b7c49d50808978fc058a7d460759376eabe5b7ce9889ecba7bed8 -->
<!-- FUM-MD-RECENCY:END -->
