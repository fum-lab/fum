# Поиск и разбиение массива по функции FUMA

## Разбить текст на группы строк

Создайте функцию, которая распознаёт пустую строку, и передайте её как разделитель. Следующие шесть команд можно подать в `fum --поток-нативных-вызовов`.

```jsonl
{"id":"0","операция":"FUMA.Function.greaterThan(Int)","аргументы":{"1":"0","сохранить":"pInt"}}
{"id":"1","операция":"FUMA.Function.length()","аргументы":{"сохранить":"len"}}
{"id":"2","операция":"FUMA.Function.then(String->Int,Int->Bool)","аргументы":{"1":"@len","2":"@pInt","сохранить":"nonempty"}}
{"id":"3","операция":"FUMA.Function.not()","аргументы":{"сохранить":"not"}}
{"id":"4","операция":"FUMA.Function.then(String->Bool,Bool->Bool)","аргументы":{"1":"@nonempty","2":"@not","сохранить":"sep"}}
{"id":"5","операция":"Swift.Collection.split([String],maxSplits:Int,omittingEmptySubsequences:Bool,whereSeparator:String->Bool)","аргументы":{"1":"[\"\",\"Глава\",\"ё\",\"👩‍💻\",\"\",\"\",\"Конец\",\"\"]","2":"8","3":"true","4":"@sep"}}
```

Последний ответ содержит `[["Глава","ё","👩‍💻"],["Конец"]]`. Пустые строки по краям и повторный разделитель пропущены. Чтобы сохранить пустые группы, измените третий аргумент с `true` на `false`. При пределе в одно разбиение вторая группа содержит весь остаток массива, включая оставшиеся разделители. Отрицательный предел возвращает EINVAL до вызова метода Swift.

## Методы и значения

[Генератор](../../../../../Инструменты/генератор-привязок/Sources/Генерация.swift) сверяет владельца, вид, доступность и объявление метода в графе Swift. [Общий исходник](../../../macOS/Sources/ИсполнениеОператора/Последовательности.swift) задаёт выражение для исполнения и для перевода. В этом наборе 144 специализации методов и 13 конструкторов функций. Получатели — массивы строк, логических значений и десяти целочисленных типов.

| Задача | Методы | Что возвращается |
|---|---|---|
| Найти позицию | `firstIndex(where:)`, `lastIndex(where:)` | Индекс с нуля или `null` |
| Найти значение, посчитать совпадения | `last(where:)`, `count(where:)` | Последний подходящий элемент или `null`, число совпадений |
| Отделить начальную часть | `prefix(while:)`, `drop(while:)` | Начальная часть или остаток массива |
| Разбить по условию | `split(maxSplits:omittingEmptySubsequences:whereSeparator:)` | Массив групп |
| Сравнить последовательности | `elementsEqual(_:by:)`, `starts(with:by:)`, `lexicographicallyPrecedes(_:by:)` | Логическое значение |
| Найти крайнее значение | `min(by:)`, `max(by:)` | Элемент или `null` для пустого массива |

Срезы материализуются как массивы с собственными индексами с нуля. Это позволяет сохранить результат в ячейке и передать его следующему методу. Для поиска в исходном массиве используйте `firstIndex` или `lastIndex`.

