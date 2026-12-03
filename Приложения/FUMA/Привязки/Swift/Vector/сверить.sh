#!/bin/bash
# Печатает сверенный отчёт. Не вызывает случайные операции из списка потерь.
set -euo pipefail
export LC_ALL=C
[[ $# == 3 ]] || { echo 'Нужны генератор, прежний каталог Swift SIL и новый каталог' >&2; exit 2; }
tool=$1
old=$2
new=$3
here=$(dirname "$0")
sil=$here/../SIL
before=$old/модуль-0.json
after=$new/модуль-0.json
ledger=отсев-специализаций.json
loss=$here/потеря-случайных.json
sha() { shasum -a256 "$1" | awk '{print $1}'; }
[[ $(sha "$before") == "$(jq -er '."доSHA256"' "$loss")" ]]
cmp "$old/реестр.json" "$new/реестр.json"
for dir in "$old" "$new"; do
  [[ $(cat "$dir/стадия.txt") == -emit-sil ]]
  [[ $(sha "$dir/модуль-0.json") == "$(jq -er '."отчёт"' "$dir/модуль-0.json.sil")" ]]
  "$tool" --диагностика-sdk "$dir" | cmp - "$dir/диагностика.json"
done
cmp "$old/$ledger" "$sil/$ledger"
jq -es 'length == 2 and (.[1] | map(select(has("протокол")|not))) == .[0]' \
  "$old/$ledger" "$new/$ledger" >/dev/null
jq 'map(select(has("протокол")))' "$new/$ledger" | cmp - "$here/отсев-протоколов.json"
stats=$(jq -es -f "$sil/сравнить.jq" "$before" "$after" "$here/отсев-протоколов.json")
"$tool" --сравнить-sdk "$old" "$new" | jq -e --argjson n "$(jq '."принято"' <<<"$stats")" '
  . == {"новые":0,"потери":[],"сохранились":$n,"уточнения":{}}' >/dev/null
# Связь с отдельной операцией допускается только как проверка каталога.
# Подменять + на &+ при исполнении нельзя.
jq -es --argjson stats "$stats" --arg old "$(sha "$before")" --arg new "$(sha "$after")" \
  --arg ledger "$(sha "$new/$ledger")" '
  .[0] as $a | .[1] as $b | .[2]."потери" as $lost
  | [$a|to_entries[] | select((.value."исход"."причина" // "") |
      contains("integer vector types do not support checked arithmetic")) | .key] as $checked
  | if ($lost|unique|length)!=42 or any($lost[]; . as $k |
        (contains(".random(in:")|not) or $b[$k]."исход"."статус"!="проверено" or $a[$k]!=$b[$k])
    then error("Потеря перегрузки random(in:)") else . end
  | if ($checked|length)!=1050 or any($checked[]; . as $k |
        ($b|has($k)) or $b[($k|sub(">\\."; ">.&"))]."исход"."статус"!="проверено")
    then error("Изменился набор операторов SIMD") else . end
  | {"доSHA256":$old,"послеSHA256":$new,"весьОтсевSHA256":$ledger,
     "сохраненыСлучайные":($lost|length),"провереныОтдельныеОперацииСПереполнением":($checked|length),
     "Swift":$stats}
' "$before" "$after" "$loss"
