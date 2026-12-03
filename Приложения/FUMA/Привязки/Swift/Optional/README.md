# Поиск и вычисления с отсутствующими значениями

[Изменение словаря и возврат прежнего значения](../Mutation/README.md).

Для одной строки можно [вызвать конструктор напрямую](../Radix/README.md). Оба способа поддерживают Int128 и UInt128 при наличии этих типов в системе.

## Прочитать и удвоить ширину

В [потоке FUMA](проверка.jsonl) ширина хранится строкой. Поиск по ключу возвращает `String?`. Следующая команда разбирает найденную строку как `Int8`, а последняя удваивает число.

```jsonl
{"id":"0","операция":"FUMA.Function.parse<Int8>(radix:Int)","аргументы":{"1":"10","сохранить":"parse"}}
{"id":"1","операция":"FUMA.Text.value(String)","аргументы":{"1":"\"ширина\"","сохранить":"key"}}
{"id":"2","операция":"Swift.Dictionary.subscript([String:String],String)","аргументы":{"1":"{\"ширина\":\"42\"}","2":"@key","сохранить":"value"}}
{"id":"3","операция":"Swift.Optional.flatMap(String?,String->Int8?)","аргументы":{"1":"@value","2":"@parse","сохранить":"width"}}
{"id":"4","операция":"FUMA.Function.scale(Int8)","аргументы":{"1":"2","сохранить":"twice"}}
{"id":"5","операция":"Swift.Optional.map(Int8?,Int8->Int8)","аргументы":{"1":"@width","2":"@twice"}}
```

Для ширины `"42"` ответ равен `84`. Если ключ отсутствует, в ячейке `value` лежит типизированное `String?.none`. Вызов `flatMap` возвращает `Int8?.none`, а `map` пропускает умножение. Во внешнем ответе это значение записано как `null`. Если нужно различать отсутствие ключа и неудачный разбор, сохраняйте промежуточный результат поиска.

| Вход | Результат |
|---|---|
| Нет ключа или число не помещается в Int8 при разборе | `nil` |
| Число помещается, но удвоение переполняет Int8 | ошибка ERANGE |
| Основание системы счисления вне 2…36 | ошибка EINVAL при создании функции |
| Вместо ссылки на Int8? передана ссылка на String?, даже если в ней nil | ошибка типа ссылки |

## Выбрать операцию

| Семейство | Действие | Вариантов |
|---|---|---:|
| `Swift.Dictionary.subscript` | Получить значение по ключу, при желании задать запасное значение | 48 |
| `Swift.Optional.map` | Преобразовать имеющееся значение | 43 |
| `Swift.Optional.flatMap` | Применить функцию, которая сама может вернуть nil | 26 |
| `Swift.Sequence.compactMap` | Преобразовать элементы массива, пропуская nil и сохраняя порядок | 38 |
| `Swift.Dictionary.compactMapValues` | Сохранить пары, для которых функция вернула значение | 76 |
| `FUMA.Function.lookup` | Создать функцию поиска в заданном словаре | 24 |
| `FUMA.Function.parse` | Создать функцию разбора целого числа с заданным основанием | 12 |
| `FUMA.Function.identity<T?>` | Вернуть исходное значение, в том числе nil | 12 |

Например, команда 18 выбирает десятичные числа из восьми строк и возвращает `[127,0,-128]`. Нуль, `false` и пустая строка сохраняются. Для фильтрации уже готового массива `[T?]` используйте `identity<T?>` с `compactMap`.

Функция поиска захватывает значение словаря при создании. Запасное значение у `subscript` передаётся готовым аргументом. Словарь остаётся прежним. Поддержаны ключи Int и String и специализации десяти целочисленных типов, String и Bool. Для `flatMap` входной тип — Int? или String?. [Отдельный поток](../RadixFunctions/README.md) проверяет ещё десять вариантов для Int128 и UInt128 из таблицы. Они охватывают создание функции, разбор String?, отбор чисел из массива строк и преобразование значений словаря с ключами Int или String. Не все сочетания типов и перегрузки Swift представлены в каталоге.

## Генерация и проверка

[Генератор](../../../../../Инструменты/генератор-привязок/Sources/Генерация.swift) проверяет точные объявления, в том числе вид и перегрузку индексации. Одно выражение служит обоим исполнителям. Следуйте [процедуре генерации общих привязок](../Sequence/README.md#генерация-и-проверка-на-mac). Из корня репозитория в Bash выполните

```bash
set -euo pipefail
swift test --scratch-path .fum-sdk/dispatch-build --filter последовательностиТребуютТочныхСигнатур
for name in Sequence Collection Dictionary Optional Mutation Set RadixFunctions; do
    bash Приложения/FUMA/Привязки/проверить-перевод.sh "$fum" Swift "$name"
done
```

Тест проверяет, что каждый ключ общего исходника имеет успешный пример в одном из наборов. Сценарий отдельно воспроизводит [сохранённый перевод](перевод.swift), компилирует и запускает его и сравнивает оба потока с [ожиданиями](ожидание.jsonl). При сравнении удаляется только номер процесса. Для обновления перевода выполните из этого каталога `"$fum" --перевести-вызовы-в-swift < проверка.jsonl > перевод.swift`, затем повторите проверки.

Для симуляторов iOS, tvOS, visionOS и watchOS используйте [общую процедуру](../Edits/README.md). Для компиляции под устройства без запуска выполните из корня

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Optional
b=Приложения/FUMA/Симуляторы
for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}; sdk=${pair#*:}
    flags=(-sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "arm64-apple-${os}27.3" -module-cache-path "$PWD/.fum-sdk/sim-$os/cache" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -emit-sil -o /dev/null)
    xcrun swiftc "${flags[@]}" -D FUMA_SEQUENCE -D FUMA_TEXT -D FUMA_TUPLES "$src"/{КаталогAPI,КортежиSwift,Последовательности,ДиапазоныТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift
    patch -s -F0 -o - "$d/перевод.swift" <"$d/../Simulator.diff" | xcrun swiftc "${flags[@]}" -
    echo "$os SIL OK"
done
```

## Запуск Linux ARM64

Подготовьте [сборочную машину, ядра и программы запуска](../Edits/README.md#linux-arm64). Используйте свободные каталоги для нового выпуска. Команды рассчитаны на остановленную машину `fuma-kernel`. Для всех наборов используется одна [дельта Linux](../Linux.diff).

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/optional-10bb1ac2e;tar -xf - -C FUMA/optional-10bb1ac2e'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/optional-10bb1ac2e;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --optional'
mkdir .fum-sdk/linux/Optional
limactl shell fuma-kernel tar cf - -C FUMA/optional-10bb1ac2e/образы-Optional fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Optional
(cd .fum-sdk/linux/Optional; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --optional
    done
done
```

Контрольные суммы проверенных архивов

```text
77efc04ad1e6276df26868e44dd099e239bae819ce27154a75598851b5366d9b  fum.cpio.gz
7225e5ecb297c846e175b2c1f1484f12e90b5c2ed344c7445af86cd326f1dd20  перевод.cpio.gz
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 17:40:47 MSK -->
<!-- content-sha256: sha256:4f3ca8a9ebcbae111f29657d5db75f41718deff267457b53dfdc2021139e3bec -->
<!-- FUM-MD-RECENCY:END -->
