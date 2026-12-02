# Привязки visionOS 27.3

## Извлечение графов SDK

| Цель arm64 | Кандидаты | Основной граф | Только дополнительные графы | Пусто | Ошибка |
|---|---:|---:|---:|---:|---:|
| [Устройство](arm64-apple-xros27.3.json) | 1372 | 222 | 48 | 76 | 1026 |
| [Симулятор](arm64-apple-xros27.3-simulator.json) | 1355 | 212 | 46 | 71 | 1026 |

У каждой цели 1009 ошибок извлечения относятся к кандидатам с источником в usr/include/c++. Кандидат в реестре может не быть импортируемым модулем Swift. Для извлечения и проверки использован генератор из коммита `e5825cb66`.

## Воспроизведение

В Bash из корня FUM укажите в `tool` путь к собранному продукту `фум-привязки`. Для нового измерения выберите свободные каталоги результатов.

```sh
set -euo pipefail
for platform in xros xrsimulator; do
    sdk=$(xcrun --sdk "$platform" --show-sdk-path)
    target=arm64-apple-xros27.3
    if [[ $platform == xrsimulator ]]; then target+=-simulator; fi
    dir=.fum-sdk/$target
    mkdir -p "$dir"
    "$tool" --модули-sdk "$sdk" "$target" "$dir/полный" --все
    cmp "$dir/полный/реестр.json" "Приложения/FUMA/Привязки/visionOS/$target.json"
    "$tool" --проверить-специализации "$sdk" "$dir/полный" "$dir/spec" Приложения/FUMA/macOS/docs/специализации-Swift.json
    "$tool" --проверить-sdk "$sdk" "$dir/полный" "$dir/SIL"
done
```

## Результат парной генерации

| Цель | Модулей с операциями | Принято | Отклонено | Неизвестно | Файлов Swift |
|---|---:|---:|---:|---:|---:|
| [Устройство](../arm64-apple-xros27.3/охват.tsv) | 210 | 156 097 | 5679 | 0 | 667 |
| [Симулятор](../arm64-apple-xros27.3-simulator/охват.tsv) | 200 | 153 681 | 5572 | 0 | 639 |

На стадии SIL у каждой цели принято 12 921 из 17 877 специализаций Swift. Они включены в итог. Отклонённые ключи перечислены отдельно для [устройства](arm64-apple-xros27.3.tsv) и [симулятора](arm64-apple-xros27.3-simulator.tsv). Числа описывают ключи, представимые генератором. Декларации без графа или способа вызова в этот подсчёт не входят.

По 15 093 ключа относятся к Swift, 10 125 к UIKit и 2134 к CoreText. У Metal 3180 и 2369, у ARKit 634 и 635 соответственно. Сравнение полных привязок дало 153 591 общую операцию в частях 0–631. Дополнительно у устройства 2506 операций, у симулятора 90.

Для [парного выпуска](../Парный-выпуск.md) и проверки используйте генератор из коммита `d57bb1dd2`. Укажите его путь в `tool`.

```sh
set -euo pipefail
export LC_ALL=C
base=Приложения/FUMA/Привязки
a=arm64-apple-xros27.3
b=$a-simulator
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
"$tool" --выпустить-пару-sdk \
  .fum-sdk/$a/полный .fum-sdk/$a/SIL "$base/$a" .fum-sdk/$a/spec \
  .fum-sdk/$b/полный .fum-sdk/$b/SIL "$base/$b" .fum-sdk/$b/spec
bash "$base/проверить-UIKit.sh" xros "$tool" --полный
for t in "$a" "$b"; do
    d=.fum-sdk/$t
    (cd "$base/$t" && shasum -a256 -c SHA256SUMS)
    jq -r 'to_entries[]|select(.value."исход"."статус"=="проверено")|.key' \
        "$d"/{SIL,spec}/модуль-*.json | sort > "$d/ключи-всех-проб"
    awk -F'"' '/^        добавить(Ожидание|Изменение)?\(/{print $2}' \
        "$base/$t"/модуль-*.swift | sort | cmp "$d/ключи-всех-проб" -
    test -z "$(uniq -d "$d/ключи-всех-проб")"
    platform=xros
    if [[ $t == "$b" ]]; then platform=xrsimulator; fi
    sdk=$(xcrun --sdk "$platform" --show-sdk-path)
    xcrun --sdk "$platform" swiftc -typecheck -D FUMA_CTLINE -whole-module-optimization \
        -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
        -sdk "$sdk" -target "$t" -module-name ПроверкаFUMA -module-cache-path "$d/SIL/.cache" \
        "$src"/{КаталогAPI,ПотокНативныхВызовов,Библиотеки,ПривязкиCTLine}.swift \
        Приложения/FUMA/Симуляторы/main.swift "$base/$t"/*.swift
done
```

Контрольные суммы SHA-256 файлов SHA256SUMS

- Устройство — `5ba199cb1722c9f1c4ee38fbd29cc355f91fd3bc45d3dc4beabe3c241f0f71d5`
- Симулятор — `15b26de5a6935696629bd8eba6d0d35500ada650cfacd71e0431536e03458866`

Обе цели прошли совместную проверку типов с предупреждениями как ошибками. Все 1306 файлов Swift отмечены как сгенерированные. Полные наборы ключей совпали с принятыми без повторов. На симуляторе в 8 случаях UIKit/Swift и 10 случаях CTLine ответы рантайма и скомпилированного перевода совпали после исключения идентификатора процесса. Для устройства проверены сборка примеров и платформа Mach-O. На физическом Apple Vision Pro программы не запускались.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 21:51:49 MSK -->
<!-- content-sha256: sha256:3585cbcc992a266182e8d6ce4d4397a28946bb99525b3d125ed7a681fd30ff4f -->
<!-- FUM-MD-RECENCY:END -->
