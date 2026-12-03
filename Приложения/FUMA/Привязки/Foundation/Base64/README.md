# Base64 в Foundation.Data

Для преобразования текста в байты и обратно используйте [кодировки строк](../Encoding/README.md). В примере строка проходит через UTF-8 и Base64 и возвращается в исходном виде.

FUMA кодирует байты в Base64 и восстанавливает байты из строки или данных. Для каждого из четырёх вызовов есть короткая форма с параметрами Foundation по умолчанию и полная форма с набором параметров. При неверном тексте строгий декодер возвращает пустой Optional, который в потоке представлен значением `null`.

| Ключ | Вход | Результат Swift |
| --- | --- | --- |
| `Foundation.Data.base64EncodedString(Data)` | Байты | `String` |
| `Foundation.Data.base64EncodedData(Data)` | Байты | `Data` с байтами ASCII |
| `Foundation.Data.init(base64Encoded:String)` | Строка Base64 | `Data?` |
| `Foundation.Data.init(base64Encoded:Data)` | Байты текста Base64 | `Data?` |

В JSON тип `Data` сам использует Base64. Например, для одного байта `f` первый метод возвращает строку `Zg==`. Второй возвращает четыре байта текста `Zg==`, их JSON-представление — `"Wmc9PQ=="`. Между операциями FUMA можно передать сохранённое значение по ссылке. В [потоке проверки](проверка.jsonl) запрос 15 сохраняет результат декодирования в `bytes`, а запрос 16 передаёт `@!bytes` в кодировщик.

## Параметры кодирования и декодирования

Сохраните типизированный набор в ячейке и передайте её вторым аргументом. В примере декодер пропускает посторонний знак `!` и возвращает байт `f`, представленный в JSON строкой `Zg==`. Строгий декодер на этом входе возвращает `null`.

```jsonl
{"id":"mode","операция":"Foundation.Data.Base64DecodingOptions.ignoreUnknownCharacters()","аргументы":{"сохранить":"ignore"}}
{"id":"read","операция":"Foundation.Data.init(base64Encoded:String,options:Data.Base64DecodingOptions)","аргументы":{"1":"\"Z!g==\"","2":"@ignore"}}
```

Общий каталог предоставляет четыре именованных флага `Data.Base64EncodingOptions`. Задайте длину строки через `lineLength64Characters` или `lineLength76Characters`. По умолчанию разделитель строк состоит из CR и LF. Для одного символа выберите `endLineWithCarriageReturn` или `endLineWithLineFeed`. Объедините флаги через `union`, затем вызовите `Foundation.Data.base64EncodedString(Data,options:Data.Base64EncodingOptions)` либо `Foundation.Data.base64EncodedData(Data,options:Data.Base64EncodingOptions)`.

Оба типа параметров поддерживают `init()`, `init(rawValue:UInt)` и `union`. При передаче числовой маски её смысл определяет местная версия Foundation. Для передачи декодеру байтов используйте `Foundation.Data.init(base64Encoded:Data,options:Data.Base64DecodingOptions)`. Попытка передать декодеру набор кодировщика или наоборот даёт ошибку `тип-ссылки`.

В проверенном графе Apple имена типов параметров Data ссылаются на структуры NSData. В Linux структуры объявлены внутри Data. Генератор проверяет эти объявления и выдаёт 19 общих операций с одинаковыми ключами.

## Проверенный результат

На macOS 27.3, Ubuntu 24.04 ARM64 и симуляторах iOS, tvOS, visionOS и watchOS 27.3 каждый из двух исполнителей дал 44 ожидаемых ответа. Штатный перевод macOS имеет SHA-256 `b5620feb546f6f2d11caa7350f8971e8c3b6a0da2d4f7d197c845e26ca958dfb`. В нём контрольный вызов `Swift.min` учитывает версию полного каталога. В минимальных каталогах он доступен без условия. [Разница](Доступность.diff) вместе с общей поправкой импорта и типов Foundation воспроизводит проверенные переводы Linux и симуляторов.

## Воспроизведение

Генератор сопоставляет точные объявления с параметром `options = []` в графе символов SDK. В Apple SDK их публикует модуль Foundation, в проверенном Linux — FoundationEssentials. По любому из двух графов генератор выпускает [один и тот же Swift-файл](../../../macOS/Sources/ИсполнениеОператора/ДанныеBase64.swift). Он регистрирует типизированные выражения и для рантайма, и для транслятора.

Из корня FUM выполните в Bash следующие команды. В переменной `fum` укажите путь к [собранному приложению](../../WebKit/README.md).

