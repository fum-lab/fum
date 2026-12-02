# Векторы и маски стандартной библиотеки Swift

План строится по связям `conformsTo` из графа Swift. В SDK macOS 27.3 для arm64 нашлось 13 скалярных типов, соответствующих SIMDScalar, и 7 размеров вектора. Пять знаковых целочисленных типов подходят для хранения масок. Всего получилось 91 сочетание размера и скаляра и 35 типов масок. Модуль `simd` и его собственные функции учитываются отдельно.

Векторное сравнение `.<` возвращает маску. Для `SIMD4<Float>` тип результата записан как `SIMDMask<SIMD4<Float>.MaskStorage>`. Swift сам разрешает его в `SIMDMask<SIMD4<Int32>>`. В ключе операции перед знаком сравнения две точки. Первая отделяет тип, вторая входит в имя оператора. Тот же результат подходит для поэлементного выбора значений и логических действий над маской.

## Результат проверки

Из 15 209 разных ключей компилятор Swift 6.4.4 принял 10 397, включая 1 260 операций масок. Коллизий и неопределённых исходов нет. В 4 812 отказов входят 1 872 неподходящих конструктора и 1 050 попыток применить проверяемую арифметику к целочисленному вектору. Swift требует для таких операций явного выбора арифметики с переполнением, например `&+`. Генератор сохраняет оператор, указанный в ключе.

Все принятые привязки собраны в один исполняемый файл. Перечень из рантайма сверён с отчётом. SHA-256 ключей в порядке байтов UTF-8, по одному в строке — `4c559a35e88b619924242c61e54e23f79a90e03e26d81a368f3f74433598e168`.

В двух сценариях использованы 258 разных ключей API и команда освобождения ячейки. Совпали 389 успешных ответов и 129 предусмотренных отказов рантайма и самостоятельных программ Swift. У каждой из 126 специализаций проверено исполнение. Остальные операции этого каталога по отдельности не запускались. Каталог генерируется по плану и не включается автоматически в приложение.

## Построение плана и каталога

В Bash из корня FUM задайте `sdk`, `out`, `tool` и внешний `FUM_BUILD_ROOT` по [инструкции проверки SDK](проверка-сигнатур.md). Для всех блоков используйте ту же оболочку. Проверка числа запросов соответствует описанной версии SDK.

```bash
set -eu
set -o pipefail
plan="$FUM_BUILD_ROOT/векторы.json"
probe="$FUM_BUILD_ROOT/проверка-векторов"
code="$FUM_BUILD_ROOT/код-векторов"
test ! -e "$plan"
jq -e '
  .symbols as $s | .relationships as $r |
  def c($p):
    ([$s[]|select(.pathComponents == [$p])|.identifier.precise] | first) as $id |
    [$r[]|select(.kind=="conformsTo" and .target==$id)|.source];
  c("SIMDScalar") as $scalars | c("SignedInteger") as $signed |
  [$s[]|select(.kind.identifier=="swift.struct" and (.pathComponents|length)==1)
        |select(.identifier.precise as $i|$scalars|index($i))] as $types |
  [$s[]|select(.kind.identifier=="swift.struct" and (.pathComponents|length)==1)
        |.pathComponents[0]|select(test("^SIMD[0-9]+$"))] as $vectors |
  {"Swift/Swift.symbols.json": ([
    $vectors[] as $v | $types[] | .pathComponents[0] as $t |
    { "тип": $v, "аргументы": [$t] },
    (select(.identifier.precise as $i|$signed|index($i)) |
     { "тип": "SIMDMask", "аргументы": [($v+"<"+$t+">")] })
  ] | unique)}' "$out/Swift/Swift.symbols.json" > "$plan"
"$tool" --проверить-специализации "$sdk" "$out" "$probe" "$plan"
"$tool" --собрать-sdk "$out" "$probe" "$code"
```

## Выбор по маске

В векторе `[1,-2,3,-4]` сравнение с нулём отмечает вторую и четвёртую компоненты. Замена отмеченных значений нулями даёт `[1,0,3,0]`. Инверсия маски позволяет обнулить положительные значения. После их замены на 7 сумма равна 8. Вход также проверяет индекс за границей, целочисленное деление на ноль и переполнение в одной компоненте. После отказов процесс и ячейка остаются доступны.

