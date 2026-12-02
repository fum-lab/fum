# Привязки tvOS 27.3

| Цель arm64 | Кандидаты SDK | Основной граф | Только дополнительные графы | Пусто | Ошибка |
|---|---:|---:|---:|---:|---:|
| [Устройство](arm64-apple-tvos27.3.json) | 1304 | 176 | 28 | 75 | 1025 |
| [Симулятор](arm64-apple-tvos27.3-simulator.json) | 1291 | 169 | 27 | 67 | 1028 |

У каждой цели 1009 ошибок извлечения относятся к кандидатам с источником в usr/include/c++. Кандидат в реестре может не быть импортируемым модулем Swift.

## Основной выпуск

Генератор из коммита `f3e469c5e` проверил операции на стадии Swift SIL для [парного выпуска](../Парный-выпуск.md). Каждый включает 12 921 из 17 877 проверенных специализаций Swift. Полные перечни пропусков сохранены для [устройства](arm64-apple-tvos27.3.tsv) и [симулятора](arm64-apple-tvos27.3-simulator.tsv).

| Цель | Модулей с операциями | Принято | Отклонено | Неизвестно | Файлов Swift |
|---|---:|---:|---:|---:|---:|
| [Устройство](../arm64-apple-tvos27.3/охват.tsv) | 164 | 136 564 | 5430 | 3 | 510 |
| [Симулятор](../arm64-apple-tvos27.3-simulator/охват.tsv) | 157 | 133 863 | 5417 | 3 | 494 |

В обоих каталогах по 15 093 операции Swift, 7742 UIKit, 2130 CoreText, 137 TVServices и 136 TVUIKit. В Metal 3180 и 2369 соответственно. Для 133 685 совпадающих привязок части 0–486 созданы один раз. Единица счёта — представимый генератором ключ. Эти результаты не устанавливают полный охват деклараций SDK.

## Воспроизведение

В Bash из корня FUM укажите в `tool` путь к продукту версии `f3e469c5e` `фум-привязки`. Для нового измерения выберите свободные каталоги результатов.

```sh
set -euo pipefail
for platform in appletvos appletvsimulator; do
    sdk=$(xcrun --sdk "$platform" --show-sdk-path)
    target=arm64-apple-tvos27.3
    if [[ $platform == appletvsimulator ]]; then target+=-simulator; fi
    dir=.fum-sdk/$target
    mkdir -p "$dir"
    "$tool" --модули-sdk "$sdk" "$target" "$dir/полный" --все
    cmp "$dir/полный/реестр.json" "Приложения/FUMA/Привязки/tvOS/$target.json"
    "$tool" --проверить-специализации "$sdk" "$dir/полный" "$dir/spec" Приложения/FUMA/macOS/docs/специализации-Swift.json
    "$tool" --проверить-sdk "$sdk" "$dir/полный" "$dir/SIL"
done
```

Для побайтного воспроизведения основных каталогов переназначьте `tool` на генератор версии `7c613d47f`. Он читает прежние отчёты, сохраняет принятые операции и уточняет импорт ColorSync. Общая точка входа хранится в каталоге симуляторов.

```sh
set -euo pipefail
export LC_ALL=C
base=Приложения/FUMA/Привязки
a=arm64-apple-tvos27.3
b=$a-simulator
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
"$tool" --выпустить-пару-sdk \
  .fum-sdk/$a/полный .fum-sdk/$a/SIL "$base/$a" .fum-sdk/$a/spec \
  .fum-sdk/$b/полный .fum-sdk/$b/SIL "$base/$b" .fum-sdk/$b/spec
bash "$base/проверить-UIKit.sh" tvos "$tool"
for t in "$a" "$b"; do
    d=.fum-sdk/$t
    (cd "$base/$t" && shasum -a256 -c SHA256SUMS)
    keys=$(jq -r 'to_entries[]|select(.value."исход"."статус"=="проверено")|.key' \
        "$d"/{SIL,spec}/модуль-*.json | sort)
    awk -F'"' '/^        добавить(Ожидание|Изменение)?\(/{print $2}' \
        "$base/$t"/модуль-*.swift | sort | cmp <(printf '%s\n' "$keys") -
    test -z "$(printf '%s\n' "$keys" | uniq -d)"
    platform=appletvos
    if [[ $t == "$b" ]]; then platform=appletvsimulator; fi
    sdk=$(xcrun --sdk "$platform" --show-sdk-path)
    xcrun --sdk "$platform" swiftc -typecheck -D FUMA_CTLINE -whole-module-optimization \
        -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -sdk "$sdk" -target "$t" -module-name ПроверкаFUMA -module-cache-path "$d/SIL/.cache" \
        "$src"/{КаталогAPI,ПотокНативныхВызовов,Библиотеки,ПривязкиCTLine}.swift \
        Приложения/FUMA/Симуляторы/main.swift "$base/$t"/*.swift
done
```

