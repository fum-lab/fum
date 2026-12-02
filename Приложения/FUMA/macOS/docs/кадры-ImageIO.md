# Декодирование кадров ImageIO в CoreGraphics

Следующий пример — [запись декодированного кадра в PNG в памяти](запись-PNG.md).

Поток создаёт источник из байтов GIF, декодирует два кадра в ячейки типа `CGImage?` и освобождает исходный объект. CoreGraphics читает размеры каждого кадра и возвращает поставщика данных. После освобождения изображения из поставщика всё ещё можно получить `CFData?`. Сравнение данных двух кадров возвращает false, сравнение с собой — true. Сценарий проверяет различие данных, без проверки цвета каждого пикселя.

## Откуда берётся модуль типа

Для `CGImage` графы ImageIO и CoreGraphics указывают один идентификатор `c:@T@CGImageRef`. Только основной граф CoreGraphics объявляет соответствующий класс. Генератор добавляет импорт и указывает тип результата `CoreGraphics.CGImage?`. Swift проверяет и объединяет его с локальным типом параметра методов CoreGraphics.

[Индекс ссылочных типов](../../../../Инструменты/генератор-привязок/Sources/ВладельцыСсылок.swift) генерируется по основным графам из реестра SDK. Рассматриваются классы верхнего уровня с точным идентификатором C typedef вида `c:@T@ИмяRef`. Уже имеющийся суффикс Ref не удваивается. Несколько объявляющих модулей исключают автоматический выбор. Обновляйте индекс при смене входных графов и пересобирайте генератор. Единственность проверяется в пределах доступных основных графов.

В SDK macOS 27.3 на arm64 нашлись 239 однозначных имён в 26 модулях, в том числе 53 в CoreFoundation и 26 в CoreGraphics. Два пропуска из-за неоднозначности — ColorSyncProfile и IOSurfaceRef. Это не препятствует использованию локальных типов этих модулей.

## Воспроизведение

Задайте `out`, `tool` и `sdk` по [инструкции для SDK](проверка-сигнатур.md). Используйте новый каталог `dir` вне репозитория. Для проверки индекса нужен полный исходный реестр графов. Для исполнения выбраны восемь ключей из трёх модулей. Размеры собственного GIF — 2 × 3. В рантайме и отдельной программе Swift совпали 21 результат и два отказа.