```bash
set -eu
set -o pipefail
export LC_ALL=C
target="$(jq -er '."цель"' "$out/реестр.json")"
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
sed -n '/^public enum ОшибкаКомандногоИсполнения:/,/^}/p' "$src/КомандноеИсполнение.swift" > "$probe/main.swift"
echo 'try await ПотокНативныхВызовов.обслужить(аргументы: Array(CommandLine.arguments.dropFirst()))' >> "$probe/main.swift"
flags=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -sdk "$sdk" -target "$target")
xcrun swiftc "${flags[@]}" -module-cache-path "$probe/.cache" "$src/КаталогAPI.swift" \
  "$src/ПотокНативныхВызовов.swift" "$code"/*.swift "$probe/main.swift" -o "$probe/fum"
jq -r 'to_entries[]|select(.value."исход"."статус"=="проверено")|.key' "$probe"/модуль-*.json | sort > "$probe/принятые"
n=$(wc -l < "$probe/принятые")
jq -cn --argjson n "$n" 'range(0;$n;32) | {id:tostring,"операция":"каталог-функций","аргументы":{"начало":tostring}}' |
  "$probe/fum" --поток-нативных-вызовов |
  jq -er '."результат"|fromjson|."функции"[]."операция"' | sort | cmp "$probe/принятые" -
dir="$probe/операции"
mkdir "$dir"
input="$dir/вход"
cat > "$input" <<'REQUESTS'
{"id":"0","операция":"Swift.SIMD4<Float>..<(SIMD4<Float>,Float)","аргументы":{"1":"[1,-2,3,-4]","2":"0","сохранить":"минус"}}
{"id":"1","операция":"Swift.SIMDMask<SIMD4<Int32>>..!(SIMDMask<SIMD4<Int32>>)","аргументы":{"1":"@минус","сохранить":"плюс"}}
{"id":"2","операция":"Swift.SIMDMask<SIMD4<Int32>>.subscript(SIMDMask<SIMD4<Int32>>,Int)","аргументы":{"1":"@минус","2":"1"}}
{"id":"3","операция":"Swift.SIMDMask<SIMD4<Int32>>.subscript(SIMDMask<SIMD4<Int32>>,Int)","аргументы":{"1":"@минус","2":"0"}}
{"id":"4","операция":"Swift.SIMDMask<SIMD4<Int32>>.subscript(SIMDMask<SIMD4<Int32>>,Int)","аргументы":{"1":"@минус","2":"4"}}
{"id":"5","операция":"Swift.SIMD4<Float>.replacing(SIMD4<Float>,Float,SIMDMask<SIMD4<Float>.MaskStorage>)","аргументы":{"1":"[1,-2,3,-4]","2":"0","3":"@минус"}}
{"id":"6","операция":"Swift.SIMD4<Float>.replacing(SIMD4<Float>,Float,SIMDMask<SIMD4<Float>.MaskStorage>)","аргументы":{"1":"[1,-2,3,-4]","2":"0","3":"@плюс","сохранить":"х"}}
{"id":"7","операция":"Swift.SIMD4<Float>.sum(SIMD4<Float>)","аргументы":{"1":"@х"}}
{"id":"8","операция":"Swift.SIMD4<Float>.replace(SIMD4<Float>,Float,SIMDMask<SIMD4<Float>.MaskStorage>) mutating","аргументы":{"1":"@х","2":"7","3":"@плюс"}}
{"id":"9","операция":"Swift.SIMD4<Float>.sum(SIMD4<Float>)","аргументы":{"1":"@х"}}
{"id":"10","операция":"Swift.SIMD4<Int32>./(SIMD4<Int32>,SIMD4<Int32>)","аргументы":{"1":"[2,4,6,8]","2":"[1,2,3,4]"}}
{"id":"11","операция":"Swift.SIMD4<Int32>./(SIMD4<Int32>,SIMD4<Int32>)","аргументы":{"1":"[2,4,6,8]","2":"[1,2,0,4]"}}
{"id":"12","операция":"Swift.SIMD4<Int32>./(SIMD4<Int32>,SIMD4<Int32>)","аргументы":{"1":"[2,4,-2147483648,8]","2":"[1,2,-1,4]"}}
{"id":"13","операция":"Swift.SIMD4<Float>.sum(SIMD4<Float>)","аргументы":{"1":"@х"}}
REQUESTS
jq -cS . > "$dir/ожидается" <<'RESULTS'
{"id":"0","результат":"\"@минус\""}
{"id":"1","результат":"\"@плюс\""}
{"id":"2","результат":"true"}
{"id":"3","результат":"false"}
{"id":"4","ошибка":"неверные-аргументы"}
{"id":"5","результат":"[1,0,3,0]"}
{"id":"6","результат":"\"@х\""}
{"id":"7","результат":"-6"}
{"id":"8","результат":"null"}
{"id":"9","результат":"8"}
{"id":"10","результат":"[2,2,2,2]"}
{"id":"11","ошибка":"неверные-аргументы"}
{"id":"12","ошибка":"неверные-аргументы"}
{"id":"13","результат":"8"}
RESULTS
"$probe/fum" --перевести-вызовы-в-swift < "$input" > "$dir/перевод.swift"
xcrun swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
"$probe/fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' > "$dir/ответ"
"$dir/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ответ" -
cmp "$dir/ожидается" "$dir/ответ"
```

