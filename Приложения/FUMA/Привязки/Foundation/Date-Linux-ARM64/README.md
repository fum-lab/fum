# Date на Linux ARM64

Выпуск содержит 18 привязок FoundationEssentials. Он охватывает создание даты из явных входов, преобразование между эпохами, смещения, разности и шесть сравнений. Для всех этих операций каталог сообщает чистоту и отсутствие ввода-вывода. Операции, читающие текущее время, остаются за пределами выпуска.

Штатная сборка Linux ARM64 сверяет SHA-256 исходника и примеров. Проверка повторно использует девять эталонов общего набора Foundation и добавляет 25 случаев. Оба исполнителя должны совпасть с ожиданиями на дробных и отрицательных интервалах, равных датах и обоих направлениях порядка. Каталог проверяется для всех 18 ключей. Действующий `Foundation.Date.init()` служит контрпримером с чтением часов.

В Ubuntu ARM64 со Swift 6.2.4 задайте `graph` как путь к извлечённому `FoundationEssentials.symbols.json`, `fum` как путь к штатному рантайму с этим выпуском и `out` как новый каталог результата. Из корня FUM выполните:

```bash
set -euo pipefail
release=Приложения/FUMA/Привязки/Foundation/Date-Linux-ARM64
swift build --product фум-привязки
generator="$(swift build --show-bin-path)/фум-привязки"
"$generator" --точка-подключения подключитьDateLinux "$release/Карточка.md" "$graph" |
  cmp "$release/Date.swift" -
(cd "$release"; sha256sum --strict -c SHA256SUMS)
bash "$release/проверить.sh" "$(command -v swiftc)" "$fum" "$out"
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 02:26:29 MSK -->
<!-- content-sha256: sha256:4bfc4bb27887e2ce2ea8e0d6a036e0f3e19e219d92be27fdcfd75bf6ac631dc8 -->
<!-- FUM-MD-RECENCY:END -->
