# Сборка отдельного каталога Swift

Для SDK macOS 27.3 и цели arm64 macOS 14.0 в модуле Swift с расширениями различаются 2 045 ключей. Компилятор принял 2 004. Для цели 27.3 приняты 2 180 из 2 268. У типа Never нет значений. В обеих исполняемых выборках исключены два свойства и шесть сравнений этого типа. Полная таблица проверки типов содержит все восемь регистраций.

После [извлечения графов](модули-SDK.md) выполните команды в bash или zsh. Переменные `tool`, `sdk`, `out` и `FUM_BUILD_ROOT` должны указывать на инструмент, SDK, реестр и внешнюю папку сборки. Для проверки и каталога нужны новые папки. Временная точка входа использует тип ошибки из исходника приложения и штатный обработчик потока.

```sh
set -eu
target="$(jq -er '."цель"' "$out/реестр.json")"
case "$target" in
  arm64-apple-macos14.0) expected=1996 ;;
  arm64-apple-macos27.3) expected=2172 ;;
  *) echo "Нет контрольного числа для $target" >&2; exit 1 ;;
esac
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sw="$FUM_BUILD_ROOT/проверка-Swift"
catdir="$FUM_BUILD_ROOT/каталог-Swift"
"$tool" --проверить-sdk "$sdk" "$out" "$sw" Swift
jq '[to_entries[] | select(.value."исход"."статус" == "проверено") | .key |
      select(startswith("Swift.Never.") | not)] | sort' "$sw/модуль-0.json" > "$sw/ключи.json"
"$tool" --собрать-sdk "$out" "$sw" "$catdir" "$sw/ключи.json"
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$sw/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$sw/main.swift"
cp "$catdir/модуль-0.swift" "$sw/часть.swift"
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -sdk "$sdk" -target "$target" -module-cache-path "$sw/.cache" \
  "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" \
  "$catdir/ПривязкиAPI.swift" "$sw/часть.swift" "$sw/main.swift" -o "$sw/fum"
```

## Сверка результата

Проверьте весь список операций по страницам и затем чтение Mirror и замену содержимого строки через представление UTF-8. Восемь запроса используют одинаковые данные в обоих процессах. Сравнение исключает идентификатор процесса. После освобождения повторное обращение должно завершиться ошибкой.

```sh
set -o pipefail
export LC_ALL=C
jq -cn --argjson n "$expected" 'range(0;$n;32) | {id:tostring, "операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$sw/fum" --поток-нативных-вызовов |
  jq -er '."результат"|fromjson|."функции"[]."операция"' | sort > "$sw/список"
awk -F'"' '/^        добавить(Изменение|Ожидание)?\(/{print $2}' "$sw/часть.swift" | sort | cmp "$sw/список" -
jq -r '.[]' "$sw/ключи.json" | cmp "$sw/список" -
test "$(wc -l < "$sw/список")" -eq "$expected"
cat > "$sw/вход" <<'DATA'
{"id":"1","операция":"Swift.Bool.customMirror(Bool)","аргументы":{"1":"true","сохранить":"описание"}}
{"id":"2","операция":"Swift.Mirror.description(Mirror)","аргументы":{"1":"@описание"}}
{"id":"3","операция":"освободить-значение","аргументы":{"имя":"описание"}}
{"id":"4","операция":"Swift.Mirror.description(Mirror)","аргументы":{"1":"@описание"}}
{"id":"5","операция":"Swift.String.description(String)","аргументы":{"1":"\"старая\"","сохранить":"строка"}}
{"id":"6","операция":"Swift.String.utf8(String)","аргументы":{"1":"\"ёж\"","сохранить":"байты"}}
{"id":"7","операция":"Swift.String.utf8(String,String.UTF8View) set","аргументы":{"1":"@строка","2":"@байты"}}
{"id":"8","операция":"Swift.String.description(String)","аргументы":{"1":"@строка"}}
DATA
"$sw/fum" --перевести-вызовы-в-swift < "$sw/вход" > "$sw/перевод.swift"
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -sdk "$sdk" -target "$target" "$sw/перевод.swift" -o "$sw/перевод"
"$sw/fum" --поток-нативных-вызовов < "$sw/вход" | jq -cS 'del(."процесс")' > "$sw/ответ"
"$sw/перевод" < "$sw/вход" | jq -cS 'del(."процесс")' | cmp "$sw/ответ" -
jq -es 'length == 8 and (.[0]."результат" | fromjson) == "@описание"
  and (.[1]."результат" | fromjson | contains("Bool"))
  and .[2]."результат" == "true" and .[3]."ошибка" == "неизвестная-ссылка"
  and (.[4]."результат"|fromjson) == "@строка" and (.[5]."результат"|fromjson) == "@байты"
  and .[6]."результат" == "null" and (.[7]."результат"|fromjson) == "ёж"' "$sw/ответ"
```

Выпуск, компоновка, запуск и сверка регистраций прошли для обеих целей. В исполняемом каталоге 1 996 операций для macOS 14.0 и 2 172 для macOS 27.3. Оба каталога запускались на macOS 27.3. Сравнение семи значений и одной ошибки прошло. Это отдельный исполняемый файл вне поставки приложения. Остальные функции при перечислении каталога не вызываются.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 10:37:25 MSK -->
<!-- content-sha256: sha256:d8d5f36d0dea01fe1d5fa3669f35174ee888417f012ee26cca1dbf218032f07c -->
<!-- FUM-MD-RECENCY:END -->
