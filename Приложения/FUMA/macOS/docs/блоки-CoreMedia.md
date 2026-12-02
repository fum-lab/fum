# Буферы Core Media и передача владения между модулями

[Владелец пиксельного буфера](владение-буфером.md) сохраняет ресурс при вызове `CMFormatDescription.init(pixelBuffer:)`. В интерфейсе Swift параметр объявлен как `borrowing`. Фабрика `AVVideoCompositionRenderContext.makeMutablePixelBuffer()` возвращает ресурс того же типа. Эти выражения пригодны для сборки с общей памятью разных модулей.

Для блока `CMMutableDataBlockBuffer` владелец дополнительно сообщает текущую длину. Рантайм FUMA и самостоятельная программа используют один исходник для проверки целочисленного индекса, отрицательной длины и переполнения при увеличении. Перед присоединением сравнивается идентичность владельцев, даже если у них разные имена. У операций с параметром `consuming` прежняя ссылка отзывается после передачи. Лимит памяти для допустимых положительных размеров здесь не устанавливается.

## Проверка после анализа типов

Из 19 прежних отказов в AVFoundation и CoreMedia все 19 прошли `-typecheck`. При сборке выборки обнаружилась диагностика `SendingRisksDataRace` для `CMMutableDataBlockBuffer.init(unsafeBlockBuffer:)`. Параметр `sending` требует исключить последующий доступ к переданному `CMBlockBuffer`. Обычная ссылка в памяти этого не обеспечивает.

Теперь генератор проверяет выражения командой `swiftc -emit-sil -o /dev/null` и записывает ключ стадии в `стадия.txt` по завершении проверки. Прошли 18 из 19. Прежняя [таблица](проверка-типов-SDK.tsv) относится к стадии проверки типов. В следующем выпуске выполнена [проверка всех отобранных выражений на стадии SIL](проверка-SIL.md).

## Воспроизведение

Пример для SDK macOS 27.3 компилирует 29 операций, включая 18 восстановленных. Из восстановленных 16 вызваны с настоящими буферами. Для фабрик контекста видеокомпозиции и пула памяти проверен только отказ до вызова из-за отсутствия объекта. Входы заданы явно. Сравниваются 62 ответа, в том числе 13 отказов. Размер кадра после заимствования остаётся 32 × 20. Из блоков получаются байты `42 42 42 17 17 99 7 8`. После сборки прочитан каждый байт.

В Bash из корня проекта задайте `tool` и `out` по [инструкции](проверка-сигнатур.md).

