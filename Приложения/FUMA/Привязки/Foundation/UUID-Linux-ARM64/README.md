# UUID на Linux ARM64

Выпуск содержит восемь привязок FoundationEssentials. Он разбирает UUID из строки, возвращает каноническую строку и выполняет шесть сравнений. Для всех восьми операций каталог сообщает чистоту и отсутствие ввода-вывода. Разбор некорректной строки возвращает `null`. Конструктор случайного UUID отсутствует в этом выпуске.

Штатная сборка Linux ARM64 сверяет SHA-256 исходника и примеров, подключает выпуск и проверяет рантайм и программу из его фактической трансляции. В 22 запросах проверяются регистр шестнадцатеричных цифр, неверный формат и три отношения порядка для каждой операции сравнения. Проверка каталога сверяет эффекты всех восьми ключей.

В Ubuntu ARM64 со Swift 6.2.4 задайте `graph` как путь к извлечённому `FoundationEssentials.symbols.json`, `fum` как путь к штатному рантайму с подключённым выпуском и `out` как новый каталог результата. Из корня FUM выполните:

```bash
set -euo pipefail
release=Приложения/FUMA/Привязки/Foundation/UUID-Linux-ARM64
swift build --product фум-привязки
generator="$(swift build --show-bin-path)/фум-привязки"
"$generator" --точка-подключения подключитьUUIDLinux "$release/Карточка.md" "$graph" |
  cmp "$release/UUID.swift" -
(cd "$release"; sha256sum --strict -c SHA256SUMS)
bash "$release/проверить.sh" "$(command -v swiftc)" "$fum" "$out"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 02:19:57 MSK -->
<!-- content-sha256: sha256:7360a8ec29348fe586c787b0b851ccb1e9783714ff282d2dbe4a8bfcea7af942 -->
<!-- FUM-MD-RECENCY:END -->
