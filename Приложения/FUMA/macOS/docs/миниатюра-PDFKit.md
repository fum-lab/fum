# Миниатюра страницы PDF через PDFKit и AppKit

![Миниатюра, записанная FUMA](парус-PDFKit.png)

Генератор читает параметры и результат `PDFPage.thumbnail(of:for:)` из графа PDFKit. Первому параметру нужен `Foundation.NSSize`, результату — `AppKit.NSImage`. Модуль определяется по первичному объявлению в SDK. Для класса Objective-C проверяется точный идентификатор `c:objc(cs)Имя`, для прямого псевдонима простого типа — `c:@T@Имя`. Написание имени тоже должно совпадать. При нескольких владельцах запись в индекс не включается. Классы с переименованием и цепочки псевдонимов этим способом не разрешаются.

## Повторение индекса

Для arm64 macOS 27.3 в [таблице владельцев](../../../../Инструменты/генератор-привязок/Sources/ИмпортыТипов.swift) 4 768 классов и 1 127 псевдонимов из 196 модулей. Генератор дважды получил одинаковый исходный файл. SHA-256 — `1ce7723e9ec800ff789167985d798eb6b80857936f111af45c5936682dc85a52`. Для другого SDK таблицу нужно сформировать заново, проверить различия и пересобрать генератор. Окончательное решение о пригодности конкретного выражения принимает компилятор Swift.

Из корня проекта в Bash задайте `tool` и `out` по [инструкции проверки сигнатур](проверка-сигнатур.md). Для повторения на тех же графах выполните

```bash
set -o pipefail
"$tool" --импорты-типов "$out" | cmp Инструменты/генератор-привязок/Sources/ИмпортыТипов.swift -
```

[Итоги совместной проверки импортов](межмодульные-вызовы.md) включают отказы компилятора и порядок выбора новых ключей.

## Изменение ключа AppKit

С появлением второй перегрузки прежний короткий ключ `AppKit.NSSplitViewController.splitView(NSSplitViewController,NSSplitView,Int)` стал неоднозначным. В файле ключей замените последний параметр на `shouldHideDividerAt:Int`. Выражение, граф и зависимости старой и новой карточек совпали. Вторая операция имеет метку `additionalEffectiveRectOfDividerAt:Int`. Обе прошли проверку компилятором. Для старого короткого ключа генератор не выбирает перегрузку автоматически.

## Исполнение

Для проверки нарисована векторная страница 400 × 240. Её 991 байт вложен в первый запрос в Base64. В рантайме FUMA и скомпилированной программе совпали все 13 ответов без номера процесса, включая оба полных TIFF и отказ принять документ вместо изображения. Проверены число страниц, размеры и пригодность обоих изображений. Установленный ImageMagick прочитал TIFF и сохранил PNG для просмотра. В других версиях macOS байты TIFF могут отличаться.

