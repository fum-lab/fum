# Арифметика Double на Linux ARM64

Выпуск подключает сложение, вычитание, умножение и деление `Double`. Общие сигнатуры Swift используются для генерации выражений, которые вызывает рантайм и включает транслятор. Каталог отмечает эти операции как чистые и без ввода-вывода.

Из корня FUM на Linux ARM64 со Swift 6.2.4 задайте `graph` как путь к `Swift.symbols.json`, `fum` как путь к рантайму, собранному штатной процедурой с этим выпуском, и `out` как новый каталог результата.

```bash
set -euo pipefail
release=Приложения/FUMA/Привязки/Swift/Double-Linux-ARM64
swift build --product фум-привязки
generator="$(swift build --show-bin-path)/фум-привязки"
"$generator" --точка-подключения подключитьDoubleLinux "$release/Карточка.md" "$graph" |
  cmp "$release/Double.swift" -
(cd "$release"; sha256sum --strict -c SHA256SUMS)
bash "$release/проверить.sh" "$(command -v swiftc)" "$fum" "$out"
```

Проверка покрывает четыре конечных результата с дробными и отрицательными значениями, а также единственность регистраций, тип результата и эффекты. Граничные случаи IEEE 754 требуют отдельной проверки.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-05 03:01:42 MSK -->
<!-- content-sha256: sha256:75993497f9a949b8aa9698a72b29b790b0f2017efe329abb6a7d8c286960fa20 -->
<!-- FUM-MD-RECENCY:END -->
