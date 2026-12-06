# Modelj khoda Codex

`fum-modelj-khoda` vozvraschaet modelj tochnogo khoda po yavno zadannomu JSONL.

```sh
swift run fum-modelj-khoda "$JSONL" "$THREAD_UUID" "$TURN_UUID"
swift run fum-modelj-khoda --avtor "$JSONL" "$THREAD_UUID" "$TURN_UUID"
```

Peredayte absolyutnyij putj k obychnomu fajlu i doverennyye UUID zadachi i khoda. Instrument sveryaet `session_meta` i ischet tochnyij `turn_context`. Он читает до 64 КиБ начала и до 1 МиБ хвоста. Если в корректном хвосте нет точного UUID хода, инструмент проверяет до 4 МиБ хвоста, чтобы принять длинный ход. Проверки свежести, принадлежности файла и согласованности снимка применяются к обоим чтениям. V vyvode tolko imya modeli ili `UNKNOWN`.

Для текущего хода принимается файл, изменённый за последние 300 секунд. Будущая метка отклоняется. Для UUIDv7 время записи должно быть не раньше создания идентификатора хода. Проверка работает по открытому дескриптору. Совпадение обоих UUID обязательно.

`--archive` первым аргументом отключает только сравнение с текущими часами для исторического чтения. Коммит этот режим не использует. `--avtor` форматирует запись контекста для просмотра. Код 0 означает найденную запись, 1 означает `UNKNOWN`, 2 означает ошибку аргументов.

До исправления читатель принимал файл старше хода. `swift test --filter свежестьОтносительноХода` проверяет границы времени и несовпадение хода.

Flag `--diagnostika` pri `UNKNOWN` vyivodit v stderr kod prichinyi bez soderzhimogo JSONL. `turn-context-unavailable-in-tail` oznachayet, chto v prochitannom khvoste net zapisi dlya tochnogo UUID khoda.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-06 10:42:16 MSK -->
<!-- content-sha256: sha256:3e8a7cd7c1b7a3e6aac0e1f5d415f08f73c634cff9ff9cc8d909802bf16a9b3b -->
<!-- FUM-MD-RECENCY:END -->
