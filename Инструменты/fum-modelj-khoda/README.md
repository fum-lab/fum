# Modelj khoda Codex

`fum-modelj-khoda` vozvraschaet modelj tochnogo khoda po yavno zadannomu JSONL.

```sh
swift run fum-modelj-khoda "$JSONL" "$THREAD_UUID" "$TURN_UUID"
swift run fum-modelj-khoda --avtor "$JSONL" "$THREAD_UUID" "$TURN_UUID"
```

Peredayte absolyutnyij putj k obychnomu fajlu i doverennyye UUID zadachi i khoda. Instrument sveryaet `session_meta` i ischet tochnyij `turn_context`. On chitaet do 64 KiB nachala i do 1 MiB khvosta. V vyvode tolko imya modeli ili `UNKNOWN`.

Kod 0 oznachaet podtverzhdyonnuyu modelj, kod 1 — `UNKNOWN`, kod 2 — oshibku argumentov. Pri `UNKNOWN` imya avtora Git — `FUM Codex`.

Flag `--avtor` pokazyivayet polnoye imya avtora s modeljyu i podtverzhdyonnyim `effort` iz togo zhe khoda. Bez flaga format vyivoda ostayotsya prezhnim.

Flag `--diagnostika` pri `UNKNOWN` vyivodit v stderr kod prichinyi bez soderzhimogo JSONL. `turn-context-unavailable-in-tail` oznachayet, chto v prochitannom khvoste net zapisi dlya tochnogo UUID khoda.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-04 20:27:09 MSK -->
<!-- content-sha256: sha256:83093fc26a00ea9f4eed447d41c1a19706a0a8587c62e909a3455c822d82bb74 -->
<!-- FUM-MD-RECENCY:END -->
