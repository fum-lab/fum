# Поверхность сцены UIKit

Полотно принимает представление с текстом, изображением, кнопкой,
адресом элемента и редакцией. Геометрия взята из того же исходника,
что и в окне macOS. Касание в пределах кнопки и действие доступности
передают адрес и редакцию одному обработчику. Без присоединённого окна
и вне области кнопки вызова обработчика нет. Следующее представление публикует сеанс UIKit после вычисления
графа перехода FUMA. Сеанс передаёт тот же формат входа и вызывает
тот же оператор, что редактор macOS.

## Проверка на iOS Simulator

В терминале из корня FUM задайте `device` как UUID загруженного
симулятора iOS 27.3. Соберите и запустите отдельный пакет:

```bash
dir=Приложения/FUMA/Привязки/UIKit/Сцена
shared=Приложения/FUMA/macOS/Sources/FUMTextWindow
runtime=Прототипы/память-структурирующих-операторов
scratch=$(mktemp -d)
app="$scratch/Fixture.app"
mkdir "$app"
sdk=$(xcrun --sdk iphonesimulator --show-sdk-path)
target=arm64-apple-ios27.3-simulator
swift build --package-path "$runtime" --scratch-path "$scratch/build" \
  --triple "$target" --sdk "$sdk" --target FUMStructuringOperatorMemory
bin=$(swift build --package-path "$runtime" --scratch-path "$scratch/build" \
  --triple "$target" --sdk "$sdk" --show-bin-path)
cp "$dir/Проверка/Info.plist" "$app/Info.plist"
cp fuma/packages/переход-сцены/определение.json "$app/переход-сцены.json"
cp -R "$bin/FUMStructuringOperatorMemory_FUMStructuringOperatorMemory.bundle" "$app/"
xcrun --sdk iphonesimulator swiftc -target "$target" -sdk "$sdk" \
  -swift-version 6 -strict-concurrency=complete -warnings-as-errors -I "$bin" \
  "$shared/ГеометрияКнопкиСцены.swift" "$shared/ПереходКнопкиСцены.swift" \
  "$dir/ПолотноСцены.swift" "$dir/СеансСцены.swift" "$dir/Проверка/Проверка.swift" \
  "$bin/FUMStructuringOperatorMemory.o" "$bin/МодельГлифа.o" -o "$app/Fixture"
id=local.fum.scene-uikit-fixture
xcrun simctl install "$device" "$app"
xcrun simctl launch "$device" "$id"
data=$(xcrun simctl get_app_container "$device" "$id" data)
cat "$data/Documents/result.json"
```

В симуляторе iPhone 18 Pro получено `{"редакция":2}`. Касание
внутри области кнопки изменило редакцию 0 → 1. Действие доступности
UIKit изменило редакцию 1 → 2. Старая редакция, точка вне кнопки и
вызов до присоединения окна отклонены. Сценарий вызывает обработчик
касания с заданной координатой и исследует объект доступности внутри
приложения. Пространственный ввод и сравнение кадров
между поверхностями остаются этапами подключения.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-11 07:49:30 MSK -->
<!-- content-sha256: sha256:5828b35b9d4f2457d93ad3503765a3802669c27e1a64770aea6026e08ae4ca9a -->
<!-- FUM-MD-RECENCY:END -->
