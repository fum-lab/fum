# Обратимые правки в памяти FUMA

## Отменить замену и повторить её

Сохраните исходный текст. После редактирования создайте правку между прежним и новым значениями. Обратную правку примените для отмены, прямую — для повтора. Подайте следующие строки на стандартный ввод `fum --поток-нативных-вызовов`.

```jsonl
{"id":"0","операция":"FUMA.Text.value(String)","аргументы":{"1":"\"Xё👩‍💻!\"","сохранить":"doc"}}
{"id":"1","операция":"FUMA.Text.value(String)","аргументы":{"1":"@doc","сохранить":"before"}}
{"id":"2","операция":"FUMA.Text.leap(String,String,Int,Bool)","аргументы":{"1":"@doc","2":"\"ё👩‍💻\"","3":"0","4":"true","сохранить":"hit"}}
{"id":"3","операция":"Swift.String.replaceSubrange(String,Range<String.Index>,String) mutating","аргументы":{"1":"@doc","2":"@hit","3":"\"🙂\""}}
{"id":"4","операция":"FUMA.Edit.between(String,String)","аргументы":{"1":"@before","2":"@doc","сохранить":"redo"}}
{"id":"5","операция":"FUMA.Edit.inverse(Edit<String>)","аргументы":{"1":"@redo","сохранить":"undo"}}
{"id":"6","операция":"FUMA.Edit.removals(Edit<String>)","аргументы":{"1":"@redo"}}
{"id":"7","операция":"FUMA.Edit.insertions(Edit<String>)","аргументы":{"1":"@redo"}}
{"id":"8","операция":"FUMA.Edit.apply(String,Edit<String>) mutating","аргументы":{"1":"@doc","2":"@undo"}}
{"id":"9","операция":"FUMA.Edit.apply(String,Edit<String>) mutating","аргументы":{"1":"@doc","2":"@redo"}}
```

[Поиск LEAP](../Text/README.md) находит две графемы. Из прежней строки удалены позиции `[1,2]`, в новой строке вставлен элемент на позиции `[1]`. Отмена возвращает `Xё👩‍💻!`, повтор даёт `X🙂!`.

## Контракт

Правка привязана к полному исходному значению. Изменение вне затронутого фрагмента тоже приводит к отказу. Если значение документа снова совпало с исходным, правку можно применить повторно. В тексте единица позиции — графема Swift Character. В массиве единица позиции — элемент. Начало отсчёта — ноль. Строки сравниваются по байтам UTF‑8, поэтому замена `ё` на `е` с отдельным знаком диерезиса обратима.

| Операция FUMA.Edit | Результат |
|---|---|
| `between` | Правка из первого значения во второе. Требуется ячейка для сохранения |
| `applying` | Изменённая копия значения |
| `apply … mutating` | Запись в ячейку документа и возврат нового значения |
| `inverse` | Правка для обратного перехода |
| `removals` | Позиции в исходной версии |
| `insertions` | Позиции в новой версии |
| `moves` | Пары исходной и новой позиций, которые Swift смог связать |

Поддерживаются текст и массивы из `String`, `Bool` или одного из десяти целочисленных типов. Текст и массив строк имеют разные типы правки. При несовпадении исходного значения возвращается `FUMA.Edit`, код 1. Ячейки документа и результата сохраняют прежнее состояние. Чтобы отменить несколько последовательных правок, применяйте обратные шаги в обратном порядке. Для повтора используйте исходный порядок.

Каждый массив ограничен 65 536 элементами. Отдельный текст или совокупность строк одного массива ограничены 65 536 байтами UTF‑8. Перед вычислением разности исключаются общий префикс и суффикс. Если внутри остались и старые, и новые элементы, их суммарное число ограничено 2 048. Это ограничивает стоимость поиска различий. Чистая вставка или удаление допускаются вплоть до общего предела документа. Превышение возвращает E2BIG.

Ячейки живут в процессе. В Git сохраняются инструкции, [вход](проверка.jsonl), [ожидания](ожидание.jsonl) и [полный перевод](перевод.swift). Для воспроизведения выполните поток заново. Автоматическая история окна редактора, обработчики клавиш, восстановление курсора и запись пользовательского документа на диск в этот выпуск не входят.

## Генерация и проверка на Mac

[Генератор](../../../../../Инструменты/генератор-привязок/Sources/Генерация.swift) сверяет шесть объявлений Swift. [Общий исходник](../../../macOS/Sources/ИсполнениеОператора/Правки.swift) использует `Array.difference(from:)`, `Array.applying(_:)`, `CollectionDifference.inverse()`, `inferringMoves()`, `insertions` и `removals`. Рантайм и перевод используют одни и те же выражения и определение типа правки.

