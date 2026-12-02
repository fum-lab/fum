# Modelj khoda Codex

`fum-modelj-khoda` vozvraschaet modelj tochnogo khoda po yavno zadannomu JSONL.

```sh
swift run fum-modelj-khoda "$JSONL" "$THREAD_UUID" "$TURN_UUID"
swift run fum-modelj-khoda --avtor "$JSONL" "$THREAD_UUID" "$TURN_UUID"
```

Peredayte absolyutnyij putj k obychnomu fajlu i doverennyye UUID zadachi i khoda. Instrument sveryaet `session_meta` i ischet tochnyij `turn_context`. On chitaet do 64 KiB nachala i do 1 MiB khvosta. V vyvode tolko imya modeli ili `UNKNOWN`.

Kod 0 oznachaet podtverzhdyonnuyu modelj, kod 1 — `UNKNOWN`, kod 2 — oshibku argumentov. Pri `UNKNOWN` imya avtora Git — `FUM Codex`.

Flag `--avtor` pokazyivayet polnoye imya avtora s modeljyu i podtverzhdyonnyim `effort` iz togo zhe khoda. Bez flaga format vyivoda ostayotsya prezhnim.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 03:58:39 MSK -->
<!-- content-sha256: sha256:d92f71f749458b845cfa14b79909c2cde9ede89baf194a67d4b7412cd16f6f8c -->
<!-- FUM-MD-RECENCY:END -->
