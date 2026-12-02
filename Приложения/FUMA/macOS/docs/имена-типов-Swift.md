# Имя типа в ключе и в выражении Swift

У `ObjectiveC.Protocol` последнее слово имеет специальный смысл в синтаксисе Swift. В позиции типа генератор пишет `` ObjectiveC.`Protocol` ``. У `IOSurface.IOSurface` сам класс затеняет модуль. После импорта достаточно имени `IOSurface`. Идентификаторы в каталоге, списки зависимостей и типы результатов в описании сохраняют полное написание. Замена ограничена точными именами типов внутри сигнатуры.

Из девяти [прежних отказов](межмодульные-вызовы.md) заново проверены семь выражений Foundation, одно Core Image и одно Core Video. Первые восемь приняты. Для `CVMutablePixelBuffer.init(unsafeBacking:matching:)` имя разрешилось, но результат не удовлетворяет требованию `Copyable` у регистрации. В следующем выпуске [ячейка владельца](владение-буфером.md) позволила выполнить этот вызов. Чтобы собрать полную выборку с исправлениями, замените прежние отчёты для соответствующих ключей. Ключи из двух версий отчёта одновременно выбирать нельзя.

## Проверка на arm64 macOS 27.3

Девять запросов используют семь операций. FUMA нашла протокол NSObject по имени и прочитала его имя обратно. Обращение через пустую ссылку для неизвестного протокола завершилось ожидаемым отказом. Из поверхности BGRA создано назначение рендеринга Core Image размером 32 × 20. Рисование на поверхности и обмен данными через XPC не выполнялись.

Скомпилированная программа дала те же восемь результатов и один отказ. Прошли 50 тестов генератора. Встроенный каталог приложения при повторной генерации не изменился. Общая таблица и совместная проверка 204 480 выражений относятся к предыдущему выпуску.

В Bash из корня проекта задайте `tool` и `out` по [инструкции](проверка-сигнатур.md).

```bash
set -euo pipefail
sdk=$(xcrun --show-sdk-path)
dir=$(mktemp -d /private/tmp/fuma-types.XXXXXXXX)
probe="$dir/проверка"
input="$dir/вход"
cat >"$input" <<'REQUESTS'
{"id":"0","операция":"Foundation.NSProtocolFromString(String)","аргументы":{"1":"\"NSObject\"","сохранить":"p"}}
{"id":"1","операция":"Foundation.NSStringFromProtocol(ObjectiveC.Protocol)","аргументы":{"1":"@!p"}}
{"id":"2","операция":"Foundation.NSProtocolFromString(String)","аргументы":{"1":"\"FUMANoSuchProtocol67\"","сохранить":"q"}}
{"id":"3","операция":"Foundation.NSStringFromProtocol(ObjectiveC.Protocol)","аргументы":{"1":"@!q"}}
{"id":"4","операция":"IOSurface.IOSurfaceCreate(CoreFoundation.CFDictionary)","аргументы":{"1":"{\"IOSurfaceWidth\":32,\"IOSurfaceHeight\":20,\"IOSurfaceBytesPerElement\":4,\"IOSurfacePixelFormat\":1111970369}","сохранить":"ref"}}
{"id":"5","операция":"IOSurface.IOSurface.init(IOSurfaceRef)","аргументы":{"1":"@!ref","сохранить":"img"}}
{"id":"6","операция":"CoreImage.CIRenderDestination.init(ioSurface:IOSurface.IOSurface)","аргументы":{"1":"@img","сохранить":"dst"}}
{"id":"7","операция":"CoreImage.CIRenderDestination.width(CIRenderDestination)","аргументы":{"1":"@dst"}}
{"id":"8","операция":"CoreImage.CIRenderDestination.height(CIRenderDestination)","аргументы":{"1":"@dst"}}
REQUESTS
jq -cS . >"$dir/ожидание" <<'ANSWERS'
{"id":"0","результат":"\"@p\""}
{"id":"1","результат":"\"NSObject\""}
{"id":"2","результат":"\"@q\""}
{"id":"3","ошибка":"неверные-аргументы"}
{"id":"4","результат":"\"@ref\""}
{"id":"5","результат":"\"@img\""}
{"id":"6","результат":"\"@dst\""}
{"id":"7","результат":"32"}
{"id":"8","результат":"20"}
ANSWERS
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
"$tool" --проверить-ключи "$sdk" "$out" "$probe" "$dir/ключи.json" Foundation CoreImage IOSurface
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
<!-- last-content-edit: 2026-12-02 13:42:47 MSK -->
<!-- content-sha256: sha256:19ee0ce0409af77a061959b3b4b591308751136514e8d6080f89bda69ff16959 -->
<!-- FUM-MD-RECENCY:END -->
