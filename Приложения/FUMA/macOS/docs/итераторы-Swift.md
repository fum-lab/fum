# Итераторы коллекций Swift в FUMA

Вызов `makeIterator()` возвращает итератор. Сохраните его в ячейке и передавайте ссылку на неё в `next()`. Каждый успешный вызов меняет позицию этого итератора. После последнего элемента возвращается `nil`, который в ответе представлен текстом `null`. Два итератора одного массива могут находиться в разных позициях.

План строится без LLM из проверенных сигнатур `makeIterator()`. Для `IndexingIterator<Elements>` генератор выводит `Elements.Element` из определения коллекции в графе Swift. Например, для `IndexingIterator<Slice<ArraySlice<String>>>` тип результата `next()` — `String?`. Глубина подстановки ограничена цепочкой от итератора через срез к базовому массиву. Цепочка может проходить и прямо к массиву.

## Результат на arm64 macOS 27.3

Для трёх видов массивов с пятью типами элементов и срезов на их основе получено 30 специализаций. Из 390 ключей компилятор принял 348, включая все 30 вариантов `next()`. Среди 42 отказов 24 относятся к `joined` на элементах, отличных от строк, и 18 — к `max`, `min` и `sorted` на `Bool`.

Для исполнения скомпилированы вместе 2 498 привязок из трёх планов. В 495 запросах использованы 175 разных ключей. Рантайм FUMA и отдельная программа Swift выдали по 375 результатов и 120 ожидаемых отказов. Сравнение с заранее заданными ответами учитывает все поля, кроме идентификатора процесса.

Проверены два независимых прохода, повторный вызов в конце, чтение суффикса без перемещения исходной позиции и отказ сохранить элемент под занятым именем. Проверены отрицательные длины `suffix` и `dropLast` и отрицательный предел `split`. Эти отказы не меняют позицию. Отдельно прошли 47 тестов генератора и 34 теста нативных вызовов.

## Совместная проверка каталога

К шести наборам из [проверки срезов](обобщённые-срезы-Swift.md) добавлен седьмой отчёт. Ни один из 348 принятых ключей итераторов не встречался в предыдущей выборке. После сборки седьмого набора вместе с предыдущими число регистраций составило 195 852 в 283 модулях, в том числе 15 101 в модуле Swift. Списки выбранных ключей, карточек и регистраций совпали. SHA-256 списка в порядке байтов с переводом строки после каждого ключа — `5d11480cdde5eddac198cfb659ebacf09f225e08d21b369bbc36c12248486014`.

Совместная проверка типов с исходниками FUMA в Swift 6 с полным контролем конкурентности и запретом предупреждений прошла без диагностик. Сборка и исполнение всего каталога не проводились.

## Повторение

В Bash из корня проекта задайте `tool` и `out` по [инструкции генератора](проверка-сигнатур.md). Переменные `collections` и `slices` указывают на каталоги отчётов о [коллекциях](специализации-Swift.md) и [срезах](обобщённые-срезы-Swift.md). Во всех отчётах используется один реестр SDK. Встроенный каталог приложения автоматически не расширяется.

