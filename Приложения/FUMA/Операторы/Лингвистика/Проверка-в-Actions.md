# Лингвистический профиль FUMA в GitHub Actions

[Ручной workflow](../../../../.github/workflows/fuma-linguistics.yml) проверяет контекстную ячейку из [PR № 125](https://github.com/fum-lab/fum/pull/125) для интеграции по [задаче № 1](https://github.com/fum-lab/fum/issues/1). Он фиксирует ревизию, среду, результаты 58 положительных и 16 отрицательных фикстур и проверяет повтор CLI из журнала после удаления исходных файлов.

## Первый прогон

[Запуск 47706799606](https://github.com/fum-lab/fum/actions/runs/47706799606) проверил `e3726718efe1acadad21c61808a461b3d52de254`. SHA-256 workflow `d2e85ee65c35fb206c41d80d4730a50d6107c993bdf3585caaa026100a800972`. Артефакт этого запуска содержит `environment.txt`, `fixtures.json` и `rejections.json`.

Из чистого checkout на macOS 27.0.1 ARM64 прошли все 74 фикстуры, включая точные коды 16 отказов и повтор полного наблюдения harness. SHA-256 набора `04ced7cc84fa3894d469d1c573d737d84136219ccd462f0c5c9149724250d9b5`, графа `1f3670730eb82a4c0602f27f76b44150de32ef4f97d8d7005e1431b25cece1fb`. Эталон LinguisticKit в этом профиле не вызывался.

Шаг CLI завершился кодом 1 до повтора. Образ `xcode-27` предоставил Xcode 27.1 (27A9275), Swift 6.4. Компилятор остановился на сгенерированных привязках `BindWidgetKit` из выпуска SDK macOS 27.3. В SDK runner типы `ActivityFamily`, `DynamicIsland` и связанные функции помечены недоступными для macOS.

Отдельная чистая локальная сборка тех же исходников CLI с Xcode 27.3 (27C5035i) прошла. Новый процесс восстановил полное наблюдение `sha256:ebaac54183d7454b88e0372379a69e3f3b03ccc4840d6d9263248368f2933412` после удаления файлов определения и входа. Префикс журнала сохранился. Приёмка CLI в GitHub Actions остаётся открытой до прогона с совместимым SDK.

## Повтор на SDK 27.2

[Запуск 47707770168](https://github.com/fum-lab/fum/actions/runs/47707770168) проверил `a49a7b97b1cee90bda3e43408eb4f8b36c6e23e3`. Workflow SHA-256 `6448b2e62d92f8962a75a606f23a2ffd54683f5f718142126363ad90b4cab001`. Все 74 фикстуры прошли. На Xcode 27.2 (27B52) и SDK 27.2 адресная проверка отклонила `ActivityFamily` и `DynamicIsland` до полной сборки.

Сборка CLI теперь выбирает Xcode 27.3 с SDK 27.3 и сохраняет версию инструментария отдельно. При отсутствии этого Xcode она завершается с явной диагностикой и сохраняет уже полученные квитанции фикстур. В [описании образа GitHub](https://github.com/actions/runner-images/blob/main/images/macos/xcode-27-arm64-Readme.md#xcode) перечислены Xcode 27.0–27.2.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-07 01:07:13 MSK -->
<!-- content-sha256: sha256:83ebe0f69485696dea2e27acbcebd6bacb164440238d4024f8d5a176125a28fd -->
<!-- FUM-MD-RECENCY:END -->
