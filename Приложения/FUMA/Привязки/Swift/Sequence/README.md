# Функции в памяти FUMA и методы Swift.Sequence

Создайте функцию, сохраните её и передайте по имени. Например, три запроса ниже выбирают числа больше единицы и выводят `[3,2,2]` дважды. Порог захвачен при создании функции. Для повторного вызова достаточно ссылки `@p`.

```jsonl
{"id":"0","операция":"FUMA.Function.greaterThan(Int)","аргументы":{"1":"1","сохранить":"p"}}
{"id":"1","операция":"Swift.Sequence.filter([Int],Int->Bool)","аргументы":{"1":"[3,1,2,2]","2":"@p"}}
{"id":"2","операция":"Swift.Sequence.filter([Int],Int->Bool)","аргументы":{"1":"[0,3,2,2]","2":"@p"}}
```

## Область применения

В [общем исходнике](../../../macOS/Sources/ИсполнениеОператора/Последовательности.swift) 88 специализаций семи методов стандартной библиотеки и 55 операций создания функций. Получателем служит массив. Поддерживаются `String`, `Int`, `UInt` и знаковые и беззнаковые целые разрядности 8, 16, 32 и 64 бита. Для каждого типа доступны два варианта `map`.

| Метод | Какую функцию передать |
|---|---|
| `filter`, `first(where:)`, `contains(where:)`, `allSatisfy` | Сравнение с порогом `greaterThan` |
| `sorted(by:)` | Порядок `order`, по возрастанию или убыванию |
| `reduce` | Сложение `add` или соединение строк `concat` |
| `map` | Умножение на коэффициент `scale`, десятичная запись `decimal`, число графем `length` или верхний регистр `uppercase` |

Функции синхронные, с точными типами аргументов и результата. В памяти текущего процесса хранится само замыкание Swift, в Git — [инструкции для его создания и вызова](проверка.jsonl). После перезапуска повторите инструкции. Произвольный исходный текст функции во входе не принимается. Разрешения MCP не расширены.

Тип ссылки проверяется до вызова. Переполнение целого при сложении или умножении возвращает ERANGE. Если ошибка возникла в середине `map`, ячейка результата остаётся свободной. Последние запросы передают итог `reduce` в метод [сложения с признаком переполнения](../README.md).

## Генерация и проверка на Mac

Из корня FUM запустите Bash. Нужны извлечённые графы Swift и [полная сборка fum](../../WebKit/README.md#сборка-и-проверка). Задайте путь к ней в переменной `fum`. Генератор сверяет точные объявления и использует одну строку выражения для регистрации функции и для [самостоятельной программы](перевод.swift).

```bash
swift build --scratch-path .fum-sdk/dispatch-build --product фум-привязки
set -e -o pipefail
for graph in .fum-sdk/arm64-apple-*27.3*/graphs/Swift/Swift.symbols.json; do
    .fum-sdk/dispatch-build/debug/фум-привязки --последовательности "$graph" | cmp Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Последовательности.swift -
    echo "$graph OK"
done
d=Приложения/FUMA/Привязки/Swift/Sequence
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Последовательности.swift
awk -F'"' '/^        добавить\(/{print $2}' "$src" | LC_ALL=C sort | cmp - <(jq -r '."операция"|select(startswith("Swift.Sequence.") or startswith("FUMA.Function."))' "$d/проверка.jsonl" | LC_ALL=C sort -u)
test "$(wc -l < "$d/проверка.jsonl")" -eq 214
test "$(wc -l < "$d/ожидание.jsonl")" -eq 214
"$fum" --перевести-вызовы-в-swift < "$d/проверка.jsonl" | cmp "$d/перевод.swift" -
"$fum" --поток-нативных-вызовов < "$d/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$d/перевод.swift" -o .fum-sdk/sequence
.fum-sdk/sequence < "$d/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
echo "macOS 214 OK"
```

Для нового выпуска сохраните вывод генератора в `Последовательности.swift`, пересоберите fum и сохраните вывод переводчика в `перевод.swift`. [Ожидания](ожидание.jsonl) формируются отдельно. При сравнении из ответов исключается только идентификатор процесса.

## Платформы Apple

Запустите [цикл проверки симуляторов](../../UIKit/Selection/README.md#воспроизведение). Он включает поток Sequence на всех четырёх платформах. Для дополнительной проверки компиляции под устройства выполните команды ниже.

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Sequence
b=Приложения/FUMA/Симуляторы
for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}; sdk=${pair#*:}
    flags=(-sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "arm64-apple-${os}27.3" -module-cache-path "$PWD/.fum-sdk/sim-$os/cache" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -emit-sil -o /dev/null)
    xcrun swiftc "${flags[@]}" -D FUMA_SEQUENCE -D FUMA_TUPLES "$src"/{КаталогAPI,КортежиSwift,Последовательности,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift
    patch -s -F0 -o - "$d/перевод.swift" <"$d/../Simulator.diff" | xcrun swiftc "${flags[@]}" -
    echo "$os SIL OK"
done
```

## Linux ARM64

Нужны [подготовленная машина сборки и два ядра](../../../Симуляторы/README.md). Начните с остановленной машины. Для первого запуска нужны новые каталоги. При неудаче сохраните файлы и остановите запущенную вами машину. Для повторной проверки образов достаточно последнего цикла.

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/sequence-8d1ea5f9d;tar -xf - -C FUMA/sequence-8d1ea5f9d'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/sequence-8d1ea5f9d;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --sequence'
mkdir .fum-sdk/linux/Sequence
limactl shell fuma-kernel tar cf - -C FUMA/sequence-8d1ea5f9d/образы-Sequence fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Sequence
(cd .fum-sdk/linux/Sequence; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --sequence
    done
done
```

В Ubuntu ARM64 со Swift 6.2.4 исходник Linux-транслятора совпал по SHA‑256 с восстановленным через [общую разницу](../Linux.diff). Рантайм и программа дали 214 ожидаемых ответов. В минимальном Linux с ядрами 6.12.120 и 7.3.7 повторена проверка обоими исполнителями через Virtualization.framework и QEMU. На физическом MacBook с Ubuntu новая часть пока не запускалась.

## Приёмка

Первый тест не нашёл функцию генерации. Первый полученный выпуск не собрался из-за передачи невыходящего замыкания в обобщённую функцию. В генераторе и тесте теперь явно задано `@escaping`. Все семь графов Swift для Mac, iOS, tvOS и visionOS дали один и тот же файл. Пройдены 66 выбранных тестов генератора и 47 тестов нативных вызовов. При сборке Mac сохраняется предупреждение о более новой целевой версии библиотеки mpv.

Проверены все 143 ключа. Полный рантайм macOS и переведённая программа дали 214 ожидаемых ответов, включая 43 отказа. Каждый из четырёх симуляторов 27.3 прошёл этот же набор и прежние проверки. Для устройств arm64 подтверждена компиляция до SIL. Исполнение на физических устройствах не проверено.

В [каталоге macOS](../../охват-рантайма-macOS.tsv) 204 706 ключей. Из основного выпуска подключены 204 362 из 204 421. Дополнительно зарегистрированы 344 ключа, включая 143 из этого выпуска. Эти числа описывают регистрацию. Проверка исполнения всех функций SDK ещё не завершена.


<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 02:01:02 MSK -->
<!-- content-sha256: sha256:c168b1c344afe2e277283e98dcbe894730b9d586be24d7bd14ea54e9052de489 -->
<!-- FUM-MD-RECENCY:END -->
