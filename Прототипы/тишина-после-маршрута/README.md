# Раскадровка «Тишины после маршрута»

[Сценарий и монтажный лист](сценарий.md) задают 16 кадров на 4:32. Редактируемый источник `Кадры.swift` рисует повторяющийся общий план остановки, автобус, героиню, освещение и отметку резерва. Это черновые схемы для проверки композиции и последовательности. Титры временно замещают детали реквизита и салона. Все рисунки оригинальные, внешние изображения отсутствуют. Для локального рендера применяется системная Verdana.

Из этого каталога на macOS со Swift 6, ImageMagick и Fontconfig:

```sh
out=$(mktemp -d)
swift -swift-version 6 -strict-concurrency=complete Кадры.swift "$out/кадры"
font=$(fc-match -f '%{file}' Verdana)
test -f "$font"
for frame in "$out"/кадры/*.svg; do
    magick -font "$font" "$frame" "${frame%.svg}.png" || exit
done
magick montage "$out"/кадры/*.png -geometry 240x135+2+2 -tile 4x4 "$out/раскадровка.png"
```

SVG и PNG — производные. Для рабочего аниматика остаются монтаж по таймкодам, черновой звук и просмотр.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-12 01:32:27 MSK -->
<!-- content-sha256: sha256:ce5c546afdb137a96d71a786c85ec361d97bdec848aba1db4374984844afe760 -->
<!-- FUM-MD-RECENCY:END -->
