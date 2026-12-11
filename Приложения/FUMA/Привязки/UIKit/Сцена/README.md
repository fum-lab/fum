# Поверхность сцены UIKit

Полотно принимает представление с текстом, изображением, кнопкой,
адресом элемента и редакцией. Геометрия взята из того же исходника,
что и в окне macOS. Касание в пределах кнопки и действие доступности
передают адрес и редакцию одному обработчику. Без присоединённого окна
и вне области кнопки вызова обработчика нет. Следующее представление
передаёт владелец модели. В тесте эту роль выполняет приёмник событий.

## Проверка на iOS Simulator

В терминале из корня FUM задайте `device` как UUID загруженного
симулятора iOS 27.3. Соберите и запустите отдельный пакет:

```bash
dir=Приложения/FUMA/Привязки/UIKit/Сцена
geometry=Приложения/FUMA/macOS/Sources/FUMTextWindow/ГеометрияКнопкиСцены.swift
scratch=$(mktemp -d)
app="$scratch/Fixture.app"
mkdir "$app"
cp "$dir/Проверка/Info.plist" "$app/Info.plist"
xcrun --sdk iphonesimulator swiftc -target arm64-apple-ios27.3-simulator \
  -sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" -swift-version 6 \
  -strict-concurrency=complete -warnings-as-errors "$geometry" \
  "$dir/ПолотноСцены.swift" "$dir/Проверка/Проверка.swift" -o "$app/Fixture"
id=local.fum.scene-uikit-fixture
xcrun simctl install "$device" "$app"
xcrun simctl launch "$device" "$id"
data=$(xcrun simctl get_app_container "$device" "$id" data)
cat "$data/Documents/result.json"
```

В симуляторе iPhone 18 Pro получено `["signal:7","signal:7"]`.
Первое событие подано вызовом маршрута касания с точкой внутри
кнопки, второе пришло через действие доступности UIKit. Касание
вне кнопки и вызов до присоединения окна отклонены. Исходники
поверхности также прошли проверку типов для visionOS Simulator.
Общий переход FUMA, пространственный ввод и сравнение кадров
между поверхностями остаются этапами подключения.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-11 07:47:12 MSK -->
<!-- content-sha256: sha256:67fd675f1229b8d589efddcda897fda218f4d77ab6db0591a6712ee48f42748a -->
<!-- FUM-MD-RECENCY:END -->
