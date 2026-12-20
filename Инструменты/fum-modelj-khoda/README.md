# Modelj khoda Codex

`fum-modelj-khoda` vozvraschaet modelj tochnogo khoda po yavno zadannomu JSONL.

```sh
swift run fum-modelj-khoda "$JSONL" "$THREAD_UUID" "$TURN_UUID"
swift run fum-modelj-khoda --avtor "$JSONL" "$THREAD_UUID" "$TURN_UUID"
```

Передайте абсолютный путь к обычному файлу и доверенные UUID задачи и хода. Инструмент сверяет session_meta в первых 64 КиБ и проверяет все полные записи turn_context в последних 4 МиБ. Один байт перед окном определяет, начинается ли первая запись сразу после LF. Обрезанная запись пропускается. Противоречащие имена модели для одного хода приводят к отказу даже по разные стороны границы 1 МиБ. Если контекст целиком за пределом окна, результат остаётся UNKNOWN. При чтении проверяются свежесть, владелец и неизменность файла.

Для текущего хода принимается файл, изменённый за последние 300 секунд. Будущая метка отклоняется. Для UUIDv7 время записи должно быть не раньше создания идентификатора хода. Проверка работает по открытому дескриптору. Совпадение обоих UUID обязательно.

`--archive` первым аргументом отключает только сравнение с текущими часами для исторического чтения. Коммит этот режим не использует. `--avtor` форматирует запись контекста для просмотра. Код 0 означает найденную запись, 1 означает `UNKNOWN`, 2 означает ошибку аргументов.

До исправления читатель принимал файл старше хода. `swift test --filter свежестьОтносительноХода` проверяет границы времени и несовпадение хода.

Flag `--diagnostika` pri `UNKNOWN` vyivodit v stderr kod prichinyi bez soderzhimogo JSONL. `turn-context-unavailable-in-tail` oznachayet, chto v prochitannom khvoste net zapisi dlya tochnogo UUID khoda.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-20 14:43:19 MSK -->
<!-- content-sha256: sha256:5c3c5a90a04b52b06b61a3f5ebd87b9f2d58f467d6084743a36ca3032a3014d3 -->
<!-- FUM-MD-RECENCY:END -->
