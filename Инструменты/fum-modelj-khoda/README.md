# Modelj khoda Codex

`fum-modelj-khoda` vozvraschaet modelj tochnogo khoda po yavno zadannomu JSONL.

```sh
swift run fum-modelj-khoda "$JSONL" "$THREAD_UUID" "$TURN_UUID"
```

Peredayte absolyutnyij putj k obychnomu fajlu i doverennyye UUID zadachi i khoda. Instrument sveryaet `session_meta` i ischet tochnyij `turn_context`. On chitaet do 64 KiB nachala i do 1 MiB khvosta. V vyvode tolko imya modeli ili `UNKNOWN`.

Kod 0 oznachaet podtverzhdyonnuyu modelj, kod 1 — `UNKNOWN`, kod 2 — oshibku argumentov. Pri `UNKNOWN` imya avtora Git — `FUM Codex`.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 03:03:14 MSK -->
<!-- content-sha256: sha256:85dd48c12b69e087959c32eb3ff62c5d3887c120856604f817a4b23508fc3509 -->
<!-- FUM-MD-RECENCY:END -->
