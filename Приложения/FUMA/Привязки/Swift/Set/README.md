# Множества Swift в FUMA

## Сравнить два набора операций

Первые семь команд [потока](проверка.jsonl) сравнивают две короткие выборки. Общий ключ — `Swift.Set.init([String])`. В разности остаются команды чтения выделения двух разных текстовых полей.

```jsonl
{"id":"0","операция":"Swift.Set.init([String])","аргументы":{"1":"[\"Swift.Set.init([String])\",\"FUMA.Text.selection(NSTextView)\"]","сохранить":"mac"}}
{"id":"1","операция":"Swift.Set.init([String])","аргументы":{"1":"[\"FUMA.Text.selection(UITextView)\",\"Swift.Set.init([String])\"]","сохранить":"ios"}}
{"id":"2","операция":"Swift.Set.intersection(Set<String>,Set<String>)","аргументы":{"1":"@mac","2":"@ios"}}
{"id":"3","операция":"Swift.Set.subtracting(Set<String>,Set<String>)","аргументы":{"1":"@mac","2":"@ios"}}
{"id":"4","операция":"Swift.Set.subtracting(Set<String>,Set<String>)","аргументы":{"1":"@ios","2":"@mac"}}
{"id":"5","операция":"Swift.Set.symmetricDifference(Set<String>,Set<String>)","аргументы":{"1":"@ios","2":"@mac","сохранить":"diff"}}
{"id":"6","операция":"Swift.Set.sorted(Set<String>)","аргументы":{"1":"@diff"}}
```

Укажите `сохранить`, чтобы передать следующей команде нативное значение `Set<T>` без сортировки. Без этого аргумента тот же вызов выдаёт отсортированный массив JSON. Числа упорядочиваются по значению, строки сравниваются средствами Swift, `false` предшествует `true`. Для преобразования сохранённого множества в массив используйте `Swift.Set.sorted`, для Bool — `FUMA.Set.ordered`.

## Выбрать операцию

| Действие | Получить новое множество | Изменить первую ячейку |
|---|---|---|
| Все элементы обоих наборов | `union` | `formUnion` |
| Общие элементы | `intersection` | `formIntersection` |
| Элементы первого набора, которых нет во втором | `subtracting` | `subtract` |
| Элементы, которые есть ровно в одном наборе | `symmetricDifference` | `formSymmetricDifference` |

Вторым аргументом может быть множество или массив того же типа. Ключи изменяющих методов заканчиваются на ` mutating`. Доступны проверки включения, строгого включения, непересечения, наличия элемента, размера и пустоты. Поддерживаются десять целочисленных типов, String и Bool.

Для `insert` обязательно сохраните результат. Прочитайте пару вызовами `FUMA.Set.inserted` и `FUMA.Set.memberAfterInsert`. При повторной вставке равной строки Swift оставляет её прежнее написание. Чтобы заменить и его, вызовите `update(with:)`. Например, «ё» и «ё» равны в Swift, хотя имеют разные последовательности байтов. Сортировка не нормализует байты и не задаёт, какое из равных написаний вернёт каждая операция над двумя множествами.

## Проверить оба способа исполнения

