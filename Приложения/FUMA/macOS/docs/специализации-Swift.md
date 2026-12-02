# Автоматическая проверка специализаций Swift

План перечисляет относительные пути графов из [реестра](модули-SDK.md). Для каждого графа задайте имена обобщённых типов верхнего уровня и конкретные аргументы в порядке объявления. Режим проверяет только операции этих специализаций. Каждая прошедшая проверку пара «граф, специализация» получает отдельную карточку. Отчёт хранит параметры вместе с выражением. Перед выпуском исходников сборщик сверяет их заново.

## Воспроизведение

В bash задайте `sdk`, `tool`, `out` и внешний `FUM_BUILD_ROOT` как при [проверке SDK](проверка-сигнатур.md). Работайте из корня репозитория. Создайте новый план и выберите свободные каталоги.

```sh
set -eu
plan="$FUM_BUILD_ROOT/план.json"
probe="$FUM_BUILD_ROOT/проверка-специализаций"
code="$FUM_BUILD_ROOT/код-специализаций"
test ! -e "$plan"
jq -n '{"Swift/Swift.symbols.json": [
  ("Int","UInt8","Double","String","Bool") as $t |
  (("Array","ArraySlice","ContiguousArray","Set","Optional") | {"тип":., "аргументы":[$t]}),
  (("Int","String") | {"тип":"Dictionary", "аргументы":[.,$t]})
]}' > "$plan"
"$tool" --проверить-специализации "$sdk" "$out" "$probe" "$plan"
"$tool" --собрать-sdk "$out" "$probe" "$code"
```

## Исполнение и сравнение

Для Swift 6.4.4 и macOS 27.3 на arm64 план дал 710 разных ключей. Компилятор принял 682 и отклонил 28. Например, `Array<Bool>.min()` требует соответствия Bool протоколу Comparable. Принятые операции образовали 35 карточек. Все 682 ключа перечислены из скомпонованной программы и совпали с отчётом. SHA-256 отсортированного списка с переводами строк — `902b2af8e3bd74ab113ad67460485916f148324473d3c1f8862174e4e2afa056`.

Из этого отдельного каталога выполнены четыре операции и один ошибочный запрос. Совпали сортировка строк, чтение по целому ключу, размер множества с повтором во входе, отсутствующее значение и отказ неподходящего элемента. Код ниже проверяет также ожидаемые ответы независимо от сравнения двух программ.

```sh
set -eu
set -o pipefail
export LC_ALL=C
target="$(jq -er '."цель"' "$out/реестр.json")"
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$probe/main.swift"
echo 'try ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$probe/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target")
xcrun swiftc "${flags[@]}" -module-cache-path "$probe/.cache" "$src/КаталогAPI.swift" \
  "$src/ПотокНативныхВызовов.swift" "$code"/*.swift "$probe/main.swift" -o "$probe/fum"
jq -r 'to_entries[]|select(.value."исход"."статус"=="проверено")|.key' "$probe"/модуль-*.json | sort > "$probe/принятые"
n=$(wc -l < "$probe/принятые")
jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$probe/fum" --поток-нативных-вызовов |
  jq -er '."результат"|fromjson|."функции"[]."операция"' | sort | cmp "$probe/принятые" -
cat > "$probe/вход" <<'CASES'
{"id":"1","операция":"Swift.Array<String>.sorted(Array<String>)","аргументы":{"1":"[\"z\",\"a\"]"}}
{"id":"2","операция":"Swift.Dictionary<Int,Double>.subscript(Dictionary<Int,Double>,Int)","аргументы":{"1":"{\"1\":2.5}","2":"1"}}
{"id":"3","операция":"Swift.Set<String>.count(Set<String>)","аргументы":{"1":"[\"x\",\"y\",\"x\"]"}}
{"id":"4","операция":"Swift.Optional<Bool>.none()","аргументы":{}}
{"id":"5","операция":"Swift.Array<String>.sorted(Array<String>)","аргументы":{"1":"[1]"}}
CASES
"$probe/fum" --перевести-вызовы-в-swift < "$probe/вход" > "$probe/перевод.swift"
xcrun swiftc "${flags[@]}" "$probe/перевод.swift" -o "$probe/перевод"
"$probe/fum" --поток-нативных-вызовов < "$probe/вход" | jq -cS 'del(."процесс")' > "$probe/ответ"
"$probe/перевод" < "$probe/вход" | jq -cS 'del(."процесс")' | cmp "$probe/ответ" -
jq -es 'length == 5 and (.[0]."результат"|fromjson) == ["a","z"] and .[1]."результат" == "2.5"
  and .[2]."результат" == "2" and .[3]."результат" == "null" and .[4]."ошибка" == "неверные-аргументы"' "$probe/ответ"
```

Приложение включает собственную выборку из [девяти операций массива](массив-Swift.md) и [четырёх операций словаря](словарь-Swift.md). Каталог специализаций пересекается с этой выборкой. Числа нельзя складывать без сверки ключей.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:29:44 MSK -->
<!-- content-sha256: sha256:8c66b73043e89aa9ed1aca63b106906c5f7df9a09a220ad1337d8d2840f3938d -->
<!-- FUM-MD-RECENCY:END -->
