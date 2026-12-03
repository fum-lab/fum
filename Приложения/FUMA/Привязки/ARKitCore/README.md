# ARKitCore для iOS 27.3 на arm64

[Дополнение](arm64-apple-ios27.3/) содержит все 580 принятых регистраций ARKitCore из отчёта Swift SIL. Из 800 записей графов предварительный отбор исключил 49 устаревших и три недоступных. Остальные 748 записей включают типы и другие объявления, из которых не всегда получается вызов. Все 43 проверенные регистрации потребителя ARKit совпали с общей библиотекой и в дополнение не входят.

Рантайм FUMA с этим каталогом скомпонован для физического устройства. Проверены цель Mach-O и зависимость от публичного ARKit. Исполнение на устройстве, доступ к камере и работа отслеживания здесь не проверялись. Дополнение образует самостоятельный каталог операций. Для включения в общий выпуск требуется повторное объединение. Два исходника с точкой заполнения одного каталога одновременно не подключайте.

## Воспроизведение

В Bash из корня FUM с выбранным Xcode выполните следующие команды. Для графов и отчёта нужны свободные пути. Если есть прежний реестр этой цели, укажите его в `OLD`. При первом запуске можно создать исходный реестр без извлечения. В этом случае план отметит первое наблюдение обоих модулей.

```bash
set -euo pipefail
swift build --scratch-path .fum-sdk/dispatch-build --jobs 3 --product фум-привязки
tool=.fum-sdk/dispatch-build/debug/фум-привязки
b=Приложения/FUMA/Привязки
s=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
target=arm64-apple-ios27.3
sdk=$(xcrun --sdk iphoneos --show-sdk-path)
dir=".fum-sdk/$target/графы-ARKitCore"
sil=".fum-sdk/$target/проверка-ARKitCore"
release="$b/ARKitCore/$target"
if [[ -z ${OLD:-} ]]; then
  OLD=".fum-sdk/$target/начало-ARKitCore"
  [[ ! -e "$OLD" ]]
  "$tool" --модули-sdk "$sdk" "$target" "$OLD"
fi
"$tool" --пересобрать-модули-sdk "$sdk" "$target" "$OLD" "$dir" "$b/Библиотеки" "$sil" ARKitCore
"$tool" --выпустить-модуль-sdk "$dir" "$sil" ARKitCore
(cd "$release" && shasum -a 256 -c SHA256SUMS)
expected=$(jq -r 'to_entries[] | select(.value."исход"."статус" == "проверено" and (.key | startswith("ARKitCore."))) | .key' "$sil"/модуль-*.json | LC_ALL=C sort)
actual=$(awk -F'"' '/^        добавить(Изменение|Ожидание)?\("/{print $2}' "$release"/модуль-*.swift | LC_ALL=C sort)
[[ -n "$expected" && "$expected" == "$actual" ]]
printf '%s\n' "$actual" | wc -l
```

Команда выпуска принимает графы, один соответствующий отчёт SIL и имя модуля. Она восстанавливает карточки, выбирает все принятые ключи этого модуля, сверяет число с таблицей и сохраняет исходники и суммы в каталоге модуля по цели. При повторе имеющийся выпуск сверяется побайтно. Для отчёта по выборке результат ограничен этой выборкой.

## Компоновка

Продолжите в той же оболочке. Используйте отдельный кэш по физическому пути. При первом опыте компилятор увидел один модуль кэша по двум разным путям и завершился по сигналу 11. После смены кэша обнаружилась ошибка компоновки без ARKit. В SDK этой цели ARKit повторно экспортирует ARKitCore. Укажите публичный фреймворк явно. Предупреждение компоновщика также останавливает сборку.

```bash
bin=".fum-sdk/$target/ARKitCore-FUMA"
[[ ! -e "$bin" ]]
xcrun --sdk iphoneos swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -whole-module-optimization -sdk "$sdk" -target "$target" -module-cache-path "$(pwd -P)/.fum-sdk/$target/ARKitCore-cache" \
  "$s"/{КаталогAPI,ПотокНативныхВызовов}.swift Приложения/FUMA/Симуляторы/main.swift \
  "$release"/*.swift -framework ARKit -Xlinker -fatal_warnings -o "$bin"
xcrun vtool -show-build "$bin"
xcrun otool -L "$bin" | grep ARKit
```

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 13:38:18 MSK -->
<!-- content-sha256: sha256:8ad9edcfbfc57bc36476ee2239907837e53546ff97dca0f9a1065b9f85495f68 -->
<!-- FUM-MD-RECENCY:END -->
