# Запись PNG в памяти FUMA

Программа читает второй кадр двухкадрового GIF, создаёт буфер `CFMutableData` и записывает в него один кадр PNG. После `CGImageDestinationFinalize` она освобождает объект записи и исходный кадр. Из полученных данных создаётся другой источник ImageIO. Проверяются его тип `public.png`, число кадров и размеры декодированного кадра 2 × 3. Внешние файлы изображений не нужны. Цвета пикселей и двоичное совпадение разных PNG в этом опыте не сравниваются.

## Типы на границе C и Swift

У импортированных C-функций граф Swift может указывать `T!` при неизвестной допустимости нулевого значения. Для идентификаторов C-функций и глобальных значений, совпавших с именем объявления, генератор сохраняет такой результат как `T?`. Вход `T!` принимает только `T`. Это консервативное ограничение исключает передачу nil даже в функции, где она могла бы быть допустима. Для создания буфера явно выбран системный аллокатор. Параметры, уже объявленные как `T?`, принимают nil по прежним правилам.

Ячейка сохраняет точный тип. Прямое использование `CFMutableData` вместо `CFData` приводит к ошибке типа. Если граф содержит однозначную связь наследования двух доступных ссылочных C-классов, генератор предлагает отдельную операцию приведения к базовому типу. Её проверяет компилятор. В примере `CoreFoundation.CFMutableData(CFMutableData)->CFData` даёт ещё одну ссылку на тот же объект. Освобождение первой ячейки сохраняет объект во второй.

## Проверка

Выполните [проверку трёх модулей](кадры-ImageIO.md), сохраните `out`, `probe`, `tool` и задайте новый путь `dir`. На macOS 27.3 для arm64 приняты 2 023 ключа CoreFoundation, 1 705 CoreGraphics и 872 ImageIO. По сравнению с первым замером декодирования прибавилось 584 ключа, прежние записи этих модулей сохранились целиком. Две сигнатуры CoreGraphics остаются отклонёнными.

Ниже выбраны 13 операций. В рантайме и скомпилированной программе совпали 24 ожидаемых результата и два отказа. Один отказ проверяет запрет nil для `T!`, другой — необходимость явного приведения к базовому классу.

