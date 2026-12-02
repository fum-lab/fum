# Сборка отдельного каталога Swift

Для SDK macOS 27.3 и цели arm64 macOS 14.0 в модуле Swift с расширениями различаются 1 428 ключей. По типам совместимы 1 392. Для цели 27.3 различаются 1 554 ключей, по типам совместимы 1 491. На следующем этапе компилятор сообщает о недостижимом коде для двух свойств с аргументом Never. У этого типа нет значений. В исполняемой выборке исключены именно эти две регистрации. Полная таблица результатов проверки типов сохраняется отдельно.

После [извлечения графов](модули-SDK.md) выполните команды в bash или zsh. Переменные `tool`, `sdk`, `out` и `FUM_BUILD_ROOT` должны указывать на инструмент, SDK, реестр и внешнюю папку сборки. Для проверки и каталога нужны новые папки. Временная точка входа использует тип ошибки из исходника приложения и штатный обработчик потока.

```sh
set -eu
target="$(jq -er '."цель"' "$out/реестр.json")"
case "$target" in
  arm64-apple-macos14.0) expected=1459 ;;
  arm64-apple-macos27.3) expected=1559 ;;
  *) echo "Нет контрольного числа для $target" >&2; exit 1 ;;
esac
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
  -sdk "$sdk" -target "$target" -module-cache-path "$sw/.cache" \
  "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" \
  "$catdir/ПривязкиAPI.swift" "$sw/часть.swift" "$sw/main.swift" -o "$sw/fum"
```

## Сверка результата

Проверьте весь список операций по страницам и затем одну последовательность с объектом Mirror. Четыре запроса используют одинаковые данные в обоих процессах. Сравнение исключает идентификатор процесса. После освобождения повторное обращение должно завершиться ошибкой.

```sh
set -o pipefail
export LC_ALL=C
jq -cn --argjson n "$expected" 'range(0;$n;32) | {id:tostring, "операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$sw/fum" --поток-нативных-вызовов |
  jq -er '."результат"|fromjson|."функции"[]."операция"' | sort > "$sw/список"
awk -F'"' '/^        добавить(Изменение)?\(/{print $2}' "$sw/часть.swift" | sort | cmp "$sw/список" -
test "$(wc -l < "$sw/список")" -eq "$expected"
cat > "$sw/вход" <<'DATA'
{"id":"1","операция":"Swift.Bool.customMirror(Bool)","аргументы":{"1":"true","сохранить":"описание"}}
{"id":"2","операция":"Swift.Mirror.description(Mirror)","аргументы":{"1":"@описание"}}
{"id":"3","операция":"освободить-значение","аргументы":{"имя":"описание"}}
{"id":"4","операция":"Swift.Mirror.description(Mirror)","аргументы":{"1":"@описание"}}
DATA
"$sw/fum" --перевести-вызовы-в-swift < "$sw/вход" > "$sw/перевод.swift"
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -sdk "$sdk" -target "$target" "$sw/перевод.swift" -o "$sw/перевод"
"$sw/fum" --поток-нативных-вызовов < "$sw/вход" | jq -cS 'del(."процесс")' > "$sw/ответ"
"$sw/перевод" < "$sw/вход" | jq -cS 'del(."процесс")' | cmp "$sw/ответ" -
jq -es 'length == 4 and (.[0]."результат" | fromjson) == "@описание"
  and (.[1]."результат" | fromjson | contains("Bool"))
  and .[2]."результат" == "true" and .[3]."ошибка" == "неизвестная-ссылка"' "$sw/ответ"
```

Выпуск, компоновка, запуск и сверка регистраций прошли для обеих целей. В исполняемом каталоге 1 459 операций для macOS 14.0 и 1 559 для macOS 27.3. Оба каталога запускались на macOS 27.3. Сравнение трёх значений и одной ошибки прошло. Это отдельный исполняемый файл вне поставки приложения. Остальные функции при перечислении каталога не вызываются.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:57:12 MSK -->
<!-- content-sha256: sha256:828a232237cd67b68399e4bf22992df6cf3791359e5299524138ff83e84f94d3 -->
<!-- FUM-MD-RECENCY:END -->