```bash
set -euo pipefail
graph=.fum-sdk/arm64-apple-macos27.3/graphs/Foundation/Foundation.symbols.json
swift run фум-привязки --base64 "$graph" |
  cmp Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ДанныеBase64.swift -
bash Приложения/FUMA/Привязки/проверить-перевод.sh "$fum" Foundation Base64
```

На Ubuntu ARM64 со Swift 6.2.4 получите граф с помощью `swift-symbolgraph-extract -target aarch64-unknown-linux-gnu -minimum-access-level public -module-name FoundationEssentials -output-dir "$graphs"`, указав существующий каталог вывода компилятора. Передайте полученный `FoundationEssentials.symbols.json` той же команде генератора. SHA-256 исходного графа Linux — `48e74ed3ee664634aa962f2a9ad7978dc1f06d103e7f6c31849f1bca9ee3d0e5`, графа macOS 27.3 — `135232d592cbd6247363204dbabcca09601f2b7d79eb3827efc4c0ced8984453`.

[Ожидания](ожидание.jsonl) заданы для 44 запросов. Они охватывают пустой ввод, группы из одного, двух и трёх байтов, двоичные данные, ошибочный символ, обрезанный ввод, сохранение Optional и неизвестную ссылку. Проверяются также все пять именованных флагов, переносы CR, LF и CRLF, комбинации параметров, неверный тип ссылки и отказ при отрицательной маске.

Для Ubuntu x86-64 используйте [установку и проверку Swift](../../../Симуляторы/Ubuntu-x86_64/README.md). На Ubuntu ARM64 распакуйте выдачу `bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux` в отдельный каталог сборки и выполните `bash проверить.sh "$(command -v swiftc)"` из него. Пакет содержит [исходник перевода](перевод.swift), разницу для Linux и общий набор ожиданий. Для загруженного симулятора Apple используйте `bash Приложения/FUMA/Симуляторы/проверить.sh ios --base64`, подставив нужную платформу.

## Base64 для URL на macOS

В полном каталоге macOS 27.3 есть ещё два флага у `NSData.Base64EncodingOptions`. [Четыре дополнительных запроса](для-url.jsonl) выбирают алфавит URL через `base64URLAlphabet`, отключают завершающий знак `=` через `omitPaddingCharacter`, объединяют параметры и передают их методу `Data`. Для байтов `fb ff` обычное представление — `+/8=`. [Ожидаемый результат](ожидание-url.jsonl) с обоими флагами — `-_8`.

На Mac оба исполнителя прошли все 48 запросов. [Разница с общей программой](ДляURL.diff) восстанавливает перевод расширенного потока. Следующие команды сверяют SHA-256 перевода, собирают программу и сравнивают с ожиданиями SHA-256 ответов обоих исполнителей. При сравнении удаляется поле процесса. Выполните в Bash из корня FUM с той же переменной `fum`.

```bash
set -euo pipefail
dir=Приложения/FUMA/Привязки/Foundation/Base64
work=.fum-sdk/arm64-apple-macos27.3/проверка-Foundation-Base64
mkdir -p "$work"

input() {
  cat "$dir/проверка.jsonl" "$dir/для-url.jsonl"
}
expected() {
  cat "$dir/ожидание.jsonl" "$dir/ожидание-url.jsonl"
}
source_url() {
  patch -s -F0 -o - "$dir/перевод.swift" < "$dir/ДляURL.diff"
}

test "$(input | jq -s length)" = 48
test "$(expected | jq -s length)" = 48
actual=$(input | "$fum" --перевести-вызовы-в-swift | shasum -a 256)
saved=$(source_url | shasum -a 256)
test "$actual" = "$saved"
source_url | xcrun swiftc -swift-version 6 -strict-concurrency=complete \
  -warnings-as-errors -target arm64-apple-macos14.0 \
  -module-cache-path "$work/cache" - -o "$work/для-url"
reference=$(expected | shasum -a 256)
runtime=$(input | "$fum" --поток-нативных-вызовов | jq -cS 'del(."процесс")' | shasum -a 256)
compiled=$(input | "$work/для-url" | jq -cS 'del(."процесс")' | shasum -a 256)
test "$runtime" = "$reference"
test "$compiled" = "$reference"
echo "Base64 macOS 48/48"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 06:55:12 MSK -->
<!-- content-sha256: sha256:8a844211416d252c2524a2d309df8025725cb949ea7816986ca3a28294f0a61c -->
<!-- FUM-MD-RECENCY:END -->
