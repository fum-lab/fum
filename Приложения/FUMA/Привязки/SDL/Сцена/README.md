# Поверхность сцены SDL

Адаптер передаёт событие левой кнопки из очереди SDL в тот же граф
перехода FUMA, что AppKit и UIKit. SDL переводит координаты окна
в координаты рендерера. Область попадания и прямоугольник кнопки
используют общую геометрию. Адаптер принимает текстуру изображения
и раздельно вызывает рисование и предъявление. Текст в этом
профиле рисуется диагностическим ASCII-шрифтом SDL.

## Проверка на macOS

Используйте установленный SDL 3.4 и каталог `bin` сборки
`fum-text-window`, полученный командой `swift build --show-bin-path`
с тем же путём сборки. Из корня FUM выполните:

```bash
dir=Приложения/FUMA/Привязки/SDL/Сцена
shared=Приложения/FUMA/macOS/Sources/FUMTextWindow
sdl=$(brew --prefix sdl3)
scratch=$(mktemp -d)
swiftc -swift-version 6 -strict-concurrency=complete -warnings-as-errors \
  -I "$bin" -I "$dir/CSDL3" -Xcc -I"$sdl/include" -L "$sdl/lib" \
  "$shared/ГеометрияКнопкиСцены.swift" "$shared/ПереходКнопкиСцены.swift" \
  "$dir/ПолотноСцены.swift" "$dir/Проверка.swift" \
  "$bin/FUMStructuringOperatorMemory.o" "$bin/МодельГлифа.o" -o "$scratch/проверить"
SDL_VIDEODRIVER=dummy "$scratch/проверить" fuma/packages/переход-сцены/определение.json
```

Прогон с программным рендерером SDL занял 0,67 с. Из трёх событий
принято одно, редакция изменилась 0 → 1. Проверка прочитала пиксель
кнопки до и после события и подтвердила неизменный пиксель фона.
Проверены очередь и программная отрисовка на macOS. Запуск в Linux
и Windows, системные события видимого окна и полная сверка кадров
между поверхностями остаются открытыми.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-11 07:56:35 MSK -->
<!-- content-sha256: sha256:dd8eaccdb740f36448630216212c535dabd9a7e508f794945d10a58515f7cd0d -->
<!-- FUM-MD-RECENCY:END -->
