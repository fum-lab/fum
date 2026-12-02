# Sozdaniye tochnogo kommita

Podgotovjte indeks i peredayte fizicheskij absolyutnyij putj k svoemu derevu.
Komanda `plan` vozvraschaet polnyij ref vetki, OID roditelya i OID dereva na tryokh strokakh.

```sh
swift run fum-kommit plan "$REPO" "$FILE"
swift run fum-kommit kommit "$REPO" "$REF" "$PARENT" "$TREE" "$MESSAGE" "$FILE"
```

Peredayte polnyij spisok fajlov iz indeksa otdeljnymi argumentami. Komanda
`kommit` povtorno sveryaet sostav i derevo, sozdayot obyyekt kommita i prodvigayet
vetku `fum-lab/fum/master` ili vetku s prefiksom `codex/`, yesli yeyo vershina
sovpadayet s ozhidayemoj. Dlya `fum-lab/fum/master` instrument beret adres avtora
i dannyye kommittera iz ozhidayemogo roditelya s avtorom `FUM Codex`.
Modelj iz roditelya ne perenositsya. Dlya `codex/` imya i pochtu zadaet
lokaljnaya Git-konfiguraciya. Rezultat — OID kommita.

Dlya zapisi modeli tekuschego khoda v imya avtora na `fum-lab/fum/master`
ispoljzujte variant s absolyutnyim putyom k JSONL i tochnyimi UUID zadachi i khoda.

```sh
swift run fum-kommit kommit-s-modelju "$REPO" "$REF" "$PARENT" "$TREE" "$MESSAGE" \
  "$JSONL" "$THREAD_UUID" "$TURN_UUID" "$FILE"
```

Instrument sam vyizyivayet obschee chteniye [`fum-modelj-khoda`](../fum-modelj-khoda/README.md)
i zapisyiwayet `FUM Codex [<modelj>; effort=<usiliye>]`, yesli oba znacheniya
najdenyi v tochnom khode. Bez podtverzhdyonnogo usiliya ostayotsya `FUM Codex [<modelj>]`.
Pri nedostupnyikh ili protivorechivyikh dannyikh on zapisyiwayet `FUM Codex`.
Pochta avtora i dannyye kommittera sokhranyayutsya. Komanda `kommit` bez
konteksta khoda na glavnoj vetke ispoljzuyet `FUM Codex`.

Instrument ne vypolnyayet push i ne zapuskayet khuki. Dopusk i obyazateljnyye
proverki FUM vypolnyayutsya do vyzova `kommit`. Pokazannyij plan sam po sebe
ne podtverzhdayet priyomku.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 03:58:39 MSK -->
<!-- content-sha256: sha256:edea1de1488a31b3ffd145e951bac8f7870273912adc94a62e6718c9a7e4b65f -->
<!-- FUM-MD-RECENCY:END -->
