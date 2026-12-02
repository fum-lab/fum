# Передача изображения из памяти FUMA в ImageIO

[Декодирование кадров в CoreGraphics](кадры-ImageIO.md) продолжает этот пример.

Для аргумента `CFData` передайте JSON-строку Base64. Используется тот же формат, что у `Data` в JSONDecoder. Пустая строка представляет ноль байтов. Повреждённый Base64 отклоняется до вызова функции. [Ссылки на ячейки](поверхности-IOSurface.md) позволяют передать объект между модулями без сериализации.

В примере синтетическое изображение GIF89a размером 1 × 1 содержит два кадра с чёрной и белой точками. Вход не обращается к файлам или сети. Идентификатор формата, полученный от ImageIO, сравнивается средствами CoreFoundation с двумя строками. Проверяются число кадров, индекс основного изображения и формат. Цвет пикселей здесь не проверяется.

## Воспроизведение на macOS 27.3 для arm64

В Bash из корня FUM задайте путь `tool` к генератору и пути `out`, `probe` к [графам и отчётам компилятора](проверка-сигнатур.md). Нужны модули ImageIO и CoreFoundation. В `dir` укажите новый каталог вне репозитория.

Сценарий выбирает пять ключей, сверяет перечень регистраций и компилирует перевод тех же запросов. Оба процесса должны выдать восемь значений и одну ошибку в заданном порядке. Из ответов исключается только идентификатор процесса.

```bash
set -eu
set -o pipefail
mkdir "$dir"
input="$dir/вход"
cat > "$input" <<'REQUESTS'
{"id":"0","операция":"ImageIO.CGImageSourceCreateWithData(CoreFoundation.CFData,CoreFoundation.CFDictionary?)","аргументы":{"1":"\"%?\"","2":"null","сохранить":"gif"}}
{"id":"1","операция":"ImageIO.CGImageSourceCreateWithData(CoreFoundation.CFData,CoreFoundation.CFDictionary?)","аргументы":{"1":"\"R0lGODlhAQABAIAAAAAAAP///yH5BAAKAAAALAAAAAABAAEAAAICRAEAIfkEAAoAAAAsAAAAAAEAAQAAAgJMAQA7\"","2":"null","сохранить":"gif"}}
{"id":"2","операция":"ImageIO.CGImageSourceGetCount(CGImageSource)","аргументы":{"1":"@!gif"}}
{"id":"3","операция":"ImageIO.CGImageSourceGetPrimaryImageIndex(CGImageSource)","аргументы":{"1":"@!gif"}}
{"id":"4","операция":"ImageIO.CGImageSourceGetType(CGImageSource)","аргументы":{"1":"@!gif","сохранить":"тип"}}
{"id":"5","операция":"CoreFoundation.CFString.==(CFString,CFString)","аргументы":{"1":"@!тип","2":"\"com.compuserve.gif\""}}
{"id":"6","операция":"CoreFoundation.CFString.==(CFString,CFString)","аргументы":{"1":"@!тип","2":"\"public.png\""}}
{"id":"7","операция":"освободить-значение","аргументы":{"имя":"gif"}}
{"id":"8","операция":"освободить-значение","аргументы":{"имя":"тип"}}
REQUESTS
jq -cS . > "$dir/ожидается" <<'RESULTS'
{"id":"0","ошибка":"неверные-аргументы"}
{"id":"1","результат":"\"@gif\""}
{"id":"2","результат":"2"}
{"id":"3","результат":"0"}
{"id":"4","результат":"\"@тип\""}
{"id":"5","результат":"true"}
{"id":"6","результат":"false"}
{"id":"7","результат":"true"}
{"id":"8","результат":"true"}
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
<!-- last-content-edit: 2026-12-02 11:59:30 MSK -->
<!-- content-sha256: sha256:8d6381ea8f37d113eeba32cd92d944225a02b3b6677b741a1e514866277fa748 -->
<!-- FUM-MD-RECENCY:END -->
