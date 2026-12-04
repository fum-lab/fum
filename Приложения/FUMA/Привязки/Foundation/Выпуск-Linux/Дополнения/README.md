# Дополнения к выпуску Foundation для Linux ARM64

Генератор сверяет публичные графы Swift 6.2.4 для Foundation, FoundationEssentials, FoundationInternationalization, FoundationNetworking и FoundationXML с 10 320 ключами общей библиотеки macOS 27.3. [Отчёт сверки](сверка.json) содержит хеши всех графов, причины отсева и список дополнений.

| Измерение | Число |
| --- | ---: |
| Объявления в 15 графах | 14 097 |
| Ключи кандидатов после приведения имени модуля | 7 529 |
| Точные совпадения с общим выпуском | 6 115 |
| Ключи после снятия квалификаторов Foundation в типах | 7 489 |
| Совпадения после снятия квалификаторов | 6 375 |
| Кандидаты, отсутствующие в общем выпуске | 1 114 |

Снятие квалификаторов применяется к ключу. Выражение Swift сохраняет типы из графа. Сверка принимает решение только по кандидатам текущего генератора. Компиляция и исполнение дают отдельное подтверждение для выбранных ключей.

## Проверенное дополнение

Из графов [выбрано восемь ключей](ключи.json). [Пробная генерация](проба.swift) содержит все восемь регистраций. Компилятор пропустил создание DateFormatter, чтение и запись `amSymbol`. Для пяти setters ISO 8601 граф указал `get set`, а компилятор вернул [недоступность записи](отказы.json). Генератор сохраняет для них явный отказ. Прямой импорт FoundationEssentials вызвал неоднозначность `URLResourceKey` в уже рабочем коде. Публичный импорт Foundation устранил эту неоднозначность. Swift-драйвер в первом запуске остановился на кириллице в `TMPDIR`. Повторная сборка прошла с каталогом компилятора с ASCII-путём.

На прежнем госте создание формата прошло, запись дробных секунд вернула `неизвестная-операция`. В расширенном профиле на Ubuntu ARM64 сверены все **7 015 имён каталога**. Рантайм FUMA и скомпилированный Swift получили одинаковый поток из 46 запросов, включая [31 новую проверку](проверка.jsonl). Проверены сохранение значений ISO 8601 после отказа, рабочий метод изменения копии, две последовательные записи `amSymbol` и отказ при ссылке неверного типа. Все ответы совпали с [ожиданиями](ожидание.jsonl) с прежней поправкой Linux для XML. На минимальном Linux 7.3.7 Apple Virtualization и QEMU каждый также дал 46 ответов у каждого исполнителя.

| Проверенный артефакт | SHA-256 |
| --- | --- |
| Foundation.swift | `97d76e610adb1664c0ffeb3b210bde4b7cd5df43c90322decab0333504105657` |
| Вход из 46 запросов | `943274bc1f58c563f74bf10f5f08821eb15b1fc9227683b4d8cd1d4d146224ff` |
| Ожидаемые ответы Linux | `4a682699f01db209a20313efd35fae7a9ac596f29c32e9d60ace0bbeef35a2eb` |
| Фактический перевод Swift | `6e778665aa6d81225253daa50fff4059773b384ab354776ff50b351acac33f71` |
| Образ рантайма | `918cb3097336127ffc00ced8a6a80a36f95f94a45200d0dc7f2b295139edc604` |
| Образ перевода | `e2778767cc9ac5074a8eb738ab1bd825b1bab1966fbd9fd91ff5e276eaafc101` |

Прошли 162 выбранные проверки Swift Testing. В этот запуск не входили шесть сценариев, которые создают отдельные временные файлы.

## Воспроизвести сверку

В Ubuntu ARM64 со Swift 6.2.4 укажите путь к `swift-symbolgraph-extract` в `extractor`. В новом каталоге компилятора с ASCII-путём выполните

```bash
set -euo pipefail
export LC_ALL=C
mkdir graphs cache tmp
export TMPDIR="$PWD/tmp"
for module in Foundation FoundationEssentials FoundationInternationalization FoundationNetworking FoundationXML; do
  "$extractor" -target aarch64-unknown-linux-gnu -minimum-access-level public \
    -module-cache-path "$PWD/cache" -module-name "$module" -output-dir "$PWD/graphs"
done
```

Перенесите каталог графов на Mac и укажите его в `graphs`. Из корня FUM выполните команды. Лишний граф отклоняется ещё до создания комплекта. Прежний профиль воспроизводится без аргумента `--дополнения` и совпадает с исходным побайтно.

```bash
set -euo pipefail
d=Приложения/FUMA/Привязки/Foundation/Выпуск-Linux
b=Приложения/FUMA/Привязки/Библиотеки
gen=.fum-sdk/dispatch-build/debug/фум-привязки
work=.fum-sdk/foundation-linux-additions
"$gen" --сопоставить-foundation-linux "$b" "$graphs" | cmp "$d/Дополнения/сверка.json" -
"$gen" --дополнения-foundation-linux "$b" "$graphs" "$d/Дополнения/ключи.json" | cmp "$d/Дополнения/проба.swift" -
bash "$d/проверить.sh" --исходники "$gen" "$work" --дополнения "$graphs" > "$work.tar"
```

Распакуйте комплект в Ubuntu. Явно задайте компилятору отдельный `TMPDIR` с ASCII-путём. Сохраните диагностику до запуска обоих исполнителей.

```bash
set -euo pipefail
tar -xkf foundation-linux-additions.tar
bash проверить.sh --диагностика-дополнений "$swiftc" > диагностика-дополнений.txt
bash проверить.sh --исполнить "$swiftc"
bash гость.sh --весь-foundation
```

На Mac сверка отказов использует `Проба-дополнения.swift` из созданного комплекта и возвращённую диагностику. Перенесите два образа и `SHA256SUMS` в `.fum-sdk/linux/Foundation-Additions`, затем запустите оба бэкенда по [процедуре основного выпуска](../README.md#минимальный-гость-linux-737).

```bash
set -euo pipefail
"$gen" --отказы-регистраций-sdk "$work/Проба-дополнения.swift" Foundation < "$work/диагностика-дополнений.txt" |
  jq 'map_values(.[0])' | cmp "$d/Дополнения/отказы.json" -
b=Приложения/FUMA/Симуляторы
bash "$b/linux.sh" linux --7.3.7 --foundation-с-дополнениями
bash "$b/linux.sh" qemu --7.3.7 --foundation-с-дополнениями
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-04 06:57:23 MSK -->
<!-- content-sha256: sha256:4b4a85cd7622aca8118446b3f0f627d943efa2f857d390c62a05d6cf08b1d9c4 -->
<!-- FUM-MD-RECENCY:END -->
