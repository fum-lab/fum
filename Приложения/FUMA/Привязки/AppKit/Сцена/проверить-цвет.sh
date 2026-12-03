#!/bin/bash
set -euo pipefail
fum=${1:?Укажите абсолютный путь к fum}
[[ "$fum" = /* && -x "$fum" && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
cd "$(dirname "$0")"
"$fum" --поток-нативных-вызовов < цвет.jsonl | jq -es '
  def readback($id): map(select(.id==$id)) | if length==1 then .[0]."результат"|fromjson else error($id) end;
  def rgba($prefix): [readback($prefix+"R"), readback($prefix+"G"), readback($prefix+"B"), readback($prefix+"A")] | map(. * 255 | round);
  if (map(."процесс")|unique|length)!=1 or any(.[];has("ошибка")) or readback("draw")!=true
    then error("Сбой вызова или смена процесса") else . end |
  {before:rgba("before"),after:rgba("after"),text:rgba("text")} |
  if . == {before:[255,255,255,255],after:[184,240,219,255],text:[22,48,78,255]}
    then . else error("Цвет поля не совпал") end'
