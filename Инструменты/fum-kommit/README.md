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

Instrument ne vypolnyayet push i ne zapuskayet khuki. Dopusk i obyazateljnyye
proverki FUM vypolnyayutsya do vyzova `kommit`. Pokazannyij plan sam po sebe
ne podtverzhdayet priyomku.

<!-- FUM-MD-RECENCY:BEGIN -->
<!-- last-content-edit: 2026-12-02 03:01:55 MSK -->
<!-- content-sha256: sha256:cddadaf61be8b6c8188ebef454f159395c6aecbceb22f274e41ec7a0a33be44c -->
<!-- FUM-MD-RECENCY:END -->
