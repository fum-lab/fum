# Общий выпуск Swift на Linux ARM64

В Ubuntu ARM64 со Swift 6.2.4 проверены все 15 093 регистрации общей библиотеки Swift. Первый проход типизации указал 55 ключей. Компилятор отверг 40 вызовов `isTriviallyIdentical`. Остальные диагностики относятся к отсутствующим членам, внутренним инициализаторам, недоступному имени типа и ограничениям `Sendable`. [Список отказов](../Swift/отказы-выпуска-linux.json) получен из строк диагностик LLVM по проверенному исходнику.

Генератор восстановил полный профиль из общих регистраций. Все **15 038 доступных ключей** прошли совместную типизацию и совпали по именам с каталогом работающего FUMA в Ubuntu. Для 55 недоступных ключей перевод сохраняет явный отказ. Эти ключи отсутствуют в каталоге доступных вызовов.

Короткий [поток перегрузок](../Swift/Overloads/README.md#linux-arm64) дал 39 ожидаемых ответов у каждого исполнителя в Ubuntu. Оба бинарника также прошли этот поток на ядре 7.3.7 через Virtualization.framework и QEMU. Проверена и прежняя сборка из 24 ключей на том же входе. Статический компоновщик выдал предупреждения о функциях загрузки и временных файлах glibc. В проверенных вызовах эти пути не использовались.

Сверка выпуска macOS после изменения генератора прошла. Оба перевода совпали побайтно с сохранёнными исходниками, на Mac получены все 39 ожидаемых ответов, а компиляция до SIL прошла на пяти целях Apple.

## Сборочная среда для sdk-linux-01

При возобновлении карточки `sdk-linux-01` запущена существующая машина Lima `fuma-kernel` с Virtualization.framework. Проверены Ubuntu 24.04.4 LTS, архитектура aarch64, ядро сборочной машины `6.8.0-151-generic`, glibc 2.39 и Swift 6.2.4 с целью `aarch64-unknown-linux-gnu`. Проверки целевого ядра 7.3.7 в начале отчёта относятся к отдельному загрузочному образу.

Повторите в запущенной сборочной машине:

```bash
limactl shell fuma-kernel bash -lc '
  set -eu
  uname -smr
  grep "^PRETTY_NAME=" /etc/os-release
  getconf GNU_LIBC_VERSION
  "$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swiftc" --version
'
```

## Сверка графов

По публичным графам Swift, `_Concurrency` и `_StringProcessing` получено 15 337 уникальных идентификаторов. Из 4345 ключей прежней сверки методов Apple для 4302 найден хотя бы один точный идентификатор кандидата. Из 916 идентификаторов, выбранных компилятором Apple, в графах Linux присутствуют 725. Фактические ссылки компилятора получены в [следующей сверке SIL](2026-12-04-перегрузки-SIL-Linux.md).

Для `Swift.Int128.isMultiple(Int128,Int128)` точного совпадения с идентификатором из графа Apple нет. Общая регистрация прошла типизацию. При исполнении в Ubuntu рантайм и скомпилированный Swift подтвердили `42 → true` и `43 → false` при делителе 7.

### Извлечь графы

В Ubuntu ARM64 со Swift 6.2.4 используйте отдельные рабочие каталоги для графов и кэша компилятора. После извлечения перенесите каталоги `Swift` и `расширения-Swift` на Mac.

```bash
set -euo pipefail
swift="$HOME/swift-6.2.4-RELEASE-ubuntu24.04-aarch64/usr/bin/swift-symbolgraph-extract"
work=/dev/shm/графы-swift
mkdir "$work"
mkdir "$work/cache" "$work/Swift" "$work/расширения-Swift"
args=(-target aarch64-unknown-linux-gnu -minimum-access-level public -module-cache-path "$work/cache")
"$swift" "${args[@]}" -module-name Swift -output-dir "$work/Swift"
for module in _Concurrency _StringProcessing; do
  "$swift" "${args[@]}" -module-name "$module" -output-dir "$work/расширения-Swift"
done
for group in Swift расширения-Swift; do
  (cd "$work/$group"; LC_ALL=C sha256sum -- *.symbols.json > SHA256SUMS)
done
```

В проверке использованы следующие суммы.

| Граф | SHA-256 |
| --- | --- |
| Swift.symbols.json | `5a7bd4180deb75cf064245724413e22eabd2078d0b37a39ad10887d1bdf17a9f` |
| _Concurrency.symbols.json | `9244345cc4485c695a63c6cf9c3f5ecd3407decd24e7da659532df536ef93ec1` |
| _StringProcessing.symbols.json | `e6e4d113a809f0e67f86b4bd9c6af04ac2439d96933fecb15e7fc637aacec7ae` |
| _StringProcessing@Swift.symbols.json | `3ff6cf2d7deb50ede40ca897e2dfccb1f7e1f86ea1c5cf1c7cc2a2362913f2f0` |

### Сопоставить идентификаторы

Из корня FUM на Mac задайте `graphs` путём к двум перенесённым каталогам. Сценарий принимает только графы Linux ARM64. Проверка с входным графом Apple завершилась с кодом 5.

```bash
set -euo pipefail
d=Приложения/FUMA/Привязки/Swift
for group in Swift расширения-Swift; do
  (cd "$graphs/$group"; shasum -a 256 -c SHA256SUMS)
done
jq -es --slurpfile plan "$d/Overloads/сопоставление.json" \
  --slurpfile proof "$d/Overloads/выбор.json" \
  --slurpfile rejected "$d/отказы-выпуска-linux.json" \
  -f "$d/сверить-графы-linux.jq" \
  "$graphs/Swift/Swift.symbols.json" "$graphs/расширения-Swift/"*.symbols.json
```

## Воспроизвести выпуск

Проверенный исходник общего выпуска [Swift](../Библиотеки/Swift/бdf2c91c138d9cdb74aa30983.swift) имеет SHA-256 `ec5ae6bca2071d3e4cac5b68b38d14ea9fe3ad0c24ee63dce204d049c0ad924d`. Генератор читает список частей из манифеста библиотек.

Для повторной проверки списка отказов передайте в Ubuntu этот файл под именем `Проба.swift`, текущие файлы `КаталогAPI.swift`, `ПотокНативныхВызовов.swift` и файлы симулятора `ПривязкиAPI.swift`, `main.swift`, `Минимум.swift`. Задайте `swiftc` путём к компилятору Swift 6.2.4. Из каталога этих файлов выполните типизацию. Для указанного исходника ожидается код 1.

```bash
"$swiftc" -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -typecheck -whole-module-optimization -diagnostic-style llvm -no-color-diagnostics \
  -module-name fum Проба.swift КаталогAPI.swift ПотокНативныхВызовов.swift \
  ПривязкиAPI.swift main.swift Минимум.swift 2>диагностика.txt
```

Верните точные `Проба.swift` и `диагностика.txt` на Mac. Следующая команда сравнивает первые диагностики по ключам с файлом выпуска. Переменная `gen` задаёт путь к собранному генератору, `probe` — каталог возвращённых файлов.

```bash
set -euo pipefail
d=Приложения/FUMA/Привязки/Swift
"$gen" --отказы-регистраций-sdk "$probe/Проба.swift" Swift < "$probe/диагностика.txt" |
  jq 'map_values(.[0])' | cmp "$d/отказы-выпуска-linux.json" -
```

Для сборки и запуска используйте [процедуру проверки перегрузок](../Swift/Overloads/README.md#повторить-linux-проверку). При передаче исходников добавьте флаг `--весь-swift` после `--исходники-перегрузок-linux`. Для передачи образов на Mac задайте `out=.fum-sdk/linux/Overloads-FullSwift`. При запуске через `linux.sh` замените последний аргумент `--перегрузки` на `--весь-swift`. Так оба профиля сохраняют свои образы.

Команда сборки повторно проверяет типы и сравнивает имена всех активных регистраций с именами, которые выдал рантайм. Компилятор получает один общий исходник регистраций, а недоступные выражения заменяются на явные отказы. Прогон перегрузок использует фактический перевод собранного FUMA.

| Образ полного профиля | SHA-256 |
| --- | --- |
| fum.cpio.gz | `659302af6b57e31f18e051936075695153036224b55cdb1d87581a5f2fa0d334` |
| перевод.cpio.gz | `71ae596543cac090cb1ea19f4e2bf632ab9f7cca5220d5bed662fa1b04ec77a0` |

## Граф Glibc для ARM64

Swift 6.2.4 в гостевой Ubuntu 24.04.4 извлекает граф модуля Glibc без системных функций из `unistd.h`. Для этого заголовка используйте Clang из той же поставки Swift и передайте его граф общему генератору.

1. В гостевой Linux выполните `bash Приложения/FUMA/Симуляторы/граф-glibc.sh /абсолютный/путь/к/swiftc / каталог-графа`. Каталог графа создаётся командой и содержит `Glibc.symbols.json` и `SHA256SUMS`.
2. Выполните `фум-привязки --охват каталог-графа/Glibc.symbols.json` на хосте с собранным генератором. Отчёт выдаёт по одному объекту JSON на строку.

Фактический граф содержит 130 символов. Среди них генератор распознал `getpid`, `getppid` и `getpagesize` с результатом `Int32`, а `getuid`, `geteuid`, `getgid` и `getegid` с результатом `UInt32`. Все семь выражений выполнились в гостевом Swift с указанными типами. Сопоставление псевдонимов ограничено модулем Glibc, целевой платформой ARM64 GNU/Linux и точными идентификаторами типов Clang.

Проверен путь от заголовка до кандидатов генератора. Следующий этап связывает эти сигнатуры с регистрациями FUMA и сравнивает исполнение через рантайм и трансляцию в Swift.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 00:37:13 MSK -->
<!-- content-sha256: sha256:f6127754d5b74f6fe2c7b1f7414c6b9037db763f1d37cb6c98d5da8c522edf25 -->
<!-- FUM-MD-RECENCY:END -->
