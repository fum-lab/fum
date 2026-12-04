# Data на Linux ARM64

Штатная сборка ARM64 подключает пять ключей `FoundationEssentials.Data` из фактического графа Swift 6.2.4. Это пустой инициализатор, размер, признак пустоты и две границы индексации. Для каждого ключа правило эффектов совпадает с точным типом и выражением регистрации. Операции читают байтовое значение или создают пустое значение. Правило не включает автоматический пересчёт.

Из корня FUM на Linux с готовым графом `FoundationEssentials.symbols.json` выполните:

```bash
release=Приложения/FUMA/Привязки/Foundation/Data-Linux-ARM64
generator="$(swift build --show-bin-path)/фум-привязки"
"$generator" --точка-подключения подключитьDataLinux "$release/Карточка.md" "$graph" |
  cmp "$release/Data.swift" -
(cd "$release"; sha256sum --strict -c SHA256SUMS)
bash "$release/проверить.sh" "$(command -v swiftc)" "$runtime" "$out"
```

Каталог `runtime` содержит исходники из команды сборки `гость.sh`, включая подготовленный `ПереносимыеТипы.swift`. Сценарий сам подключает файл этого выпуска. Для сравнения используются сохранённый пустой буфер и трёхбайтовый вход из байтов 0, 255 и 128. Рантайм и скомпилированный Swift на Ubuntu ARM64 дали по девять ожидаемых ответов.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 01:36:43 MSK -->
<!-- content-sha256: sha256:08fcedad4095a8e222cfc5dd633e0e3c4759bd8e452be94fe554518d020bb4b7 -->
<!-- FUM-MD-RECENCY:END -->