```bash
set -eu
set -o pipefail
sdk=$(xcrun --show-sdk-path)
dir=$(mktemp -d /private/tmp/fuma-pdf.XXXXXXXX)
probe="$dir/проверка"
input="$dir/вход"
cat > "$input" <<'REQUESTS'
{"id":"0","операция":"PDFKit.PDFDocument.init(data:Foundation.Data)","аргументы":{"1":"\"JVBERi0xLjQKMSAwIG9iago8PCAvVHlwZSAvQ2F0YWxvZyAvUGFnZXMgMiAwIFIgPj4KZW5kb2JqCjIgMCBvYmoKPDwgL1R5cGUgL1BhZ2VzIC9LaWRzIFszIDAgUl0gL0NvdW50IDEgPj4KZW5kb2JqCjMgMCBvYmoKPDwgL1R5cGUgL1BhZ2UgL1BhcmVudCAyIDAgUiAvTWVkaWFCb3ggWzAgMCA0MDAgMjQwXSAvUmVzb3VyY2VzIDw8ID4+IC9Db250ZW50cyA0IDAgUiA+PgplbmRvYmoKNCAwIG9iago8PCAvTGVuZ3RoIDU1OSA+PgpzdHJlYW0KMC4wOSAwLjE1IDAuMzIgcmcgMCAwIDQwMCAyNDAgcmUgZgoxIDAuODAgMC4zMCByZwozMDIgMTgzIG0gMzAyIDE5NyAyOTEgMjA4IDI3NyAyMDggYyAyNjMgMjA4IDI1MiAxOTcgMjUyIDE4MyBjIDI1MiAxNjkgMjYzIDE1OCAyNzcgMTU4IGMgMjkxIDE1OCAzMDIgMTY5IDMwMiAxODMgYyBmCjAuMzAgMC40MiAwLjY1IHJnIDAgNTggbSA5NSAxNDcgbCAxNTUgOTUgbCAyMDcgMTM5IGwgMjkyIDcyIGwgMzM3IDExNSBsIDQwMCA2NSBsIDQwMCAwIGwgMCAwIGwgZgowLjE5IDAuNjAgMC42MyByZyAwIDAgNDAwIDcwIHJlIGYKMSAwLjgwIDAuMzAgcmcgMjUyIDU5IDUwIDMgcmUgZiAyNjEgNDYgNDQgMyByZSBmIDI1NSAzMyAzMCAzIHJlIGYgMjY3IDIwIDIzIDMgcmUgZgoxIDEgMSByZyA4NCA1OCBtIDE0NSAxODAgbCAxNDUgNTggbCBmCjEgMC4zOCAwLjI4IHJnIDE1MSA1OCBtIDE1MSAxNDMgbCAyMDAgNTggbCBmCjAuMDkgMC4xNSAwLjMyIHJnIDc5IDUyIG0gMjA2IDUyIGwgMTg4IDM3IGwgOTYgMzcgbCBmCjEgMSAxIHJnIDU4IDMwIDEwMyAyIHJlIGYgODcgMjEgOTYgMiByZSBmCmVuZHN0cmVhbQplbmRvYmoKeHJlZgowIDUKMDAwMDAwMDAwMCA2NTUzNSBmIAowMDAwMDAwMDA5IDAwMDAwIG4gCjAwMDAwMDAwNTggMDAwMDAgbiAKMDAwMDAwMDExNSAwMDAwMCBuIAowMDAwMDAwMjE5IDAwMDAwIG4gCnRyYWlsZXIKPDwgL1NpemUgNSAvUm9vdCAxIDAgUiA+PgpzdGFydHhyZWYKODI4CiUlRU9GCg==\"","сохранить":"doc"}}
{"id":"1","операция":"PDFKit.PDFDocument.pageCount(PDFDocument)","аргументы":{"1":"@!doc"}}
{"id":"2","операция":"PDFKit.PDFDocument.page(PDFDocument,Int)","аргументы":{"1":"@!doc","2":"0","сохранить":"page"}}
{"id":"3","операция":"PDFKit.PDFDisplayBox.mediaBox()","аргументы":{"сохранить":"box"}}
{"id":"4","операция":"PDFKit.PDFPage.thumbnail(PDFPage,Foundation.NSSize,PDFDisplayBox)","аргументы":{"1":"@!page","2":"[100,60]","3":"@box","сохранить":"p0"}}
{"id":"5","операция":"AppKit.NSImage.size(NSImage)","аргументы":{"1":"@p0"}}
{"id":"6","операция":"AppKit.NSImage.isValid(NSImage)","аргументы":{"1":"@p0"}}
{"id":"7","операция":"AppKit.NSImage.tiffRepresentation(NSImage)","аргументы":{"1":"@p0"}}
{"id":"8","операция":"PDFKit.PDFPage.thumbnail(PDFPage,Foundation.NSSize,PDFDisplayBox)","аргументы":{"1":"@!page","2":"[300,180]","3":"@box","сохранить":"p1"}}
{"id":"9","операция":"AppKit.NSImage.size(NSImage)","аргументы":{"1":"@p1"}}
{"id":"10","операция":"AppKit.NSImage.isValid(NSImage)","аргументы":{"1":"@p1"}}
{"id":"11","операция":"AppKit.NSImage.tiffRepresentation(NSImage)","аргументы":{"1":"@p1"}}
{"id":"12","операция":"AppKit.NSImage.size(NSImage)","аргументы":{"1":"@!doc"}}
REQUESTS
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
"$tool" --проверить-ключи "$sdk" "$out" "$probe" "$dir/ключи.json" PDFKit AppKit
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
jq -es '[.[]|select(.id!="7" and .id!="11")| (."результат"//."ошибка")] ==
 ["\"@doc\"","1","\"@page\"","\"@box\"","\"@p0\"","[100,60]","true",
  "\"@p1\"","[300,180]","true","тип-ссылки"]' "$dir/ответ"
for i in 7 11; do
  jq -er --arg i "$i" 'select(.id==$i)|."результат"|fromjson' "$dir/ответ" |
    base64 -D > "$dir/$i.tiff"
  if test "$i" = 7; then size=100x60; else size=300x180; fi
  test "$(magick identify -format '%wx%h' "$dir/$i.tiff")" = "$size"
  magick "$dir/$i.tiff" "$dir/$i.png"
done
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 13:23:05 MSK -->
<!-- content-sha256: sha256:2573d157bfe030d474c1597869f248543649a9c4177e9b065c30f67358c46c42 -->
<!-- FUM-MD-RECENCY:END -->