## Общий дополнительный выпуск

У секции разметки коллекции совпадает идентификатор Objective-C в AppKit и UIKit. Первая проверка функции TVUIKit.orthogonalLayoutSectionForMediaItems ошибочно требовала AppKit. В исправленном генераторе только для tvOS этот идентификатор связан с UIKit. Два оставшихся неизвестных ключа INDateComponentsRange из Intents требуют отсутствующий в SDK модуль EventKit.

[Общий комплект](../arm64-apple-tvos27.3-common/охват.tsv) включает 10 проверенных ключей. Девять совпадают с обоими основными выпусками, один добавлен. Итог без повторов — **136 565** ключей устройства и **133 864** симулятора. Комплект собирается отдельно. Для воспроизведения нужен исправленный генератор этого выпуска и свободный каталог назначения.

```sh
for platform in appletvos appletvsimulator; do
    sdk=$(xcrun --sdk "$platform" --show-sdk-path)
    d=.fum-sdk/arm64-apple-tvos27.3
    if [[ $platform == appletvsimulator ]]; then d+=-simulator; fi
    "$tool" --проверить-ключи "$sdk" "$d/полный" "$d/owners" \
        Приложения/FUMA/Привязки/tvOS/перепроверка.json TVServices TVUIKit UIKit
done
set -euC
base=Приложения/FUMA/Привязки
d=.fum-sdk/arm64-apple-tvos27.3
for f in "$d"/owners/{модуль-*.json,модуль-*.md,стадия.txt,карточки.json}; do
  cmp "$f" "$d-simulator/owners/${f##*/}"
done
out="$base/arm64-apple-tvos27.3-common"
"$tool" --собрать-sdk "$d/полный" "$d/owners" "$out" "$base/tvOS/перепроверка.json"
(cd "$out"; LC_ALL=C shasum -a256 *.swift охват.tsv > SHA256SUMS)
```

SHA-256 списков контрольных сумм

- Устройство — `953ff0bc64794215c83082bb1b13c546d3f4469c4ce10247907ff02367a29b50`
- Симулятор — `27e7a9cedbf598b9dc2235e94eedd6808c58f00bbfac495c18342b433910729a`
- Общий дополнительный комплект — `c8317ca39dde08b394bc899d31a2e2f22c35276ffb14f9508df39d671d384cbe`

## Что удалось исполнить

В Bash с генератором из коммита `7c613d47f` выполните

```sh
bash Приложения/FUMA/Привязки/проверить-UIKit.sh tvos "$tool" --полный
```

Скрипт проверяет контрольные суммы, сборку под обе цели и платформу полученных исполняемых файлов. На симуляторе Apple TV сверяются ответы рантайма и самостоятельного перевода на одинаковых данных. Прошли 37 запросов, включая ожидаемые отказы.

| Поток | Запросов | Что проверено |
|---|---:|---|
| [UIKit и Swift](../UIKit/проверка.jsonl) | 8 | Поля структуры, минимум, ошибочные ссылки |
| [CoreText](../ctline/проверка.jsonl) | 10 | Позиции в строке |
| [TVServices, TVUIKit и UIKit](проверка.jsonl) | 13 | Свойства элементов верхней полки и создание секции разметки |
| [ColorSync](../ColorSync/проверка.jsonl) | 6 | Display P3, создание настроек и порядок ошибок двух перегрузок |

При первой совместной проверке типов возник конфликт имени ColorSyncProfile с CoreGraphics. Перестановка частей его не устранила. В части 60 явно импортирован класс из ColorSync. Такой же импорт получает самостоятельная программа для любой из 46 затронутых сигнатур. Оба полных каталога прошли совместную проверку типов с общей точкой входа, без диагностик. Исполнение на физическом Apple TV и проверка каждого API в рантайме остаются открытыми.

У двух вызовов `adding` первая проверка ожидала ошибку отсутствующей ссылки. Оба исполнителя раньше потребовали ключ сохранения. Сохранили исходные запросы и добавили два с ключом. Сверка обнаружила устаревший перевод после изменения потока. Новый [исходник Swift](../ColorSync/перевод.swift) получен командой `--перевести-вызовы-в-swift` на симуляторе. Проверка подтверждает порядок валидации, но не успешное добавление кривой к реальному профилю.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 21:51:49 MSK -->
<!-- content-sha256: sha256:702922c783118f1d81732f67bd6725d5fe09ea722da84bf48b17bf5db9616c4d -->
<!-- FUM-MD-RECENCY:END -->
