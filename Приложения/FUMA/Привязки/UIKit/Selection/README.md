# Выделение текста в UITextView

[Заменить выделение в самом поле, отменить и повторить правку](../../AppKit/Editor/README.md).

Один [исходник привязок](привязки.swift) обслуживает iOS, tvOS и visionOS начиная с версии 26. Вызовы исполняются на главном акторе. При переводе в Swift используются те же выражения. За переход между графемами и UTF‑16 отвечает [общая реализация Foundation](../../AppKit/Selection/README.md).

## От поиска к замене

[Поток FUMA](проверка.jsonl) создаёт UITextView с TextKit 2, записывает `Xё👩‍💻!` и ищет `ё👩‍💻` через LEAP. Команда `FUMA.Text.select(UITextView,TextRange)` сверяет документ побайтно и выделяет две графемы. UIKit возвращает начало 1 и длину 7 в единицах UTF‑16. Команда `FUMA.Text.selection(UITextView)` восстанавливает границы `1..<3`. После замены получается `X🙂!`.

Для нескольких выделений считайте массив через `UIKit.UITextView.selectedRanges(UITextView)`. Обратный вызов FUMA для одного выделения принимает ровно один диапазон. Перед записью массива проверяются границы **каждого** элемента. Неверный диапазон и устаревший результат поиска оставляют выделение без изменений. Свойство `text` при отсутствии значения читается как пустая строка.

В первом испытании на iOS TextKit 1 объединил `[[0,1],[3,1]]` в `[[0,4]]`. При включённом TextKit 2 сохранились оба фрагмента. Теперь перед множественным выделением проверяется наличие `textLayoutManager`. Если его нет, операция возвращает EINVAL. Последние пять запросов проверяют сохранность прежнего одиночного выделения в TextKit 1.

## Воспроизведение

Нужны Xcode с SDK и симуляторами 27.3, jq и [графы UIKit](../../UIKit.md). Выполняйте из корня FUM в Bash. Команды сравнивают вывод генератора с полным выпуском. Для нового выпуска сохраните вывод `--выделение-uikit` в `привязки.swift`, а вывод `проверить.sh ios --перевод-выделения` на запущенном симуляторе в [перевод.swift](перевод.swift). Ожидания задаются отдельно.

```bash
swift build --scratch-path .fum-sdk/dispatch-build --product фум-привязки
set -e -o pipefail
ui=Приложения/FUMA/Привязки/UIKit/Selection
src=Приложения/FUMA/macOS/Sources/ИсполнениеОператора
b=Приложения/FUMA/Симуляторы
for pair in ios:iphoneos tvos:appletvos xros:xros; do
  os=${pair%:*}; sdk=${pair#*:}
  for suffix in "" -simulator; do
    graph=".fum-sdk/arm64-apple-${os}27.3$suffix/graphs/UIKit/UIKit.symbols.json"
    .fum-sdk/dispatch-build/debug/фум-привязки --выделение-uikit "$graph" | cmp "$ui/привязки.swift" -
  done
  flags=(-sdk "$(xcrun --sdk "$sdk" --show-sdk-path)" -target "arm64-apple-${os}26.0" -module-cache-path "$PWD/.fum-sdk/sim-$os/cache" -swift-version 6 -strict-concurrency=complete -warnings-as-errors -whole-module-optimization -emit-sil -o /dev/null)
  xcrun swiftc "${flags[@]}" -D FUMA_UIKIT_SELECTION -D FUMA_SELECTION -D FUMA_TUPLES "$ui/привязки.swift" "$src"/{КаталогAPI,КортежиSwift,ДиапазоныТекста,ВыделениеТекста,ПотокНативныхВызовов}.swift "$b"/{ПривязкиAPI,Минимум,main}.swift
  xcrun swiftc "${flags[@]}" "$ui/перевод.swift"
  echo "$os OK"
done
```

Проверка исполнения использует первый доступный симулятор каждой платформы. Начните с выключенных устройств. Сценарий сверяет исходник перевода побайтно, собирает его и сравнивает оба потока с [ожиданиями](ожидание.jsonl), исключив только идентификатор процесса. На watchOS выполняются переносимые проверки без UITextView.

```bash
set -e -o pipefail
for pair in ios:iOS tvos:tvOS visionos:xrOS watchos:watchOS; do
  id=$(xcrun simctl list devices available -j | jq -er --arg r "com.apple.CoreSimulator.SimRuntime.${pair#*:}-27-3" '.devices[$r][0] | select(.state=="Shutdown") | .udid')
  xcrun simctl boot "$id"
  trap 'xcrun simctl shutdown "$id"' EXIT
  xcrun simctl bootstatus "$id" >/dev/null
  bash Приложения/FUMA/Симуляторы/проверить.sh "${pair%:*}" | grep ' OK'
  xcrun simctl shutdown "$id"
  trap - EXIT
done
```

## Результат

До реализации тест не нашёл функцию генерации. После исправления прошли 65 выбранных тестов генератора. Все шесть графов SDK 27.3 дали побайтно одинаковый выпуск. На каждом из трёх симуляторов рантайм и самостоятельная программа дали 30 ожидаемых ответов, включая шесть отказов. Прежние 788 запросов прошли на всех четырёх симуляторах.

Для физических устройств оба варианта скомпилированы до SIL с минимальной версией ОС 26.0. Исполнение на устройствах и отображение выделения на экране не проверялись. Проверки используют настоящее представление без окна. Разрешения MCP не изменены.


<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-03 03:39:48 MSK -->
<!-- content-sha256: sha256:1c4f98ef14c32ed3ea1f5141ed2b685d67edf693fecb08b4665230d812f96a74 -->
<!-- FUM-MD-RECENCY:END -->
