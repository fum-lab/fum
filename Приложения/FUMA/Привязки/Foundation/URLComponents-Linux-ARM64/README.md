# URLComponents на Linux ARM64

Выпуск содержит 28 привязок FoundationEssentials. Он охватывает разбор URL из строки, сравнение, чтение компонентов, построение значения URL и получение строки с процентным кодированием. Все входы и результаты проходят через рантайм и программу из его Swift-трансляции. Вызовы обрабатывают значения URL и не обращаются к сети.

В первых 24 случаях проверяются пустые компоненты, чтение порта, различие кодированной и декодированной форм, сравнение, а также отказ и кодирование пробела при явно заданном режиме разбора. Успешный разбор сохраняет `URLComponents?`. Входы чтения из такой ячейки используют явную ссылку `@!имя`. Каталог проверяется для всех 28 ключей.

Ещё 22 случая проверяют изменение восьми декодированных полей на сохранённом значении. Схема должна начинаться с латинской буквы и содержать только латинские буквы, цифры, плюс, дефис или точку. Неверный ввод даёт `EINVAL`. Отрицательный порт даёт `ERANGE`. Оба отказа сохраняют прежнее значение. Допускаются `null` в необязательных полях и относительный путь в компоненте, который может привести к отсутствию итогового URL. [Исходник Foundation для Swift 6.2.4](https://raw.githubusercontent.com/swiftlang/swift-foundation/swift-6.2.4-RELEASE/Sources/FoundationEssentials/URL/URLComponents.swift)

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
<!-- last-content-edit: 2026-12-05 02:37:26 MSK -->
<!-- content-sha256: sha256:16571ca57111955f1d5d6535e00ae2e474fc630af8f457b129164db8fb3e3354 -->
<!-- FUM-MD-RECENCY:END -->
