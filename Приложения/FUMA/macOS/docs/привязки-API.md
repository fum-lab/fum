# Генерация нативных привязок FUMA

## Задание

Открой агенту чистые вычислительные функции macOS по их типизированным сигнатурам. Возьми имена из списка ниже, а параметры и результаты — из Swift Symbol Graph установленного SDK. Сгенерируй Swift-код прямых вызовов и включи его в приложение. Сохрани общий поток запросов, обработку ошибок и операцию `тип-содержимого`.

## Каталог и вызов

Операция `каталог-функций` принимает необязательные строковые аргументы `префикс` и `начало` (индекс с нуля). Результат — строка JSON с числом подходящих сигнатур `всего`, списком `функции` и индексом `далее`, если есть следующая страница. Каждая запись содержит полное имя операции с типами параметров и тип результата.

Вызови операцию по точному имени из каталога. Ключи аргументов — номера с единицы в порядке сигнатуры. Значение каждого аргумента — строка с JSON-значением требуемого типа или ссылкой на сохранённое значение. Ответ содержит строку с JSON-значением результата либо код ошибки. При ошибке процесс продолжает приём строк. [Память и освобождение значений](память-вызовов.md)

Например, скалярное произведение векторов `[1,2,3]` и `[4,5,6]` равно `32`. Вектор из двух чисел вместо трёх должен дать `неверные-аргументы`.

## Поиск и вызов в работающем приложении

Страница содержит до 32 записей в порядке имени. Передайте значение `далее` как строку в `начало` с прежним префиксом. Если ответ содержит `результат`, разберите эту строку как JSON. Для больших целых сохраняйте точность UInt64. Нечисловой или бесконечный результат вычисления даёт `недопустимый-результат`.

```sh
printf '%s\n' \
  '{"id":"1","операция":"каталог-функций","аргументы":{"префикс":"Darwin."}}' \
  '{"id":"2","операция":"Darwin.mach_continuous_time()","аргументы":{}}' \
  '{"id":"3","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2,3]","2":"[4,5,6]"}}' \
  | "$FUM_BUILD_ROOT/debug/fum" --поток-нативных-вызовов
```

## Перевод последовательности вызовов в Swift

Режим `--перевести-вызовы-в-swift` принимает от 1 до 65 536 строк нативного потока FUMA (до 4096 байт перед LF). Каждой сигнатуре соответствует одно выражение Swift, которое генератор использует и как функцию рантайма, и как текст для транслятора. Транслятор проверяет структуру запросов и наличие сигнатур, затем выдаёт самостоятельный исходник. Функции исполняются при запуске программы. Для перевода достаточно работающей сборки FUMA. Граф SDK нужен при обновлении самих привязок.

В исходнике фиксируются порядок и типы вызовов. Идентификаторы и значения аргументов программа читает со стандартного ввода. Их можно менять без пересборки. Программа проверяет имя операции перед каждым вызовом и пишет ответ с собственным PID. Ошибка аргументов или результата возвращается в потоке. Нарушение порядка, числа строк или формата ввода завершает программу с кодом 2. Предыдущие вызовы к этому моменту уже исполнены.

```sh
set -eu
out="$FUM_BUILD_ROOT/пример-перевода"
mkdir -p "$out"
fum="$FUM_BUILD_ROOT/debug/fum"
printf '%s\n' '{"id":"1","операция":"simd.dot(SIMD3<Float>,SIMD3<Float>)","аргументы":{"1":"[1,2,3]","2":"[4,5,6]"}}' > "$out/вход.jsonl"
"$fum" --перевести-вызовы-в-swift < "$out/вход.jsonl" > "$out/main.swift"
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$out/main.swift" -o "$out/пример"
"$fum" --поток-нативных-вызовов < "$out/вход.jsonl"
"$out/пример" < "$out/вход.jsonl"
```

Оба ответа содержат `"результат":"32"`. Для сравнения всего каталога добавьте `--сравнить` после пути к программе в последней команде раздела ниже. Проверка сохраняет байты запросов, переводит их, собирает полученный исходник, исполняет его на тех же байтах и сверяет значения и ошибки по порядку и идентификатору. Для часов проверяется интервал каждого запуска. Транслятор обрабатывает сигнатуры каталога и освобождение сохранённых значений. Служебная операция поиска и встроенная операция определения MIME-типа обслуживаются рантаймом.