```bash
set -eu
set -o pipefail
mkdir "$dir"
"$tool" --владельцы-ссылок "$out" > "$dir/индекс.swift"
cmp "$dir/индекс.swift" Инструменты/генератор-привязок/Sources/ВладельцыСсылок.swift
probe="$dir/проверка"
"$tool" --проверить-sdk "$sdk" "$out" "$probe" CoreGraphics CoreFoundation ImageIO
input="$dir/вход"
cat > "$input" <<'REQUESTS'
{"id":"0","операция":"ImageIO.CGImageSourceCreateWithData(CoreFoundation.CFData,CoreFoundation.CFDictionary?)","аргументы":{"1":"\"R0lGODlhAgADAIAAAAAAAP///yH5BAAKAAAALAAAAAACAAMAAAIFBEEQBFEAIfkEAAoAAAAsAAAAAAIAAwAAAgUMwzAMUwA7\"","2":"null","сохранить":"gif"}}
{"id":"1","операция":"ImageIO.CGImageSourceGetCount(CGImageSource)","аргументы":{"1":"@!gif"}}
{"id":"2","операция":"ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!gif","2":"0","3":"null","сохранить":"кадр0"}}
{"id":"3","операция":"ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!gif","2":"1","3":"null","сохранить":"кадр1"}}
{"id":"4","операция":"освободить-значение","аргументы":{"имя":"gif"}}
{"id":"5","операция":"CoreGraphics.CGImage.width(CGImage)","аргументы":{"1":"@!кадр0"}}
{"id":"6","операция":"CoreGraphics.CGImage.height(CGImage)","аргументы":{"1":"@!кадр0"}}
{"id":"7","операция":"CoreGraphics.CGImage.dataProvider(CGImage)","аргументы":{"1":"@!кадр0","сохранить":"источник0"}}
{"id":"8","операция":"освободить-значение","аргументы":{"имя":"кадр0"}}
{"id":"9","операция":"CoreGraphics.CGDataProvider.data(CGDataProvider)","аргументы":{"1":"@!источник0","сохранить":"данные0"}}
{"id":"10","операция":"освободить-значение","аргументы":{"имя":"источник0"}}
{"id":"11","операция":"CoreGraphics.CGImage.width(CGImage)","аргументы":{"1":"@!кадр1"}}
{"id":"12","операция":"CoreGraphics.CGImage.height(CGImage)","аргументы":{"1":"@!кадр1"}}
{"id":"13","операция":"CoreGraphics.CGImage.dataProvider(CGImage)","аргументы":{"1":"@!кадр1","сохранить":"источник1"}}
{"id":"14","операция":"освободить-значение","аргументы":{"имя":"кадр1"}}
{"id":"15","операция":"CoreGraphics.CGDataProvider.data(CGDataProvider)","аргументы":{"1":"@!источник1","сохранить":"данные1"}}
{"id":"16","операция":"освободить-значение","аргументы":{"имя":"источник1"}}
{"id":"17","операция":"CoreGraphics.CGImage.width(CGImage)","аргументы":{"1":"@!кадр0"}}
{"id":"18","операция":"CoreGraphics.CGImage.width(CGImage)","аргументы":{"1":"@!данные0"}}
{"id":"19","операция":"CoreFoundation.CFData.==(CFData,CFData)","аргументы":{"1":"@!данные0","2":"@!данные0"}}
{"id":"20","операция":"CoreFoundation.CFData.==(CFData,CFData)","аргументы":{"1":"@!данные0","2":"@!данные1"}}
{"id":"21","операция":"освободить-значение","аргументы":{"имя":"данные0"}}
{"id":"22","операция":"освободить-значение","аргументы":{"имя":"данные1"}}
REQUESTS
jq -cS . > "$dir/ожидается" <<'RESULTS'
{"id":"0","результат":"\"@gif\""}
{"id":"1","результат":"2"}
{"id":"2","результат":"\"@кадр0\""}
{"id":"3","результат":"\"@кадр1\""}
{"id":"4","результат":"true"}
{"id":"5","результат":"2"}
{"id":"6","результат":"3"}
{"id":"7","результат":"\"@источник0\""}
{"id":"8","результат":"true"}
{"id":"9","результат":"\"@данные0\""}
{"id":"10","результат":"true"}
{"id":"11","результат":"2"}
{"id":"12","результат":"3"}
{"id":"13","результат":"\"@источник1\""}
{"id":"14","результат":"true"}
{"id":"15","результат":"\"@данные1\""}
{"id":"16","результат":"true"}
{"id":"17","ошибка":"неизвестная-ссылка"}
{"id":"18","ошибка":"тип-ссылки"}
{"id":"19","результат":"true"}
{"id":"20","результат":"false"}
{"id":"21","результат":"true"}
{"id":"22","результат":"true"}
RESULTS
sdk=$(xcrun --show-sdk-path)
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
"$tool" --собрать-sdk "$out" "$probe" "$dir/код" "$dir/ключи.json"
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$dir/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$dir/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target" -module-cache-path "$probe/.cache")
xcrun swiftc "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" "$dir"/код/*.swift "$dir/main.swift" -o "$dir/fum"
n=$(jq length "$dir/ключи.json")
jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$dir/fum" --поток-нативных-вызовов |
  jq -es --slurpfile keys "$dir/ключи.json" '([.[] | ."результат" | fromjson | ."функции"[]."операция"]|sort) == $keys[0]'
"$dir/fum" --перевести-вызовы-в-swift < "$input" > "$dir/перевод.swift"
xcrun swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
"$dir/fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' > "$dir/ответ"
"$dir/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ответ" -
cmp "$dir/ожидается" "$dir/ответ"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 12:03:24 MSK -->
<!-- content-sha256: sha256:a6b89d098b5465f57b8d0e4d542d30ff8969a01df37a90f741fc4f7256eed9c9 -->
<!-- FUM-MD-RECENCY:END -->
