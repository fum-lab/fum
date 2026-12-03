#!/bin/bash
set -euo pipefail
fum=${1:?Укажите абсолютный путь к fum}
[[ "$fum" = /* && -x "$fum" && "$(sw_vers -productVersion)" = 27.3 ]] || exit 2
cd "$(dirname "$0")"
{
  jq -c 'select(.id != "run" and (.id|startswith("show")|not))' показ.jsonl
  cat документ.jsonl
} | "$fum" --поток-нативных-вызовов | jq -es '
  def p($n): .["probe"+($n|tostring)];
  def value($n): p($n)."результат"|fromjson;
  if (map(."процесс")|unique|length)!=1 or (map(.id)|unique|length)!=length
     or (map(select(has("ошибка"))|.id)!=["probe3","probe4","probe5","probe14"])
  then error("Изменился набор ответов. Проверьте, устранено ли ограничение привязки.") else . end |
  INDEX(.id) |
  if value(1)==false and value(2)==value(13) and value(2)[1][0]>0 and
     p(3)."ошибка"=="тип-ссылки" and p(4)."ошибка"=="неверные-аргументы" and
     p(5)."ошибка"=="тип-ссылки" and value(6)==null and value(7)==true and
     value(8)==null and value(10)==0.12 and p(14)."ошибка"=="тип-ссылки"
  then {scrollDrawsBackground:value(1),needsDisplay:value(7),setterError:p(14)."ошибка"}
  else error("Проверьте ответы сцены") end'
