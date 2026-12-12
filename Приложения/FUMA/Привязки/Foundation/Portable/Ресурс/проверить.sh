#!/bin/bash
# Проверяем обе программы в одном каталоге сборки до и после добавления ресурса.
set -euo pipefail
runtime=${1:?Нужен путь к fum}
compiled=${2:?Нужен путь к переводу}
work=${3:?Нужен новый каталог сборки}
shift 3
dir=$(cd "$(dirname "$0")" && pwd -P)
name=FUMA-resource-419c.txt
mkdir "$work"
work=$(cd "$work" && pwd -P)
copy=(cp)
if [[ $(uname -s) == Darwin ]]; then copy+=(-c); fi
"${copy[@]}" "$runtime" "$work/fum"
"${copy[@]}" "$compiled" "$work/translated"
# Даже когда файл есть в рабочем каталоге, поиск должен зависеть от комплекта программы.
cd "$dir"
run(){
  local mode=$1
  shift
  "$@" < проверка.jsonl |
    jq -cseS --arg mode "$mode" --arg path "$work/$name" --slurpfile expected ожидание.jsonl '
      def absent:
        if .id=="4" then {id,"ошибка":"ошибка-api","сбой":{"домен":"FUMA.Bundle","код":1}}
        elif (.id|tonumber) as $n | (($n>=5 and $n<=10) or $n>=14) then {id,"ошибка":"неизвестная-ссылка"}
        else . end;
      def present:
        if .id=="7" then .["результат"]=($path|tojson) else . end;
      map(del(."процесс")) |
      if length==16 and .==($expected|map(if $mode=="absent" then absent else present end))
      then . else error("Ответы расходятся с ожиданием " + $mode) end'
}
for mode in absent present; do
  if [[ $mode == present ]]; then
    cp "$name" "$work/$name"
    cmp "$name" "$work/$name"
  fi
  a=$(run "$mode" "$@" "$work/fum" --поток-нативных-вызовов)
  b=$(run "$mode" "$@" "$work/translated")
  [[ $a == "$b" ]] || exit 1
  echo "Foundation/Ресурс $mode 16 OK"
done
# Каталог создан этим запуском. При отказе оставляем обе копии для разбора.
rm -f "$work/fum" "$work/translated"