```bash
set -eu
set -o pipefail
mkdir "$dir"
input="$dir/вход"
cat > "$input" <<'REQUESTS'
{"id":"0","операция":"ImageIO.CGImageSourceCreateWithData(CoreFoundation.CFData,CoreFoundation.CFDictionary?)","аргументы":{"1":"\"R0lGODlhAgADAIAAAAAAAP///yH5BAAKAAAALAAAAAACAAMAAAIFBEEQBFEAIfkEAAoAAAAsAAAAAAIAAwAAAgUMwzAMUwA7\"","2":"null","сохранить":"gif"}}
{"id":"1","операция":"ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!gif","2":"1","3":"null","сохранить":"кадр"}}
{"id":"2","операция":"освободить-значение","аргументы":{"имя":"gif"}}
{"id":"3","операция":"CoreFoundation.CFDataCreateMutable(CFAllocator,CFIndex)","аргументы":{"1":"null","2":"0","сохранить":"буфер"}}
{"id":"4","операция":"CoreFoundation.kCFAllocatorSystemDefault() get","аргументы":{"сохранить":"аллокатор"}}
{"id":"5","операция":"CoreFoundation.CFDataCreateMutable(CFAllocator,CFIndex)","аргументы":{"1":"@!аллокатор","2":"0","сохранить":"буфер"}}
{"id":"6","операция":"ImageIO.CGImageDestinationCreateWithData(CoreFoundation.CFMutableData,CoreFoundation.CFString,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!буфер","2":"\"public.png\"","3":"1","4":"null","сохранить":"запись"}}
{"id":"7","операция":"ImageIO.CGImageDestinationAddImage(CGImageDestination,CoreGraphics.CGImage,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!запись","2":"@!кадр","3":"null"}}
{"id":"8","операция":"ImageIO.CGImageDestinationFinalize(CGImageDestination)","аргументы":{"1":"@!запись"}}
{"id":"9","операция":"освободить-значение","аргументы":{"имя":"запись"}}
{"id":"10","операция":"освободить-значение","аргументы":{"имя":"кадр"}}
{"id":"11","операция":"ImageIO.CGImageSourceCreateWithData(CoreFoundation.CFData,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!буфер","2":"null","сохранить":"png"}}
{"id":"12","операция":"CoreFoundation.CFMutableData(CFMutableData)->CFData","аргументы":{"1":"@!буфер","сохранить":"байты"}}
{"id":"13","операция":"освободить-значение","аргументы":{"имя":"буфер"}}
{"id":"14","операция":"ImageIO.CGImageSourceCreateWithData(CoreFoundation.CFData,CoreFoundation.CFDictionary?)","аргументы":{"1":"@байты","2":"null","сохранить":"png"}}
{"id":"15","операция":"освободить-значение","аргументы":{"имя":"байты"}}
{"id":"16","операция":"ImageIO.CGImageSourceGetCount(CGImageSource)","аргументы":{"1":"@!png"}}
{"id":"17","операция":"ImageIO.CGImageSourceGetType(CGImageSource)","аргументы":{"1":"@!png","сохранить":"тип"}}
{"id":"18","операция":"CoreFoundation.CFString.==(CFString,CFString)","аргументы":{"1":"@!тип","2":"\"public.png\""}}
{"id":"19","операция":"ImageIO.CGImageSourceCreateImageAtIndex(CGImageSource,Int,CoreFoundation.CFDictionary?)","аргументы":{"1":"@!png","2":"0","3":"null","сохранить":"кадр"}}
{"id":"20","операция":"освободить-значение","аргументы":{"имя":"png"}}
{"id":"21","операция":"CoreGraphics.CGImage.width(CGImage)","аргументы":{"1":"@!кадр"}}
{"id":"22","операция":"CoreGraphics.CGImage.height(CGImage)","аргументы":{"1":"@!кадр"}}
{"id":"23","операция":"освободить-значение","аргументы":{"имя":"аллокатор"}}
{"id":"24","операция":"освободить-значение","аргументы":{"имя":"тип"}}
{"id":"25","операция":"освободить-значение","аргументы":{"имя":"кадр"}}
REQUESTS
jq -cS . > "$dir/ожидается" <<'RESULTS'
{"id":"0","результат":"\"@gif\""}
{"id":"1","результат":"\"@кадр\""}
{"id":"2","результат":"true"}
{"id":"3","ошибка":"неверные-аргументы"}
{"id":"4","результат":"\"@аллокатор\""}
{"id":"5","результат":"\"@буфер\""}
{"id":"6","результат":"\"@запись\""}
{"id":"7","результат":"null"}
{"id":"8","результат":"true"}
{"id":"9","результат":"true"}
{"id":"10","результат":"true"}
{"id":"11","ошибка":"тип-ссылки"}
{"id":"12","результат":"\"@байты\""}
{"id":"13","результат":"true"}
{"id":"14","результат":"\"@png\""}
{"id":"15","результат":"true"}
{"id":"16","результат":"1"}
{"id":"17","результат":"\"@тип\""}
{"id":"18","результат":"true"}
{"id":"19","результат":"\"@кадр\""}
{"id":"20","результат":"true"}
{"id":"21","результат":"2"}
{"id":"22","результат":"3"}
{"id":"23","результат":"true"}
{"id":"24","результат":"true"}
{"id":"25","результат":"true"}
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
<!-- content-sha256: sha256:2202de02786e290601d4fab59af4df94dcd6b2353d29871715efde9608b11c93 -->
<!-- FUM-MD-RECENCY:END -->
