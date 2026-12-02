# Metal в рантайме FUMA и в переводе

На macOS 27.3 со Swift 6.4 подключены все 3181 ключ выпуска Metal из модулей 513 и 514. Совпадение перечней проверяется отдельно от исполнения. Один пример использует четыре привязки размеров и операцию адаптера. Остальные ключи этим примером не исполняются. Для более ранних систем регистрация этих двух модулей отключена.

Адаптер `FUMA.Metal.coverage(Paths,Int,Int)` принимает пути из [графа контура](../../../../fuma/packages/контур-ttf/определение.json), ширину и высоту. Координаты удвоены. Первый пиксель ответа расположен вверху слева. Ограничения этой операции — до 128 путей и 64×64 пикселя. Через локальный fum-mcp доступен адаптер с фиксированным шейдером. Произвольный MSL и весь каталог Metal через MCP не открываются.

## Воспроизведение

Выполните из корня в bash или zsh. Нужны Mac с Metal, Xcode, зависимости приложения и jq.

```sh
set -eo pipefail
mkdir -p .fum-sdk
swift build --package-path Приложения/FUMA/macOS --product fum
fum="$(swift build --package-path Приложения/FUMA/macOS --show-bin-path)/fum"
dir=Приложения/FUMA/Привязки/Metal
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" > .fum-sdk/metal.swift
cmp "$dir/перевод.swift" .fum-sdk/metal.swift
swiftc -swift-version 6 -warnings-as-errors .fum-sdk/metal.swift -o .fum-sdk/metal
"$fum" --поток-нативных-вызовов < "$dir/проверка.jsonl" > .fum-sdk/met1
.fum-sdk/metal < "$dir/проверка.jsonl" > .fum-sdk/met2
jq -ne --slurpfile a .fum-sdk/met1 --slurpfile b .fum-sdk/met2 '
 def clean: map(del(.["процесс"]));
 ($a|clean) == ($b|clean) and ($a|length)==6 and
 ([$a[0:5][]["результат"]|fromjson] == ["@grid",960,220,1,[255,255,255,255,255,0,0,255,255,0,0,255,255,255,255,255]]) and
 $a[5]["сбой"] == {"домен":"FUMA.Metal","код":2}'
jq -nc 'range(0;3181;32) as $n | {id:($n|tostring),"операция":"каталог-функций","аргументы":{"префикс":"Metal.","начало":($n|tostring)}}' |
  "$fum" --поток-нативных-вызовов | jq -r '.["результат"]|fromjson|.["функции"][]["операция"]' | LC_ALL=C sort > .fum-sdk/metal-active
awk -F'"' '$2 ~ /^Metal[.]/ {print $2}' Приложения/FUMA/Привязки/arm64-apple-macos27.3/модуль-51[34].swift | LC_ALL=C sort > .fum-sdk/metal-release
cmp .fum-sdk/metal-active .fum-sdk/metal-release
wc -l .fum-sdk/metal-active
```

Ожидаются true и 3181 ключ. Из сравнения исключается только PID. В наборе есть рамка с прозрачным центром и отказ при нулевой ширине.

## Обновление производных файлов

```sh
swift run фум-привязки --подключить-metal Приложения/FUMA/Привязки/arm64-apple-macos27.3 Приложения/FUMA/macOS/Sources/ИсполнениеОператора
swift run фум-привязки --растр-metal Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/РастрMetal.swift fuma/packages/растр-metal/покрытие.metal > Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиРастра.swift
```

После пересборки приложения переведите проверку в `перевод.swift`. Для низкоуровневых операций источником остаётся выпуск SDK. Для покрытия используется один исходник адаптера и одна сигнатура. Тест сверяет код и шейдер в самостоятельной программе с первичными файлами. Шейдер сверяется с результатом графа FUMA в тестах шрифтов.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 17:40:15 MSK -->
<!-- content-sha256: sha256:e1d393cc96c0f6e6f4243bbcb6e357eac94148ebf60d3d07c6d124db614878b8 -->
<!-- FUM-MD-RECENCY:END -->