```bash
set -euo pipefail
sdk=$(xcrun --show-sdk-path)
dir=$(mktemp -d /private/tmp/fuma-media.XXXXXXXX)
probe="$dir/проверка"
input="$dir/вход"
cat >"$input" <<'REQUESTS'
{"id":"0","операция":"CoreVideo.CVPixelFormatType.init(rawValue:OSType)","аргументы":{"1":"1111970369","сохранить":"fmt"}}
{"id":"1","операция":"CoreVideo.CVImageSize.init(width:Int,height:Int)","аргументы":{"1":"32","2":"20","сохранить":"sz"}}
{"id":"2","операция":"CoreVideo.CVPixelFormatDescription.Compatibility.init()","аргументы":{"сохранить":"compat"}}
{"id":"3","операция":"CoreVideo.CVPixelBufferCreationAttributes.init(pixelFormatType:CVPixelFormatType,size:CVImageSize,compatibility:CVPixelFormatDescription.Compatibility,bytesPerRowAlignment:Int?,planeAlignment:Int?,extendedPixels:CVPixelBufferPadding?)","аргументы":{"1":"@fmt","2":"@sz","3":"@compat","4":"null","5":"null","6":"null","сохранить":"attr"}}
{"id":"4","операция":"CoreVideo.CVMutablePixelBuffer.init(CVPixelBufferCreationAttributes) throws","аргументы":{"1":"@attr","сохранить":"buf"}}
{"id":"5","операция":"CoreMedia.CMFormatDescription.init(pixelBuffer:CoreVideo.CVMutablePixelBuffer)","аргументы":{"1":"@buf","сохранить":"desc"}}
{"id":"6","операция":"CoreMedia.CMFormatDescription.dimensions(CMFormatDescription)","аргументы":{"1":"@desc","сохранить":"dim"}}
{"id":"7","операция":"CoreMedia.CMVideoDimensions.width(CMVideoDimensions)","аргументы":{"1":"@dim"}}
{"id":"8","операция":"CoreMedia.CMVideoDimensions.height(CMVideoDimensions)","аргументы":{"1":"@dim"}}
{"id":"9","операция":"CoreVideo.CVMutablePixelBuffer.encodedSize(CVMutablePixelBuffer)","аргументы":{"1":"@buf"}}
{"id":"10","операция":"AVFoundation.AVVideoCompositionRenderContext.makeMutablePixelBuffer(AVVideoCompositionRenderContext) throws","аргументы":{"1":"@missing","сохранить":"frame"}}
{"id":"11","операция":"CoreMedia.CMMutableDataBlockBuffer.init(count:Int,blockSource:CMMutableDataBlockBuffer.BlockSource?)","аргументы":{"1":"-1","2":"null","сохранить":"a"}}
{"id":"12","операция":"CoreMedia.CMMutableDataBlockBuffer.init(count:Int,blockSource:CMMutableDataBlockBuffer.BlockSource?)","аргументы":{"1":"3","2":"null","сохранить":"a"}}
{"id":"13","операция":"CoreMedia.CMMutableDataBlockBuffer.replaceAll(CMMutableDataBlockBuffer,UInt8) mutating","аргументы":{"1":"@a","2":"42"}}
{"id":"14","операция":"CoreMedia.CMMutableDataBlockBuffer.subscript(CMMutableDataBlockBuffer,Int)","аргументы":{"1":"@a","2":"-1"}}
{"id":"15","операция":"CoreMedia.CMMutableDataBlockBuffer.subscript(CMMutableDataBlockBuffer,Int)","аргументы":{"1":"@a","2":"3"}}
{"id":"16","операция":"CoreMedia.CMMutableDataBlockBuffer.subscript(CMMutableDataBlockBuffer,Int)","аргументы":{"1":"@a","2":"2"}}
{"id":"17","операция":"CoreMedia.CMMutableDataBlockBuffer.+=(CMMutableDataBlockBuffer,CMMutableDataBlockBuffer) mutating","аргументы":{"1":"@a","2":"@a"}}
{"id":"18","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@a"}}
{"id":"19","операция":"CoreMedia.CMMutableDataBlockBuffer.extend(CMMutableDataBlockBuffer,Int) mutating","аргументы":{"1":"@a","2":"9223372036854775807"}}
{"id":"20","операция":"CoreMedia.CMMutableDataBlockBuffer.init(count:Int,blockSource:CMMutableDataBlockBuffer.BlockSource?)","аргументы":{"1":"2","2":"null","сохранить":"b"}}
{"id":"21","операция":"CoreMedia.CMMutableDataBlockBuffer.replaceAll(CMMutableDataBlockBuffer,UInt8) mutating","аргументы":{"1":"@b","2":"17"}}
{"id":"22","операция":"CoreMedia.CMMutableDataBlockBuffer.+=(CMMutableDataBlockBuffer,CMMutableDataBlockBuffer) mutating","аргументы":{"1":"@a","2":"@b"}}
{"id":"23","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@a"}}
{"id":"24","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@b"}}
{"id":"25","операция":"CoreMedia.CMMutableDataBlockBuffer.subscript(CMMutableDataBlockBuffer,Int)","аргументы":{"1":"@a","2":"3"}}
{"id":"26","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.init(CMMutableDataBlockBuffer)","аргументы":{"1":"@a","сохранить":"ro"}}
{"id":"27","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@a"}}
{"id":"28","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@ro","2":"4"}}
{"id":"29","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@ro","2":"5"}}
{"id":"30","операция":"CoreMedia.CMMutableDataBlockBuffer.init(count:Int,blockSource:CMMutableDataBlockBuffer.BlockSource?)","аргументы":{"1":"1","2":"null","сохранить":"b"}}
{"id":"31","операция":"CoreMedia.CMMutableDataBlockBuffer.replaceAll(CMMutableDataBlockBuffer,UInt8) mutating","аргументы":{"1":"@b","2":"99"}}
{"id":"32","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.append(CMReadOnlyDataBlockBuffer,CMMutableDataBlockBuffer,Bool) mutating","аргументы":{"1":"@ro","2":"@b","3":"true"}}
{"id":"33","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@b"}}
{"id":"34","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@ro","2":"5"}}
{"id":"35","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.count(CMReadOnlyDataBlockBuffer)","аргументы":{"1":"@ro"}}
{"id":"36","операция":"CoreMedia.CMMutableDataBlockBuffer.init(subBlockCapacity:Int,blockSource:CMMutableDataBlockBuffer.BlockSource?)","аргументы":{"1":"2","2":"null","сохранить":"c"}}
{"id":"37","операция":"CoreMedia.CMMutableDataBlockBuffer.isEmpty(CMMutableDataBlockBuffer)","аргументы":{"1":"@c"}}
{"id":"38","операция":"CoreMedia.CMMutableDataBlockBuffer.extend(CMMutableDataBlockBuffer,Int) mutating","аргументы":{"1":"@c","2":"1"}}
{"id":"39","операция":"CoreMedia.CMMutableDataBlockBuffer.replaceAll(CMMutableDataBlockBuffer,UInt8) mutating","аргументы":{"1":"@c","2":"7"}}
{"id":"40","операция":"CoreMedia.CMMutableDataBlockBuffer.startIndex(CMMutableDataBlockBuffer)","аргументы":{"1":"@c"}}
{"id":"41","операция":"CoreMedia.CMMutableDataBlockBuffer.endIndex(CMMutableDataBlockBuffer)","аргументы":{"1":"@c"}}
{"id":"42","операция":"CoreMedia.CMMutableDataBlockBuffer.isContiguous(CMMutableDataBlockBuffer)","аргументы":{"1":"@c"}}
{"id":"43","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.+(CMReadOnlyDataBlockBuffer,CMMutableDataBlockBuffer)","аргументы":{"1":"@ro","2":"@c","сохранить":"sum"}}
{"id":"44","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.count(CMReadOnlyDataBlockBuffer)","аргументы":{"1":"@ro"}}
{"id":"45","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.count(CMReadOnlyDataBlockBuffer)","аргументы":{"1":"@sum"}}
{"id":"46","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@c"}}
{"id":"47","операция":"CoreMedia.CMMutableDataBlockBuffer.init(count:Int,blockSource:CMMutableDataBlockBuffer.BlockSource?)","аргументы":{"1":"1","2":"null","сохранить":"c"}}
{"id":"48","операция":"CoreMedia.CMMutableDataBlockBuffer.replaceAll(CMMutableDataBlockBuffer,UInt8) mutating","аргументы":{"1":"@c","2":"8"}}
{"id":"49","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.+=(CMReadOnlyDataBlockBuffer,CMMutableDataBlockBuffer) mutating","аргументы":{"1":"@sum","2":"@c"}}
{"id":"50","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"7"}}
{"id":"51","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.count(CMReadOnlyDataBlockBuffer)","аргументы":{"1":"@sum"}}
{"id":"52","операция":"CoreMedia.CMMutableDataBlockBuffer.count(CMMutableDataBlockBuffer)","аргументы":{"1":"@c"}}
{"id":"53","операция":"CoreMedia.CMMutableDataBlockBuffer.MemoryPool.makeBlockBuffer(CMMutableDataBlockBuffer.MemoryPool,Int)","аргументы":{"1":"@missing","2":"1","сохранить":"poolbuf"}}
{"id":"54","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"0"}}
{"id":"55","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"1"}}
{"id":"56","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"2"}}
{"id":"57","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"3"}}
{"id":"58","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"4"}}
{"id":"59","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"5"}}
{"id":"60","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"6"}}
{"id":"61","операция":"CoreMedia.CMReadOnlyDataBlockBuffer.subscript(CMReadOnlyDataBlockBuffer,CMReadOnlyDataBlockBuffer.Index)","аргументы":{"1":"@sum","2":"7"}}
REQUESTS
cat >"$dir/ожидание" <<'EXPECTED'
{"id":"0","результат":"\"@fmt\""}
{"id":"1","результат":"\"@sz\""}
{"id":"2","результат":"\"@compat\""}
{"id":"3","результат":"\"@attr\""}
{"id":"4","результат":"\"@buf\""}
{"id":"5","результат":"\"@desc\""}
{"id":"6","результат":"\"@dim\""}
{"id":"7","результат":"32"}
{"id":"8","результат":"20"}
{"id":"9","результат":"[32,20]"}
{"id":"10","ошибка":"неизвестная-ссылка"}
{"id":"11","ошибка":"неверные-аргументы"}
{"id":"12","результат":"\"@a\""}
{"id":"13","результат":"null"}
{"id":"14","ошибка":"неверные-аргументы"}
{"id":"15","ошибка":"неверные-аргументы"}
{"id":"16","результат":"42"}
{"id":"17","ошибка":"неверные-аргументы"}
{"id":"18","результат":"3"}
{"id":"19","ошибка":"неверные-аргументы"}
{"id":"20","результат":"\"@b\""}
{"id":"21","результат":"null"}
{"id":"22","результат":"null"}
{"id":"23","результат":"5"}
{"id":"24","ошибка":"неизвестная-ссылка"}
{"id":"25","результат":"17"}
{"id":"26","результат":"\"@ro\""}
{"id":"27","ошибка":"неизвестная-ссылка"}
{"id":"28","результат":"17"}
{"id":"29","ошибка":"неверные-аргументы"}
{"id":"30","результат":"\"@b\""}
{"id":"31","результат":"null"}
{"id":"32","результат":"null"}
{"id":"33","ошибка":"неизвестная-ссылка"}
{"id":"34","результат":"99"}
{"id":"35","результат":"6"}
{"id":"36","результат":"\"@c\""}
{"id":"37","результат":"true"}
{"id":"38","результат":"null"}
{"id":"39","результат":"null"}
{"id":"40","результат":"0"}
{"id":"41","результат":"1"}
{"id":"42","результат":"true"}
{"id":"43","результат":"\"@sum\""}
{"id":"44","результат":"6"}
{"id":"45","результат":"7"}
{"id":"46","ошибка":"неизвестная-ссылка"}
{"id":"47","результат":"\"@c\""}
{"id":"48","результат":"null"}
{"id":"49","результат":"null"}
{"id":"50","результат":"8"}
{"id":"51","результат":"8"}
{"id":"52","ошибка":"неизвестная-ссылка"}
{"id":"53","ошибка":"неизвестная-ссылка"}
{"id":"54","результат":"42"}
{"id":"55","результат":"42"}
{"id":"56","результат":"42"}
{"id":"57","результат":"17"}
{"id":"58","результат":"17"}
{"id":"59","результат":"99"}
{"id":"60","результат":"7"}
{"id":"61","результат":"8"}
EXPECTED
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
bad='CoreMedia.CMMutableDataBlockBuffer.init(unsafeBlockBuffer:CMBlockBuffer)'
jq --arg bad "$bad" '. + [$bad]' "$dir/ключи.json" > "$dir/проверяемые.json"
"$tool" --проверить-ключи "$sdk" "$out" "$probe" "$dir/проверяемые.json" AVFoundation CoreMedia CoreVideo
test "$(cat "$probe/стадия.txt")" = "-emit-sil"
jq -es --arg bad "$bad" 'map(.[$bad] // empty) | length == 1 and
  (.[0]."исход" | ."статус" == "отклонено" and (."причина" | contains("SendingRisksDataRace")))' "$probe"/модуль-*.json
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
cmp "$dir/ответ" "$dir/ожидание"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 14:43:23 MSK -->
<!-- content-sha256: sha256:df0b180f6ba87a745ee707b93b76de94e098f757192123c73bed7fcc2bb903f8 -->
<!-- FUM-MD-RECENCY:END -->