Передайте `FUMA.Function.equal<T>()` для проверки равенства, `order<T>(Bool)` для упорядочивания. Логические значения по возрастанию идут от `false` к `true`. Для строк оператор Swift `==` учитывает каноническую эквивалентность. Для проверки точной последовательности байтов UTF‑8 есть [правило согласования agree](../Sequence/README.md#две-ветви-и-одно-решение).

## Проверка на Mac

Из корня FUM в Bash выполните [проверку генератора и охвата](../Sequence/README.md#генерация-и-проверка-на-mac). Укажите путь к полной сборке в `fum`. Для нового выпуска сохраните вывод `--перевести-вызовы-в-swift` в [перевод.swift](перевод.swift). [Вход](проверка.jsonl) и [ожидания](ожидание.jsonl) заданы отдельно.

```bash
set -e -o pipefail
d=Приложения/FUMA/Привязки/Swift/Collection
"$fum" --перевести-вызовы-в-swift < "$d/проверка.jsonl" | cmp "$d/перевод.swift" -
"$fum" --поток-нативных-вызовов < "$d/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
xcrun swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors "$d/перевод.swift" -o .fum-sdk/collection
.fum-sdk/collection < "$d/проверка.jsonl" | jq -cS 'del(."процесс")' | cmp "$d/ожидание.jsonl" -
echo "macOS 354 OK"
```

В той же оболочке поменяйте по очереди предел, сохранение пустых групп и функцию разделения. Для каждого случая проверьте ответ 340 и SHA‑256 полного потока. Пересборка не нужна.

```bash
splitResult() {
    jq -c --arg key "$key" --arg val "$val" 'if .id=="340" then ."аргументы"[$key]=$val else . end' "$d/проверка.jsonl" |
        "$@" | jq -csS --argjson want "$want" '
            if length==354 and .[340].id=="340" and (.[340]."результат"|fromjson)==$want
            then .[] | del(."процесс") else error("Разбиение") end' | shasum -a 256
}
for key in 2 3 4; do
    case "$key" in
        2) val=1; want='[["Глава","ё","👩‍💻"],["","Конец",""]]' ;;
        3) val=false; want='[[],["Глава","ё","👩‍💻"],[],["Конец"],[]]' ;;
        4) val=@nonempty; want='[[""],["",""],[""]]' ;;
    esac
    live=$(splitResult "$fum" --поток-нативных-вызовов)
    compiled=$(splitResult .fum-sdk/collection)
    test "$live" = "$compiled"
    echo "$key $live"
done
```

## Другие платформы Apple

[Проверка симуляторов](../../UIKit/Selection/README.md#воспроизведение) включает этот набор на всех четырёх платформах. Для устройств можно проверить компиляцию до SIL.

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Collection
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

Используйте [подготовленную машину сборки и ядра](../../../Симуляторы/README.md). Начните с остановленной машины. Каталоги выпуска должны быть новыми. При сбое сохраните файлы и остановите запущенную вами машину. Для повторной проверки образов достаточно последнего цикла.

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/collection-a3742a86c;tar -xf - -C FUMA/collection-a3742a86c'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/collection-a3742a86c;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --collection'
mkdir .fum-sdk/linux/Collection
limactl shell fuma-kernel tar cf - -C FUMA/collection-a3742a86c/образы-Collection fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Collection
(cd .fum-sdk/linux/Collection; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --collection
    done
done
```

## Результаты

До реализации тест генератора выявил шесть несовпадений. После исправления прошли 66 выбранных тестов генератора и 52 теста нативных вызовов. Все семь графов Swift дали побайтно одинаковые привязки. Полный транслятор Mac выдал сохранённую программу. Проверены все 157 новых ключей. В двух наборах вместе проверены все 602 ключа общего исходника.

Рантайм и скомпилированная программа дали 354 ожидаемых ответа, включая 14 отказов, на Mac, четырёх симуляторах Apple 27.3, в Ubuntu ARM64 и минимальном Linux 6.12.120 и 7.3.7 через Virtualization.framework и QEMU. На Mac также прошли три дополнительных варианта разбиения без пересборки. Проверка короткого поиска останавливается до элемента, на котором функция вызвала бы переполнение. При подсчёте всех совпадений тот же элемент приводит к ERANGE. Ячейка остаётся свободной.

Для физических устройств Apple проверена компиляция до SIL. На физическом MacBook с Ubuntu новый набор не запускался. При сборке Mac сохраняется предупреждение компоновщика об установленной версии mpv. Доступ через MCP не расширен.

В [каталоге macOS](../../охват-рантайма-macOS.tsv) 205 165 ключей. Из 204 421 ключа основного выпуска зарегистрированы 204 362, ещё 59 недоступны. Вне основного выпуска зарегистрированы 803 ключа. Эти числа описывают подключение функций, а проверка исполнения относится к указанным наборам.


<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 02:46:55 MSK -->
<!-- content-sha256: sha256:dd043dcdab67bd677e64c1a44bd3d389e54056920d4bbf4d15071d2d179825b6 -->
<!-- FUM-MD-RECENCY:END -->
