# Обобщённый срез Swift в FUMA

[Итераторы этих коллекций](итераторы-Swift.md) позволяют перебирать элементы через `makeIterator()` и `next()`.

`Slice<Base>` описывает часть коллекции в её исходных индексах. Для `Array`, `ArraySlice` и `ContiguousArray` генератор читает параметры и прямые псевдонимы базового типа в том же графе Swift. Например, у `Slice<ArraySlice<String>>` тип `Base.Element` — `String`, а `Base.Index` — `Int`. Сокращение `[String]` также допускается. Подстановка по имени `Slice<Base>.Index` учитывает владельца. При неоднозначном псевдониме результат не угадывается.

При создании среза память проверяет обе границы по базовой коллекции. Допустим пустой диапазон у правой границы. Для этих массивов и срезов проверяются также перемещение индекса, расстояние, вставка и удаление. Пересечение действующего предела в `index(_:offsetBy:limitedBy:)` возвращает `nil`. Переполнение суммы отклоняется до вызова. Это проверки отдельных предусловий. Они не гарантируют, что любой вызов любой операции допустим.

## Что проверено

В SDK macOS 27.3 для arm64 проверены три вида базовых массивов с элементами `Int`, `UInt8`, `Double`, `String` и `Bool`. Из 870 ключей Swift принял 801. Из 69 отказов 15 относятся к недоступному варианту диапазонного индекса, 15 — к `deinitialize`, 15 — к `elements`, 12 — к `joined` и 12 — к операциям сравнения или сортировки над `Bool`.

В исполняемый каталог включены 801 выражение для срезов и 10 для получения базовых коллекций. В испытании использованы 130 разных ключей. Для каждого базового типа проверены создание среза `2..<4`, границы, чтение, перемещение с пределом в обе стороны и обмен элементов. Одни и те же 235 запросов дали 160 результатов и 75 ожидаемых отказов в каждом режиме. Ответы сверены с ожиданиями, заданными до исполнения. Идентификатор процесса исключён из сравнения.

## Совместная проверка каталога

К [пяти наборам](проверка-выбранных-ключей.md) добавлен шестой отчёт со срезами. В список включены все его ключи со статусом «проверено». При сборке каталога путь к нему указан последним. Получено 195 504 выражения в 283 модулях, в том числе 14 753 в модуле Swift. Выборка, принятые карточки и регистрации в исходниках совпали. SHA-256 отсортированного в порядке байтов списка ключей с переводом строки после каждого ключа — `be2211a2f108d8cdfd700d77d223b3b00569db573ef5c9c3781111c1ae528211`.

Совместная проверка типов Swift 6 с полным контролем конкурентности и запретом предупреждений прошла без диагностик. Отдельно прошли 46 тестов генератора и 33 теста нативных вызовов. При сборке приложения были предупреждения об устаревшем OpenGL и версии macOS у libmpv. Полный каталог не исполнялся.

## Повторение

В Bash из корня проекта задайте `tool` и `out` как при [проверке SDK](проверка-сигнатур.md). В `collections` укажите каталог проверенных карточек из [плана коллекций Swift](специализации-Swift.md). Скрипт сохраняет план, исходники обоих исполнителей, запросы и ожидаемые ответы в новом временном каталоге.