```bash
set -eu
set -o pipefail
sdk=$(xcrun --show-sdk-path)
dir=$(mktemp -d /private/tmp/fuma-iterator.XXXXXXXX)
probe="$dir/проверка"
jq -s '{"Swift/Swift.symbols.json":
  ([.[] | to_entries[] |
    select(.value."исход"."статус"=="проверено" and (.key | contains(".makeIterator("))) |
    .value."вызов" | capture(" -> IndexingIterator<(?<base>.+)>$") |
    {"тип":"IndexingIterator","аргументы":[."base"]}] | unique)}' \
  "$collections"/модуль-*.json "$slices"/модуль-*.json > "$dir/план.json"
"$tool" --проверить-специализации "$sdk" "$out" "$probe" "$dir/план.json"
input="$dir/вход"
jq -cn '
def ok($op; $args; $cell; $r):
  {q:{"операция":("Swift."+$op), "аргументы":
      ((reduce range(0; $args|length) as $i ({}; .[($i+1|tostring)]=$args[$i]))
      + if $cell==null then {} else {"сохранить":$cell} end)},
   a: (if $r=="!" then {"ошибка":"имя-занято"} elif $r=="?" then {"ошибка":"неверные-аргументы"} else {"результат":$r} end)};
[("Array","ArraySlice","ContiguousArray") as $base |
 ("Int","UInt8","Double","String","Bool") as $t |
 ($base+"<"+$t+">") as $b | ("Slice<"+$b+">") as $s |
 ($base+$t) as $id |
 (if $t=="Bool" then [true,false,true,false]
  elif $t=="String" then ["а","б","в","г"]
  else [10,20,30,40] end) as $arr |
 ($arr[2]|tojson) as $first |
 ($id+"B") as $c | ("@"+$c) as $ref |
 (if $base=="Array" then ($arr|tojson) else $ref end) as $source |
 ($s+".init(base:"+$b+",bounds:Range<Int>)") as $init |
 ("@"+$id) as $x |
 (if $base=="ArraySlice" then
     ok("Array<"+$t+">.suffix(Array<"+$t+">,from:Int)"; [($arr|tojson),"1"]; $c; ($ref|tojson))
  elif $base=="ContiguousArray" then
     ok($b+".init(repeating:"+$t+",count:Int)"; [$first,"4"]; $c; ($ref|tojson))
  else empty end),
 ok($init; [$source,"[2,4]"]; $id; ($x|tojson)),
 ((if $base=="ArraySlice" then $arr[1:]
   elif $base=="ContiguousArray" then [$arr[2],$arr[2],$arr[2],$arr[2]]
   else $arr end) as $full |
  ([$b,$source,$full,"A"],[$s,$x,$full[-2:],"S"]) as [$type,$value,$elements,$tag] |
  ("IndexingIterator<"+$type+">") as $it |
  ($type+".makeIterator("+$type+")") as $maker |
  ($it+".next("+$it+") mutating") as $next |
  ($id+$tag+"1") as $a | ($id+$tag+"2") as $b2 |
  ok($maker; [$value]; $a; ("@"+$a|tojson)),
  ok($maker; [$value]; $b2; ("@"+$b2|tojson)),
  ok($next; ["@"+$a]; $b2; "!"),
  (("suffix","dropLast") as $op |
    ok($it+"."+$op+"("+$it+",Int)"; ["@"+$a,"-1"]; null; "?")),
  ok($it+".split("+$it+","+$t+",Int,Bool)"; ["@"+$a,$first,"-1","true"]; "разбиение"; "?"),
  ok($it+".suffix("+$it+",Int)"; ["@"+$a,"1"]; null; ($elements[-1:] | tojson)),
  ($elements[] | ok($next; ["@"+$a]; null; tojson)),
  ok($next; ["@"+$a]; null; "null"),
  ok($next; ["@"+$a]; null; "null"),
  ($elements[] | ok($next; ["@"+$b2]; null; tojson)),
  ok($next; ["@"+$b2]; null; "null"))
] | to_entries[] | (.key|tostring) as $n | .value | .q.id=$n | .a.id=$n
' > "$dir/пары"
jq -c .q "$dir/пары" > "$input"
jq -cS .a "$dir/пары" > "$dir/ожидается"
target=$(jq -er '."цель"' "$out/реестр.json")
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
jq -s '[.[]."операция" | select(. != "освободить-значение")] | unique' "$input" > "$dir/ключи.json"
jq -s '.[0] + [.[1:][]|to_entries[]|select(.value."исход"."статус"=="проверено")|.key]|unique' "$dir/ключи.json" "$probe"/модуль-*.json "$collections"/модуль-*.json "$slices"/модуль-*.json > "$dir/все.json"
"$tool" --собрать-sdk "$out" "$probe" "$dir/код" "$dir/все.json" "$collections" "$slices"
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
<!-- content-sha256: sha256:417572ace3f327fdaa9b8bcdf2bef5405063d6095490fe812419fff12a6b72db -->
<!-- FUM-MD-RECENCY:END -->
