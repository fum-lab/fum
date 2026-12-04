# URLComponents на Linux ARM64

Выпуск содержит 20 привязок FoundationEssentials. Он охватывает разбор URL из строки, сравнение, чтение компонентов, построение значения URL и получение строки с процентным кодированием. Все входы и результаты проходят через рантайм и программу из его Swift-трансляции. Вызовы обрабатывают значения URL и не обращаются к сети.

В 24 случаях проверяются пустые компоненты, чтение порта, различие кодированной и декодированной форм, сравнение, а также отказ и кодирование пробела при явно заданном режиме разбора. Успешный разбор сохраняет `URLComponents?`. Входы чтения из такой ячейки используют явную ссылку `@!имя`. Каталог проверяется для всех 20 ключей.

В Ubuntu ARM64 со Swift 6.2.4 задайте `graph` как путь к извлечённому `FoundationEssentials.symbols.json`, `fum` как путь к штатному рантайму с этим выпуском и `out` как новый каталог результата. Из корня FUM выполните:

```bash
set -euo pipefail
release=Приложения/FUMA/Привязки/Foundation/URLComponents-Linux-ARM64
swift build --product фум-привязки
generator="$(swift build --show-bin-path)/фум-привязки"
"$generator" --точка-подключения подключитьURLComponentsLinux "$release/Карточка.md" "$graph" |
  cmp "$release/URLComponents.swift" -
(cd "$release"; sha256sum --strict -c SHA256SUMS)
bash "$release/проверить.sh" "$(command -v swiftc)" "$fum" "$out"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 02:30:13 MSK -->
<!-- content-sha256: sha256:784219deaace8831e06ed4c881dcd84583c0968e7f4e982c24b411abcf2bf402 -->
<!-- FUM-MD-RECENCY:END -->
