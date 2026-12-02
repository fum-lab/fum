# Системный шрифт через CoreText

Для macOS 27.3 и Swift 6.4 в каталоге доступны 2146 ключей CoreText. [Выбор частей](../подключение-macOS.json) передаётся генератору. Он проверяет SHA-256 отчёта и частей, число и уникальность ключей. Для нового пространства имён добавьте соответствующие номера в JSON и повторите генерацию. Нужны доверенный выпуск и повторная проверка компиляции. Прямые вызовы CoreText через MCP не открыты. Собственный рендер на Metal от этих операций не зависит.

Из корня выполните в bash или zsh с Xcode и зависимостями приложения.

```sh
set -eo pipefail
mkdir -p .fum-sdk
swift run фум-привязки --подключить-sdk Приложения/FUMA/Привязки/arm64-apple-macos27.3 Приложения/FUMA/Привязки/подключение-macOS.json Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПодключениеSDK.swift
swift build --package-path Приложения/FUMA/macOS --product fum
fum="$(swift build --package-path Приложения/FUMA/macOS --show-bin-path)/fum"
dir=Приложения/FUMA/Привязки/CoreText
"$fum" --перевести-вызовы-в-swift < "$dir/проверка.jsonl" > .fum-sdk/ct.swift
cmp "$dir/перевод.swift" .fum-sdk/ct.swift
swiftc -swift-version 6 -warnings-as-errors .fum-sdk/ct.swift -o .fum-sdk/ct
"$fum" --поток-нативных-вызовов < "$dir/проверка.jsonl" > .fum-sdk/ct1
.fum-sdk/ct < "$dir/проверка.jsonl" > .fum-sdk/ct2
jq -ne --slurpfile a .fum-sdk/ct1 --slurpfile b .fum-sdk/ct2 '
 def clean: map(del(.["процесс"]));
 ($a|clean) == ($b|clean) and ($a|length)==8 and
 ([$a[0:3][]["результат"]|fromjson] == ["@kind","@font",18]) and
 all($a[3:7][]; (.["результат"]|tonumber) > 0) and
 $a[7]["ошибка"] == "тип-ссылки"'
jq -nc 'range(0;2146;32) as $n | {id:($n|tostring),"операция":"каталог-функций","аргументы":{"префикс":"CoreText.","начало":($n|tostring)}}' |
  "$fum" --поток-нативных-вызовов | jq -r '.["результат"]|fromjson|.["функции"][]["операция"]' | LC_ALL=C sort > .fum-sdk/ct-active
awk -F'"' '$2 ~ /^CoreText[.]/ {print $2}' Приложения/FUMA/Привязки/arm64-apple-macos27.3/модуль-{197,198,199,200,201}.swift | LC_ALL=C sort > .fum-sdk/ct-release
cmp .fum-sdk/ct-active .fum-sdk/ct-release
wc -l .fum-sdk/ct-active
```

Ожидаются true и 2146 ключей. Из восьми ответов исключён только PID. В проверке создаётся системный шрифт 18 пунктов, читаются размер, единицы на em, число глифов и вертикальные метрики. Последняя команда передаёт неверный тип ссылки. Параметры системного шрифта зависят от версии ОС. Сверка каталога не доказывает исполнение всех операций.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 17:44:14 MSK -->
<!-- content-sha256: sha256:7874eb0d9a28cd01b539b59925aa702b803164e71009bffd5babf39e2412246f -->
<!-- FUM-MD-RECENCY:END -->
