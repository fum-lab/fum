# Сборка отдельного каталога Swift

Для SDK macOS 27.3 и цели arm64 macOS 14.0 в модуле Swift с расширениями различаются 1 310 ключей. По типам совместимы 1 281. На следующем этапе компилятор сообщает о недостижимом коде для двух свойств с аргументом Never. У этого типа нет значений. В исполняемой выборке исключены именно эти две регистрации. Полная таблица результатов проверки типов сохраняется отдельно.

После [извлечения графов](модули-SDK.md) выполните команды в bash или zsh. Переменные `tool`, `sdk`, `out` и `FUM_BUILD_ROOT` должны указывать на инструмент, SDK, реестр и внешнюю папку сборки. Для проверки и каталога нужны новые папки. Временная точка входа использует тип ошибки из исходника приложения и штатный обработчик потока.

```sh
set -eu
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sw="$FUM_BUILD_ROOT/проверка-Swift"
catdir="$FUM_BUILD_ROOT/каталог-Swift"
"$tool" --проверить-sdk "$sdk" "$out" "$sw" Swift
"$tool" --собрать-sdk "$out" "$sw" "$catdir"
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$sw/main.swift"
echo 'try ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$sw/main.swift"
awk -F'"' '$2 != "Swift.Never.hashValue(Never)" && $2 != "Swift.Never.id(Never)"' \
  "$catdir/модуль-0.swift" > "$sw/часть.swift"
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -sdk "$sdk" -target arm64-apple-macos14.0 -module-cache-path "$sw/.cache" \
  "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" \
  "$catdir/ПривязкиAPI.swift" "$sw/часть.swift" "$sw/main.swift" -o "$sw/fum"
```

## Сверка результата

Проверьте весь список операций по страницам и затем одну последовательность с объектом Mirror. Четыре запроса используют одинаковые данные в обоих процессах. Сравнение исключает идентификатор процесса. После освобождения повторное обращение должно завершиться ошибкой.

```sh
set -o pipefail
export LC_ALL=C
jq -cn 'range(0;1279;32) | {id:tostring, "операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$sw/fum" --поток-нативных-вызовов |
  jq -er '."результат"|fromjson|."функции"[]."операция"' | sort > "$sw/список"
awk -F'"' '/^        добавить\(/{print $2}' "$sw/часть.swift" | sort | cmp "$sw/список" -
test "$(wc -l < "$sw/список")" -eq 1279
cat > "$sw/вход" <<'DATA'
{"id":"1","операция":"Swift.Bool.customMirror(Bool)","аргументы":{"1":"true","сохранить":"описание"}}
{"id":"2","операция":"Swift.Mirror.description(Mirror)","аргументы":{"1":"@описание"}}
{"id":"3","операция":"освободить-значение","аргументы":{"имя":"описание"}}
{"id":"4","операция":"Swift.Mirror.description(Mirror)","аргументы":{"1":"@описание"}}
DATA
"$sw/fum" --перевести-вызовы-в-swift < "$sw/вход" > "$sw/перевод.swift"
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -sdk "$sdk" -target arm64-apple-macos14.0 "$sw/перевод.swift" -o "$sw/перевод"
"$sw/fum" --поток-нативных-вызовов < "$sw/вход" | jq -cS 'del(."процесс")' > "$sw/ответ"
"$sw/перевод" < "$sw/вход" | jq -cS 'del(."процесс")' | cmp "$sw/ответ" -
jq -es 'length == 4 and (.[0]."результат" | fromjson) == "@описание"
  and (.[1]."результат" | fromjson | contains("Bool"))
  and .[2]."результат" == "true" and .[3]."ошибка" == "неизвестная-ссылка"' "$sw/ответ"
```

Выпуск, компоновка, запуск и сверка 1 279 регистраций прошли. Сравнение трёх значений и одной ошибки прошло. Это отдельный исполняемый файл вне поставки приложения. Остальные функции при перечислении каталога не вызываются.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 08:43:20 MSK -->
<!-- content-sha256: sha256:8488f1a552561a5f83c4d4537c94be4dc9b1d93f115dfe082bf52674acf11ac2 -->
<!-- FUM-MD-RECENCY:END -->