В Bash из корня FUM задайте путь к [полной сборке fum](../../WebKit/README.md#сборка-и-проверка) в переменной `fum`. Для нового выпуска сохраните вывод генератора в `Правки.swift`, пересоберите fum и сохраните вывод транслятора в `перевод.swift`. Для сверки готового выпуска нужны извлечённые графы Swift.

```bash
set -e -o pipefail
swift build --scratch-path .fum-sdk/dispatch-build --product фум-привязки
for graph in .fum-sdk/arm64-apple-*27.3*/graphs/Swift/Swift.symbols.json; do
    .fum-sdk/dispatch-build/debug/фум-привязки --правки "$graph" | cmp Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Правки.swift -
    echo "$graph OK"
done
d=Приложения/FUMA/Привязки/Swift/Edits
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Правки.swift
awk -F'"' '/^        добавить/{print $2}' "$src" | LC_ALL=C sort | cmp - <(jq -r '."операция"|select(startswith("FUMA.Edit."))' "$d/проверка.jsonl" | LC_ALL=C sort -u)
test "$(wc -l < "$d/проверка.jsonl")" -eq 192
test "$(wc -l < "$d/ожидание.jsonl")" -eq 192
"$fum" --перевести-вызовы-в-swift < "$d/проверка.jsonl" | cmp "$d/перевод.swift" -
"$fum" --поток-нативных-вызовов < "$d/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$d/перевод.swift" -o .fum-sdk/edits
.fum-sdk/edits < "$d/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
echo "macOS 192 OK"
```

В той же оболочке измените строку замены без пересборки. Проверьте исходный текст после отмены, новый текст после повтора и совпадение SHA‑256 полных потоков обоих исполнителей. Из ответов исключён только идентификатор процесса.

```bash
editResult() {
    jq -c --arg replacement "$replacement" 'if .id=="3" then ."аргументы"."3"=($replacement|tojson) else . end' "$d/проверка.jsonl" |
        "$@" | jq -csS --arg replacement "$replacement" '
            if length==192 and (.[8]."результат"|fromjson)=="Xё👩‍💻!" and
               (.[9]."результат"|fromjson)==("X"+$replacement+"!")
            then .[] | del(."процесс") else error("Отмена или повтор") end' | shasum -a 256
}
for replacement in "" "👨‍👩‍👧" "ё"; do
    live=$(editResult "$fum" --поток-нативных-вызовов)
    compiled=$(editResult .fum-sdk/edits)
    test "$live" = "$compiled"
    echo "$live"
done
```

## Другие платформы Apple

[Проверка на четырёх симуляторах](../../UIKit/Selection/README.md#воспроизведение) включает этот набор. Для устройств arm64 выполните компиляцию до SIL.

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Edits
b=Приложения/FUMA/Симуляторы
for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}; sdk=${pair#*:}
    flags=(-sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "arm64-apple-${os}27.3" -module-cache-path "$PWD/.fum-sdk/sim-$os/cache" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -emit-sil -o /dev/null)
    xcrun swiftc "${flags[@]}" -D FUMA_EDITS -D FUMA_TEXT -D FUMA_TUPLES "$src"/{КаталогAPI,КортежиSwift,Правки,ДиапазоныТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift
    patch -s -F0 -o - "$d/перевод.swift" <"$d/../Simulator.diff" | xcrun swiftc "${flags[@]}" -
    echo "$os SIL OK"
done
```

## Linux ARM64

Нужны [подготовленная машина сборки и ядра](../../../Симуляторы/README.md). Начните с остановленной машины. Каталоги выпуска должны быть новыми. При сбое сохраните файлы и остановите запущенную вами машину. Для повторной проверки готовых образов достаточно последнего цикла.

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/edits-18d31a270;tar -xf - -C FUMA/edits-18d31a270'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/edits-18d31a270;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --edits'
mkdir .fum-sdk/linux/Edits
limactl shell fuma-kernel tar cf - -C FUMA/edits-18d31a270/образы-Edits fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Edits
(cd .fum-sdk/linux/Edits; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --edits
    done
done
```

## Результаты

До реализации тест не нашёл функцию генерации. После реализации прошли 67 выбранных тестов генератора и 55 тестов нативных вызовов. Проверены отмена и повтор нескольких шагов, отказ при изменении исходной версии и побайтное восстановление для 6 561 пары коротких текстов. Отдельный тест предельного размера на Mac занял 11,916 с.

Семь графов Swift дали идентичный общий исходник. Проверена каждая из 91 операции. Получено 192 ожидаемых ответа, включая 16 ожидаемых отказов, в обоих режимах на Mac, четырёх симуляторах Apple 27.3, в Ubuntu ARM64 и минимальном Linux 6.12.120 и 7.3.7 через Virtualization.framework и QEMU. Три варианта строки замены на Mac проверены без пересборки. Для физических устройств Apple подтверждена компиляция до SIL. На физическом MacBook с Ubuntu новый набор не запускался. При сборке Mac сохраняется предупреждение о целевой версии mpv.

В каталоге Mac 205 256 ключей. Добавлена 91 операция FUMA. В основном выпуске SDK по-прежнему 59 недоступных ключей. Разрешения MCP не изменились.


<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 03:04:44 MSK -->
<!-- content-sha256: sha256:ae8c07c5c24fc08e7c93e36ab647fcbeb41a5a0eed4c76d923d7dc1e7d85c5bb -->
<!-- FUM-MD-RECENCY:END -->
