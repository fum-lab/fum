# Словари Swift с функциями FUMA

[Изменение словаря и возврат прежнего значения](../Mutation/README.md).

[Прочитать значение по ключу и обработать его отсутствие](../Optional/README.md).

## Подсчитать слова и объединить результаты

Первые шесть команд [потока](проверка.jsonl) группируют слова по записи в верхнем регистре, считают элементы каждой группы и прибавляют частоты из второго словаря.

```jsonl
{"id":"0","операция":"FUMA.Function.uppercase()","аргументы":{"сохранить":"upper"}}
{"id":"1","операция":"FUMA.Function.count<[String]>()","аргументы":{"сохранить":"size"}}
{"id":"2","операция":"FUMA.Function.add<Int>()","аргументы":{"сохранить":"add"}}
{"id":"3","операция":"Swift.Dictionary.init(grouping:[String],by:String->String)","аргументы":{"1":"[\"мир\",\"Мир\",\"текст\"]","2":"@upper","сохранить":"groups"}}
{"id":"4","операция":"Swift.Dictionary.mapValues([String:[String]],[String]->Int)","аргументы":{"1":"@groups","2":"@size","сохранить":"counts"}}
{"id":"5","операция":"Swift.Dictionary.merging([String:Int],[String:Int],uniquingKeysWith:(Int,Int)->Int)","аргументы":{"1":"@counts","2":"{\"МИР\":3}","3":"@add"}}
```

Итоговое значение

```json
{
  "МИР": 5,
  "ТЕКСТ": 1
}
```

Для каждой команды конструктор функции выдаёт ссылку с точными типами. Передавайте её в метод Swift через `@имя`. Внутри группы сохраняется порядок входного массива. Для равных строковых ключей действуют правила сравнения строк Swift. Порядок обхода самого словаря не определён.

| Операция | Действие | Вариантов |
|---|---|---:|
| `Dictionary.init(grouping:by:)` | Получить ключ для элемента и добавить элемент в группу | 22 |
| `Dictionary.mapValues` | Преобразовать значения с сохранением ключей, в том числе подсчитать элементы групп | 108 |
| `Dictionary.merging(_:uniquingKeysWith:)` | При совпадении ключей передать функции значение из первого словаря, затем из второго | 24 |
| `FUMA.Function.count` | Создать функцию подсчёта элементов массива | 11 |

[Генератор](../../../../../Инструменты/генератор-привязок/Sources/Генерация.swift) проверяет три точные сигнатуры Swift, включая перегрузку объединения двух словарей. По [графу типов функций](../Sequence/README.md) он выбирает доступные сочетания для десяти целочисленных типов, String и Bool. Ключи ограничены Int и String для представления словаря объектом JSON. Функции получения такого ключа из Bool пока нет. Произвольные замыкания, типы ключей и перегрузка объединения последовательности пар в этот набор не входят.

Все три метода возвращают новый словарь. При переполнении сложения или умножения команда возвращает ERANGE. Исходная ячейка сохраняется, имя результата остаётся свободным. Несовпадение типа функции даёт отказ до вызова метода. Для примера см. команды 249–256.

## Проверка на Mac

Выполните [генерацию привязок](../Sequence/README.md#генерация-и-проверка-на-mac) и соберите `fum`. Из корня репозитория в Bash сравните [полный перевод](перевод.swift) с результатом транслятора. Сценарий собирает его и сверяет оба потока с [ожиданиями](ожидание.jsonl), удаляя только номер процесса.

```bash
bash Приложения/FUMA/Привязки/проверить-перевод.sh "$fum" Swift Dictionary
```

При обновлении выпуска заново получите `перевод.swift` командой `"$fum" --перевести-вызовы-в-swift < проверка.jsonl > перевод.swift` из этого каталога. Чтобы убедиться, что для каждого нового ключа есть успешный пример, выполните из корня

```bash
set -euo pipefail
d=Приложения/FUMA/Привязки/Swift/Dictionary
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Последовательности.swift
jq -rn --slurpfile a "$d/проверка.jsonl" --slurpfile b "$d/ожидание.jsonl" '
  if ($a|length)!=($b|length) then error("длина") else
    range(0; $a|length) as $i |
    if $a[$i].id!=$b[$i].id then error("id") else
      select($b[$i]|has("результат")) | $a[$i]."операция"
    end
  end' |
awk -F'"' 'FILENAME=="-" {ok[$0]=1;next}
  /^        добавить\("(Swift\.Dictionary\.(init|merging|mapValues)\(|FUMA\.Function\.count<)/ {
    if (!($2 in ok) || seen[$2]++) {print $2; bad=1}
    n++
  } END{print n;exit(bad || n!=165)}' - "$src"
```

## Симуляторы и устройства Apple

В [процедуре симуляторов](../Edits/README.md) используйте обычный сценарий `Приложения/FUMA/Симуляторы/проверить.sh` для iOS, tvOS, visionOS и watchOS. Он сверяет исходник с общей [дельтой](../Simulator.diff) и запускает оба исполнителя. Для проверки компиляции под устройства без запуска используйте

```bash
set -e -o pipefail
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
d=Приложения/FUMA/Привязки/Swift/Dictionary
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

Нужны настроенная сборочная машина Ubuntu, ядра и программы запуска по [процедуре Linux](../Edits/README.md#linux-arm64). Используйте свободные каталоги для нового выпуска, не перезаписывая прежние. Команды ниже рассчитаны на остановленную машину `fuma-kernel`. [Дельта Linux](../Linux.diff) общая для всех наборов.

```bash
set -euo pipefail
limactl start --tty=false fuma-kernel
bash Приложения/FUMA/Симуляторы/проверить.sh --исходники-linux | limactl shell fuma-kernel bash -c 'set -eu;umask 077;mkdir -p FUMA;mkdir FUMA/dictionary-9653091a0;tar -xf - -C FUMA/dictionary-9653091a0'
limactl shell fuma-kernel bash -c 'set -e;cd FUMA/dictionary-9653091a0;bash проверить.sh "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc";bash гость.sh --dictionary'
mkdir .fum-sdk/linux/Dictionary
limactl shell fuma-kernel tar cf - -C FUMA/dictionary-9653091a0/образы-Dictionary fum.cpio.gz перевод.cpio.gz SHA256SUMS |tar -xkf - -C .fum-sdk/linux/Dictionary
(cd .fum-sdk/linux/Dictionary; shasum -a 256 fum.cpio.gz перевод.cpio.gz |cmp SHA256SUMS -)

limactl stop fuma-kernel
for backend in linux qemu; do
    for kernel in --7.3.7 ""; do
        bash Приложения/FUMA/Симуляторы/linux.sh "$backend" "$kernel" --dictionary
    done
done
```

Контрольные суммы проверенных архивов

```text
8f2d770584371a2f0dce1ed1924656567d8426027f85e754e6ab10b4d07bec93  fum.cpio.gz
52c7da6c43bbad3fae16950e9ea9719b7bcfc1de31253dcc08362f4c7ec2bfad  перевод.cpio.gz
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 04:14:31 MSK -->
<!-- content-sha256: sha256:22be75692b1218fd1d784c5a98bf6cc116b75eccd04fa6fb18ac91e1ac3c2ab5 -->
<!-- FUM-MD-RECENCY:END -->
