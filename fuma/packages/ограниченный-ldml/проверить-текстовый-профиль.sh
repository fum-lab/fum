#!/bin/bash
set -euo pipefail

probe=${1:?}
out=${2:?}
root=$(cd "$(dirname "$0")/../../.." && pwd -P)
[[ "$probe" = /* && -x "$probe" && "$out" = /* ]]
mkdir "$out"
mkdir "$out/повтор"
cases="$root/fuma/packages/ограниченный-ldml/числа.json"
jq -c '.[]' "$cases" > "$out/случаи.jsonl"
n=0
while IFS= read -r row; do
  n=$((n + 1))
  integer=$(jq -r '."целое"' <<< "$row")
  tenth=$(jq -r '."десятая" // "-"' <<< "$row")
  if refusal=$(jq -er '."ожидание" | objects | ."отказ"' <<< "$row"); then
    if "$probe" текстовый-профиль-часов "$root" "$integer" "$tenth" "$out/$n.png" > "$out/$n.json" 2> "$out/$n.err"; then
      printf 'Ожидался отказ %s\n' "$refusal" >&2
      exit 1
    fi
    [[ ! -s "$out/$n.json" && ! -e "$out/$n.png" ]]
    grep -Fq "$refusal" "$out/$n.err"
    continue
  fi
  for directory in "$out" "$out/повтор"; do
    "$probe" текстовый-профиль-часов "$root" "$integer" "$tenth" "$directory/$n.png" > "$directory/$n.json"
    [[ -s "$directory/$n.png" ]]
  done
  jq -e --argjson row "$row" '
    [."категория", ."число", ."подпись"] == $row."ожидание" and
    ."целое" == $row."целое" and ."десятая" == $row."десятая" and
    (."границыГрафем" | length > 1)
  ' "$out/$n.json" >/dev/null
  cmp "$out/$n.json" "$out/повтор/$n.json"
  cmp "$out/$n.png" "$out/повтор/$n.png"
done < "$out/случаи.jsonl"

"$probe" металл-шрифта "$root/Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf" \
  "$root/fuma/packages/метрики-ttf/определение.json" "$root/fuma/packages/контур-ttf/определение.json" \
  "$root/fuma/packages/растр-metal/определение.json" "$out/прежний.png" > "$out/прежний.json"
[[ $(shasum -a 256 < "$out/прежний.png" | cut -d " " -f 1) == a664b59609654ffe68626988fc0fbfe47a8872b5c58ddb0359abc9051c66effe ]]
printf 'Проверено эталонных случаев: %s. Повтор и прежний растр совпали.\n' "$n"