```bash
set -eu
set -o pipefail
sdk=$(xcrun --show-sdk-path)
dir=$(mktemp -d /private/tmp/fuma-slice.XXXXXXXX)
probe="$dir/проверка"
jq -n '{"Swift/Swift.symbols.json": [
  ("Array","ArraySlice","ContiguousArray") as $a |
  ("Int","UInt8","Double","String","Bool") as $t |
  {"тип":"Slice","аргументы":[($a+"<"+$t+">")]}
]}' > "$dir/план.json"
"$tool" --проверить-специализации "$sdk" "$out" "$probe" "$dir/план.json"
input="$dir/вход"
jq -cn '
def ok($op; $args; $cell; $r):
  {q:{"операция":("Swift."+$op), "аргументы":
      ((reduce range(0; $args|length) as $i ({}; .[($i+1|tostring)]=$args[$i]))
      + if $cell==null then {} else {"сохранить":$cell} end)},
   a: (if $r=="!" then {"ошибка":"неверные-аргументы"} else {"результат":$r} end)};
[("Array","ArraySlice","ContiguousArray") as $base |
 ("Int","UInt8","Double","String","Bool") as $t |
 ($base+"<"+$t+">") as $b | ("Slice<"+$b+">") as $s |
 ($base+$t) as $id |
 (if $t=="Bool" then [true,false,true,false]
  elif $t=="String" then ["а","б","в","г"]
  else [10,20,30,40] end) as $arr |
 ($arr[2]|tojson) as $first |
 (if $base=="ContiguousArray" then $first else ($arr[3]|tojson) end) as $last |
 ($id+"B") as $c | ("@"+$c) as $ref |
 (if $base=="Array" then ($arr|tojson) else $ref end) as $source |
 ($s+".init(base:"+$b+",bounds:Range<Int>)") as $init |
 ("@"+$id) as $x |
 def call($name; $tail; $args; $r): ok($s+"."+$name+"("+$s+$tail; [$x]+$args; null; $r);
 (if $base=="ArraySlice" then
     ok("Array<"+$t+">.suffix(Array<"+$t+">,from:Int)"; [($arr|tojson),"1"]; $c; ($ref|tojson))
  elif $base=="ContiguousArray" then
     ok($b+".init(repeating:"+$t+",count:Int)"; [$first,"4"]; $c; ($ref|tojson))
  else empty end),
 ok($init; [$source,"[2,5]"]; $id; "!"),
 ok($init; [$source,"[2,4]"]; $id; ($x|tojson)),
 call("startIndex"; ")"; []; "2"),
 call("endIndex"; ")"; []; "4"),
 call("subscript"; ",Int)"; ["1"]; "!"),
 call("subscript"; ",Int)"; ["2"]; $first),
 call("index"; ",after:Int)"; ["4"]; "!"),
 call("index"; ",before:Int)"; ["4"]; "3"),
 call("index"; ",Int,Int,Int)"; ["2","3","4"]; "null"),
 call("index"; ",Int,Int,Int)"; ["4","-3","2"]; "null"),
 call("index"; ",Int,Int,Int)"; ["3","2","2"]; "!"),
 call("swapAt"; ",Int,Int) mutating"; ["1","3"]; "!"),
 call("swapAt"; ",Int,Int) mutating"; ["2","3"]; "null"),
 call("subscript"; ",Int)"; ["2"]; $last),
 call("subscript"; ",Int)"; ["3"]; $first)
] | to_entries[] | (.key|tostring) as $n | .value | .q.id=$n | .a.id=$n
' > "$dir/пары"
jq -c .q "$dir/пары" > "$input"
jq -cS .a "$dir/пары" > "$dir/ожидается"
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
jq -s '.[0] + [.[1:][]|to_entries[]|select(.value."исход"."статус"=="проверено")|.key]|unique' "$dir/ключи.json" "$probe"/модуль-*.json > "$dir/все.json"
"$tool" --собрать-sdk "$out" "$probe" "$dir/код" "$dir/все.json" "$collections"
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$dir/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$dir/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target" -module-cache-path "$probe/.cache")
xcrun swiftc "${flags[@]}" "$src/КаталогAPI.swift" "$src/ПотокНативныхВызовов.swift" "$dir"/код/*.swift "$dir/main.swift" -o "$dir/fum"
n=$(jq length "$dir/все.json")
jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$dir/fum" --поток-нативных-вызовов |
  jq -es --slurpfile keys "$dir/все.json" '([.[] | ."результат" | fromjson | ."функции"[]."операция"]|sort) == $keys[0]'
"$dir/fum" --перевести-вызовы-в-swift < "$input" > "$dir/перевод.swift"
xcrun swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
"$dir/fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' > "$dir/ответ"
"$dir/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ответ" -
cmp "$dir/ожидается" "$dir/ответ"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 12:58:26 MSK -->
<!-- content-sha256: sha256:1327ad7bc5e53dbea92a6e625b918b47fcc48774f47ed18e6fdc0d83b6c3f564 -->
<!-- FUM-MD-RECENCY:END -->