## Проверка каждого типа

Для вектора длины N прибавляем 1 к компонентам от 0 до N−1. Ожидаем N в последней компоненте. Для маски заполняем все компоненты значением true. Перед чтением последнего элемента проверяем отказ по индексу N, затем освобождаем ячейку. Успешное обращение в следующем запросе подтверждает, что работа продолжилась.

```bash
set -eu
set -o pipefail
dir="$probe/все-типы"
mkdir "$dir"
jq -c '
  def step($op;$args;$value):
    {in:{"операция":$op,"аргументы":$args},
     out:(if $value==null then {"ошибка":"неверные-аргументы"} else {"результат":$value} end)};
  .["Swift/Swift.symbols.json"][] |
  .["тип"] as $name | .["аргументы"][0] as $scalar |
  ($name=="SIMDMask") as $mask |
  ($name+"<"+$scalar+">") as $t |
  ($t|capture("SIMD(?<n>[0-9]+)")|.n|tonumber) as $n |
  ("Swift."+$t+".") as $key |
  (if $mask then step($key+"init(repeating:Bool)";{"1":"true","сохранить":"x"};"\"@x\"")
   else (if $scalar|contains("Int") then "&+" else "+" end) as $add |
     step($key+$add+"("+$t+","+$scalar+")";{"1":([range(0;$n)]|tojson),"2":"1","сохранить":"x"};"\"@x\"")
   end),
  step($key+"subscript("+$t+",Int)";{"1":"@x","2":($n|tostring)};null),
  step($key+"subscript("+$t+",Int)";{"1":"@x","2":(($n-1)|tostring)};(if $mask then "true" else ($n|tostring) end)),
  step("освободить-значение";{"имя":"x"};"true")
' "$plan" > "$dir/пары"
test "$(wc -l < "$dir/пары")" -eq 504
jq -c '.in + {id:(input_line_number|tostring)}' "$dir/пары" > "$dir/вход"
jq -cS '.out + {id:(input_line_number|tostring)}' "$dir/пары" > "$dir/ожидается"
input="$dir/вход"
"$probe/fum" --перевести-вызовы-в-swift < "$input" > "$dir/перевод.swift"
xcrun swiftc "${flags[@]}" "$dir/перевод.swift" -o "$dir/перевод"
"$probe/fum" --поток-нативных-вызовов < "$input" | jq -cS 'del(."процесс")' > "$dir/ответ"
"$dir/перевод" < "$input" | jq -cS 'del(."процесс")' | cmp "$dir/ответ" -
cmp "$dir/ожидается" "$dir/ответ"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 11:43:03 MSK -->
<!-- content-sha256: sha256:13ee8c3186cc824560f3a3d9c8f73380d692104a989797990f315d0427bd43bd -->
<!-- FUM-MD-RECENCY:END -->
