# Изменение словаря Swift в ячейке FUMA

## Обновить значение и вернуть прежнее

Первые семь команд [потока](проверка.jsonl) задают ширину 42, меняют её на 84 и возвращают 42.

```jsonl
{"id":"0","операция":"Swift.Dictionary.init<[String:Int]>()","аргументы":{"сохранить":"table"}}
{"id":"1","операция":"FUMA.Text.value(String)","аргументы":{"1":"\"ширина\"","сохранить":"key"}}
{"id":"2","операция":"Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating","аргументы":{"1":"@table","2":"42","3":"@key"}}
{"id":"3","операция":"Swift.Dictionary.updateValue([String:Int],Int,forKey:String) mutating","аргументы":{"1":"@table","2":"84","3":"@key","сохранить":"previous"}}
{"id":"4","операция":"Swift.Dictionary.subscript([String:Int],String)","аргументы":{"1":"@table","2":"@key"}}
{"id":"5","операция":"Swift.Dictionary.subscript([String:Int],String,Int?) set","аргументы":{"1":"@table","2":"@key","3":"@previous"}}
{"id":"6","операция":"Swift.Dictionary.subscript([String:Int],String)","аргументы":{"1":"@table","2":"@key"}}
```

У команды изменения первый аргумент — ссылка `@table` на словарь. В аргументе `сохранить` укажите отдельное свободное имя для прежнего значения. Команда `updateValue` вернёт его с типом `Int?`. Передайте эту ссылку в записывающий `subscript`, чтобы восстановить запись. Если ключа раньше не было, сохранённое значение равно `nil` и восстановление удаляет ключ. Так работают команды 11–13.

Это присваивание без проверки версии. Если значение успело измениться ещё раз, перед восстановлением проверьте его сами. Для [обратимой правки текста](../Edits/README.md) предусмотрена проверка исходных байтов.

## Операции

| Ключ вызова | Результат |
|---|---|
| `Swift.Dictionary.init<[K:V]>()` | Пустой словарь выбранного типа |
| `Swift.Dictionary.subscript([K:V],K,V?) set` | Установить значение или удалить ключ через `null` |
| `Swift.Dictionary.updateValue([K:V],V,forKey:K) mutating` | Записать значение и вернуть прежнее |
| `Swift.Dictionary.removeValue([K:V],forKey:K) mutating` | Удалить запись и вернуть прежнее значение |
| `Swift.Dictionary.removeAll([K:V],keepingCapacity:Bool) mutating` | Очистить словарь с возможностью сохранить ёмкость |
| `Swift.Dictionary.merge([K:V],[K:V],uniquingKeysWith:(V,V)->V) mutating` | Объединить словари в первой ячейке |

Подставьте вместо `K` тип Int или String. Вместо `V` подойдёт один из десяти целочисленных типов, Bool, String или массив элементов одного из этих двенадцати типов. Для массивов доступны и обе формы [чтения по ключу](../Optional/README.md). Это позволяет изменять результат [группировки](../Dictionary/README.md).

Выберите функцию разрешения совпадений ключей. Например, `add<Int>()` суммирует частоты, `concat<[String]>()` добавляет слова в конец группы. У обеих команд префикс `FUMA.Function.`. При соединении массивов предел результата — 65 536 элементов. Для массива строк дополнительно ограничена сумма длин строк в UTF‑8, тоже 65 536 байт. Это предел одной операции соединения. Он не ограничивает суммарный размер словаря.

Вызов `merge` сначала изменяет локальную копию словаря. Запись в исходную ячейку происходит после успеха всех вызовов функции. При ошибке функция могла уже обработать другие пары. Гарантия сохранности касается содержимого словаря, не внешних эффектов произвольной функции. Порядок обхода ключей не определён.

## Воспроизвести проверку

После [генерации привязок и сборки fum](../Sequence/README.md#генерация-и-проверка-на-mac) выполните из корня в Bash

```bash
set -euo pipefail
swift test --scratch-path .fum-sdk/dispatch-build --filter последовательностиТребуютТочныхСигнатур
for name in Sequence Collection Dictionary Optional Mutation; do
    bash Приложения/FUMA/Привязки/проверить-перевод.sh "$fum" Swift "$name"
done
```

Первый тест требует успешного примера для каждого ключа. Сценарий сверяет [полный перевод](перевод.swift) с выводом транслятора и запускает оба варианта на одинаковом входе. С [ожиданиями](ожидание.jsonl) сравниваются все поля ответа кроме номера процесса. Для обновления перевода запустите из этого каталога `"$fum" --перевести-вызовы-в-swift < проверка.jsonl > перевод.swift` и повторите проверку.

[Нативный тест](../../../macOS/Tests/ИсполнениеОператораTests/НативныеВызовыTests.swift) `ошибкаНаВторомКлючеСохраняетВесьСловарь` намеренно прерывает второе сведение независимо от порядка ключей. Поток также проверяет слияние ячейки с самой собой, переполнение Int8, предел числа элементов и предел размера текста.

На симуляторах iOS, tvOS, visionOS и watchOS примените [общую процедуру](../Edits/README.md). Для компиляции без запуска на устройствах выполните из корня

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Mutation
b=Приложения/FUMA/Симуляторы
for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}; sdk=${pair#*:}
    flags=(-sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "arm64-apple-${os}27.3" -module-cache-path "$PWD/.fum-sdk/sim-$os/cache" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -emit-sil -o /dev/null)
    xcrun swiftc "${flags[@]}" -D FUMA_SEQUENCE -D FUMA_TEXT -D FUMA_TUPLES "$src"/{КаталогAPI,КортежиSwift,Последовательности,ДиапазоныТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift
    patch -s -F0 -o - "$d/перевод.swift" <"$d/../Simulator.diff" | xcrun swiftc "${flags[@]}" -
    echo "$os SIL OK"
done
```

## Linux ARM64

После [подготовки сборочной машины и ядер](../Edits/README.md#linux-arm64) используйте свободные каталоги для нового выпуска. Машина `fuma-kernel` перед началом остановлена. Используется общая [дельта перевода для Linux](../Linux.diff).

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/mutation-8dab0f79c;tar -xf - -C FUMA/mutation-8dab0f79c'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/mutation-8dab0f79c;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --mutation'
mkdir .fum-sdk/linux/Mutation
limactl shell fuma-kernel tar cf - -C FUMA/mutation-8dab0f79c/образы-Mutation fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Mutation
(cd .fum-sdk/linux/Mutation; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --mutation
    done
done
```

Контрольные суммы проверенных архивов

```text
64cf3c95d5aab3340ca4a471f7ab1565ad9baec758e42795531e1d44b0f60d03  fum.cpio.gz
8f8210f02f404236030a3df39796a90be409b25a0664cacbb398fda497675fcf  перевод.cpio.gz
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 04:14:31 MSK -->
<!-- content-sha256: sha256:206217dfd4c088eeccea87302f6119856b74542bac57cacbdb9f623cd380e308 -->
<!-- FUM-MD-RECENCY:END -->