## Воспроизведение

Команды выполняются из корня FUM на macOS arm64 после подготовки [зависимостей](../README.md#зависимости-и-сборка). Задайте переменную `FUM_BUILD_ROOT` с абсолютным путём к своему каталогу сборки вне Git. Для сохранённой версии использован SDK macOS 27.3 с целевой версией macOS 14.0.

```sh
set -eu
app=Приложения/FUMA/macOS
out="$FUM_BUILD_ROOT/привязки"
mkdir -p "$out"
for module in simd Darwin Swift CoreGraphics Foundation SwiftUICore AppKit SpriteKit; do
  xcrun swift-symbolgraph-extract -module-name "$module" -target arm64-apple-macos14.0 \
    -minimum-access-level public -sdk "$(xcrun --show-sdk-path)" -output-dir "$out"
done
sdk="$(xcrun --show-sdk-path)"
xcrun clang -extract-api -x c-header -target arm64-apple-macos14.0 -isysroot "$sdk" \
  --product-name=Darwin "$sdk/usr/include/unistd.h" -o "$out/unistd.symbols.json"
swift test --scratch-path "$out/сборка" --filter ПроверкиГенерации
swift run --scratch-path "$out/сборка" фум-привязки \
  "$app/docs/привязки-API.md" "$out/simd.symbols.json" \
  "$app/docs/часы-Darwin.md" "$out/Darwin.symbols.json" \
  "$app/docs/процесс-Darwin.md" "$out/unistd.symbols.json" \
  "$app/docs/числа-CoreGraphics.md" "$out/CoreGraphics.symbols.json" \
  "$app/docs/геометрия-CoreGraphics.md" "$out/CoreGraphics@CoreFoundation.symbols.json" \
  "$app/docs/значения-Swift.md" "$out/Swift.symbols.json" \
  "$app/docs/массив-Swift.md" "$out/Swift.symbols.json" \
  "$app/docs/словарь-Swift.md" "$out/Swift.symbols.json" \
  "$app/docs/значения-Foundation.md" "$out/Foundation.symbols.json" \
  "$app/docs/коллекции-Foundation.md" "$out/Foundation.symbols.json" \
  "$app/docs/состояние-Progress.md" "$out/Foundation.symbols.json" \
  "$app/docs/ошибки-Swift.md" "$out/Foundation.symbols.json" \
  "$app/docs/память-вызовов.md" "$out/Swift.symbols.json" \
  "$app/docs/угол-SwiftUI.md" "$out/SwiftUICore.symbols.json" \
  "$app/docs/главный-актор-AppKit.md" "$out/AppKit.symbols.json" \
  "$app/docs/флаги-SpriteKit.md" "$out/_SpriteKit_SwiftUI@SpriteKit.symbols.json" \
  "$app/docs/целые-128-Swift.md" "$out/Swift.symbols.json" \
  "$app/docs/числа-Swift.md" "$out/Swift.symbols.json" > "$out/ПривязкиAPI.swift"
cmp "$out/ПривязкиAPI.swift" "$app/Sources/ИсполнениеОператора/ПривязкиAPI.swift"
swift test --package-path "$app" --scratch-path "$FUM_BUILD_ROOT" --filter ПроверкиНативныхВызовов
swift build --package-path "$app" --scratch-path "$FUM_BUILD_ROOT" --product fum
swift -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  "$app/проверки/проверить-привязки.swift" "$FUM_BUILD_ROOT/debug/fum"
```

## Добавление функций

Для поиска объявлений SDK, включая расширения типов, используйте [реестр модулей](модули-SDK.md). Для публичного заголовка C можно использовать граф Clang. При разборе `c.func` поддержаны `int`, `unsigned int`, `pid_t`, `float` и `double`.

1. Опишите назначение, разрешения и проверяемый результат. Напишите тест вызова из потока и получите отказ для нового имени.
2. Дополните список имён или создайте карточку модуля по образцу [часов Darwin](часы-Darwin.md). Подключите библиотеку к обеим сборкам. Передайте генератору дополнительную пару путей к карточке и графу.
3. Просмотрите различия с сохранённым Swift-файлом. Поле `функции` выбирает все подходящие перегрузки свободной функции, метода или свойства экземпляра. Поле `сигнатуры` выбирает точные ключи из вывода `--охват` и позволяет подключать также конструкторы, статические члены, варианты перечислений и типы, обнаруженные по связям графа. При точном выборе одинаковые привязки из одного графа объединяются. Если выбранное имя или ключ отсутствует либо ему соответствуют разные привязки с одним ключом, генерация завершится ошибкой.
4. Перенесите принятый результат генерации в `Sources/ИсполнениеОператора/ПривязкиAPI.swift`. Обновите состав проверки и добавьте подходящие входы для новых функций. Повторите сравнение, тесты и проверку обеих сборок. Обычная сборка использует сохранённый исходник.

## Проверенный охват

На macOS arm64 каталог содержит 2 005 сигнатур simd, [190 числовых методов и свойств Swift](числа-Swift.md), [247 операций над значениями Swift](значения-Swift.md), три функции Darwin, [40 функций для CGFloat](числа-CoreGraphics.md), [50 геометрических операций](геометрия-CoreGraphics.md). В модуле Foundation доступны [80 операций](значения-Foundation.md), [пять операций с коллекциями](коллекции-Foundation.md), [шесть операций Progress](состояние-Progress.md) и [четыре операции NSRegularExpression](ошибки-Swift.md). Ещё [23 операции Swift](память-вызовов.md) работают с индексами и представлениями строки и правилами округления. Две операции [SwiftUI](угол-SwiftUI.md) создают угол и читают его значение в радианах. Три операции [AppKit](главный-актор-AppKit.md) возвращают имена элементов коллекции. В [SpriteKit](флаги-SpriteKit.md) доступны 37 операций над флагами SpriteView. Стандартная библиотека дополнена девятью операциями [`Array<Int>`](массив-Swift.md) и четырьмя [`Dictionary<String,Int>`](словарь-Swift.md). Для macOS 14 предусмотрены 2 708 сигнатуры у 699 имён. Начиная с macOS 15 подключаются 42 операции [Int128 и UInt128](целые-128-Swift.md). Тогда в каталоге 2 750 сигнатур у 729 имён с учётом модуля и типа получателя. Внешняя программа проверяет порядок страниц, уникальность сигнатур, PID, соответствие запроса ответу и форму результата на одном наборе входов для каждой сигнатуры. Отдельные проверки сверяют [PID и размер страницы памяти](процесс-Darwin.md), интервал показания часов, скалярное произведение, обработку ошибки и последующий вызов встроенной операции.

## Разрешённые имена

Список задаёт область генерации при сборке. Данные запросов выбирают только уже собранные функции.

```json
{
  "модуль": "simd",
  "функции": [
    "abs", "acos", "acosh", "asin", "asinh",
    "atan", "atan2", "atanh", "cbrt", "ceil",
    "clamp", "cos", "cosh", "cospi", "cross",
    "distance", "distance_squared", "dot", "erf", "erfc",
    "exp", "exp10", "exp2", "expm1", "floor",
    "fma", "fmax", "fmin", "fmod", "fract",
    "hypot", "isfinite", "isinf", "isnan", "isnormal",
    "length", "length_squared", "lgamma", "log", "log10",
    "log1p", "log2", "max", "min", "mix",
    "nextafter", "norm_inf", "norm_one", "normalize", "pow",
    "project", "recip", "reduce_add", "reduce_max", "reduce_min",
    "reflect", "refract", "remainder", "round",
    "rsqrt", "sign", "simd_abs", "simd_all", "simd_any",
    "simd_bitselect", "simd_clamp", "simd_equal", "simd_fast_recip", "simd_fast_rsqrt",
    "simd_fract", "simd_make_char16", "simd_make_char2", "simd_make_char3", "simd_make_char32",
    "simd_make_char4", "simd_make_char64", "simd_make_char8", "simd_make_double2", "simd_make_double3",
    "simd_make_double4", "simd_make_double8", "simd_make_float16", "simd_make_float2", "simd_make_float3",
    "simd_make_float4", "simd_make_float8", "simd_make_half16", "simd_make_half2", "simd_make_half3",
    "simd_make_half32", "simd_make_half4", "simd_make_half8", "simd_make_int16", "simd_make_int2",
    "simd_make_int3", "simd_make_int4", "simd_make_int8", "simd_make_long2", "simd_make_long3",
    "simd_make_long4", "simd_make_long8", "simd_make_short16", "simd_make_short2", "simd_make_short3",
    "simd_make_short32", "simd_make_short4", "simd_make_short8", "simd_make_uchar16", "simd_make_uchar2",
    "simd_make_uchar3", "simd_make_uchar32", "simd_make_uchar4", "simd_make_uchar64", "simd_make_uchar8",
    "simd_make_uint16", "simd_make_uint2", "simd_make_uint3", "simd_make_uint4", "simd_make_uint8",
    "simd_make_ulong2", "simd_make_ulong3", "simd_make_ulong4", "simd_make_ulong8", "simd_make_ushort16",
    "simd_make_ushort2", "simd_make_ushort3", "simd_make_ushort32", "simd_make_ushort4", "simd_make_ushort8",
    "simd_max", "simd_min", "simd_mix", "simd_muladd", "simd_precise_recip",
    "simd_precise_rsqrt", "simd_recip", "simd_reduce_add", "simd_reduce_max", "simd_reduce_min",
    "simd_rsqrt", "simd_select", "simd_sign", "simd_smoothstep", "simd_step",
    "sin", "sinh", "sinpi", "smoothstep",
    "step", "tan", "tanh", "tanpi", "tgamma",
    "trunc"
  ]
}
```

## Обобщённый тип

Укажите граф, имя типа верхнего уровня и аргументы в порядке объявления. Например, `фум-привязки --специализация Swift.symbols.json Dictionary String Int` перечислит кандидатов и причины пропуска. Скопируйте нужные ключи в [карточку специализации](словарь-Swift.md). После выпуска Swift-кода проверьте компиляцию и сравните результат обоих способов исполнения.

Подстановка учитывает индекс параметра в графе, его имя и форму `Self.имя`. Проверку условий `where` выполняет компилятор Swift. Чтение по индексу или ключу использует стандартный синтаксис `получатель[аргумент]`. Для индексных операций соблюдайте предусловия соответствующего API. Для теста в приложении выбрано чтение по ключу словаря, у которого отсутствие ключа даёт `nil`.

В полный замер SDK вручную выбранные специализации не включаются. Множество сочетаний типов открыто, поэтому охват обобщённых объявлений и число собранных специализаций нужно учитывать отдельно.

## Программа из нескольких файлов

Если в разных модулях встречаются одинаковые имена типов, используйте `--перевести-вызовы-в-swift --файлы`. На стандартный вывод поступит объект JSON с исходниками `main.swift` и `часть-0.swift`, `часть-1.swift` и так далее. Транслятор не записывает файлы на диск. [Программа сравнения](../проверки/проверить-привязки.swift) проверяет имена файлов, записывает их в новую временную папку и передаёт компилятору одним списком.

Общая память и порядок вызовов заданы в `main.swift`. Части с одинаковыми импортами собраны в одном файле. Идентификаторы и аргументы запросов поступают при исполнении. Компиляторный тест воспроизводит конфликт StoreKit.Transaction и SwiftUI.Transaction в одном файле и проверяет его устранение при разделении.

Без `--файлы` результатом остаётся один исходник Swift. Ключ `--сравнить` у внешней программы проверяет оба варианта на одинаковой последовательности запросов.

[Пакетная проверка специализаций](специализации-Swift.md) выпускает карточки автоматически, проверяет выражения компилятором и сравнивает два способа исполнения.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 09:36:16 MSK -->
<!-- content-sha256: sha256:308bee7f06b6f9abb6f6d862bae026d0bcf071da33c6d0702707a029fd566595 -->
<!-- FUM-MD-RECENCY:END -->