После [генерации общих привязок и сборки fum](../Sequence/README.md#генерация-и-проверка-на-mac) выполните из корня в Bash

```bash
set -euo pipefail
swift test --scratch-path .fum-sdk/dispatch-build --filter последовательностиТребуютТочныхСигнатур
for name in Set Mutation Optional Dictionary Sequence Collection; do
    bash Приложения/FUMA/Привязки/проверить-перевод.sh "$fum" Swift "$name"
done
```

Сценарий сверяет [полный перевод](перевод.swift) с результатом транслятора, компилирует его и сравнивает ответы обоих исполнителей с [ожиданиями](ожидание.jsonl). Исключён только номер процесса. Чтобы обновить перевод, выполните в этом каталоге `"$fum" --перевести-вызовы-в-swift < проверка.jsonl > перевод.swift`, затем повторите проверки.

Первый вариант перевода привёл к аварийному завершению компилятора в Linux и на iOS. При генерации SIL на Mac ошибка возникла при приведении функции чтения поля кортежа к пакету аргументов. Для этих проекций генератор теперь использует тип функции без `throws`. Обязательная проверка — сборка и исполнение полной программы с чтением обоих полей, включая пару из двух Bool.

## Полные выпуски macOS и iOS 27.3

Сравниваются имена вызовов в исходниках [общих библиотек](../../Общие-библиотеки.md) для ARM64. Совпадение имён не гарантирует одинаковость реализации или доступность на устройстве. Наборы включают допущенные ключи основного выпуска. Дополнительные операции и исключения при компоновке рантайма учитываются [отдельно](../../охват-рантайма-macOS.tsv).

| Набор | Ключей |
|---|---:|
| macOS | 204 421 |
| iOS | 166 775 |
| Общие | 139 807 |
| Только в выпуске macOS | 64 614 |
| Только в выпуске iOS | 26 968 |

Максимальная длина ключа в обоих выпусках — 6 107 байт. Она превышает лимит строки входного потока в 4 096 байт. [Нативный тест](../../../macOS/Tests/ИсполнениеОператораTests/НативныеВызовыTests.swift) передаёт массивы напрямую через память FUMA. Рантайм строит множества, вычисляет пересечение и обе разности, сортирует результаты. Тест сравнивает длину и SHA‑256 каждого списка с независимым результатом `comm`. Это отдельная проверка рантайма на Mac.

Для вызова самой длинной функции по JSONL доступно [короткое имя из каталога](../../Darwin/LongNames/README.md). Сверка двух выпусков выше использует полные имена.

Для выполнения из корня с установленными зависимостями полной сборки примените те же параметры сборки, что и для `fum`, и выберите тест

```bash
swift test --package-path Приложения/FUMA/macOS --jobs 3 \
  -Xlinker -L/opt/homebrew/lib -Xcc -I/opt/homebrew/include \
  --filter сравнитьВыпускиЧерезМножества
```

Для независимой сверки в Bash получите по порядку пересечение, ключи только macOS и ключи только iOS. В подсчёт SHA‑256 входит LF после каждого ключа.

```bash
set -euo pipefail
export LC_ALL=C
b=Приложения/FUMA/Привязки/Библиотеки
keys() (
    cd "$b"
    target=arm64-apple-${1}27.3
    total=$(awk 'NR>1{n+=$2}END{print n}' "../$target/охват.tsv")
    files=()
    while IFS= read -r f; do
        case "$f" in Основа.swift|цели/*) ;; *) files+=("$f");; esac
    done < "цели/$target.txt"
    awk -F'"' -v total="$total" '/^        добавить/ {
        if (seen[$2]++ || $2 ~ /[^ -~]/ || index($2,"\\") || !length($2)) exit 1
        print $2; n++
    } END{if(n!=total || !n)exit 1}' "${files[@]}"
)
for option in -12 -23 -13; do
    comm "$option" <(keys macos | sort) <(keys ios | sort) |
        tee >(wc -l >&2) | shasum -a256
done
```

## Другие платформы

Для симуляторов iOS, tvOS, visionOS и watchOS используйте [общую процедуру](../Edits/README.md). Для компиляции обоих вариантов под устройства без запуска выполните

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Set
b=Приложения/FUMA/Симуляторы
for pair in ios:iphoneos tvos:appletvos xros:xros watchos:watchos; do
    os=${pair%:*}; sdk=${pair#*:}
    flags=(-sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "arm64-apple-${os}27.3" -module-cache-path "$PWD/.fum-sdk/sim-$os/cache" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -emit-sil -o /dev/null)
    xcrun swiftc "${flags[@]}" -D FUMA_SEQUENCE -D FUMA_TEXT -D FUMA_TUPLES "$src"/{КаталогAPI,КортежиSwift,Последовательности,ДиапазоныТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift
    patch -s -F0 -o - "$d/перевод.swift" <"$d/../Simulator.diff" | xcrun swiftc "${flags[@]}" -
    echo "$os SIL OK"
done
```

Для Linux ARM64 [подготовьте сборочную машину и ядра](../Edits/README.md#linux-arm64). Используйте свободные каталоги. Команды рассчитаны на остановленную машину `fuma-kernel`.

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/set-ed7274833-v2;tar -xf - -C FUMA/set-ed7274833-v2'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/set-ed7274833-v2;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --set'
mkdir .fum-sdk/linux/Set
limactl shell fuma-kernel tar cf - -C FUMA/set-ed7274833-v2/образы-Set fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Set
(cd .fum-sdk/linux/Set; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --set
    done
done
```

Перед созданием деревьев `гость.sh` проверяет свободное место в файловой системе рабочего каталога. Для двух деревьев и архивов берётся удвоенный размер обоих бинарников и двух копий входа плюс 32 МиБ. Проверка не резервирует место и не учитывает предыдущий этап компиляции. При отказе сохраните незавершённое дерево. После освобождения места повторите только упаковку в свободный каталог.

Контрольные суммы проверенных архивов

```text
42baff8fc4ddb3cd7f0d6b5bb393113c9a36ba6576323896716d85b1220184c0  fum.cpio.gz
0cc62bdff67d51451ab623b93df74540d83b1bdc32f2dffbc868e4ac45094219  перевод.cpio.gz
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 05:00:13 MSK -->
<!-- content-sha256: sha256:bae199336c36dbfdb88e318715ffbcf2f9f00d055d0233b3e7be0e83dd777060 -->
<!-- FUM-MD-RECENCY:END -->
